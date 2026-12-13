"""Phrases batch 138 (wave 5, slice 592:598): ar lt lv et af gl bs sq mk be. Keyed by English; gender-neutral wording; blank = unsure."""
from phrase_columns import anchored
from w5 import build
A, B = 592, 598
CODES = ['lt', 'lv', 'et', 'af', 'gl', 'bs', 'sq', 'mk', 'be']
SCRIPT = {'lt': 'Latn', 'lv': 'Latn', 'et': 'Latn', 'af': 'Latn', 'gl': 'Latn', 'bs': 'Latn', 'sq': 'Latn', 'mk': 'Cyrl', 'be': 'Cyrl'}

LANG, T = anchored(['ar', *CODES], """
I will get back to you by tomorrow=سأردّ عليك غدًا على أبعد تقدير|Atsakysiu iki rytojaus|Atbildēšu līdz rītdienai|Vastan homseks|Ek sal jou teen môre antwoord|Respondereiche para mañá|Javit ću se do sutra|Do të përgjigjem deri nesër|Ќе одговорам до утре|Адкажу да заўтра
please raise your hand if you have a question=يرجى رفع يدك إن كان لديك سؤال|Pakelkite ranką, jei turite klausimą|Paceliet roku, ja ir jautājums|Tõstke käsi, kui teil on küsimus|Steek jou hand op as jy 'n vraag het|Levante a man se ten unha pregunta|Podignite ruku ako imate pitanje|Ngrini dorën nëse keni pyetje|Кревете рака ако имате прашање|Падніміце руку, калі ёсць пытанне
I got a high grade on the test=حصلت على درجة عالية في الاختبار|Už testą gavau aukštą pažymį|Testā saņēmu augstu vērtējumu|Sain testist kõrge hinde|Ek het 'n hoë punt vir die toets gekry|Saquei boa nota no exame|Dobio sam visoku ocjenu na testu|Mora notë të lartë në test|Добив висока оценка на тестот|Я атрымаў высокую адзнаку за тэст
I am going to take a quick nap=سآخذ غفوة قصيرة|Trumpam numigsiu|Īsi nosnauzīšos|Võtan kiire uinaku|Ek gaan vinnig 'n slapie doen|Vou botar unha sesta rápida|Odspavat ću malo|Do të bëj një sy gjumë|Ќе дремнам малку|Крыху ўздрамну
let us go for a picnic in the park=لنذهب في نزهة في الحديقة|Eikime į iškylą parke|Dosimies pikniku parkā|Lähme pargis piknikule|Kom ons gaan piekniek in die park|Imos de picnic ao parque|Idemo na piknik u park|Të shkojmë për piknik në park|Да одиме на пикник во паркот|Пойдзем на пікнік у парк
do you have a charger I can borrow=هل لديك شاحن يمكنني استعارته|Ar turi įkroviklį, kurį galėčiau pasiskolinti|Vai tev ir lādētājs, ko varu aizņemties|Kas sul on laadija, mida laenata|Het jy 'n laaier om te leen|Tes un cargador que me poidas deixar|Imaš li punjač koji mogu posuditi|A ke karikues për hua|Имаш ли полнач за позајмување|Ці ёсць зарадка, каб пазычыць
""", build, A, B)
