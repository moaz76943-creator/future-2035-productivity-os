# Hand-written words that need native review

All hand batches (core_25 to core_35) were written without a native reviewer. Please check, in this order:

- (removed 2026-12-09, see docs/CLEANUP_REPORT.md) `tr` lest, `el` restless, the whole `sw` "mwenye ..." set, `si` batches 47-49.
- `el` `restless` (feelings) may contain a Latin letter in the first character; re-type it in Greek.
- Compound or sense-dependent cells: `de` "Prototyp bauen", `pt` "fazer brainstorming", `nl` "prototype maken", `sk` "oddaný" for committed, `ru` "преданный делу" for committed.
- Languages not trusted without a reviewer and left untouched: bo, ug, dv, ff, gn, hmn, haw, ckb, as, fo and the other rare non-UI packs.
- zh_Hant is converted from zh by machine (OpenCC); review first.

## Batches 36-51 ("15,000 words" request): ar fa ur th sr sl, lt lv et is sq mk, be hy ka az kk uz, ta te ml kn mr gu, pa ne si sw af gl, eu zh bs mn ky fil

All written by hand without native review. Please check first (these are the cells I trust least):
- Every language: the long-tail academic words (zenith, latitude, concentric, perpendicular, vector, solstice, chronometer-style words) and the colour/shade names (cerulean, periwinkle, malachite, vermilion, umber, sepia, garnet, auburn). Many are loanwords or guessed equivalents.
- `ar fa ur`: clothing loans (thobe, abaya, kaftan, kurta, saree, poncho); `ur` "تھوب" (thobe), "لیموں جیسا" (lemon colour); `ar` "منتشٍ" (ecstatic).
- `th`: "ปีติยินดี", "อายนานต์" (solstice), "สีเขียวอมฟ้า" (aquamarine).
- `sr sl`: "барвило мета" style colour phrases; `sl` "barvilo meta" (periwinkle) and "svetlo vijolična" (mauve).
- `lt lv et is sq mk`: `lt` "žydrynė" (cerulean); `lv` "ģeogrāfiskā platums"; `is` "jaði", "fúksíubleikur", "kornblár", "hugsjónaríkur"; `sq` "ngjyrë jargavani", "i hidhur e i ëmbël"; `mk` "нормален" for perpendicular, "што се сечат" for intersecting.
- `be hy ka az kk uz`: `ka` science and colour terms (ბინდი, ცინობარი, ფიქალისფერი, ჭკვიანი for insightful); `hy` "թիթեռ փողկապ", "քրքում" (saffron); `kk` "жан-жақты", "қызылкүрең" (magenta); `az` "en dairəsi", "uzunluq dairəsi"; `uz` "bag'rikeng" for magnanimous.
- `ta te ml kn mr gu`: shade and clothing loanwords (te "మరకతం" is emerald, used for jade; ml "ചെമ്പൻ" for auburn; ta "கசப்பும் இனிப்பும்"); mr/gu academic words (अयनांत, सदिश, समकेंद्री, અયન).
- `pa ne si`: Sinhala (si) is the least certain of all; please review all si cells first. `pa` "ਸ਼ਾਲੀਨ", "ਸਾਫ਼ਗੋ"; `ne` "ढुक्क", "डाही".
- `sw`: many adjectives are "mwenye ..." constructions (calques of one word); `sw` "rangi ya udongo wa manjano" (ochre), "mwaka wa leap" was removed but similar calques may remain.
- `af gl`: `af` "ergerlik" (exasperated), "heerlik"-type generic words; `gl` "padal" (palate), "cortaventos".
- `eu zh bs mn ky fil`: `mn` and `ky` Cyrillic cells (many "-тай/-луу" adjectives are literal); `eu` "garratz-gozoa", "begirunetsua"; `fil` English loans ("flashcard", "subtitle", "shampoo").
- zh_Hant: `packs/hand/zh_hant_from_zh_3.csv` and `zh_hant_from_zh_4.csv` are machine conversions (OpenCC s2twp) of the zh cells from batches 50 and 51; native review needed.
- `he` (Hebrew) is not a UI language in this project (no pack), so it was skipped. Rare packs (bo ug dv ff gn hmn haw ckb as fo ...) were not touched on purpose.

