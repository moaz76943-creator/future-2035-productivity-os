#!/usr/bin/env python3
"""Adds the section titles that appeared when leaves were merged (flat 2-level tree) to every
assets/taxonomy/names/<code>.json and drops titles no longer in either taxonomy.
Order per language: Bedroom & bathroom | Shades | Sports & play | Thinking & motion verbs | Opposites"""
from pathlib import Path
import json, os, glob
HERE = os.path.dirname(os.path.abspath(__file__))
KEYS = ['Bedroom & bathroom', 'Shades', 'Sports & play', 'Thinking & motion verbs', 'Opposites']
T = {
 'af': 'Slaapkamer en badkamer|Skakerings|Sport en spel|Dink- en beweegwerkwoorde|Teenoorgesteldes',
 'ar': 'غرفة النوم والحمام|درجات الألوان|الرياضة واللعب|أفعال التفكير والحركة|الأضداد',
 'az': 'Yataq otağı və hamam|Çalarlar|İdman və oyun|Düşüncə və hərəkət feilləri|Antonimlər',
 'be': 'Спальня і ванная|Адценні|Спорт і гульні|Дзеясловы мыслення і руху|Антонімы',
 'bg': 'Спалня и баня|Нюанси|Спорт и игри|Глаголи за мислене и движение|Антоними',
 'bn': 'শোবার ঘর ও বাথরুম|রঙের ছায়া|খেলাধুলা ও খেলা|চিন্তা ও চলার ক্রিয়া|বিপরীত শব্দ',
 'bs': 'Spavaća soba i kupatilo|Nijanse|Sport i igra|Glagoli mišljenja i kretanja|Suprotnosti',
 'ca': 'Dormitori i bany|Tonalitats|Esport i joc|Verbs de pensar i moure\'s|Contraris',
 'cs': 'Ložnice a koupelna|Odstíny|Sport a hry|Slovesa myšlení a pohybu|Protiklady',
 'da': 'Soveværelse og badeværelse|Nuancer|Sport og leg|Tanke- og bevægelsesverber|Modsætninger',
 'de': 'Schlafzimmer & Bad|Farbtöne|Sport & Spiel|Denk- & Bewegungsverben|Gegensätze',
 'el': 'Υπνοδωμάτιο και μπάνιο|Αποχρώσεις|Αθλήματα και παιχνίδι|Ρήματα σκέψης και κίνησης|Αντίθετα',
 'es': 'Dormitorio y baño|Tonos|Deporte y juego|Verbos de pensamiento y movimiento|Opuestos',
 'et': 'Magamistuba ja vannituba|Varjundid|Sport ja mäng|Mõtlemise ja liikumise tegusõnad|Vastandid',
 'eu': 'Logela eta bainugela|Tonuak|Kirola eta jolasa|Pentsatzeko eta mugitzeko aditzak|Aurkakoak',
 'fa': 'اتاق خواب و حمام|طیف رنگ‌ها|ورزش و بازی|فعل‌های فکر و حرکت|متضادها',
 'fi': 'Makuuhuone ja kylpyhuone|Sävyt|Urheilu ja leikki|Ajattelun ja liikkeen verbit|Vastakohdat',
 'fil': 'Kwarto at banyo|Mga kulay-lilim|Palakasan at laro|Mga pandiwa ng isip at galaw|Magkasalungat',
 'fr': 'Chambre et salle de bain|Nuances|Sport et jeux|Verbes de pensée et de mouvement|Contraires',
 'gl': 'Dormitorio e baño|Tons|Deporte e xogo|Verbos de pensar e moverse|Contrarios',
 'gu': 'બેડરૂમ અને બાથરૂમ|રંગછટા|રમતગમત અને રમત|વિચાર અને ગતિના ક્રિયાપદો|વિરોધી શબ્દો',
 'hi': 'शयनकक्ष और स्नानघर|रंगों के शेड|खेल और खेलकूद|सोच और गति की क्रियाएँ|विलोम शब्द',
 'hr': 'Spavaća soba i kupaonica|Nijanse|Sport i igra|Glagoli mišljenja i kretanja|Suprotnosti',
 'hu': 'Hálószoba és fürdőszoba|Árnyalatok|Sport és játék|Gondolkodás és mozgás igéi|Ellentétek',
 'hy': 'Ննջարան և լոգարան|Երանգներ|Սպորտ և խաղ|Մտածողության և շարժման բայեր|Հականիշներ',
 'id': 'Kamar tidur & kamar mandi|Nuansa warna|Olahraga & bermain|Kata kerja berpikir & bergerak|Lawan kata',
 'is': 'Svefnherbergi og baðherbergi|Litbrigði|Íþróttir og leikir|Hugsunar- og hreyfisagnir|Andstæður',
 'it': 'Camera da letto e bagno|Sfumature|Sport e gioco|Verbi di pensiero e movimento|Contrari',
 'ja': '寝室とバスルーム|色合い|スポーツと遊び|思考と動きの動詞|反対語',
 'ka': 'საძინებელი და აბაზანა|ტონები|სპორტი და თამაში|აზროვნებისა და მოძრაობის ზმნები|ანტონიმები',
 'kk': 'Жатын бөлме және монша|Реңктер|Спорт және ойын|Ойлау және қозғалыс етістіктері|Қарама-қарсы сөздер',
 'kn': 'ಮಲಗುವ ಕೋಣೆ ಮತ್ತು ಸ್ನಾನಗೃಹ|ಬಣ್ಣದ ಛಾಯೆಗಳು|ಕ್ರೀಡೆ ಮತ್ತು ಆಟ|ಚಿಂತನೆ ಮತ್ತು ಚಲನೆಯ ಕ್ರಿಯಾಪದಗಳು|ವಿರುದ್ಧಾರ್ಥಕ ಪದಗಳು',
 'ko': '침실과 욕실|색조|스포츠와 놀이|생각과 움직임 동사|반대말',
 'ky': 'Жатакана жана жуунуучу бөлмө|Түскө жараша өңдөр|Спорт жана оюн|Ойлонуу жана кыймыл этиштери|Антонимдер',
 'lt': 'Miegamasis ir vonia|Atspalviai|Sportas ir žaidimai|Mąstymo ir judėjimo veiksmažodžiai|Priešingybės',
 'lv': 'Guļamistaba un vannas istaba|Nokrāsas|Sports un rotaļas|Domāšanas un kustības darbības vārdi|Pretstati',
 'mk': 'Спална и бања|Нијанси|Спорт и игра|Глаголи за мислење и движење|Спротивности',
 'ml': 'കിടപ്പുമുറിയും കുളിമുറിയും|നിറഭേദങ്ങൾ|കായികവും കളിയും|ചിന്തയുടെയും ചലനത്തിന്റെയും ക്രിയകൾ|വിപരീത പദങ്ങൾ',
 'mn': 'Унтлагын өрөө ба угаалгын өрөө|Өнгөний бүдүүвч|Спорт ба тоглоом|Сэтгэх ба хөдлөх үйл үг|Эсрэг утгатай үгс',
 'mr': 'शयनकक्ष आणि स्नानगृह|रंगछटा|खेळ आणि क्रीडा|विचार आणि हालचालीची क्रियापदे|विरुद्धार्थी शब्द',
 'ms': 'Bilik tidur & bilik mandi|Corak warna|Sukan & permainan|Kata kerja berfikir & bergerak|Lawan kata',
 'nb': 'Soverom og bad|Nyanser|Sport og lek|Tanke- og bevegelsesverb|Motsetninger',
 'ne': 'सुत्ने कोठा र बाथरूम|रङका छायाहरू|खेलकुद र खेल|सोच र गतिका क्रियाहरू|विपरीतार्थी शब्द',
 'nl': 'Slaapkamer en badkamer|Tinten|Sport en spel|Denk- en bewegingswerkwoorden|Tegenstellingen',
 'pa': 'ਬੈੱਡਰੂਮ ਅਤੇ ਬਾਥਰੂਮ|ਰੰਗਾਂ ਦੇ ਸ਼ੇਡ|ਖੇਡਾਂ ਅਤੇ ਖੇਡ|ਸੋਚ ਅਤੇ ਹਰਕਤ ਦੀਆਂ ਕਿਰਿਆਵਾਂ|ਵਿਰੋਧੀ ਸ਼ਬਦ',
 'pl': 'Sypialnia i łazienka|Odcienie|Sport i zabawa|Czasowniki myślenia i ruchu|Przeciwieństwa',
 'pt': 'Quarto e banheiro|Tons|Esporte e brincadeiras|Verbos de pensamento e movimento|Opostos',
 'ro': 'Dormitor și baie|Nuanțe|Sport și joacă|Verbe de gândire și mișcare|Contrarii',
 'ru': 'Спальня и ванная|Оттенки|Спорт и игры|Глаголы мышления и движения|Противоположности',
 'si': 'නිදන කාමරය සහ නානකාමරය|වර්ණ සෙවනැලි|ක්‍රීඩා සහ සෙල්ලම්|සිතීමේ සහ චලනයේ ක්‍රියාපද|ප්‍රතිවිරුද්ධ පද',
 'sk': 'Spálňa a kúpeľňa|Odtiene|Šport a hry|Slovesá myslenia a pohybu|Protiklady',
 'sl': 'Spalnica in kopalnica|Odtenki|Šport in igra|Glagoli mišljenja in gibanja|Nasprotja',
 'sq': 'Dhoma e gjumit dhe banjo|Nuanca|Sport dhe lojë|Foljet e të menduarit dhe lëvizjes|Të kundërtat',
 'sr': 'Спаваћа соба и купатило|Нијансе|Спорт и игра|Глаголи мишљења и кретања|Супротности',
 'sv': 'Sovrum och badrum|Nyanser|Sport och lek|Tanke- och rörelseverb|Motsatser',
 'sw': 'Chumba cha kulala na bafu|Vivuli vya rangi|Michezo na kucheza|Vitenzi vya kufikiri na kusonga|Maneno kinyume',
 'ta': 'படுக்கையறை மற்றும் குளியலறை|நிற வேறுபாடுகள்|விளையாட்டு மற்றும் ஆட்டம்|சிந்தனை மற்றும் இயக்க வினைகள்|எதிர்ச்சொற்கள்',
 'te': 'పడకగది మరియు స్నానాల గది|రంగు ఛాయలు|క్రీడలు మరియు ఆటలు|ఆలోచన మరియు కదలిక క్రియలు|వ్యతిరేక పదాలు',
 'th': 'ห้องนอนและห้องน้ำ|เฉดสี|กีฬาและการเล่น|คำกริยาการคิดและการเคลื่อนไหว|คำตรงข้าม',
 'tr': 'Yatak odası ve banyo|Tonlar|Spor ve oyun|Düşünme ve hareket fiilleri|Zıt anlamlılar',
 'uk': 'Спальня і ванна|Відтінки|Спорт і ігри|Дієслова мислення і руху|Протилежності',
 'ur': 'خواب گاہ اور غسل خانہ|رنگوں کے شیڈ|کھیل اور کھیل کود|سوچ اور حرکت کے افعال|متضاد الفاظ',
 'uz': 'Yotoqxona va hammom|Tuslar|Sport va o‘yin|Fikrlash va harakat fe’llari|Antonimlar',
 'vi': 'Phòng ngủ và phòng tắm|Sắc thái|Thể thao và vui chơi|Động từ suy nghĩ và chuyển động|Từ trái nghĩa',
 'zh': '卧室和浴室|色调|运动与游戏|思考与动作动词|反义词',
 'zh_Hant': '臥室與浴室|色調|運動與遊戲|思考與動作動詞|反義詞',
 'ceb': 'Kwarto nga katulganan ug banyo|Mga landong sa kolor|Isport ug dula|Mga berbo sa panghunahuna ug lihok|Mga magkasumpaki',
 'nn': 'Soverom og bad|Nyansar|Idrett og leik|Tanke- og rørsleverb|Motsetningar',
 'pa_Arab': 'سون والا کمرہ تے نہان والا کمرہ|رنگاں دے روپ|کھیڈاں تے کھیڈنا|سوچ تے حرکت دے فعل|الٹ لفظ',
 'tg': 'Ҳуҷраи хоб ва ҳаммом|Тобишҳои ранг|Варзиш ва бозӣ|Феълҳои фикр ва ҳаракат|Муқобилҳо',
}


