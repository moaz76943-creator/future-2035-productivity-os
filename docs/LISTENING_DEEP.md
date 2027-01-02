# Listening, deeper — measured before/after

Dictation used to be the listening pack alone: 2,000 items per language,
500 a level, while the sentences pack beside it held all 5,000 sentences
(405,000 across the 81). The pool is now derived on the phone from the
sentences already downloaded, with the pack's gap variants overlaid
(`lib/features/languages/domain/listening_deep.dart`). No new pack, no
new download, no invented sentence: derivation excluded nothing in any
language (zero empty texts, zero unknown levels, zero orphan ids).

## Totals

| | before | after |
|---|---|---|
| dictation items | 162,000 | 405,000 |
| A1 | 40,500 | 117,612 |
| A2 | 40,500 | 125,388 |
| B1 | 40,500 | 101,250 |
| B2 | 40,500 | 60,750 |
| with gap scaffold | 140,583 | 140,583 (overlay, unchanged) |
| dialogue listening | 4,838 | 4,838 (unchanged) |

Per language the pool goes 2,000 → 5,000 dictation items
(A1 1,452 · A2 1,548 · B1 1,250 · B2 750), because sentence ids and
levels match 1:1 across all 81.

## The ladder

| level | starts | graded plays (first hearing included) |
|---|---|---|
| A1 | gap scaffold where built | 5 |
| A2 | gap scaffold where built | 4 |
| B1 | whole sentence | 3 |
| B2 | whole sentence | 2 |

Plays past the budget are practice: checked and shown word by word,
never recorded. Only a whole hearing spends budget; a stopped or
refused utterance spends nothing and unlocks nothing.

## Voice fairness (unchanged gates, named absences)

`voiceFor` + `speakFairly` still decide: a wrong accent or script is
refused where the grade is, and a cut-short utterance never unlocks
grading. The packs document why a language may be absent on a given
phone:

- No documented free voice (4): ceb, mn, pa-Arab-PK, tg-TJ — listening
  hides honestly unless the phone itself proves that exact voice.
- Only another accent documented (5): en-CA, en-IE, en-NZ, en-ZA, nn —
  never graded in a substitute accent; the exact voice, if installed,
  is what `voiceFor` proves.
- Gap scaffold absent (4): ja, th, zh, zh_Hant — no-space scripts
  where the generator built no gap variant; full dictation only.
- Every other language (72) has a documented device/open voice path;
  whether a given phone has it installed is still the engine list's
  word, asked fresh on every play.

Voice status counts across the 81: DEVICE_PLUS_OPEN 50,
DEVICE_NO_OPEN_NEURAL 13, RHVOICE_OR_ESPEAK 4, OPEN_LOCAL_ONLY 4,
ESPEAK_ROBOTIC_ONLY 1, ACCENT_MISMATCH_ONLY 5, NO_FREE_VOICE_FOUND 4.

## Per language (measured on content-packs, 2026-12-31)