## Batches 53-56 (uk sl nb ca hr sk; de fr es it pt nl; ru pl tr cs sv ro; hu fi el bg da id)
Written by hand, no native review. Please check first: `pt` (Brazil vs Portugal forms were left blank where they differ: calf, thyroid, hormone, blender, fridge, dishwasher, wholesale, in stock), `ca` cranberry "nabiu vermell", `el` bride/groom (the same word means daughter/son-in-law, so those two were left blank), `id` loans (blueberry, cranberry, asparagus), `tr` toddler/grandson (left blank), `ro` shallot/lemongrass, `sv` "shoppingkasse", `da` "foodprocessor", `hu` "mogyoróhagyma".

## Batches 57-62 (ms vi ko ja bn; ar fa ur zh th sr; lt lv et sq mk be; af gl eu bs az uz)
Written by hand, no native review. Check first:
- Katakana and English loan cells for kitchen devices, clothing and medical terms (`ja`, `ko`, `bn`, `th`, `ur`): they are the usual spoken forms but not verified.
- `bn` loanword spellings for appliances and diseases; `ur` loan transliterations (ڈرپ, پریشر ککر, ٹیونک); `th` "ผ้าปอนโช", "เสื้อทูนิก".
- `ar` "هودي", "عصابة رأس"; `fa` "ژاکت" (cardigan) and "پالتو" (overcoat); `sr` "дукс", "фармерке", "japanke" was fixed to "јапанке".
- Tier B (`lt lv et sq mk be af gl eu bs az uz`): only common words were written; check `sq` "çmimi total", `mk` "образ" (cheek), `be` "лыдка" (calf), `eu` "kokots" (chin), `uz` "sholg'om", `az` "ən yaxın dost".
- Words removed on purpose by the new owner screen (religious terms such as Eid, mosque, prayer mat; see CLEANUP_REPORT.md) are not in these batches.

## Phrases batch 1 (de fr es it pt nl; ar from the concept meaning)
Written by hand, no native review. Check first: gender (masculine forms for "I am a student/lost/not sure", fr/es/it/pt/ar); formal vs informal register
(service situations use Sie/vous/usted/Lei/u, friends use du/tu/tú/tu/você/je); `es` "billete" (Spain) vs "boleto/pasaje" (Latin America);
`pt` "bilhete", "tarifa", "Valeu mesmo" (informal), "Melhoras"; `nl` "Beterschap", "Heel erg bedankt"; `fr` "Bonne continuation", "Ça fait longtemps";
`ar` "أعمل بصفة", "أنظر فقط", "كلٌّ على حدة". Phrases such as "do you have" / "where can I find" are open fragments by design.

## Phrases batch 2 (de fr es it pt nl; work, health, phone, feelings, daily)
No native review. Check first: `pt` neutral choices where Brazil and Portugal differ ("Estou com tontura", "Preciso de um medicamento", "Entro em contato em breve", "Está calor", "Há vento"),
`es` "Voy con retraso", "Me llevo muy bien" forms, `it` "Pronto, chi parla", `fr` "On s'entend très bien", "J'ai hâte", `nl` "Ik stuur je een berichtje", "Het doet het niet", `de` "Verzeihung, meine Aussprache ...".
Left blank on purpose: pt (file, homework, appointment, call back, wifi password, forgot password, app, breakfast, shower, bus stop, train, menu, bag), es (stolen bag), de ("can I speak to").
Masculine defaults for "I am tired/worried/nervous/sick/lost" in fr es it pt ar. Health phrases carry no allergy sentences (owner rule).

## Phrases batch 3 (ru pl tr uk cs sv; greet, polite, shop, eat, travel)
No native review. Check first: `pl` plural "Czy macie/możecie" in shops (avoids Pan/Pani on purpose), `pl` "Co ostatnio porabiasz", `cs` "Není to špatné", "Dovolte, abych se představil" (masculine),
`tr` "Bana uymuyor", "Hesabı bölüşebilir miyiz", "Bu tren orada durur mu", "Olarak çalışıyorum" (open fragment), `sv` "Har ni" (plural you in shops), `uk` "Щасти" (good luck), `ru`/`uk` masculine forms
for "I agree / I am not sure / I am lost / I would like a ..." and "Это получилось случайно" for "I did not mean to".

