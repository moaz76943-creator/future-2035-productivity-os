#!/usr/bin/env python3
"""Checks every DF_* API key without ever printing one (the repository and its Actions logs are public).

Prints, per secret NAME: whether it is set, the HTTP status of a cheap call, and the short error
word the provider returns (for example API_KEY_INVALID, RESOURCE_EXHAUSTED), plus for Gemini the quota
that was hit and a short hash of the Google project, so keys that share one project show the same hash.
Run by .github/workflows/df-keys-check.yml (manual).
"""
import hashlib
import json
import os
import re
import urllib.error
import urllib.request

if __package__:
    from .provider_http import open_provider
else:
    from provider_http import open_provider

HERE = os.path.dirname(os.path.abspath(__file__))


def call(url, headers, body=None):
    headers = {'User-Agent': 'df-packs/1.0', **headers}   # Cloudflare (Groq) blocks Python's default one with error 1010
    req = urllib.request.Request(url, data=json.dumps(body).encode() if body else None, headers=headers,
                                 method='POST' if body else 'GET')
    try:
        with open_provider(req, timeout=40) as r:
            return r.status, r.read().decode(errors='ignore')
    except urllib.error.HTTPError as e:
        detail = e.read(8192).decode(errors='ignore')
        for name, value in headers.items():
            if name.lower() in ('authorization', 'x-goog-api-key'):
                detail = detail.replace(value.removeprefix('Bearer '), '')
        return e.code, detail
    except Exception as e:  # noqa: BLE001
        return 0, type(e).__name__


def word(text):
    m = re.search(r'"status"\s*:\s*"([A-Z_]+)"', text) or re.search(r'"code"\s*:\s*"?([A-Za-z_0-9]+)"?', text)
    return m.group(1) if m and len(m.group(1)) <= 32 else 'unavailable'


def main():
    cfg = json.load(open(os.path.join(HERE, 'models.json'), encoding='utf-8'))
    for p in cfg['providers']:
        print(f'== {p["name"]}')
        for env in p['keys']:
            key = os.environ.get(env, '')
            if not key:
                print(f'  {env}: NOT SET')
                continue
            if p['kind'] == 'gemini':
                h = {'x-goog-api-key': key}
                s1, t1 = call('https://generativelanguage.googleapis.com/v1beta/models?pageSize=1', h)
                model = p['models'][1] if len(p['models']) > 1 else p['models'][0]
                body = {'contents': [{'parts': [{'text': 'ok'}]}], 'generationConfig': {'maxOutputTokens': 8}}
                s2, t2 = call(p['url'].format(model=model), {**h, 'Content-Type': 'application/json'}, body)
                q = re.search(r'(?:quotaId|quotaMetric)\W+([A-Za-z0-9_.\-/]+)', t2)
                pr = re.search(r'project(?:s|_number)?\W{1,4}(\d{6,})', t2)
                extra = (f' quota={q.group(1)[:70]}' if q else '') + (
                    f' project#{hashlib.sha1(pr.group(1).encode()).hexdigest()[:6]}' if pr else '')
                print(f'  {env}: list={s1} {word(t1) if s1 != 200 else "ok"}; generate({model})={s2} '
                      f'{word(t2) if s2 != 200 else "ok"}{extra}')
            else:
                base = p['url'].split('/chat/completions')[0]
                h = {'Authorization': f'Bearer {key}'}
                if p['name'] == 'openrouter':
                    s, t = call(base + '/key', h)
                    info = ''
                    try:
                        d = json.loads(t).get('data', {})
                        info = f' free_tier={d.get("is_free_tier")} limit_remaining={d.get("limit_remaining")}'
                    except ValueError:
                        pass
                    print(f'  {env}: {s} {word(t) if s != 200 else "ok"}{info}')
                else:
                    s, t = call(base + '/models', h)
                    ids = re.findall(r'"id"\s*:\s*"([^"]+)"', t) if s == 200 else []
                    miss = [m for m in p['models'] if m not in ids] if ids else []
                    print(f'  {env}: {s} {word(t) if s != 200 else "ok, " + str(len(ids)) + " models"}'
                          + (f'; not listed: {", ".join(miss)}' if miss else ''))


if __name__ == '__main__':
    main()
