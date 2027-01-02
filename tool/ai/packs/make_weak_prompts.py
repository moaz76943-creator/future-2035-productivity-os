#!/usr/bin/env python3
"""Writes packs/gemini_prompt_<lang>.txt for weak languages (per-language quality notes). Used with make_ranked_requests.py."""
import os
BASE = open('packs/gemini_prompt_id.txt', encoding='utf-8').read()
HEAD, TAIL = BASE.split('## How to translate (important)')[0], '## OUTPUT FORMAT' + BASE.split('## OUTPUT FORMAT')[1]
L = {
 'ky': ('Kyrgyz (Кыргызча), Cyrillic script with ң ө ү', 'Standard literary Kyrgyz as spoken in Kyrgyzstan. Use the Kyrgyz letters ң, ө, ү correctly (never replace them with н, о, у). It must be Kyrgyz, NOT Russian and NOT Kazakh: where a real Kyrgyz word exists use it (e.g. китеп, мектеп); established Russian loanwords that Kyrgyz speakers really say (компьютер, телефон, автобус) are fine. Verbs: the dictionary form ending in -уу/-үү/-оо/-өө as in the existing app data (баруу, жазуу, жеүү). Adjectives and nouns in the base form without case or possessive endings. Common mistakes to avoid: Kazakh spellings (e.g. қ, ғ, ұ), Russian words used when Kyrgyz has its own, and word-for-word calques of English phrases.'),
 'sw': ('Swahili (Kiswahili sanifu)', 'Standard Kiswahili as used in Tanzania/Kenya. Verbs: infinitive with ku- (kuandika, kula); monosyllabic verbs keep ku- (kula, kunywa). Nouns: singular, no noun-class prefix error (mtu/watu: give mtu). Adjectives: give the common agreeing form shown in dictionaries (e.g. -zuri as nzuri/mzuri only when one form clearly fits; otherwise the root with a typical prefix). Prefer real Swahili words over English loans when both exist (daktari is fine, but "kompyuta" only for computer). Mistakes to avoid: literal English structure, wrong noun class, missing ku- on verbs, Arabic-only literary forms nobody says.'),
 'sk': ('Slovak (slovenčina)', 'Standard Slovak, NOT Czech. Use Slovak letters correctly (ä, ĺ, ŕ, ô, ľ, š, č, ž, ť, ď, ň) and Slovak vocabulary (e.g. hovoriť, nie Czech mluvit; chlieb, nie chléb). Verbs: infinitive; nouns: nominative singular; adjectives: masculine nominative singular. Mistakes to avoid: Czech forms, wrong aspect pair for a verb, literal English word order.'),
 'da': ('Danish (dansk)', 'Standard Danish (rigsdansk), NOT Norwegian. Verbs: infinitive without "at" (spise); nouns: indefinite singular without article (hus) – add the article only when the English phrase needs it. Use æ ø å correctly. Mistakes to avoid: Norwegian spellings (e.g. hva, noe), English word order, false friends.'),
 'hr': ('Croatian (hrvatski), Latin script', 'Standard Croatian (ijekavian, as used in Croatia), NOT Serbian or Bosnian forms: e.g. tisuća, kruh, zrakoplov, glazba. Use č ć š ž đ. Verbs: infinitive; nouns: nominative singular; adjectives: masculine nominative singular. Mistakes to avoid: Serbian ekavian forms (mleko, vreme), wrong aspect, literal English phrasing.'),
 'ro': ('Romanian (română)', 'Standard Romanian with correct diacritics ă â î ș ț (comma-below ș ț, never cedilla ş ţ). Verbs: infinitive with "a" (a scrie, a merge), as in the existing app data. Nouns: singular, indefinite; adjectives: masculine singular. Mistakes to avoid: Italian/Spanish-like invented forms, missing diacritics, literal English phrasing.'),
 'nb': ('Norwegian Bokmål (norsk bokmål)', 'Standard Bokmål, NOT Danish and NOT Nynorsk. Verbs: infinitive without "å" (spise); nouns: indefinite singular without article; use æ ø å correctly. Mistakes to avoid: Danish spellings (e.g. hvad, noget), Nynorsk forms (e.g. ikkje, eg), English word order.'),
 'ca': ('Catalan (català)', 'Standard Catalan (central/IEC norm), NOT Spanish: use ç, l·l, à è é í ò ó ú, apostrophes. Verbs: infinitive (menjar); nouns: singular without article; adjectives: masculine singular. Mistakes to avoid: Castilian forms, missing accents, literal English phrasing.'),
 'bs': ('Bosnian (bosanski), Latin script', 'Standard Bosnian, NOT Croatian-only or Serbian-only forms where Bosnian differs (e.g. hiljada, hljeb, zrakoplov/avion: use the form Bosnians really say, usually hljeb, sedmica, historija). Use č ć š ž đ. Verbs: infinitive; nouns: nominative singular; adjectives: masculine nominative singular. Mistakes to avoid: Serbian ekavian forms, wrong aspect, literal English phrasing.'),
}
MID = """## How to translate (important)
- Do NOT translate word by word. Give the natural, correct word or expression a native speaker would really use for that meaning in that topic. Respect {n} grammar, idioms, politeness level, word order and natural collocations (a phrase like "i would like a return ticket" must sound like what a native says at a ticket counter).
- Pick the right sense using `topic` (a "bank" in study.geography is a river bank, "bat" in sports is not the animal).
- Use the everyday, common, modern standard word. Avoid rare, literary, dialectal, machine-sounding forms. Established loanwords are fine when that is what native speakers really say.
- If you are not sure the word or phrase is correct and natural, LEAVE THE CELL EMPTY. Never guess and never fill a similar but different meaning. An empty cell is better than a wrong one.
- Do not give the same translation to two different English words unless they truly mean the same in that language.

## Rules (strict)
1. Fill every EMPTY `{c}` cell you are confident about. Cells marked `SKIP` stay `SKIP`. Do not change the first three columns.
2. One answer per cell: a word or short phrase, max 48 characters, no question mark, no final period, no commas inside (if unavoidable, quote the cell as valid CSV).
3. Language notes: {note}
4. Script and spelling: only the standard script of the language; no transliteration, no phonetic spelling, no pronunciation notes, no English words mixed in unless it is a real established loanword.
5. Religion-specific, region-specific or culture-specific concepts (e.g. Indian sweets, spices, clothing, Islamic items): leave empty unless the language has a real, established word.
6. Do not add, remove, merge, reorder or rename rows or columns. Keep the same header.
7. No explanations, comments, or markdown in the output.

"""
for c, (n, note) in L.items():
    h = HEAD.replace('`id` = Indonesian (Bahasa Indonesia, Latin script)', f'`{c}` = {n}')
    open(f'packs/gemini_prompt_{c}.txt', 'w', encoding='utf-8').write(h + MID.format(n=n.split(' (')[0], c=c, note=note) + TAIL)
