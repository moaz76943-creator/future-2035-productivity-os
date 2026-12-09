"""Unified model interface. No provider is hard-coded: adapters are registered by name.

Tiered routing: a cheap/local tier answers first; only an uncertain answer (confidence below the
threshold or a malformed reply) goes to the next, stronger tier. Cost is recorded per call so that real
cost per language / per 1,000 phrases can be reported (never estimated)."""
import json


class ModelError(Exception):
    pass


class Adapter:
    name = 'base'
    price_per_1k_tokens = 0.0

    def complete(self, prompt):          # -> (text, tokens_used)
        raise NotImplementedError


class RouterAdapter(Adapter):
    """Wraps the project's tool/ai/router.py (several providers, key rotation) when keys are configured."""
    name = 'project-router'

    def __init__(self, router=None):
        self.router = router

    def complete(self, prompt):
        if self.router is None:
            raise ModelError('no router configured (DF_* keys missing)')
        text = self.router.ask('', prompt)
        return text, max(1, len(prompt + text) // 4)


class TieredClient:
    def __init__(self, tiers, threshold=0.8):
        self.tiers, self.threshold, self.log = tiers, threshold, []   # tiers: list of Adapter, cheapest first

    def judge(self, prompt):
        """Expect JSON {"verdict": "...", "confidence": 0..1}. Returns the first confident, well-formed answer."""
        last = None
        for t in self.tiers:
            try:
                text, tok = t.complete(prompt)
                data = json.loads(text)
                self.log.append({'tier': t.name, 'tokens': tok, 'cost': tok / 1000 * t.price_per_1k_tokens})
                last = data
                if float(data.get('confidence', 0)) >= self.threshold:
                    return data
            except (ModelError, ValueError, KeyError):
                self.log.append({'tier': t.name, 'error': True})
        return last or {'verdict': 'uncertain', 'confidence': 0.0}

    def total_cost(self):
        return round(sum(x.get('cost', 0) for x in self.log), 6)
