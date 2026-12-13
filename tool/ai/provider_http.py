"""Keep provider requests and their credentials on the original connection."""
import urllib.request
from urllib.parse import urlsplit


APPROVED_MODELS = ("gemini-4-hydrogen", "gemini-4-neon", "gemini-4-carbon",
                   "gemini-3.8-flash", "gemini-3.7-flash", "gemini-3.6-flash")


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def open_provider(request, timeout):
    target = urlsplit(request.full_url)
    if not target.hostname or target.username is not None or target.fragment:
        raise ValueError('Invalid provider endpoint')
    if target.scheme != 'https' and request.full_url != 'http://127.0.0.1:11434/v1/chat/completions':
        raise ValueError('Invalid local endpoint')
    return urllib.request.build_opener(_NoRedirect()).open(request, timeout=timeout)
