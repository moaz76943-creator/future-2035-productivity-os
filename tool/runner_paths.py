"""Restrict assistant context and output to ordinary project files."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FOLDERS = {'lib', 'test', 'docs', 'tool', 'assets'}


def project_file(name, *, root=ROOT):
    rel = Path(name)
    if (rel.is_absolute() or len(rel.parts) < 2 or rel.parts[0] not in FOLDERS
            or any(part.startswith('.') for part in rel.parts) or '\\' in name):
        return None
    if (rel.suffix.lower() in {'.env', '.jks', '.keystore', '.pem', '.key', '.db', '.p12'}
            or 'secret' in rel.name.lower() or rel.name in {'key.properties', 'task_context.md'}):
        return None
    path = root
    for part in rel.parts:
        path /= part
        if path.is_symlink():
            return None
    if path.exists() and (not path.is_file() or path.stat().st_nlink != 1):
        return None
    return path
