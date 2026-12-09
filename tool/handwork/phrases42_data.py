"""Phrases batch 42 (wave 5, slice 0:74 of w5.ALL): ar de fr es it nl ru pt. Index-checked; neutral wording where gender shows; blank = unsure."""
from w5 import build
A, B = 0, 74
CODES = ['de', 'fr', 'es', 'it', 'nl', 'ru', 'pt']
SCRIPT = {'de': 'Latn', 'fr': 'Latn', 'es': 'Latn', 'it': 'Latn', 'nl': 'Latn', 'ru': 'Cyrl', 'pt': 'Latn'}
LANG = {}
LANG['ar'] = """001 ابقَ على تواصل
002 رحلة آمنة
003 عد إلى البيت بسلام
004 على الرحب والسعة
005 تفضل بخدمة نفسك
006 هذا منطقي
007 بالمناسبة
008 يا لها من مصادفة
009 بمناسبة هذا الموضوع
010 خذ وقتك
011 لحظة واحدة
012 كان كل شيء لذيذًا
013 رائحته رائعة
014 يناسبني تمامًا
015 لا شيء للتصريح عنه
016 اذهب إلى الأمام مباشرة
017 انتبه
018 قد بحذر
019 اربطوا أحزمة الأمان جميعًا
020 بالضبط
021 نقطة جيدة
022 أختلف معك باحترام
023 على العكس
024 هناك شخص مصاب
025 هل الجميع بخير
026 انتبه لخطواتك
027 باختصار
028 كما ناقشنا سابقًا
029 للعلم
030 هل الحضور إلزامي
031 ربما في وقت آخر
032 احسبني معكم
033 من فضلك دون كشف الأحداث
034 تجمّد حاسوبي المحمول
035 أتمنى لك إجازة ممتعة
036 أنت تستحق ذلك
037 أهلًا بعودتك إلى البيت
038 ثق بنفسك
039 التكرار يصنع الإتقان
040 اصمد
041 لا تتوقف عن التعلم أبدًا
042 واصل التقدم
043 ونتيجة لذلك
044 في الواقع
045 في الأساس
046 بعبارة أخرى
047 في النهاية
048 على أي حال
049 مثلًا
050 في الحقيقة
051 قبل كل شيء
052 للتوضيح
053 في الختام
054 كيف حالك
055 كيف تسير الأمور
056 كيف كانت أحوالك
057 أتمنى لك عطلة أسبوع رائعة
058 أحدثك لاحقًا
059 أين تسكن
060 أتحدث الإنجليزية قليلًا
061 تشرفنا
062 هل هذه أول زيارة لك إلى هنا
063 لا مشكلة إطلاقًا
064 هل يمكنك أن تكرر ذلك من فضلك
065 لا تقلق بشأن ذلك
066 لا شكر على واجب
067 شكرًا على الاقتراح
068 أعتذر بشدة
069 كان ذلك خطئي
070 أعتذر عن الانتظار
071 هل لديك خطط لعطلة نهاية الأسبوع
072 لا شيء كثير، فقط عمل
073 أخبرني المزيد
074 ما أصغر هذا العالم"""
LANG['de'] = """001 Bleib in Kontakt
002 Gute Reise
003 Komm gut nach Hause
004 Gern geschehen
005 Bedien dich bitte
006 Das ergibt Sinn
007 Übrigens
008 Was für ein Zufall
009 Apropos
010 Lass dir Zeit
011 Einen Moment
012 Alles war lecker
013 Es riecht herrlich
014 Es passt perfekt
015 Nichts zu verzollen
016 Geh geradeaus
017 Pass auf
018 Fahr vorsichtig
019 Alle bitte anschnallen
020 Genau
021 Guter Punkt
022 Ich sehe das respektvoll anders
023 Im Gegenteil
024 Jemand ist verletzt
025 Ist alles in Ordnung bei euch
026 Achte auf deine Schritte
027 Zusammenfassend
028 Wie vorhin besprochen
029 Zu deiner Information
030 Ist die Teilnahme Pflicht
031 Vielleicht ein andermal
032 Ich bin dabei
033 Bitte keine Spoiler
034 Mein Laptop hängt
035 Schönen Urlaub
036 Das hast du verdient
037 Willkommen zu Hause
038 Glaub an dich
039 Übung macht den Meister
040 Halte durch
041 Hör nie auf zu lernen
042 Mach weiter so
043 Folglich
044 Eigentlich
045 Im Grunde
046 Mit anderen Worten
047 Schließlich
048 Jedenfalls
049 Beispielsweise
050 Tatsächlich
051 Vor allem
052 Um es klar zu sagen
053 Zum Schluss
054 Wie geht es dir
055 Wie läuft es
056 Wie ist es dir ergangen
057 Schönes Wochenende
058 Wir sprechen uns später
059 Wo wohnst du
060 Ich spreche ein wenig Englisch
061 Freut mich
062 Bist du neu hier
063 Gar kein Problem
064 Kannst du das bitte wiederholen
065 Mach dir keine Sorgen
066 Keine Ursache
067 Danke für den Vorschlag
068 Es tut mir wirklich leid
069 Das war mein Fehler
070 Entschuldige die Wartezeit
071 Hast du Pläne fürs Wochenende
072 Nicht viel, ich arbeite nur
073 Erzähl mir mehr
074 Wie klein die Welt ist"""
LANG['fr'] = """001 Reste en contact
002 Bon voyage
003 Rentre bien à la maison
004 Avec plaisir
005 Sers-toi, je t'en prie
006 Ça se tient
007 Au fait
008 Quelle coïncidence
009 À ce propos
010 Prends ton temps
011 Un instant
012 Tout était délicieux
013 Ça sent merveilleusement bon
014 Ça va parfaitement
015 Rien à déclarer
016 Va tout droit
017 Fais attention
018 Conduis prudemment
019 Attachez tous vos ceintures
020 Exactement
021 Bonne remarque
022 Je ne suis pas d'accord, avec respect
023 Au contraire
024 Quelqu'un est blessé
025 Tout le monde va bien
026 Fais attention où tu marches
027 En résumé
028 Comme dit tout à l'heure
029 Pour ton information
030 La présence est-elle obligatoire
031 Peut-être une autre fois
032 Comptez sur moi
033 Pas de spoilers, s'il te plaît
034 Mon ordinateur s'est figé
035 Bonnes vacances
036 Tu le mérites
037 Bienvenue à la maison
038 Crois en toi
039 C'est en forgeant qu'on devient forgeron
040 Tiens bon
041 Ne cesse jamais d'apprendre
042 Continue d'avancer
043 Par conséquent
044 En fait
045 En gros
046 Autrement dit
047 Après tout
048 En tout cas
049 Par exemple
050 En effet
051 Avant tout
052 Pour être clair
053 En conclusion
054 Comment vas-tu
055 Comment ça va
056 Comment as-tu été
057 Bon week-end
058 On se parle plus tard
059 Où habites-tu
060 Je parle un peu anglais
061 C'est un plaisir de te rencontrer
062 Tu viens d'arriver ici
063 Aucun problème
064 Peux-tu répéter, s'il te plaît
065 Ne t'inquiète pas
066 Il n'y a pas de quoi
067 Merci pour la suggestion
068 Toutes mes excuses
069 C'était mon erreur
070 Excuse-moi pour l'attente
071 Tu as des projets pour le week-end
072 Pas grand-chose, je travaille
073 Dis-m'en plus
074"""
LANG['es'] = """001 Mantente en contacto
002 Buen viaje
003 Llega bien a casa
004 Con mucho gusto
005 Sírvete, por favor
006 Tiene sentido
007 Por cierto
008 Qué casualidad
009 Hablando de eso
010 Tómate tu tiempo
011 Un momento
012 Todo estaba delicioso
013 Huele de maravilla
014 Me queda perfecto
015 Nada que declarar
016 Sigue recto
017 Cuidado
018 Conduce con cuidado
019 Todos abróchense el cinturón
020 Exacto
021 Buen punto
022 No estoy de acuerdo, con respeto
023 Al contrario
024 Alguien está herido
025 Todos están bien
026 Cuidado con el paso
027 En resumen
028 Como dijimos antes
029 Para tu información
030 La asistencia es obligatoria
031 Quizá en otra ocasión
032 Cuenta conmigo
033 Sin spoilers, por favor
034 Mi portátil se bloqueó
035 Disfruta tus vacaciones
036 Te lo mereces
037 Qué bueno tenerte en casa
038 Cree en ti
039 La práctica hace al maestro
040 Aguanta
041 Nunca dejes de aprender
042 Sigue adelante
043 Como resultado
044 En realidad
045 Básicamente
046 En otras palabras
047 Después de todo
048 De todos modos
049 Por ejemplo
050 De hecho
051 Sobre todo
052 Para ser claro
053 En conclusión
054 Cómo estás
055 Cómo te va
056 Cómo has estado
057 Que tengas un gran fin de semana
058 Hablamos luego
059 Dónde vives
060 Hablo un poco de inglés
061 Mucho gusto
062 Es tu primera vez aquí
063 Ningún problema
064 Puedes repetir eso, por favor
065 No te preocupes por eso
066 No hay de qué
067 Gracias por la sugerencia
068 Lo siento mucho
069 Fue mi error
070 Perdona la espera
071 Tienes planes para el fin de semana
072 No mucho, solo trabajo
073 Cuéntame más
074 Qué pequeño es el mundo"""
LANG['it'] = """001 Resta in contatto
002 Buon viaggio
003 Torna a casa in sicurezza
004 Con piacere
005 Serviti pure
006 Ha senso
007 A proposito
008 Che coincidenza
009 A proposito di questo
010 Prenditi il tuo tempo
011 Un attimo
012 Era tutto delizioso
013 Ha un profumo fantastico
014 Mi va a pennello
015 Niente da dichiarare
016 Vai dritto
017 Attenzione
018 Guida con prudenza
019 Allacciate tutti le cinture
020 Esatto
021 Buon punto
022 Rispettosamente non sono d'accordo
023 Al contrario
024 Qualcuno è ferito
025 State tutti bene
026 Attenzione a dove metti i piedi
027 In sintesi
028 Come detto prima
029 Per tua informazione
030 La presenza è obbligatoria
031 Forse un'altra volta
032 Conta su di me
033 Niente spoiler, per favore
034 Il mio portatile si è bloccato
035 Buone vacanze
036 Te lo meriti
037 Che bello riaverti a casa
038 Credi in te
039 La pratica rende perfetti
040 Tieni duro
041 Non smettere mai di imparare
042 Continua ad andare avanti
043 Di conseguenza
044 In realtà
045 In pratica
046 In altre parole
047 Dopo tutto
048 Comunque
049 Ad esempio
050 Infatti
051 Soprattutto
052 Per essere chiari
053 In conclusione
054 Come te la passi
055 Come va
056 Come te la sei passata
057 Buon fine settimana
058 Ci sentiamo dopo
059 Dove abiti
060 Parlo un po' di inglese
061 Piacere di conoscerti
062 È la tua prima volta qui
063 Nessun problema
064 Puoi ripetere, per favore
065 Non preoccuparti
066 Di niente
067 Grazie per il suggerimento
068 Mi dispiace tanto
069 È stato un mio errore
070 Scusa per l'attesa
071 Hai programmi per il fine settimana
072 Niente di che, lavoro e basta
073 Dimmi di più
074 Che piccolo il mondo"""
LANG['nl'] = """001 Blijf in contact
002 Goede reis
003 Kom veilig thuis
004 Graag gedaan
005 Neem gerust
006 Dat klopt
007 Trouwens
008 Wat een toeval
009 Over dat onderwerp gesproken
010 Neem de tijd
011 Een momentje
012 Alles was heerlijk
013 Het ruikt heerlijk
014 Het past perfect
015 Niets aan te geven
016 Ga rechtdoor
017 Pas op
018 Rijd voorzichtig
019 Iedereen de gordel om
020 Precies
021 Goed punt
022 Ik ben het met alle respect oneens
023 Integendeel
024 Iemand is gewond
025 Is iedereen in orde
026 Let op je stap
027 Kortom
028 Zoals eerder besproken
029 Ter informatie
030 Is aanwezigheid verplicht
031 Misschien een andere keer
032 Ik doe mee
033 Geen spoilers, alsjeblieft
034 Mijn laptop is vastgelopen
035 Fijne vakantie
036 Dat heb je verdiend
037 Welkom thuis
038 Geloof in jezelf
039 Oefening baart kunst
040 Houd vol
041 Blijf altijd leren
042 Blijf doorgaan
043 Als gevolg daarvan
044 Eigenlijk
045 In principe
046 Met andere woorden
047 Per slot van rekening
048 Hoe dan ook
049 Bijvoorbeeld
050 Inderdaad
051 Vooral
052 Om duidelijk te zijn
053 Tot slot
054 Hoe gaat het met je
055 Hoe gaat het
056 Hoe is het je vergaan
057 Fijn weekend
058 Tot later
059 Waar woon je
060 Ik spreek een beetje Engels
061 Aangenaam
062 Ben je hier nieuw
063 Geen enkel probleem
064 Kun je dat alsjeblieft herhalen
065 Maak je geen zorgen
066 Het is niets
067 Bedankt voor de suggestie
068 Het spijt me heel erg
069 Het was mijn fout
070 Sorry dat je moest wachten
071 Heb je plannen voor het weekend
072 Niet veel, ik werk gewoon
073 Vertel me meer
074 Wat is de wereld klein"""
LANG['ru'] = """001 Оставайся на связи
002 Счастливого пути
003 Благополучно добирайся домой
004 Обращайтесь
005 Угощайся
006 Это логично
007 Кстати
008 Какое совпадение
009 Раз уж об этом зашла речь
010 Не торопись
011 Одну секунду
012 Всё было вкусно
013 Пахнет замечательно
014 Подходит идеально
015 Нечего декларировать
016 Иди прямо
017 Осторожно
018 Езжай осторожно
019 Всем пристегнуть ремни
020 Именно
021 Хорошее замечание
022 У меня с уважением другое мнение
023 Наоборот
024 Кто-то ранен
025 Со всеми всё в порядке
026 Осторожно, смотри под ноги
027 Подводя итог
028 Как мы уже обсуждали
029 К твоему сведению
030 Присутствие обязательно
031 Возможно, в другой раз
032 Рассчитывай на меня
033 Пожалуйста, без спойлеров
034 Мой ноутбук завис
035 Хорошего отпуска
036 Ты этого достоин
037 Добро пожаловать домой
038 Верь в себя
039 Повторение — мать учения
040 Держись
041 Никогда не переставай учиться
042 Продолжай двигаться вперёд
043 В результате
044 На самом деле
045 В основном
046 Другими словами
047 В конце концов
048 В любом случае
049 К примеру
050 Фактически
051 Главное
052 Чтобы было ясно
053 В заключение
054 Как у тебя дела
055 Как идут дела
056 Как твои дела в последнее время
057 Хороших выходных
058 Поговорим позже
059 Где ты живёшь
060 Я немного говорю по-английски
061 Приятно познакомиться
062 Ты здесь недавно
063 Нет проблем
064 Повтори, пожалуйста
065 Не волнуйся об этом
066 Не за что
067 Спасибо за предложение
068 Мне очень жаль
069 Это была моя ошибка
070 Извини за ожидание
071 Есть планы на выходные
072 Ничего особенного, просто работаю
073 Расскажи подробнее
074 Как тесен мир"""
LANG['pt'] = """001 Mantenha contato
002 Boa viagem
003 Chegue bem em casa
004 O prazer é meu
005 Fique à vontade
006 Faz sentido
007 A propósito
008 Que coincidência
009 Falando nisso
010 Sem pressa
011 Só um instante
012 Estava tudo delicioso
013 Está com um cheiro ótimo
014 Serve perfeitamente
015 Nada a declarar
016 Siga em frente
017 Cuidado
018 Dirija com cuidado
019 Todos, apertem os cintos
020 Exatamente
021 Bom argumento
022 Discordo, com respeito
023 Pelo contrário
024 Alguém está ferido
025 Está todo mundo bem
026 Cuidado onde pisa
027 Resumindo
028 Como foi dito antes
029 Para sua informação
030 A presença é obrigatória
031 Talvez em outra ocasião
032 Pode contar comigo
033 Sem spoilers, por favor
034 Meu notebook travou
035 Boas férias
036 Você merece
037 Que bom ter você em casa
038 Acredite em você
039 A prática leva à perfeição
040 Aguente firme
041 Nunca pare de aprender
042 Continue avançando
043 Como resultado
044 Na verdade
045 Basicamente
046 Em outras palavras
047 Afinal
048 De qualquer forma
049 Por exemplo
050 De fato
051 Acima de tudo
052 Para ser claro
053 Em conclusão
054 Como você está
055 Como vão as coisas
056 Como você tem passado
057 Tenha um ótimo fim de semana
058 Falo com você mais tarde
059 Onde você mora
060 Falo um pouco de inglês
061 Muito prazer
062 É sua primeira vez aqui
063 Sem problema algum
064 Pode repetir, por favor
065 Não se preocupe com isso
066 Não precisa agradecer
067 Obrigado pela sugestão
068 Sinto muito
069 O erro foi meu
070 Desculpe a espera
071 Tem planos para o fim de semana
072 Nada demais, só trabalhando
073 Conte-me mais
074 Como o mundo é pequeno"""
T = build(LANG, A, B)