## Phrases batch 4 (ru pl tr uk cs sv; work, health, phone, feelings, daily)
No native review. Check first: `ru`/`uk` "Это продолжается два дня", "Я хожу на работу пешком", "Кто-нибудь говорит на моём языке" (shortened for the 48-character cell limit), `pl` "od dwóch dni", "Proszę o ciszę",
"Chętnie poznam wasze opinie", `tr` "Bunu bitirmek için daha çok vakit lazım", "Görüşebilir miyim", "Bu benim erkek kardeşim"; `cs` "S radostí", "Mám objednání" (appointment), `sv` "Hur dags ska vi ses",
"Jag hör av mig". Left blank: tr "let us meet at", "my parents live in" (need a place word before the fragment). Masculine defaults for ru/pl/cs/uk first-person adjectives and past forms.

## Phrases batch 5 (ro hu fi el bg da; greet, polite, shop, eat, travel)
No native review. Check first: `hu` formal "önök/ön" vs informal "te" mix (service = formal), blanks for "I am from / I live in / I work as" (hu needs a suffix on the place word); `fi` fragments "Olen kotoisin", "Asun", "Työskentelen";
`el` "Χρόνια πολλά" (birthday) and "Περαστικά" (get well); `ro` "Însănătoșire grabnică", "Mii de mulțumiri"; `da` "De" (formal) vs "I" (plural you in shops); `bg` masculine forms ("Съгласен съм", "Не съм сигурен").

## Phrases batch 6 (ro hu fi el bg da; work, health, phone, feelings, daily)
No native review. Check first: `hu` "Ebben az ügyben hívom", "Később kitisztulhat az ég", "Ő a fivérem / nőtestvérem" (brother/sister without age), blank "my parents live in"; `el` "ουάι φάι" and "Η αναφορά επισυνάπτεται" (Greek script only, no Latin);
`fi` "Yskittää", "Minua huimaa", "Annan tiedon"; `ro` "Mi-e amețeală", "Aștept părerile dumneavoastră"; `bg` "Вие ми се свят", "уайфай"; `da` "Jeg har tid efter arbejde", formal "De" vs "I".

## Phrases batch 7 (id ms vi ca hr sk, batch-1 phrases)
- id/ms: Anda/anda for service, kamu/awak for friends; ms "Terima kasih tidak terhingga" and id "Selamat atas keberhasilanmu" were shortened for the 48-char limit.
- vi: bạn used throughout (no age/status pronouns); ca: vostè/vós vs tu split; hr/sk: Vi/vy service, ti/ty friends; masculine past forms (hr/sk "Želio/Chcel", "Nisam siguran") are defaults to review.

## Phrases batch 8 (id ms vi ca hr sk, batch-2 phrases)
- id/ms: kamu/awak vs Anda split as in batch 7; "PR" (id, homework) is colloquial, check. id/ms "this is my brother/sister" use kakak/adik wording (age-neutral); vi uses "anh hoặc em" for the same reason.
- ca/hr/sk: tu for friends, vostè/Vi for service; masculine speaker forms are defaults. vi class "em" (student to teacher) to review.

## Phrases batch 9 (ko ja bn hi fa ur, batch-1 phrases)
- ko: haeyo/hapsyo polite level throughout (friends too); "그쪽은 어때요" for "and you" chosen over 당신. ja: desu/masu; "個別に支払えますか" (々 is outside the Jpan script check).
- hi/ur: aap forms; first-person verbs reworded to avoid masculine/feminine endings (e.g. "मुझे … की तलाश है", "मैं मांसाहारी नहीं हूँ"); "I do not eat meat" ur uses "گوشت خور نہیں ہوں" (check naturalness). "सेवा शुल्क/سروس چارج" check.
- Stems with "…" (I am from, I live in, I work as, where can I find, which bus goes to ...) use the placeholder style; word order differs from English.
- fa: polite شما forms; ur "مبارک" used for congratulations/birthday/new year (secular use, confirm). bn: apni for service, no tumi used.

## Phrases batch 10 (ko ja bn hi fa ur, batch-2 phrases)
- ko/ja: "this is my brother/sister" left blank (needs elder/younger distinction: 형/오빠/남동생, 兄/弟); ja avoids 々 (outside the Jpan script check), so しばらくお待ちください is used.
- hi/ur: first-person verbs reworded to avoid gendered endings (e.g. "…पहुँच रहे हैं", "मेरी आँख सात बजे खुलती है"); routines use "…होता है/की आदत है" forms, check naturalness. hi "I will send you an email" and similar use "we" (करते हैं) as a neutral polite form.
- fa: mix of formal (شما) and neutral polite forms; "او بهترین دوست من است" has no gender. bn: apni/polite; "ওকে বলবেন" for "tell him" is gender-neutral by design.
- Stem phrases with "…" (can I speak to, I am calling about, I am excited about, on the one hand…) follow the placeholder style of batches 9.

