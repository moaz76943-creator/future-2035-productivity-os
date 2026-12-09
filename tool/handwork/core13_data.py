"""Thirteenth batch: greetings, numbers, feelings, adjectives, opposites for eo, cy, ga, jv (natural, widely spoken packs at the 720 baseline)."""
from core1_build import EN as _E
from core3_data import EN as _E3
EN = {k: _E[k] for k in ('greet', 'feelings', 'adjectives', 'opposites')}
EN['numbers'] = _E3['numbers']
D = {
 'eo': {
  'greet': 'saluton|saluton|ĝis|ĝis revido|bonan matenon|bonan posttagmezon|bonan vesperon|bonan nokton|kiel vi fartas|plezuro renkonti vin|bonvolu|dankon|dankon ankoraŭ|ne dankinde|pardonu|pardonu min|ĝis poste|prizorgu vin|bonan tagon|bonvenon|kara|sinjoro|pardonpeti|inviti',
  'feelings': 'kolera|maltrankvila|enuigita|trankvila|memcerta|konfuzita|scivola|embarasita|ekscitita|dankema|kulpa|feliĉa|nostalgia|ĵaluza|soleca|nervoza|fiera|malĝoja|timigita|timema|surprizita|laca|zorgoplena|streĉita',
  'adjectives': 'bela|enuiga|okupata|malmultekosta|lerta|danĝera|malfacila|frua|facila|multekosta|fama|sana|honesta|grava|interesa|malfrua|maldiligenta|ĝentila|preta|sekura|simpla|utila',
  'opposites': 'ĉiam|neniam|komenci|fini|granda|malgranda|pura|malpura|fermita|malfermita|malvarma|varma|malhela|tago|nokto|malproksima|proksima|antaŭo|malantaŭo|alta|malalta|ene|ekstere|supren|malsupren|vera|malvera|venki|perdi|forta',
  'numbers': 'nulo|unu|du|tri|kvar|kvin|ses|sep|ok|naŭ|dek|dek unu|dek du|dek tri|dek kvar|dek kvin|dek ses|dek sep|dek ok|dek naŭ|dudek|cent|mil'},
 'cy': {
  'greet': 'helo|hei|hwyl|hwyl fawr|bore da|prynhawn da|noswaith dda|nos da|sut wyt ti|braf cwrdd â ti|os gwelwch yn dda|diolch|diolch yn fawr|croeso|sori|esgusodwch fi|wela i di wedyn|cymer ofal|diwrnod da|croeso mawr|annwyl|syr|ymddiheuro|gwahodd',
  'feelings': 'blin|pryderus|wedi diflasu|tawel|hyderus|wedi drysu|chwilfrydig|codi cywilydd|cyffrous|diolchgar|euog|hapus|hiraethus|cenfigennus|unig|nerfus|balch|trist|ofnus|swil|synnu|blinedig|poeni|dan straen',
  'adjectives': 'hardd|diflas|prysur|rhad|clyfar|peryglus|anodd|cynnar|hawdd|drud|enwog|iach|gonest|pwysig|diddorol|hwyr|diog|cwrtais|parod|diogel|syml|defnyddiol',
  'opposites': 'bob amser|byth|dechrau|diwedd|mawr|bach|glân|brwnt|ar gau|ar agor|oer|poeth|tywyll|dydd|nos|pell|agos|blaen|cefn|uchel|isel|y tu mewn|y tu allan|i fyny|i lawr|gwir|gau|ennill|colli|cryf',
  'numbers': 'sero|un|dau|tri|pedwar|pump|chwech|saith|wyth|naw|deg|un deg un|deuddeg|tri ar ddeg|pedwar ar ddeg|pymtheg|un deg chwech|dau ar bymtheg|deunaw|pedwar ar bymtheg|ugain|cant|mil'},
 'ga': {
  'greet': 'dia duit|haigh|slán|slán leat|maidin mhaith|tráthnóna maith|tráthnóna maith duit|oíche mhaith|conas atá tú|go raibh maith agat|le do thoil|buíochas|go raibh míle maith agat|fáilte romhat|tá brón orm|gabh mo leithscéal|feicfidh mé níos déanaí thú|tabhair aire|lá maith agat|fáilte|a chara|a dhuine uasail|leithscéal a ghabháil|cuireadh a thabhairt',
  'feelings': 'feargach|imníoch||socair|muiníneach|mearbhall|fiosrach|náireach|corraithe|buíoch|ciontach|sásta|cumha|éadmhar|uaigneach|neirbhíseach|bródúil|brónach|eaglach|cúthail|ag déanamh iontais|tuirseach|buartha|faoi strus',
  'adjectives': 'álainn|leadránach|gnóthach|saor|cliste|contúirteach|deacair|luath|éasca|daor|cáiliúil|sláintiúil|macánta|tábhachtach|suimiúil|déanach|leisciúil|béasach|réidh|sábháilte|simplí|úsáideach',
  'opposites': 'i gcónaí|choíche|tosú|deireadh|mór|beag|glan|salach|dúnta|oscailte|fuar|te|dorcha|lá|oíche|i bhfad|gar|tosach|cúl|ard|íseal|istigh|amuigh|suas|síos|fíor|bréagach|buachan|cailleadh|láidir',
  'numbers': 'náid|a haon|a dó|a trí|a ceathair|a cúig|a sé|a seacht|a hocht|a naoi|a deich|a haon déag|a dó dhéag|a trí déag|a ceathair déag|a cúig déag|a sé déag|a seacht déag|a hocht déag|a naoi déag|fiche|céad|míle'},
 'jv': {
  'greet': 'halo|hai|dadah|sugeng tindak|sugeng enjing|sugeng siang|sugeng sonten|sugeng dalu|piye kabare|seneng kenal|mangga|matur nuwun|suwun|sami-sami|nuwun sewu|permisi|ketemu maneh|ngati-ati|dina sing apik|sugeng rawuh|sing kinasih|bapak|njaluk ngapura|ngundang',
  'feelings': 'nesu|kuwatir|bosen|tenang|yakin|bingung|penasaran|isin|bungah banget|bersyukur|salah|seneng|kangen omah|meri|sepi|gugup|bangga|sedhih|wedi|isinan|kaget|kesel|kuwatir banget|stres',
  'adjectives': 'ayu|mboseni|sibuk|murah|pinter|mbebayani|angel|esuk|gampang|larang|kondhang|sehat|jujur|penting|menarik|telat|kesed|sopan|siap|aman|prasaja|migunani',
  'opposites': 'tansah|ora tau|miwiti|rampung|gedhe|cilik|resik|reged|ditutup|dibukak|adhem|panas|peteng|awan|bengi|adoh|cedhak|ngarep|mburi|dhuwur|asor|njero|njaba|munggah|mudhun|bener|salah|menang|kalah|kuwat',
  'numbers': 'nol|siji|loro|telu|papat|lima|nem|pitu|wolu|sanga|sepuluh|sewelas|rolas|telulas|patbelas|limalas|nembelas|pitulas|wolulas|sangalas|rong puluh|satus|sewu'},
}
DATA = {c: ('Latn', v) for c, v in D.items()}