| code | voice status | before | after | gap | dialogue |
|---|---|---|---|---|---|
| af | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1890 | 60 |
| ar | DEVICE_PLUS_OPEN | 2000 | 5000 | 1729 | 60 |
| az | ESPEAK_ROBOTIC_ONLY | 2000 | 5000 | 1691 | 60 |
| be | RHVOICE_OR_ESPEAK | 2000 | 5000 | 1813 | 60 |
| bg | DEVICE_PLUS_OPEN | 2000 | 5000 | 1812 | 60 |
| bn | DEVICE_PLUS_OPEN | 2000 | 5000 | 1836 | 60 |
| bs | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1807 | 60 |
| ca | DEVICE_PLUS_OPEN | 2000 | 5000 | 1893 | 60 |
| ceb | NO_FREE_VOICE_FOUND | 2000 | 5000 | 1922 | 60 |
| cs | DEVICE_PLUS_OPEN | 2000 | 5000 | 1753 | 60 |
| da | DEVICE_PLUS_OPEN | 2000 | 5000 | 1867 | 60 |
| de | DEVICE_PLUS_OPEN | 2000 | 5000 | 1903 | 60 |
| el | DEVICE_PLUS_OPEN | 2000 | 5000 | 1889 | 60 |
| en | DEVICE_PLUS_OPEN | 2000 | 5000 | 1928 | 60 |
| en_AU | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1927 | 60 |
| en_CA | ACCENT_MISMATCH_ONLY | 2000 | 5000 | 1928 | 60 |
| en_GB | DEVICE_PLUS_OPEN | 2000 | 5000 | 1928 | 60 |
| en_IE | ACCENT_MISMATCH_ONLY | 2000 | 5000 | 1928 | 60 |
| en_NZ | ACCENT_MISMATCH_ONLY | 2000 | 5000 | 1928 | 60 |
| en_US | DEVICE_PLUS_OPEN | 2000 | 5000 | 1928 | 60 |
| en_ZA | ACCENT_MISMATCH_ONLY | 2000 | 5000 | 1928 | 60 |
| es | DEVICE_PLUS_OPEN | 2000 | 5000 | 1890 | 60 |
| es_419 | DEVICE_PLUS_OPEN | 2000 | 5000 | 1890 | 60 |
| et | DEVICE_PLUS_OPEN | 2000 | 5000 | 1767 | 60 |
| eu | DEVICE_PLUS_OPEN | 2000 | 5000 | 1772 | 60 |
| fa | OPEN_LOCAL_ONLY | 2000 | 5000 | 1856 | 60 |
| fi | DEVICE_PLUS_OPEN | 2000 | 5000 | 1614 | 60 |
| fil | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1909 | 60 |
| fr | DEVICE_PLUS_OPEN | 2000 | 5000 | 1941 | 60 |
| fr_CA | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1891 | 60 |
| gl | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1895 | 60 |
| gu | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1911 | 60 |
| hi | DEVICE_PLUS_OPEN | 2000 | 5000 | 1919 | 60 |
| hr | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1808 | 60 |
| hu | DEVICE_PLUS_OPEN | 2000 | 5000 | 1783 | 60 |
| hy | OPEN_LOCAL_ONLY | 2000 | 5000 | 1846 | 60 |
| id | DEVICE_PLUS_OPEN | 2000 | 5000 | 1883 | 60 |
| is | DEVICE_PLUS_OPEN | 2000 | 5000 | 1839 | 60 |
| it | DEVICE_PLUS_OPEN | 2000 | 5000 | 1874 | 60 |
| ja | DEVICE_PLUS_OPEN | 2000 | 5000 | 0 | 60 |
| ka | OPEN_LOCAL_ONLY | 2000 | 5000 | 1549 | 60 |
| kk | OPEN_LOCAL_ONLY | 2000 | 5000 | 1734 | 60 |
| kn | DEVICE_PLUS_OPEN | 2000 | 5000 | 1730 | 60 |
| ko | DEVICE_PLUS_OPEN | 2000 | 5000 | 1008 | 60 |
| ky | RHVOICE_OR_ESPEAK | 2000 | 5000 | 1761 | 60 |
| lt | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1726 | 60 |
| lv | DEVICE_PLUS_OPEN | 2000 | 5000 | 1786 | 60 |
| mk | RHVOICE_OR_ESPEAK | 2000 | 5000 | 1845 | 60 |
| ml | DEVICE_PLUS_OPEN | 2000 | 5000 | 1697 | 60 |
| mn | NO_FREE_VOICE_FOUND | 2000 | 5000 | 1838 | 60 |
| mr | DEVICE_PLUS_OPEN | 2000 | 5000 | 1818 | 60 |
| ms | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1917 | 60 |
| nb | DEVICE_PLUS_OPEN | 2000 | 5000 | 1866 | 60 |
| ne | DEVICE_PLUS_OPEN | 2000 | 5000 | 1819 | 60 |
| nl | DEVICE_PLUS_OPEN | 2000 | 5000 | 1899 | 60 |
| nn | ACCENT_MISMATCH_ONLY | 2000 | 5000 | 1868 | 60 |
| pa | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 1929 | 60 |
| pa-Arab-PK | NO_FREE_VOICE_FOUND | 2000 | 5000 | 1927 | 60 |
| pl | DEVICE_PLUS_OPEN | 2000 | 5000 | 1805 | 60 |
| pt | DEVICE_PLUS_OPEN | 2000 | 5000 | 1926 | 60 |
| pt_PT | DEVICE_PLUS_OPEN | 2000 | 5000 | 1902 | 60 |
| ro | DEVICE_PLUS_OPEN | 2000 | 5000 | 1826 | 60 |
| ru | DEVICE_PLUS_OPEN | 2000 | 5000 | 1781 | 60 |
| si | DEVICE_PLUS_OPEN | 2000 | 5000 | 1816 | 60 |
| sk | DEVICE_PLUS_OPEN | 2000 | 5000 | 1761 | 60 |
| sl | DEVICE_PLUS_OPEN | 2000 | 5000 | 1786 | 60 |
| sq | DEVICE_PLUS_OPEN | 2000 | 5000 | 1885 | 60 |
| sr | DEVICE_PLUS_OPEN | 2000 | 5000 | 1835 | 60 |
| sv | DEVICE_PLUS_OPEN | 2000 | 5000 | 1852 | 60 |
| sw | DEVICE_PLUS_OPEN | 2000 | 5000 | 1810 | 60 |
| ta | DEVICE_PLUS_OPEN | 2000 | 5000 | 1764 | 55 |
| te | DEVICE_PLUS_OPEN | 2000 | 5000 | 1782 | 43 |
| tg-TJ | NO_FREE_VOICE_FOUND | 2000 | 5000 | 1880 | 60 |
| th | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 0 | 60 |
| tr | DEVICE_PLUS_OPEN | 2000 | 5000 | 1673 | 60 |
| uk | DEVICE_PLUS_OPEN | 2000 | 5000 | 1790 | 60 |
| ur | DEVICE_PLUS_OPEN | 2000 | 5000 | 1916 | 60 |
| uz | RHVOICE_OR_ESPEAK | 2000 | 5000 | 1668 | 60 |
| vi | DEVICE_PLUS_OPEN | 2000 | 5000 | 1892 | 60 |
| zh | DEVICE_PLUS_OPEN | 2000 | 5000 | 0 | 60 |
| zh_Hant | DEVICE_NO_OPEN_NEURAL | 2000 | 5000 | 0 | 60 |

Pilot before generalising: en, ar, ja, zh_Hant, th, pa-Arab-PK, ceb,
nn, en-CA derived clean (zero skipped) before the same code ran over
all 81. Sound itself was not heard by anyone; naturalness and the
actual voices on a real phone remain UNKNOWN.