## Phrases batch 11 (zh th sr sl nb fil, batch-1 phrases)
- zh (Hans): 您 for service phrases, 你 for friends; zh_Hant will be generated from zh with OpenCC s2twp, never hand-edited.
- th: written without gendered particles (ครับ/ค่ะ) and mostly without first-person pronouns; "ฉันชื่อ" and a few "ของฉัน" cells use ฉัน (neutral/formal, men usually say ผม) — review. "เป็นนักศึกษา" assumes a university student.
- sr: Cyrillic, ekavian; Vi for service, masculine/feminine past forms avoided with neutral wording (e.g. "Не знам где сам", "Није било намерно").
- sl: vi/ti split as in earlier batches; nb: du everywhere (Norwegian has no formal register); "Jeg skal bytte fly" for "I have a connecting flight".
- fil: "po" only in a few service phrases; blank for "I will pay in cash", "I would like a return ticket" and "I have a connecting flight" (no natural non-English Tagalog wording confirmed). Several fil cells were shortened to fit the 48-char limit.

## Phrases batch 12 (zh th sr sl nb fil, batch-2 phrases)
- zh/th: "this is my brother/sister" left blank (needs elder/younger: 哥哥/弟弟, พี่/น้อง). th avoids gender particles; "ฉัน" in a few cells (see batch 11).
- sr/sl: neutral wording used where a past participle would show gender; where English only allows it (feel: "Љут сам", "Lačen sem", "Utrujen sem", "Помало сам нервозан", "Ali mu lahko poveste, da sem klical") the masculine form is the default and needs a native check.
- fil: "po" in service phrases; Latin loanwords avoided (talaksan, emerhensiya) but "email/password/wifi/app" kept as everyday Filipino usage.
- nb: du throughout. zh_Hant is derived with OpenCC (not hand-reviewed).

## Phrases batch 13 (zh_Hant, derived from zh)
- zh_Hant cells for all 326 zh phrases come from OpenCC s2twp (Taiwan wording), never typed by hand. A Traditional-Chinese native should check Taiwan-vs-Hong-Kong wording (e.g. 軟體/软件, 資訊).

## Phrases batch 14 (Tier B: lt lv et is sq mk — 76 short common phrases only)
- Tier B rule: only phrases I am certain of; gendered adjectives avoided (feelings, "I am not sure", "I am a student" are NOT included for these languages). Blanks: lt "you are right", mk "long time no see".
- Formal register: lt jūs, lv jūs, et teie, sq ju, mk вие; is uses informal þú (Icelandic has no real formal register). mk "Ова, ве молам" stands for "I would like this".
- Everything here needs a native pass before being treated as reviewed.

## Phrases batch 15 (Tier B: be hy ka az kk uz — 76 short common phrases only)
- Stems with "…" ("I am from", "I live in") only for be; blank for hy ka az kk uz (agglutinative word order). Blank: be "I did not mean to" (gender).
- Religious-root words avoided on purpose: az "təqsir" (not günah), az "Ad günün təbrik olsun" (not mübarək), hy "Իմ սխալն է" (not մեղք). "rahmat/рахмет" (kk, uz) is the ordinary word for thanks and kept.
- be "міліцыю" for police is the Belarusian official term; hy/ka sentence-final question marks omitted (Armenian ՞ mark) — add native punctuation on review. uz uses the Latin script with the apostrophe (o', g'). Not natively reviewed.

## Phrases batch 16 (Tier B: ta te ml kn mr gu — 63 short common phrases only)
- Only phrases I am certain of; stems with "…" and "I am from/live in" are NOT included (postpositional word order). Blank: "and you" for ta te ml kn.
- Honorific/plural address (ta நீங்கள், te మీరు, ml നിങ്ങൾ, kn ನೀವು, mr तुम्ही, gu તમે); mr/gu first-person verbs only where there is no gender marking. No ZWNJ-containing cells (passport written without it).
- Greeting-style wishes (शुभेच्छा / શુભકામના / శుభాకాంక్షలు ...) are secular wish words; a native should still confirm none reads as a blessing formula. Not natively reviewed.

