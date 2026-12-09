"""Phrases batch 77 (wave 5, slice 394:474): ar de fr es it nl ru pt. Index-checked; gender-neutral wording; blank = unsure."""
from w5 import build
A, B = 394, 474
CODES = ['de', 'fr', 'es', 'it', 'nl', 'ru', 'pt']
SCRIPT = {'de': 'Latn', 'fr': 'Latn', 'es': 'Latn', 'it': 'Latn', 'nl': 'Latn', 'ru': 'Cyrl', 'pt': 'Latn'}
LANG = {}
LANG['ar'] = """001 بطاقة المفتاح لا تعمل
002 هل لديكم غرف شاغرة
003 كم سعر الغرفة لليلة الواحدة
004 هل يمكنني الحصول على بطاقة مفتاح إضافية
005 هل يمكنك تنظيف الغرفة من فضلك
006 هل يمكنني طلب تسجيل خروج متأخر
007 كم الإيجار الشهري
008 بمن أتصل للصيانة
009 هل في المبنى مصعد
010 هل هو في حي هادئ
011 في أي طابق تقع الشقة
012 عفوا، كيف أصل إلى
013 انعطف يسارا عند إشارة المرور
014 هل يمكنك إنزالي هنا
015 انعطف يمينا عند الزاوية التالية
016 إنه مقابل الحديقة مباشرة
017 هل يمكنني الوصول إليه سيرا من هنا
018 استمر حتى ترى الجسر
019 تذكرة واحدة إلى وسط المدينة من فضلك
020 كم محطة حتى المحطة
021 هل تذهب هذه الحافلة إلى المطار
022 أين يمكنني شراء بطاقة المترو
023 متى يصل القطار التالي
024 أين أجد عربة تسوق
025 أتدرب على سباق الماراثون
026 هل السيارة أوتوماتيكية أم يدوية
027 خفف السرعة، هناك مطب
028 أين أقرب محطة وقود
029 أبق عينيك على الطريق
030 هل موقف السيارة مشمول
031 ما رأيك في هذا
032 لدي بعض التردد في هذا
033 هذه نقطة وجيهة جدا
034 أنا معك في ذلك
035 هذا منطقي جدا
036 لا أتفق مع هذا
037 أرى الأمر بشكل مختلف قليلا
038 لننظر إلى الجانبين
039 ما الأماكن التي لا ينبغي تفويتها هنا
040 متى يفتح المتحف
041 هل يمكنك التقاط صورة لنا
042 كم رسم الدخول
043 أين مركز المعلومات السياحية
044 هل يوجد خصم للطلاب
045 أين أقرب منطقة استراحة
046 هل المشي في هذه المنطقة آمن
047 نزورها لمدة ثلاثة أيام
048 استمتعت كثيرا بزيارة هذه المدينة
049 أين أقرب مركز شرطة
050 هل لديكم حقيبة إسعافات أولية
051 أحتاج إلى مراجعة طبيب
052 عندي حمى وسعال
053 تناوله مرتين يوميا بعد الوجبات
054 تحتاج إلى قسط كبير من الراحة
055 هل أحتاج إلى وصفة طبية لهذا
056 كم مرة يجب أن أتناول هذا الدواء
057 أود حجز موعد
058 منذ متى لديك هذه الأعراض
059 أعمل من المنزل اليوم
060 هل يمكنك إخباري بآخر المستجدات
061 أحتاج إلى يوم إجازة
062 ما أولويتنا القصوى اليوم
063 أعمل على التقرير
064 أرجو أن ترسل لي النسخة النهائية
065 من المسؤول عن هذا المشروع
066 شكرا على جهدك
067 حدثني قليلا عن نفسك
068 لماذا تريد العمل هنا
069 لدي خبرة خمس سنوات
070 هل لديك أي أسئلة لنا
071 لماذا تركت عملك السابق
072 متى سأسمع منكم
073 يمكنني البدء الشهر القادم
074 لنحدد موعدا لاجتماع متابعة
075 سأرسل ملاحظات الاجتماع قريبا
076 لننظر إلى الأرقام
077 كما ترى في هذا المخطط
078 لننه الاجتماع
079 شكرا على مساهمتك القيمة
080 أظن أن الرقم خاطئ"""
LANG['de'] = """001 Meine Schlüsselkarte funktioniert nicht
002 Haben Sie freie Zimmer
003 Was kostet ein Zimmer pro Nacht
004 Kann ich eine zweite Schlüsselkarte haben
005 Könnten Sie bitte das Zimmer reinigen
006 Kann ich einen späten Check-out erbitten
007 Wie hoch ist die monatliche Miete
008 Wen kontaktiere ich bei Reparaturen
009 Hat das Gebäude einen Aufzug
010 Liegt es in einer ruhigen Gegend
011 In welchem Stock liegt die Wohnung
012 Entschuldigung, wie komme ich zum
013 Biegen Sie an der Ampel links ab
014 Können Sie mich hier absetzen
015 Biegen Sie an der nächsten Ecke rechts ab
016 Es liegt direkt gegenüber vom Park
017 Kann ich von hier aus zu Fuß hingehen
018 Gehen Sie weiter, bis Sie die Brücke sehen
019 Eine Fahrkarte zum Stadtzentrum, bitte
020 Wie viele Haltestellen bis zum Bahnhof
021 Fährt dieser Bus zum Flughafen
022 Wo kann ich eine Metrokarte kaufen
023 Wann kommt der nächste Zug an
024 Wo bekomme ich einen Einkaufswagen
025 Ich trainiere für einen Marathon
026 Ist es ein Automatik- oder Schaltwagen
027 Fahr langsamer, da ist eine Bodenwelle
028 Wo ist die nächste Tankstelle
029 Behalte die Straße im Blick
030 Ist ein Parkplatz inbegriffen
031 Was denkst du darüber
032 Da habe ich so meine Zweifel
033 Das ist ein sehr fairer Punkt
034 Da stimme ich dir zu
035 Das ergibt viel Sinn
036 Ich sehe das leider anders
037 Ich sehe es ein bisschen anders
038 Schauen wir uns beide Seiten an
039 Was sind hier die Sehenswürdigkeiten
040 Wann öffnet das Museum
041 Könnten Sie ein Foto von uns machen
042 Wie hoch ist der Eintrittspreis
043 Wo ist die Touristeninformation
044 Gibt es eine Ermäßigung für Studenten
045 Wo ist der nächste Rastplatz
046 Kann man hier sicher spazieren gehen
047 Wir sind für drei Tage hier
048 Der Besuch dieser Stadt hat mir sehr gefallen
049 Wo ist die nächste Polizeiwache
050 Haben Sie einen Verbandskasten
051 Ich muss zum Arzt
052 Ich habe Fieber und Husten
053 Nehmen Sie es zweimal täglich nach dem Essen
054 Sie müssen sich viel ausruhen
055 Brauche ich dafür ein Rezept
056 Wie oft soll ich dieses Medikament nehmen
057 Ich möchte einen Termin vereinbaren
058 Seit wann haben Sie diese Beschwerden
059 Ich arbeite heute von zu Hause
060 Könnten Sie mich auf den neuesten Stand bringen
061 Ich brauche einen Tag frei
062 Was hat heute bei uns Vorrang
063 Ich arbeite am Bericht
064 Bitte senden Sie mir die Endversion
065 Wer leitet dieses Projekt
066 Danke für Ihre harte Arbeit
067 Erzählen Sie mir ein wenig über sich
068 Warum möchten Sie hier arbeiten
069 Ich habe fünf Jahre Erfahrung
070 Haben Sie Fragen an uns
071 Warum haben Sie Ihre letzte Stelle verlassen
072 Wann bekomme ich eine Rückmeldung
073 Ich kann nächsten Monat anfangen
074 Vereinbaren wir ein Folgetreffen
075 Ich schicke die Besprechungsnotizen bald
076 Schauen wir uns die Zahlen an
077 Wie Sie in diesem Diagramm sehen
078 Lassen Sie uns die Besprechung beenden
079 Danke für Ihren wertvollen Beitrag
080 Ich glaube, Sie haben sich verwählt"""
LANG['fr'] = """001 Ma carte-clé ne fonctionne pas
002 Avez-vous des chambres libres
003 Combien coûte une chambre par nuit
004 Puis-je avoir une carte-clé supplémentaire
005 Pourriez-vous nettoyer la chambre
006 Puis-je demander un départ tardif
007 Quel est le loyer mensuel
008 Qui contacter pour l'entretien
009 L'immeuble a-t-il un ascenseur
010 Est-ce dans un quartier calme
011 À quel étage se trouve l'appartement
012 Excusez-moi, comment aller à
013 Tournez à gauche au feu
014 Pouvez-vous me déposer ici
015 Tournez à droite au prochain coin
016 C'est juste en face du parc
017 Puis-je y aller à pied d'ici
018 Continuez jusqu'à voir le pont
019 Un billet pour le centre-ville, s'il vous plaît
020 Combien d'arrêts jusqu'à la gare
021 Ce bus va-t-il à l'aéroport
022 Où puis-je acheter une carte de métro
023 À quelle heure arrive le prochain train
024 Où puis-je trouver un chariot
025 Je m'entraîne pour un marathon
026 Est-ce une voiture automatique ou manuelle
027 Ralentis, il y a un dos d'âne
028 Où est la station-service la plus proche
029 Garde les yeux sur la route
030 Une place de parking est-elle comprise
031 Qu'en penses-tu
032 J'ai quelques doutes à ce sujet
033 C'est un point très juste
034 Je suis d'accord avec toi
035 Cela a beaucoup de sens
036 Je ne suis pas d'accord
037 Je vois les choses un peu autrement
038 Regardons les deux côtés
039 Quels sont les lieux à voir ici
040 À quelle heure ouvre le musée
041 Pourriez-vous nous prendre en photo
042 Combien coûte l'entrée
043 Où est l'office de tourisme
044 Y a-t-il une réduction pour les étudiants
045 Où est la prochaine aire de repos
046 Peut-on se promener en sécurité ici
047 Nous visitons pendant trois jours
048 J'ai beaucoup aimé visiter cette ville
049 Où est le commissariat le plus proche
050 Avez-vous une trousse de premiers secours
051 J'ai besoin de voir un médecin
052 J'ai de la fièvre et de la toux
053 Prenez-le deux fois par jour après les repas
054 Vous devez vous reposer beaucoup
055 Faut-il une ordonnance pour cela
056 À quelle fréquence prendre ce médicament
057 Je voudrais prendre un rendez-vous
058 Depuis quand avez-vous ces symptômes
059 Je travaille à la maison aujourd'hui
060 Pourriez-vous me donner des nouvelles
061 J'ai besoin d'un jour de congé
062 Quelle est notre priorité aujourd'hui
063 Je travaille sur le rapport
064 Envoyez-moi la version finale, s'il vous plaît
065 Qui dirige ce projet
066 Merci pour votre travail
067 Parlez-moi un peu de vous
068 Pourquoi voulez-vous travailler ici
069 J'ai cinq ans d'expérience
070 Avez-vous des questions pour nous
071 Pourquoi avez-vous quitté votre dernier poste
072 Quand aurai-je une réponse
073 Je peux commencer le mois prochain
074 Fixons une réunion de suivi
075 J'enverrai bientôt le compte rendu
076 Regardons les chiffres
077 Comme vous le voyez sur ce graphique
078 Terminons la réunion
079 Merci pour votre précieuse contribution
080 Je crois que vous avez fait erreur de numéro"""
LANG['es'] = """001 Mi tarjeta llave no funciona
002 Tienen habitaciones libres
003 Cuánto cuesta una habitación por noche
004 Puedo pedir una tarjeta llave adicional
005 Podría limpiar la habitación, por favor
006 Puedo pedir una salida tardía
007 Cuánto es el alquiler mensual
008 A quién contacto para el mantenimiento
009 El edificio tiene ascensor
010 Está en un barrio tranquilo
011 En qué piso está el apartamento
012 Disculpe, cómo llego a
013 Gire a la izquierda en el semáforo
014 Puede dejarme aquí
015 Gire a la derecha en la próxima esquina
016 Está justo enfrente del parque
017 Puedo ir caminando desde aquí
018 Siga hasta ver el puente
019 Un billete al centro de la ciudad, por favor
020 Cuántas paradas hay hasta la estación
021 Este autobús va al aeropuerto
022 Dónde puedo comprar una tarjeta de metro
023 A qué hora llega el próximo tren
024 Dónde consigo un carrito de compras
025 Estoy entrenando para un maratón
026 Es un coche automático o manual
027 Baja la velocidad, hay un badén
028 Dónde está la gasolinera más cercana
029 Mantén los ojos en la carretera
030 Incluye una plaza de aparcamiento
031 Qué piensas de esto
032 Tengo mis dudas sobre eso
033 Es un punto muy justo
034 Estoy contigo en eso
035 Tiene mucho sentido
036 Lamento no estar de acuerdo
037 Lo veo un poco diferente
038 Veamos ambos lados
039 Cuáles son los lugares imprescindibles aquí
040 A qué hora abre el museo
041 Podría hacernos una foto
042 Cuánto cuesta la entrada
043 Dónde está la oficina de turismo
044 Hay descuento para estudiantes
045 Dónde está el área de descanso más cercana
046 Es seguro pasear por esta zona
047 Visitamos durante tres días
048 Disfruté mucho visitando esta ciudad
049 Dónde está la comisaría más cercana
050 Tienen un botiquín de primeros auxilios
051 Necesito ver a un médico
052 Tengo fiebre y tos
053 Tómelo dos veces al día después de las comidas
054 Necesita descansar mucho
055 Necesito receta para esto
056 Con qué frecuencia debo tomar este medicamento
057 Quisiera pedir una cita
058 Desde cuándo tiene estos síntomas
059 Hoy trabajo desde casa
060 Podría ponerme al día
061 Necesito un día libre
062 Cuál es nuestra prioridad hoy
063 Estoy trabajando en el informe
064 Envíeme la versión final, por favor
065 Quién está a cargo de este proyecto
066 Gracias por su esfuerzo
067 Cuénteme un poco sobre usted
068 Por qué quiere trabajar aquí
069 Tengo cinco años de experiencia
070 Tiene alguna pregunta para nosotros
071 Por qué dejó su último trabajo
072 Cuándo tendré noticias
073 Puedo empezar el mes próximo
074 Programemos una reunión de seguimiento
075 Enviaré las notas de la reunión en breve
076 Veamos las cifras
077 Como puede ver en este gráfico
078 Terminemos la reunión
079 Gracias por su valiosa aportación
080 Creo que se ha equivocado de número"""
LANG['it'] = """001 La mia tessera chiave non funziona
002 Avete camere libere
003 Quanto costa una camera a notte
004 Posso avere una tessera chiave in più
005 Potrebbe pulire la camera, per favore
006 Posso chiedere un check-out posticipato
007 Quanto costa l'affitto mensile
008 Chi devo contattare per la manutenzione
009 L'edificio ha un ascensore
010 È in un quartiere tranquillo
011 A che piano si trova l'appartamento
012 Scusi, come arrivo a
013 Giri a sinistra al semaforo
014 Può lasciarmi qui
015 Giri a destra al prossimo angolo
016 È proprio di fronte al parco
017 Posso andarci a piedi da qui
018 Continui finché non vede il ponte
019 Un biglietto per il centro, per favore
020 Quante fermate mancano alla stazione
021 Questo autobus va all'aeroporto
022 Dove posso comprare una tessera della metro
023 A che ora arriva il prossimo treno
024 Dove trovo un carrello
025 Mi sto allenando per una maratona
026 È un'auto automatica o manuale
027 Rallenta, c'è un dosso
028 Dov'è il distributore più vicino
029 Tieni gli occhi sulla strada
030 Il posto auto è incluso
031 Che ne pensi
032 Ho qualche dubbio al riguardo
033 È un punto molto giusto
034 Sono con te su questo
035 Ha molto senso
036 Purtroppo non sono d'accordo
037 Io la vedo in modo un po' diverso
038 Guardiamo entrambi i lati
039 Quali sono i luoghi da vedere qui
040 A che ora apre il museo
041 Potrebbe farci una foto
042 Quanto costa l'ingresso
043 Dov'è l'ufficio turistico
044 C'è uno sconto per gli studenti
045 Dov'è l'area di sosta più vicina
046 È sicuro passeggiare in questa zona
047 Siamo qui per tre giorni
048 Mi è piaciuto molto visitare questa città
049 Dov'è il commissariato più vicino
050 Avete una cassetta di pronto soccorso
051 Ho bisogno di vedere un medico
052 Ho la febbre e la tosse
053 Lo prenda due volte al giorno dopo i pasti
054 Deve riposare molto
055 Serve la ricetta per questo
056 Ogni quanto devo prendere questo medicinale
057 Vorrei prenotare un appuntamento
058 Da quanto tempo ha questi sintomi
059 Oggi lavoro da casa
060 Potrebbe aggiornarmi
061 Ho bisogno di un giorno libero
062 Qual è la nostra priorità oggi
063 Sto lavorando al rapporto
064 Mi invii la versione finale, per favore
065 Chi è responsabile di questo progetto
066 Grazie per il suo impegno
067 Mi parli un po' di lei
068 Perché vuole lavorare qui
069 Ho cinque anni di esperienza
070 Ha domande per noi
071 Perché ha lasciato il suo ultimo lavoro
072 Quando avrò una risposta
073 Posso iniziare il mese prossimo
074 Fissiamo una riunione di verifica
075 Invierò presto gli appunti della riunione
076 Guardiamo i numeri
077 Come si vede in questo grafico
078 Concludiamo la riunione
079 Grazie per il suo prezioso contributo
080 Credo che abbia sbagliato numero"""
LANG['nl'] = """001 Mijn sleutelkaart werkt niet
002 Hebt u nog kamers vrij
003 Hoeveel kost een kamer per nacht
004 Kan ik een extra sleutelkaart krijgen
005 Kunt u de kamer schoonmaken, alstublieft
006 Kan ik laat uitchecken aanvragen
007 Hoeveel is de maandelijkse huur
008 Wie bel ik voor onderhoud
009 Heeft het gebouw een lift
010 Is het een rustige buurt
011 Op welke verdieping zit het appartement
012 Pardon, hoe kom ik bij
013 Ga bij het stoplicht links
014 Kunt u me hier afzetten
015 Ga bij de volgende hoek rechts
016 Het ligt recht tegenover het park
017 Kan ik er vanaf hier heen lopen
018 Blijf doorlopen tot u de brug ziet
019 Eén kaartje naar het centrum, alstublieft
020 Hoeveel haltes zijn het tot het station
021 Gaat deze bus naar de luchthaven
022 Waar kan ik een metrokaart kopen
023 Hoe laat komt de volgende trein aan
024 Waar vind ik een winkelwagentje
025 Ik train voor een marathon
026 Is het een automaat of een handgeschakelde auto
027 Rij langzamer, er is een verkeersdrempel
028 Waar is het dichtstbijzijnde tankstation
029 Houd je ogen op de weg
030 Is een parkeerplaats inbegrepen
031 Wat denk je hiervan
032 Daar heb ik mijn twijfels over
033 Dat is een heel redelijk punt
034 Daar ben ik het met je eens
035 Dat is heel logisch
036 Ik ben het helaas niet eens
037 Ik zie het een beetje anders
038 Laten we beide kanten bekijken
039 Wat zijn hier de bezienswaardigheden
040 Hoe laat opent het museum
041 Kunt u een foto van ons maken
042 Hoeveel is de toegangsprijs
043 Waar is het toeristenbureau
044 Is er korting voor studenten
045 Waar is de dichtstbijzijnde rustplaats
046 Kun je hier veilig wandelen
047 We bezoeken de stad drie dagen
048 Ik vond het bezoek aan deze stad heerlijk
049 Waar is het dichtstbijzijnde politiebureau
050 Hebt u een EHBO-doos
051 Ik moet naar een arts
052 Ik heb koorts en hoest
053 Neem het twee keer per dag na de maaltijd
054 U moet veel rusten
055 Heb ik hier een recept voor nodig
056 Hoe vaak moet ik dit medicijn innemen
057 Ik wil graag een afspraak maken
058 Hoe lang hebt u deze klachten al
059 Ik werk vandaag thuis
060 Kunt u me bijpraten
061 Ik moet een dag vrij nemen
062 Wat is vandaag onze prioriteit
063 Ik werk aan het rapport
064 Stuur me alstublieft de definitieve versie
065 Wie leidt dit project
066 Bedankt voor uw harde werk
067 Vertel me iets over uzelf
068 Waarom wilt u hier werken
069 Ik heb vijf jaar ervaring
070 Hebt u nog vragen voor ons
071 Waarom bent u bij uw vorige baan weggegaan
072 Wanneer hoor ik iets terug
073 Ik kan volgende maand beginnen
074 Laten we een vervolgafspraak plannen
075 Ik stuur binnenkort de notulen
076 Laten we naar de cijfers kijken
077 Zoals u op deze grafiek ziet
078 Laten we de vergadering afronden
079 Bedankt voor uw waardevolle inbreng
080 Volgens mij hebt u het verkeerde nummer"""
LANG['ru'] = """001 Моя карта-ключ не работает
002 У вас есть свободные номера
003 Сколько стоит номер за ночь
004 Можно получить ещё одну карту-ключ
005 Не могли бы вы убрать номер
006 Можно попросить поздний выезд
007 Какова ежемесячная арендная плата
008 К кому обращаться по ремонту
009 В здании есть лифт
010 Это тихий район
011 На каком этаже квартира
012 Извините, как пройти к
013 Поверните налево у светофора
014 Можете высадить меня здесь
015 Поверните направо на следующем углу
016 Это прямо напротив парка
017 Можно дойти туда пешком отсюда
018 Идите, пока не увидите мост
019 Один билет до центра, пожалуйста
020 Сколько остановок до вокзала
021 Этот автобус идёт в аэропорт
022 Где купить карту метро
023 Во сколько прибывает следующий поезд
024 Где взять тележку для покупок
025 Я готовлюсь к марафону
026 Это автомат или механика
027 Притормози, впереди лежачий полицейский
028 Где ближайшая заправка
029 Следи за дорогой
030 Парковочное место входит в цену
031 Что ты об этом думаешь
032 У меня есть сомнения на этот счёт
033 Это очень справедливое замечание
034 Я на твоей стороне
035 Это очень логично
036 Увы, у меня другое мнение
037 Я смотрю на это немного иначе
038 Давайте рассмотрим обе стороны
039 Какие здесь места стоит посетить
040 Во сколько открывается музей
041 Не могли бы вы нас сфотографировать
042 Сколько стоит вход
043 Где туристический информационный центр
044 Есть ли скидка для студентов
045 Где ближайшая зона отдыха
046 Здесь безопасно гулять
047 Мы здесь на три дня
048 Мне очень понравилось в этом городе
049 Где ближайшее отделение полиции
050 У вас есть аптечка
051 Мне нужно к врачу
052 У меня температура и кашель
053 Принимайте два раза в день после еды
054 Вам нужно много отдыхать
055 Нужен ли для этого рецепт
056 Как часто принимать это лекарство
057 Хочу записаться на приём
058 Как давно у вас эти симптомы
059 Сегодня я работаю из дома
060 Не могли бы вы рассказать, как дела
061 Мне нужен выходной
062 Что у нас сегодня в приоритете
063 Я работаю над отчётом
064 Пришлите мне окончательную версию, пожалуйста
065 Кто руководит этим проектом
066 Спасибо за ваш труд
067 Расскажите немного о себе
068 Почему вы хотите работать у нас
069 У меня пять лет опыта
070 У вас есть вопросы к нам
071 Почему вы ушли с прошлой работы
072 Когда я получу ответ
073 Я могу приступить в следующем месяце
074 Давайте назначим повторную встречу
075 Я скоро пришлю протокол встречи
076 Давайте посмотрим на цифры
077 Как вы видите на этом графике
078 Давайте завершим встречу
079 Спасибо за ваш ценный вклад
080 Кажется, вы ошиблись номером"""
LANG['pt'] = """001 O meu cartão-chave não funciona
002 Têm quartos livres
003 Quanto custa um quarto por noite
004 Posso ter um cartão-chave extra
005 Podia limpar o quarto, por favor
006 Posso pedir uma saída tardia
007 Quanto é a renda mensal
008 A quem contacto para a manutenção
009 O prédio tem elevador
010 É num bairro tranquilo
011 Em que andar fica o apartamento
012 Desculpe, como chego a
013 Vire à esquerda no semáforo
014 Pode deixar-me aqui
015 Vire à direita na próxima esquina
016 Fica mesmo em frente ao parque
017 Posso ir a pé daqui
018 Continue até ver a ponte
019 Um bilhete para o centro, por favor
020 Quantas paragens faltam até à estação
021 Este autocarro vai ao aeroporto
022 Onde posso comprar um cartão de metro
023 A que horas chega o próximo comboio
024 Onde arranjo um carrinho de compras
025 Estou a treinar para uma maratona
026 O carro é automático ou manual
027 Abranda, há uma lomba
028 Onde fica o posto de gasolina mais próximo
029 Mantém os olhos na estrada
030 O lugar de estacionamento está incluído
031 O que achas disto
032 Tenho algumas dúvidas sobre isso
033 Isso é um ponto muito justo
034 Estou contigo nisso
035 Faz muito sentido
036 Infelizmente não concordo
037 Eu vejo isso de forma um pouco diferente
038 Vejamos os dois lados
039 Quais são os locais a não perder aqui
040 A que horas abre o museu
041 Podia tirar-nos uma fotografia
042 Quanto custa a entrada
043 Onde fica o posto de turismo
044 Há desconto para estudantes
045 Onde fica a área de descanso mais próxima
046 É seguro passear nesta zona
047 Estamos cá por três dias
048 Gostei muito de visitar esta cidade
049 Onde fica a esquadra mais próxima
050 Têm um kit de primeiros socorros
051 Preciso de ver um médico
052 Tenho febre e tosse
053 Tome duas vezes ao dia depois das refeições
054 Precisa de descansar bastante
055 Preciso de receita para isto
056 Com que frequência devo tomar este medicamento
057 Gostaria de marcar uma consulta
058 Há quanto tempo tem estes sintomas
059 Hoje trabalho de casa
060 Podia atualizar-me
061 Preciso de um dia de folga
062 Qual é a nossa prioridade hoje
063 Estou a trabalhar no relatório
064 Envie-me a versão final, por favor
065 Quem é o responsável por este projeto
066 Agradeço o seu esforço
067 Fale-me um pouco sobre si
068 Porque quer trabalhar aqui
069 Tenho cinco anos de experiência
070 Tem alguma pergunta para nós
071 Porque saiu do seu último emprego
072 Quando terei uma resposta
073 Posso começar no próximo mês
074 Marquemos uma reunião de seguimento
075 Enviarei em breve as notas da reunião
076 Vejamos os números
077 Como pode ver neste gráfico
078 Vamos encerrar a reunião
079 Agradeço a sua valiosa contribuição
080 Acho que se enganou no número"""
T = build(LANG, A, B)
