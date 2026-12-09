"""Phrases batch 70 (wave 5, slice 314:394): ar de fr es it nl ru pt. Index-checked; neutral wording where gender shows; blank = unsure."""
from w5 import build
A, B = 314, 394
CODES = ['de', 'fr', 'es', 'it', 'nl', 'ru', 'pt']
SCRIPT = {'de': 'Latn', 'fr': 'Latn', 'es': 'Latn', 'it': 'Latn', 'nl': 'Latn', 'ru': 'Cyrl', 'pt': 'Latn'}
LANG = {}
LANG['ar'] = """001 تهانينا على وظيفتك الجديدة
002 أحسنت على إنجازك
003 أتمنى لك النجاح المستمر
004 أنت قادر على ذلك
005 لا تستسلم
006 واصل العمل الجيد
007 كل شيء سيكون بخير
008 أؤمن بك
009 أنت قادر على هذا
010 ركّز على هدفك
011 الاجتهاد يؤتي ثماره دائمًا
012 كل خطوة صغيرة لها قيمتها
013 تحرز تقدمًا رائعًا
014 كن إيجابيًا وصبورًا
015 الأخطاء تساعدك على النمو
016 تعاملت مع ذلك بشكل رائع
017 إضافة إلى ذلك
018 من ناحية أخرى
019 في الوقت نفسه
020 على المدى البعيد
021 ما عملك
022 عذرًا، لم أسمع اسمك جيدًا
023 كيف تتهجى اسمك
024 منذ متى أنت هنا
025 سعدت بلقائك
026 شكرًا على حل هذا بسرعة
027 لم أقصد فعل ذلك
028 نعتذر بصدق عن الإزعاج
029 سأكون هناك في الموعد
030 سأتأخر قليلًا
031 لنؤجل إلى الأسبوع القادم
032 الوقت يضيق علينا
033 كيف حال الطقس اليوم
034 ما درجة الحرارة الآن
035 آمل أن يصفو الجو قريبًا
036 ما توقعات الطقس لغدٍ
037 ارتدِ ملابس دافئة فالجو بارد في الخارج
038 هل يمكنني رؤية قائمة الطعام من فضلك
039 سآخذ الدجاج المشوي
040 أريد قهوة للأخذ
041 نحتاج إلى بضع دقائق أخرى
042 هل يمكنني الحصول على علبة للأخذ
043 هل يمكنني الحصول على إيصال من فضلك
044 لديّ حجز باسم
045 هل لديك حساسية من أي دواء
046 أنا أتجول فقط شكرًا
047 هل يمكنك مساعدتي في إيجاد هذا
048 نفد الحليب والخبز
049 يحتاج إلى مزيد من الملح
050 لنعدّ قائمة بالمشتريات
051 أحتاج إلى كيلوغرام من الطماطم
052 أريد إرجاع هذه القطعة
053 هل يمكنني استبدال هذا بمقاس آخر
054 هل يأتي هذا مع ضمان
055 لنقرأ العقد بعناية
056 أريد استرداد كامل المبلغ
057 هل يمكننا الوصول إلى اتفاق
058 ماذا لو جربنا بهذه الطريقة
059 لنكتب ذلك رسميًا
060 لنناقش الشروط بوضوح
061 هل يمكننا إيجاد حل وسط
062 هل هناك مرونة في السعر
063 لنراجع التفاصيل قبل التوقيع
064 هل يمكننا الاتفاق على جدول زمني
065 لننهِ الاتفاق اليوم
066 هذه السترة تناسبك كثيرًا
067 من أين اشتريت هذا الحذاء
068 يجب أن أغيّر ملابسي
069 هل لديكم هذا من القطن
070 أحتاج إلى معطف شتوي دافئ
071 أحاول المحافظة على لياقتي
072 أحاول تناول طعام أكثر صحة
073 الاستمرارية مفتاح اللياقة
074 هذا جواز سفري وبطاقة صعودي
075 أريد مقعدًا بجانب النافذة من فضلك
076 من أي بوابة تغادر رحلتي
077 كم حقيبة ستشحن
078 ضع هاتفك على وضع الطيران
079 ما غرض زيارتك
080 أريد تسجيل الوصول من فضلك"""
LANG['de'] = """001 Glückwunsch zum neuen Job
002 Gut gemacht
003 Ich wünsche dir weiterhin viel Erfolg
004 Du schaffst das
005 Gib nicht auf
006 Weiter so
007 Alles wird gut
008 Ich glaube an dich
009 Du packst das
010 Bleib auf dein Ziel konzentriert
011 Harte Arbeit zahlt sich immer aus
012 Jeder kleine Schritt zählt
013 Du machst große Fortschritte
014 Bleib positiv und geduldig
015 Aus Fehlern lernt man
016 Das hast du richtig gut gemacht
017 Außerdem
018 Andererseits
019 Gleichzeitig
020 Auf lange Sicht
021 Was machst du beruflich
022 Entschuldige, ich habe deinen Namen nicht verstanden
023 Wie buchstabiert man deinen Namen
024 Wie lange bist du schon hier
025 Es war schön, dich kennenzulernen
026 Danke, dass das so schnell gelöst wurde
027 Das wollte ich nicht
028 Wir entschuldigen uns aufrichtig für die Umstände
029 Ich werde pünktlich da sein
030 Ich komme etwas später
031 Verschieben wir auf nächste Woche
032 Uns läuft die Zeit davon
033 Wie ist das Wetter heute
034 Wie warm ist es gerade
035 Hoffentlich klart es bald auf
036 Wie ist die Vorhersage für morgen
037 Zieh dich warm an, draußen ist es kalt
038 Könnte ich bitte die Speisekarte sehen
039 Ich nehme das gegrillte Hähnchen
040 Ich hätte gern einen Kaffee zum Mitnehmen
041 Wir brauchen noch ein paar Minuten
042 Kann ich eine Box zum Mitnehmen bekommen
043 Könnte ich bitte eine Quittung bekommen
044 Ich habe eine Reservierung auf den Namen
045 Bist du gegen irgendein Medikament allergisch
046 Ich schaue nur, danke
047 Kannst du mir helfen, das zu finden
048 Uns sind Milch und Brot ausgegangen
049 Es braucht noch etwas Salz
050 Machen wir eine Einkaufsliste
051 Ich brauche ein Kilo Tomaten
052 Ich möchte diesen Artikel zurückgeben
053 Kann ich das gegen eine andere Größe tauschen
054 Gibt es darauf Garantie
055 Lesen wir den Vertrag sorgfältig
056 Ich möchte eine volle Erstattung
057 Können wir uns einigen
058 Was, wenn wir es so versuchen
059 Halten wir es schriftlich fest
060 Besprechen wir die Bedingungen klar
061 Können wir einen Mittelweg finden
062 Gibt es beim Preis Spielraum
063 Prüfen wir die Details vor der Unterschrift
064 Können wir uns auf einen Zeitplan einigen
065 Schließen wir die Vereinbarung heute ab
066 Die Jacke steht dir richtig gut
067 Wo hast du diese Schuhe her
068 Ich muss mich umziehen
069 Haben Sie das aus Baumwolle
070 Ich brauche einen warmen Wintermantel
071 Ich versuche, fit zu bleiben
072 Ich versuche, gesünder zu essen
073 Regelmäßigkeit ist der Schlüssel zur Fitness
074 Hier sind mein Reisepass und meine Bordkarte
075 Ich hätte gern einen Fensterplatz
076 Von welchem Gate fliegt mein Flug ab
077 Wie viele Gepäckstücke geben Sie auf
078 Schalte dein Handy in den Flugmodus
079 Was ist der Zweck Ihres Besuchs
080 Ich möchte bitte einchecken"""
LANG['fr'] = """001 Félicitations pour ton nouveau poste
002 Bravo pour ta réussite
003 Je te souhaite une réussite continue
004 Tu peux y arriver
005 Ne baisse pas les bras
006 Continue comme ça
007 Tout ira bien
008 Je crois en toi
009 Tu vas y arriver
010 Garde ton objectif en tête
011 Le travail finit toujours par payer
012 Chaque petit pas compte
013 Tu fais de grands progrès
014 Garde une attitude positive et patiente
015 Les erreurs aident à grandir
016 Tu t'en es très bien sorti
017 En plus de cela
018 D'un autre côté
019 En même temps
020 À long terme
021 Que fais-tu dans la vie
022 Pardon, je n'ai pas saisi ton nom
023 Comment s'écrit ton nom
024 Depuis combien de temps es-tu ici
025 Ce fut un plaisir de te rencontrer
026 Merci d'avoir réglé cela si vite
027 Je ne voulais pas faire ça
028 Nous nous excusons sincèrement pour le désagrément
029 Je serai là à l'heure
030 Je serai un peu en retard
031 Reportons à la semaine prochaine
032 Nous manquons de temps
033 Quel temps fait-il aujourd'hui
034 Quelle est la température en ce moment
035 Espérons que le ciel se dégage bientôt
036 Quelle est la météo de demain
037 Habille-toi chaudement, il fait froid dehors
038 Puis-je voir le menu, s'il vous plaît
039 Je prendrai le poulet grillé
040 Je voudrais un café à emporter
041 Il nous faut encore quelques minutes
042 Puis-je avoir une boîte à emporter
043 Puis-je avoir un reçu, s'il vous plaît
044 J'ai une réservation au nom de
045 Es-tu allergique à un médicament
046 Je regarde seulement, merci
047 Peux-tu m'aider à trouver ceci
048 Nous n'avons plus de lait ni de pain
049 Il faut un peu plus de sel
050 Faisons une liste de courses
051 Il me faut un kilo de tomates
052 Je voudrais retourner cet article
053 Puis-je l'échanger contre une autre taille
054 Cela est-il livré avec une garantie
055 Lisons le contrat attentivement
056 Je voudrais un remboursement complet
057 Pouvons-nous trouver un accord
058 Et si on essayait comme ça
059 Mettons-le par écrit
060 Discutons clairement des conditions
061 Pouvons-nous trouver un compromis
062 Y a-t-il une marge de manœuvre sur le prix
063 Revoyons les détails avant de signer
064 Pouvons-nous nous accorder sur un calendrier
065 Finalisons l'accord aujourd'hui
066 Cette veste te va très bien
067 Où as-tu trouvé ces chaussures
068 Je dois me changer
069 Avez-vous ceci en coton
070 Il me faut un manteau d'hiver chaud
071 J'essaie de rester en forme
072 J'essaie de manger plus sainement
073 La régularité est la clé de la forme
074 Voici mon passeport et ma carte d'embarquement
075 Je voudrais une place côté hublot, s'il vous plaît
076 De quelle porte part mon vol
077 Combien de bagages enregistrez-vous
078 Mets ton téléphone en mode avion
079 Quel est le but de votre visite
080 Je voudrais m'enregistrer, s'il vous plaît"""
LANG['es'] = """001 Felicidades por tu nuevo trabajo
002 Bien hecho por tu logro
003 Te deseo éxito continuo
004 Tú puedes
005 No te rindas
006 Sigue con el buen trabajo
007 Todo saldrá bien
008 Creo en ti
009 Tú puedes con esto
010 Mantén tu meta en mente
011 El trabajo duro siempre da frutos
012 Cada pequeño paso cuenta
013 Estás avanzando mucho
014 Mantén una actitud positiva y paciente
015 Los errores ayudan a crecer
016 Lo manejaste muy bien
017 Además de eso
018 Por otro lado
019 Al mismo tiempo
020 A largo plazo
021 A qué te dedicas
022 Perdón, no entendí tu nombre
023 Cómo se deletrea tu nombre
024 Cuánto tiempo llevas aquí
025 Fue un placer conocerte
026 Gracias por resolver esto tan rápido
027 No quería hacer eso
028 Nos disculpamos sinceramente por las molestias
029 Llegaré a tiempo
030 Voy a llegar un poco tarde
031 Reprogramemos para la próxima semana
032 Se nos acaba el tiempo
033 Cómo está el tiempo hoy
034 Qué temperatura hace ahora
035 Ojalá aclare pronto
036 Cuál es el pronóstico para mañana
037 Abrígate bien, hace frío afuera
038 Podría ver el menú, por favor
039 Tomaré el pollo a la parrilla
040 Quisiera un café para llevar
041 Necesitamos unos minutos más
042 Puedo pedir una caja para llevar
043 Podría darme un recibo, por favor
044 Tengo una reserva a nombre de
045 Tienes alergia a algún medicamento
046 Solo estoy mirando, gracias
047 Puedes ayudarme a encontrar esto
048 Se nos acabaron la leche y el pan
049 Le falta un poco más de sal
050 Hagamos una lista de compras
051 Necesito un kilo de tomates
052 Quisiera devolver este artículo
053 Puedo cambiar esto por otra talla
054 Esto viene con garantía
055 Leamos el contrato con cuidado
056 Quisiera un reembolso completo
057 Podemos llegar a un acuerdo
058 Y si lo intentamos así
059 Pongámoslo por escrito
060 Hablemos claramente de las condiciones
061 Podemos encontrar un punto medio
062 Hay flexibilidad en el precio
063 Revisemos los detalles antes de firmar
064 Podemos acordar un plazo
065 Cerremos el acuerdo hoy
066 Esa chaqueta te queda muy bien
067 Dónde conseguiste esos zapatos
068 Necesito cambiarme de ropa
069 Tienen esto en algodón
070 Necesito un abrigo de invierno abrigado
071 Intento mantenerme en forma
072 Intento comer más sano
073 La constancia es la clave del estado físico
074 Aquí están mi pasaporte y mi tarjeta de embarque
075 Quisiera un asiento de ventana, por favor
076 De qué puerta sale mi vuelo
077 Cuántas maletas va a facturar
078 Pon el móvil en modo avión
079 Cuál es el motivo de su visita
080 Quisiera registrarme, por favor"""
LANG['it'] = """001 Congratulazioni per il nuovo lavoro
002 Bel lavoro per il tuo risultato
003 Ti auguro un successo continuo
004 Ce la puoi fare
005 Non mollare
006 Continua così
007 Andrà tutto bene
008 Credo in te
009 Ce la fai
010 Tieni a mente il tuo obiettivo
011 Il duro lavoro ripaga sempre
012 Ogni piccolo passo conta
013 Stai facendo grandi progressi
014 Mantieni un atteggiamento positivo e paziente
015 Gli errori aiutano a crescere
016 Te la sei cavata molto bene
017 Oltre a ciò
018 D'altra parte
019 Allo stesso tempo
020 A lungo termine
021 Che lavoro fai
022 Scusa, non ho capito il tuo nome
023 Come si scrive il tuo nome
024 Da quanto tempo sei qui
025 È stato un piacere conoscerti
026 Grazie per aver risolto questo così in fretta
027 Non volevo farlo
028 Ci scusiamo sinceramente per il disagio
029 Sarò lì in orario
030 Farò un po' di ritardo
031 Rimandiamo alla prossima settimana
032 Stiamo finendo il tempo
033 Che tempo fa oggi
034 Quanti gradi ci sono adesso
035 Speriamo che si schiarisca presto
036 Che previsioni ci sono per domani
037 Vestiti caldo, fuori fa freddo
038 Potrei vedere il menù, per favore
039 Prendo il pollo alla griglia
040 Vorrei un caffè da portare via
041 Ci servono ancora qualche minuto
042 Posso avere una scatola da asporto
043 Potrei avere una ricevuta, per favore
044 Ho una prenotazione a nome di
045 Hai allergie a qualche medicinale
046 Sto solo guardando, grazie
047 Puoi aiutarmi a trovare questo
048 Abbiamo finito il latte e il pane
049 Ha bisogno di un po' più di sale
050 Facciamo una lista della spesa
051 Mi serve un chilo di pomodori
052 Vorrei restituire questo articolo
053 Posso cambiarlo con un'altra taglia
054 Viene con la garanzia
055 Leggiamo il contratto con attenzione
056 Vorrei un rimborso completo
057 Possiamo trovare un accordo
058 E se provassimo così
059 Mettiamolo per iscritto
060 Discutiamo chiaramente le condizioni
061 Possiamo trovare una via di mezzo
062 C'è flessibilità sul prezzo
063 Rivediamo i dettagli prima di firmare
064 Possiamo concordare una tempistica
065 Concludiamo l'accordo oggi
066 Quella giacca ti sta benissimo
067 Dove hai preso quelle scarpe
068 Devo cambiarmi i vestiti
069 Avete questo in cotone
070 Mi serve un cappotto invernale caldo
071 Sto cercando di rimanere in forma
072 Sto cercando di mangiare più sano
073 La costanza è la chiave della forma fisica
074 Ecco il mio passaporto e la carta d'imbarco
075 Vorrei un posto vicino al finestrino, per favore
076 Da quale gate parte il mio volo
077 Quanti bagagli registra
078 Metti il telefono in modalità aereo
079 Qual è lo scopo della sua visita
080 Vorrei fare il check-in, per favore"""
LANG['nl'] = """001 Gefeliciteerd met je nieuwe baan
002 Goed gedaan met je prestatie
003 Ik wens je blijvend succes
004 Jij kunt het
005 Geef niet op
006 Ga zo door
007 Alles komt goed
008 Ik geloof in je
009 Je redt het wel
010 Blijf gefocust op je doel
011 Hard werken loont altijd
012 Elke kleine stap telt
013 Je maakt goede vooruitgang
014 Blijf positief en geduldig
015 Fouten helpen je groeien
016 Dat heb je heel goed aangepakt
017 Daarnaast
018 Aan de andere kant
019 Tegelijkertijd
020 Op de lange termijn
021 Wat doe je voor werk
022 Sorry, ik verstond je naam niet
023 Hoe spel je je naam
024 Hoe lang ben je al hier
025 Het was een genoegen je te ontmoeten
026 Bedankt dat dit zo snel is opgelost
027 Dat was niet mijn bedoeling
028 Wij bieden oprecht onze excuses aan voor het ongemak
029 Ik ben op tijd
030 Ik ben iets te laat
031 Laten we het naar volgende week verplaatsen
032 We komen tijd tekort
033 Wat voor weer is het vandaag
034 Hoe warm is het nu
035 Hopelijk klaart het snel op
036 Wat is de voorspelling voor morgen
037 Trek je warm aan, het is koud buiten
038 Mag ik de menukaart, alstublieft
039 Ik neem de gegrilde kip
040 Ik wil graag een koffie om mee te nemen
041 We hebben nog een paar minuten nodig
042 Kan ik een doos meekrijgen
043 Mag ik een bonnetje, alstublieft
044 Ik heb een reservering op naam van
045 Ben je allergisch voor medicijnen
046 Ik kijk alleen, dank u
047 Kun je me helpen dit te vinden
048 We hebben geen melk en brood meer
049 Er moet nog wat zout bij
050 Laten we een boodschappenlijstje maken
051 Ik heb een kilo tomaten nodig
052 Ik wil dit artikel retourneren
053 Kan ik dit ruilen voor een andere maat
054 Zit hier garantie op
055 Laten we het contract zorgvuldig lezen
056 Ik wil graag mijn geld terug
057 Kunnen we tot een akkoord komen
058 Wat als we het zo proberen
059 Laten we het op papier zetten
060 Laten we de voorwaarden duidelijk bespreken
061 Kunnen we een middenweg vinden
062 Is er ruimte in de prijs
063 Laten we de details bekijken voor het tekenen
064 Kunnen we een tijdlijn afspreken
065 Laten we de afspraak vandaag afronden
066 Die jas staat je geweldig
067 Waar heb je die schoenen gekocht
068 Ik moet me omkleden
069 Hebt u dit in katoen
070 Ik heb een warme winterjas nodig
071 Ik probeer in vorm te blijven
072 Ik probeer gezonder te eten
073 Regelmaat is de sleutel tot fitheid
074 Hier zijn mijn paspoort en instapkaart
075 Ik wil graag een raamplaats
076 Vanaf welke gate vertrekt mijn vlucht
077 Hoeveel tassen checkt u in
078 Zet je telefoon in vliegtuigmodus
079 Wat is het doel van uw bezoek
080 Ik wil graag inchecken"""
LANG['ru'] = """001 Поздравляю с новой работой
002 Отлично справился
003 Желаю дальнейших успехов
004 У тебя получится
005 Не сдавайся
006 Так держать
007 Всё будет хорошо
008 Я в тебя верю
009 Ты справишься
010 Сосредоточься на своей цели
011 Упорный труд всегда окупается
012 Каждый маленький шаг важен
013 Ты делаешь большие успехи
014 Оставайся спокойным и терпеливым
015 Ошибки помогают расти
016 Ты отлично справился с этим
017 Кроме того
018 С другой стороны
019 В то же время
020 В долгосрочной перспективе
021 Кем ты работаешь
022 Извини, я не расслышал твоё имя
023 Как пишется твоё имя
024 Как давно ты здесь
025 Было приятно познакомиться
026 Спасибо, что так быстро это решили
027 Я не хотел этого делать
028 Искренне просим прощения за неудобства
029 Я приду вовремя
030 Я немного опоздаю
031 Давай перенесём на следующую неделю
032 У нас заканчивается время
033 Какая сегодня погода
034 Какая сейчас температура
035 Надеюсь, скоро прояснится
036 Какой прогноз на завтра
037 Одевайся тепло, на улице холодно
038 Можно посмотреть меню, пожалуйста
039 Я возьму курицу гриль
040 Я хотел бы кофе с собой
041 Нам нужно ещё несколько минут
042 Можно контейнер с собой
043 Можно чек, пожалуйста
044 У меня бронь на имя
045 У тебя есть аллергия на лекарства
046 Я просто смотрю, спасибо
047 Помоги мне найти это
048 У нас закончились молоко и хлеб
049 Нужно ещё немного соли
050 Давай составим список покупок
051 Мне нужен килограмм помидоров
052 Я хотел бы вернуть этот товар
053 Можно обменять на другой размер
054 На это есть гарантия
055 Давай внимательно прочитаем договор
056 Я хотел бы полный возврат
057 Можем ли мы договориться
058 А если попробовать так
059 Давайте зафиксируем это письменно
060 Давайте чётко обсудим условия
061 Можем ли мы найти компромисс
062 Есть ли гибкость в цене
063 Давайте проверим детали перед подписанием
064 Можем ли мы согласовать сроки
065 Давайте завершим соглашение сегодня
066 Эта куртка тебе очень идёт
067 Где ты взял эти туфли
068 Мне нужно переодеться
069 У вас это есть в хлопке
070 Мне нужно тёплое зимнее пальто
071 Я стараюсь поддерживать форму
072 Я стараюсь питаться здоровее
073 Постоянство — ключ к хорошей форме
074 Вот мой паспорт и посадочный талон
075 Я хотел бы место у окна
076 С какого выхода мой рейс
077 Сколько мест багажа вы сдаёте
078 Переведи телефон в режим полёта
079 Какова цель вашего визита
080 Я хотел бы пройти регистрацию"""
LANG['pt'] = """001 Parabéns pelo novo emprego
002 Parabéns pela sua conquista
003 Desejo sucesso contínuo para você
004 Você consegue
005 Não desista
006 Continue o bom trabalho
007 Tudo vai ficar bem
008 Eu acredito em você
009 Você dá conta
010 Mantenha o foco no seu objetivo
011 O trabalho duro sempre compensa
012 Cada pequeno passo conta
013 Você está progredindo muito
014 Mantenha uma atitude positiva e paciente
015 Os erros ajudam a crescer
016 Você lidou muito bem com isso
017 Além disso
018 Por outro lado
019 Ao mesmo tempo
020 A longo prazo
021 O que você faz da vida
022 Desculpe, não entendi o seu nome
023 Como se escreve o seu nome
024 Há quanto tempo você está aqui
025 Foi um prazer conhecer você
026 Agradeço por resolver isso tão rápido
027 Eu não quis fazer isso
028 Pedimos sinceras desculpas pelo transtorno
029 Chegarei no horário
030 Vou me atrasar um pouco
031 Vamos remarcar para a semana que vem
032 Estamos ficando sem tempo
033 Como está o tempo hoje
034 Qual é a temperatura agora
035 Tomara que o tempo abra logo
036 Qual é a previsão para amanhã
037 Vista-se bem, está frio lá fora
038 Posso ver o cardápio, por favor
039 Vou querer o frango grelhado
040 Quero um café para viagem
041 Precisamos de mais alguns minutos
042 Posso levar uma embalagem para viagem
043 Posso ter um recibo, por favor
044 Tenho uma reserva no nome de
045 Você tem alergia a algum medicamento
046 Só estou olhando, obrigado
047 Você pode me ajudar a encontrar isto
048 Acabaram o leite e o pão
049 Precisa de mais um pouco de sal
050 Vamos fazer uma lista de compras
051 Preciso de um quilo de tomates
052 Quero devolver este item
053 Posso trocar por outro tamanho
054 Isto vem com garantia
055 Vamos ler o contrato com atenção
056 Quero o reembolso total
057 Podemos chegar a um acordo
058 E se tentarmos assim
059 Vamos colocar isso por escrito
060 Vamos discutir os termos com clareza
061 Podemos encontrar um meio-termo
062 Há flexibilidade no preço
063 Vamos revisar os detalhes antes de assinar
064 Podemos combinar um prazo
065 Vamos fechar o acordo hoje
066 Essa jaqueta fica ótima em você
067 Onde você comprou esses sapatos
068 Preciso trocar de roupa
069 Vocês têm isto em algodão
070 Preciso de um casaco de inverno quente
071 Estou tentando manter a forma
072 Estou tentando comer de forma mais saudável
073 Regularidade é essencial para a forma
074 Aqui estão passaporte e cartão de embarque
075 Quero um assento na janela, por favor
076 De qual portão meu voo parte
077 Quantas malas você vai despachar
078 Coloque o celular no modo avião
079 Qual é o motivo da sua visita
080 Quero fazer o check-in, por favor"""
T = build(LANG, A, B)