## Phrases batch 17 (Tier B: pa ne sw af gl eu bs mn ky — 63 short common phrases only)
- Blank on purpose: pa "I speak a little" and "I cannot come" (gendered verbs), eu "can you help me" (unsure of the polite form). pa "may I come in" uses a neutral subjunctive.
- sw "Ina pilipili" for "is it spicy"; af first/second person informal (jy); gl formal "vostede/Como se chama" in service phrases, informal elsewhere; bs uses "doktor" (Bosnian) and ijekavian forms; mn and ky formal address (Та / Сиз).
- Religious-root words avoided where an alternative exists (ky "Бул менин катам" instead of күнөө; pa "ਵਧਾਈਆਂ" instead of ਮੁਬਾਰਕ). "рахмат/shukrani/ਧੰਨਵਾਦ" are the everyday words for thanks. Not natively reviewed.

## Phrases section: not written on purpose (Tier C)
- `si` (Sinhala) and every rare pack (bo ug dv ff gn hmn haw ckb as fo ...) have NO phrase cells; Hebrew is not a UI language. A native reviewer is needed before any of these is written.
- Tier B languages have only 63-76 short phrases each (see batches 14-17 above); the longer, gendered or formal phrases of batches 1-2 were skipped there for certainty.

## Phrases wave 2, batch 18 (74 NEW seeds added to phrase_spec.py; de fr es it pt nl + ar)
- New seeds (hotel, sights, transport, directions, shopping, restaurant, health, office, class, calls, weather, home, routine, small talk) added to `tool/taxonomy/phrase_spec.py`; `phrase_sections.json` regenerated with the packs dir. The 101 older seeds (hello, thank you, yes, no ...) already exist as concepts in every pack and were not re-translated.
- pt: many cells left blank because Brazil and Portugal differ (ingressos/bilhetes, trem/comboio, banheiro/casa de banho, tela/ecrã, resfriado/constipação, tu/você). Feelings with a gendered adjective ("I am proud of you") only written for de/nl and ar (neutral wording).

## Phrases wave 4, batches 35-41 (122 NEW seeds, 3 per section; ar de fr es it nl ru pt pl tr uk cs sv ko ja zh th ro hu fi el bg da id ms vi ca hr sk sr sl nb fil bn hi fa ur)
- Written by hand, no native speaker reviewed any cell. Checked with `phrase_lint.py` (typos and invented words only) plus a second read against the English.
- Gender: ar/hi/ur/th/sr/sl/pt/ro/bg/el/pl/cs/uk/hr/sk/ca/fr/es/it use neutral wording (habit/permission constructions in hi/ur; `Je me detends` in fr; no `ครับ/ค่ะ` in th). pt cells blank where BR and PT differ (week, bag, bus, train, juice, bandage, app, humid, brush teeth).
- Register is mixed on purpose where the English is neutral (de du/Sie, fr tu/vous, ru ty/vy, pl ty/Pan, cs tykani/vykani, tr sen/siz, uk ty/vy, sv du/ni, hu te/On, ko haeyo/hamnida, ja desu/masu, fa informal/formal). Needs native review.
- Possible wording issues to check first: tr `Bugun gunlerden ne`, ko `당신의 언어로` (formal address), hu `Hogy mondjak a koszonomot a nyelveden`, fil `Banayad na init ngayon`, el `Gevmatizo to mesimeri`, nb/da loan `weekend/boarding`, ca `Avui fa una temperatura agradable`.
- Skipped as near-duplicates of existing concepts (partial per language): `my head hurts`, `sorry I am late`, `that is true`, `what is the price`, `it is urgent`, `when does boarding start`, `could we have a receipt` and `that was not my intention` in languages that already had them.

## Cells found wrong by LanguageTool, still live in content-packs (replace when packs can be corrected)
- de `does it contain milk`: live `Enthält das Milch`, correct `Enthält es Milch`.
- sk `is there a toilet nearby`: live `Je tu poblízku toaleta`, correct `Je tu blízko toaleta`.
- sl `my back hurts`: live `Bolí me hrbet`, correct `Boli me hrbet`.
- Flagged but not changed (native view needed): uk `Доставка включена`, uk `Давай/Давайте ...` (style), ca `Sóc/Véns` (IEC accent), ar rules on `لا يعمل` negations (probably false positives).