def main():
    tree = json.loads(Path(f'{HERE}/sections.json').read_text(encoding='utf-8'))
    titles = [g['en'] for g in tree['groups']] + [s['en'] for g in tree['groups'] for s in g['sections']]
    # Phrase labels share the same file with the vocabulary sections.
    phrases = json.loads(Path(f'{HERE}/../../assets/taxonomy/phrases.json').read_text(encoding='utf-8'))
    keep = set(titles)
    for group in phrases['groups']:
        keep.add(group['en'])
        keep.update(section['en'] for section in group['sections'])
    problems, pending = [], []
    # A language the app ships but this folder has never heard of is the gap
    # that left ceb, nn, pa_Arab and tg showing English titles: the refresh
    # only walks files that exist, so it could not see them at all.
    registry = Path(f'{HERE}/../../lib/l10n/languages.json')
    if registry.exists():
        for lang in json.loads(registry.read_text(encoding='utf-8')):
            code = lang['code']
            if not lang.get('base') and code != 'en' and not Path(
                    f'{HERE}/../../assets/taxonomy/names/{code}.json').exists():
                problems.append(f'no title file for {code}')
    for path in sorted(glob.glob(f'{HERE}/../../assets/taxonomy/names/*.json')):
        code = os.path.basename(path)[:-5]
        if code == 'en':
            continue
        names = json.loads(Path(path).read_text(encoding='utf-8'))
        if code in T:
            vals = T[code].split('|')
            assert len(vals) == len(KEYS), code
            for key, value in zip(KEYS, vals):
                names.setdefault(key, value)
        names = {k: v for k, v in names.items() if k in keep}
        miss = keep - set(names)
        if miss and code != 'en':
            problems.append(f'{code} missing {sorted(miss)}')
        if code == 'en':
            continue
        body = ',\n'.join(f'{json.dumps(k, ensure_ascii=False)}: {json.dumps(v, ensure_ascii=False)}' for k, v in names.items())
        pending.append((path, '{\n' + body + '\n}\n'))
    if problems:
        raise SystemExit('taxonomy titles are incomplete, nothing written:\n  ' + '\n  '.join(problems))
    for path, body in pending:
        Path(path).write_text(body, encoding='utf-8')


if __name__ == '__main__':
    main()
