"""Phrase topics and English seeds. The data lives in phrase_rows.json."""
import json
from pathlib import Path

_PATH = Path(__file__).with_name('phrase_rows.json')
_ROWS = json.loads(_PATH.read_text(encoding='utf-8'))


def _section(code, title, icon):
    return code, title, icon, '\n'.join(_ROWS[code])


GROUPS = [
    ('greet', 'Greetings & meeting people', '👋', [
        _section('hello_bye', 'Hello & goodbye', '🙋'),
        _section('intro', 'Introducing yourself', '🪪'),
        _section('smalltalk', 'Small talk', '💬'),
        _section('wishes', 'Wishes & occasions', '🎉'),
    ]),
    ('polite', 'Politeness & apologies', '🙏', [
        _section('thanks', 'Thanking people', '💐'),
        _section('sorry', 'Saying sorry', '😔'),
        _section('request', 'Asking politely', '🤲'),
        _section('reply', 'Agreeing & replying', '✅'),
        _section('formal', 'Formal courtesy', '🤝'),
    ]),
    ('shop', 'Shopping', '🛍️', [
        _section('shop_find', 'Finding things', '🔎'),
        _section('shop_price', 'Prices & bargaining', '🏷️'),
        _section('shop_try', 'Trying & choosing', '👕'),
        _section('shop_pay', 'Paying & receipts', '🧾'),
    ]),
    ('eat', 'Restaurant & food', '🍴', [
        _section('eat_table', 'Getting a table', '🪑'),
        _section('eat_order', 'Ordering', '📝'),
        _section('eat_diet', 'Diet & preferences', '🥗'),
        _section('eat_bill', 'Bill & feedback', '🧾'),
    ]),
    ('travel', 'Travel & directions', '🧭', [
        _section('dir_ask', 'Asking the way', '🗺️'),
        _section('transport', 'Bus, train & taxi', '🚌'),
        _section('airport', 'At the airport', '✈️'),
        _section('hotel', 'Hotel & stay', '🏨'),
        _section('sights', 'Sightseeing', '📸'),
    ]),
    ('work', 'Work & study', '💼', [
        _section('office', 'At work', '🏢'),
        _section('meeting', 'Meetings & email', '📧'),
        _section('class', 'In class', '🎓'),
        _section('language_help', 'Language help', '🗣️'),
    ]),
    ('health', 'Health & safety', '🩺', [
        _section('pain', 'Feeling unwell', '🤒'),
        _section('pharmacy', 'Pharmacy & doctor', '💊'),
        _section('emergency', 'Emergencies', '🚨'),
    ]),
    ('phone', 'Phone & messages', '📱', [
        _section('call', 'Phone calls', '📞'),
        _section('message', 'Texting & chat', '💬'),
        _section('tech', 'Phone & internet problems', '📶'),
    ]),
    ('feelings', 'Feelings, opinions & friends', '💞', [
        _section('feel', 'How I feel', '🙂'),
        _section('opinion', 'Opinions & preferences', '🤔'),
        _section('friends', 'Family & friends', '👨\u200d👩\u200d👧'),
        _section('invite', 'Invitations & plans', '📅'),
    ]),
    ('daily', 'Daily life', '🏡', [
        _section('time_plans', 'Time & plans', '⏰'),
        _section('weather', 'Weather talk', '🌦️'),
        _section('home_talk', 'At home', '🛋️'),
        _section('routine_talk', 'Daily routine', '🌅'),
    ]),
]

if set(_ROWS) != {s[0] for group in GROUPS for s in group[3]}:
    raise ValueError("Phrase section keys differ from the seed file")
