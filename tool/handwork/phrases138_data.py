"""Phrases batch 138 (wave 5, slice 592:598): ar lt lv et af gl bs sq mk be. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 592, 598
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}
LANG = {}
LANG['ar'] = """001 سأعود إليك بحلول الغد
002 يرجى رفع اليد إن كان لديك سؤال
003 حصلت على درجة عالية في الاختبار
004 سآخذ قيلولة قصيرة
005 لنذهب في نزهة في الحديقة
006 هل لديك شاحن يمكنني استعارته"""
LANG['lt'] = """001 Atsakysiu iki rytojaus
002 Pakelkite ranką, jei turite klausimą
003 Testą parašiau aukštu pažymiu
004 Trumpam numigsiu
005 Eikime į iškylą parke
006 Ar turi įkroviklį, kurį galėčiau pasiskolinti"""
LANG['lv'] = """001 Atbildēšu līdz rītdienai
002 Paceliet roku, ja ir jautājums
003 Testā saņēmu augstu atzīmi
004 Īsi nosnauzīšos
005 Dosimies pikniku parkā
006 Vai tev ir lādētājs, ko varu aizņemties"""
LANG['et'] = """001 Vastan homseks
002 Tõstke käsi, kui teil on küsimus
003 Sain testist kõrge hinde
004 Võtan kiire uinaku
005 Lähme pargis piknikule
006 Kas sul on laadija, mida laenata"""
LANG['af'] = """001 Ek sal teen môre terugkom
002 Steek jou hand op vir vrae
003 Ek het 'n hoë punt gekry
004 Ek gaan vinnig 'n slapie doen
005 Kom ons gaan piekniek in die park
006 Het jy 'n laaier om te leen"""
LANG['gl'] = """001 Respondereiche para mañá
002 Levante a man se ten unha pregunta
003 Saquei boa nota no exame
004 Vou botar unha sesta rápida
005 Imos de picnic ao parque
006 Tes un cargador que me poidas deixar"""
LANG['bs'] = """001 Javit ću se do sutra
002 Podignite ruku ako imate pitanje
003 Na testu je ocjena visoka
004 Odspavat ću malo
005 Idemo na piknik u park
006 Imaš li punjač koji mogu posuditi"""
LANG['sq'] = """001 Do të përgjigjem deri nesër
002 Ngrini dorën nëse keni pyetje
003 Mora notë të lartë në test
004 Do të bëj një sy gjumë
005 Të shkojmë për piknik në park
006 A ke karikues për hua"""
LANG['mk'] = """001 Ќе одговорам до утре
002 Кревете рака ако имате прашање
003 Добив висока оценка на тестот
004 Ќе дремнам малку
005 Да одиме на пикник во паркот
006 Имаш ли полнач за позајмување"""
LANG['be'] = """001 Адкажу да заўтра
002 Падніміце руку, калі ёсць пытанне
003 У тэсце высокая адзнака
004 Крыху ўздрамну
005 Пойдзем на пікнік у парк
006 Ці ёсць зарадка, каб пазычыць"""
T = build(LANG, A, B)
