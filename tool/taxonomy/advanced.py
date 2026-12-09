"""Concepts that no everyday learner needs first: archaic or legal function words. They stay in the packs but do not count
toward the coverage target (python3 tool/taxonomy/coverage.py --core)."""
ARCHAIC = {w.lower() for w in (
    'hereby herein hereof hereto hereinafter hereunder heretofore hitherto hither thither thence thenceforth thereafter '
    'thereby therein thereof thereon thereto thereupon therewith wherefore wherein whereof whereon whereupon whereby '
    'whereas whither whence whilst amongst amidst betwixt albeit notwithstanding forthwith nigh ere oft naught aught '
    'insofar aforesaid aforementioned henceforth hence yonder methinks perchance peradventure anent'.split())}


def is_advanced(en):
    return str(en).strip().lower() in ARCHAIC
