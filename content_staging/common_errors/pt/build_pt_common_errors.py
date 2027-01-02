#!/usr/bin/env python3
"""Builder: pt-BR common_errors (100). Embedded source data; rerunnable.
Writes common_errors_pt.json next to this script. Original content only.
Schema: SCHEMA_UNKNOWN_PENDING_AMAL (see PRIVACY_CARD.md)."""
import json
from pathlib import Path

# (category_ar, wrong_pt, correct_pt, explanation_ar, example_pt, example_ar)
# Arabic fields are pure Arabic (no Latin letters) by design; pt fields pure pt.
DATA = [
("النطق والإملاء","O caro passou rápido na rua.","O carro passou rápido na rua.","الحرف المكرر في الوسط صوت قوي مختلف عن الحرف المفرد، والخلط بينهما يغير المعنى من سيارة إلى غالٍ.","O carro novo é azul.","السيارة الجديدة زرقاء."),
("النطق والإملاء","Quero um pau com queijo.","Quero um pão com queijo.","العلامة فوق الحرف تجعل الصوت أنفياً، وبدونها تصبح الكلمة عصا بدل خبز.","O pão está quente.","الخبز ساخن."),
("النطق والإملاء","Levante a mão, por favor.","Levante a mão, por favor.","نهاية الكلمة أنفية، أما الصيغة الخاطئة فتعني سيئاً ولا تعني اليد.","Ele lava a mão antes de comer.","يغسل يده قبل الأكل."),
("النطق والإملاء","O coracao bate rápido.","O coração bate rápido.","في الكلمة حرف خاص قبل الحرف الأنفي، وحذف العلامات يجعل الإملاء خاطئاً وإن فُهم المعنى.","Depois da corrida, o coração bate rápido.","بعد الجري ينبض القلب بسرعة."),
("النطق والإملاء","Coloque açúcar no café.","Coloque açúcar no café.","الحرف الخاص في الوسط يُكتب بصورته المميزة، ولا يُستبدل بحرفين عاديين.","Não uso açúcar no chá.","لا أستعمل السكر في الشاي."),
("النطق والإملاء","Não há exessão para esta regra.","Não há exceção para esta regra.","في هذه الكلمة يجتمع الحرف الخاص مع حرف آخر، وإملاؤها ثابت يجب حفظه كما هو.","Esta é a única exceção.","هذا هو الاستثناء الوحيد."),
("النطق والإملاء","Uma chícara de café, por favor.","Uma xícara de café, por favor.","تبدأ الكلمة بحرف يُنطق قريباً من الشين، لكن إملاءه الصحيح ليس بحرفين.","A xícara está na mesa.","الفنجان على الطاولة."),
("النطق والإملاء","A caicha está pesada.","A caixa está pesada.","الحرف في وسط الكلمة يُنطق قريباً من الشين هنا، ويُكتب مفرداً لا بحرفين.","Guardo os livros na caixa.","أحفظ الكتب في الصندوق."),
("النطق والإملاء","O ezame é amanhã.","O exame é amanhã.","الحرف نفسه يُنطق هنا قريباً من الزاي، فلا يُكتب كما يُسمع.","Estudo para o exame de amanhã.","أدرس لامتحان الغد."),
("النطق والإملاء","O prósimo ônibus chega logo.","O próximo ônibus chega logo.","في هذه الكلمة يُنطق الحرف قريباً من السين، وعلامة النبر على المقطع الأول واجبة.","O próximo passo é simples.","الخطوة التالية بسيطة."),
("النطق والإملاء","Abra a janela, por favor.","Abra a janela, por favor.","تبدأ الكلمة بحرف يُنطق قريباً من الجيم الفرنسية، لا بالحرف الذي يبدأ كلمات أخرى.","A janela do quarto é grande.","نافذة الغرفة كبيرة."),
("النطق والإملاء","Muita jente chegou cedo.","Muita gente chegou cedo.","قبل الحرفين الأماميين يتغير نطق الحرف الأول، لكن إملاءه يبقى كما هو في أصل الكلمة.","Muita gente mora aqui.","يسكن هنا أناس كثيرون."),
("النطق والإملاء","O gia da cidade chegou cedo.","O guia da cidade chegou cedo.","الحرف الزائد بعد الحرف الأول يحفظ صوته القوي قبل الحرف الأمامي، ولا يُنطق وحده.","O guia mostra o centro da cidade.","يُري الدليل الزوار وسط المدينة."),
("النطق والإملاء","Quero quejo no pão.","Quero queijo no pão.","في الكلمة حرف صامت بعد الحرف الأول وحرف علة قبل حرف الجيم الفرنسية، وحذف أي منهما خطأ إملائي.","O queijo está na geladeira.","الجبن في الثلاجة."),
("النطق والإملاء","O café está cuente.","O café está quente.","الحرف الزائد هنا صامت ويحفظ الصوت القوي، فلا تُكتب الكلمة كما تُسمع تماماً.","A sopa está quente.","الحساء ساخن."),
("النطق والإملاء","Bebo agua todos os dias.","Bebo água todos os dias.","علامة النبر على المقطع الأول واجبة، وحذفها خطأ إملائي شائع عند من لا توجد العلامات في لغته.","A água está fria.","الماء بارد."),
("النطق والإملاء","São sinquenta reais.","São cinquenta reais.","تبدأ الكلمة بحرف يُنطق سيناً قبل الحرف الأمامي، لكن إملاءه مختلف.","Tenho cinquenta páginas para ler.","عندي خمسون صفحة للقراءة."),
("النطق والإملاء","Meu filio tem dez anos.","Meu filho tem dez anos.","الحرفان المتجاوران في الوسط صوت واحد مميز، لا يُفصلان في النطق ولا في الكتابة.","Meu filho estuda de manhã.","يدرس ابني في الصباح."),
("النطق والإملاء","Meu olio está vermelho.","Meu olho está vermelho.","الصوت نفسه في كلمة العين يُكتب بحرفين متجاورين، وهو من أكثر الأصوات خطأ عند العربي.","Ele fecha o olho esquerdo.","يغلق عينه اليسرى."),
("النطق والإملاء","Acordo cedo de manha.","Acordo cedo de manhã.","الحرفان في الوسط صوت أنفي واحد، والعلامة فوق الحرف الأخير تجعل النهاية أنفية.","De manhã, tomo café.","في الصباح أشرب القهوة."),
("النطق والإملاء","O banio está limpo.","O banho está limpo.","الصوت الأنفي الواحد يُكتب بحرفين، ولا يُنطق كل حرف وحده.","O banho de manhã é rápido.","الاستحمام في الصباح سريع."),
("النطق والإملاء","Minha mae mora perto.","Minha mãe mora perto.","النهاية أنفية مزدوجة، وحذف العلامة يجعل الكلمة ناقصة إملائياً.","Minha mãe cozinha muito bem.","تطبخ أمي جيداً جداً."),
("النطق والإملاء","Ele poe o livro na mesa.","Ele põe o livro na mesa.","العلامة فوق الحرف تجعل الصوت أنفياً، وهي جزء من إملاء الفعل لا زخرفة اختيارية.","Ela põe as chaves na bolsa.","تضع المفاتيح في الحقيبة."),
("النطق والإملاء","O leao é forte.","O leão é forte.","نهاية الكلمة أنفية، وتُكتب بالعلامة فوق الحرف قبل الأخير دائماً.","O leão dorme durante o dia.","ينام الأسد أثناء النهار."),
("النطق والإملاء","Tem muinto trabalho hoje.","Tem muito trabalho hoje.","يُسمع صوت أنفي خفيف في الوسط لكنه لا يُكتب حرفاً، فلا تُكتب الكلمة كما تُسمع. ومثال الوجود بصيغة الكلام اليومي، وفي الصياغة الرسمية يستعمل فعل الوجود.","Tem muito trabalho esta semana.","يوجد عمل كثير هذا الأسبوع."),
]
DATA += [
("النبر والكلمات المتشابهة","Quero um cafe sem açúcar.","Quero um café sem açúcar.","النبر على المقطع الأخير وتُكتب علامته، وحذفها يجعل الكلمة ناقصة.","O café da manhã é às sete.","الفطور في الساعة السابعة."),
("النبر والكلمات المتشابهة","O onibus está atrasado.","O ônibus está atrasado.","النبر على المقطع الأول في هذه الكلمة، وعلامته واجبة دائماً في هذا النوع.","Pego o ônibus às oito.","أركب الحافلة في الساعة الثامنة."),
("النبر والكلمات المتشابهة","O medico chegou cedo.","O médico chegou cedo.","النبر على المقطع الأول، وحذف العلامة خطأ إملائي وإن صح النطق.","O médico trabalha no hospital.","يعمل الطبيب في المستشفى."),
("النبر والكلمات المتشابهة","Minha avô mora aqui.","Minha avó mora aqui.","علامة النبر تفرق بين الجد والجدة، فاختيار العلامة الخاطئة يقلب المعنى.","Minha avó faz um bolo ótimo.","تصنع جدتي كعكة ممتازة."),
("النبر والكلمات المتشابهة","Ontem ele não pode vir.","Ontem ele não pôde vir.","صيغة الماضي من هذا الفعل تحمل علامة نبر تفرقها عن صيغة الحاضر.","Ontem ela pôde sair cedo.","استطاعت أمس أن تخرج مبكراً."),
("النبر والكلمات المتشابهة","Eles tem dois carros.","Eles têm dois carros.","مع ضمير الجمع تحمل صيغة الفعل علامة نبر، وبدونها تكون للمفرد.","Eles têm uma casa grande.","عندهم بيت كبير."),
("النبر والكلمات المتشابهة","Eles vem amanhã.","Eles vêm amanhã.","صيغة الجمع من فعل المجيء تحمل علامة نبر، وصيغة المفرد بلا علامة.","Eles vêm de ônibus.","يأتون بالحافلة."),
("النبر والكلمات المتشابهة","Ele e professor.","Ele é professor.","حرف العطف بلا علامة، أما فعل الكينونة فيحمل علامة نبر ويعني يكون.","Ela é médica.","هي طبيبة."),
("النبر والكلمات المتشابهة","Vou a escola agora.","Vou à escola agora.","عند اجتماع حرف الجر مع أداة تعريف مؤنثة محددة تُكتب علامة خاصة فوق الحرف، ولا تأتي مع اسم غير محدد، وتسمى هذه الظاهرة اندماجاً.","Vou à feira no sábado.","أذهب إلى السوق يوم السبت."),
("النبر والكلمات المتشابهة","Quero ir, mais estou cansado.","Quero ir, mas estou cansado.","كلمة الاستدراك قصيرة بلا حرف زائد، أما الكلمة الأطول فتعني أكثر.","Quero estudar, mas estou com sono.","أريد أن أدرس لكنني نعسان."),
("النبر والكلمات المتشابهة","Ele é um homem mal.","Ele é um homem mau.","الصفة التي تصف الرجل تنتهي بحرف مختلف عن الظرف الذي يصف الفعل.","Ele é um homem mau e injusto.","هو رجل سيئ وظالم."),
("النبر والكلمات المتشابهة","Aonde você mora?","Onde você mora?","سؤال المكان الثابت بلا حرف اتجاه، أما صيغة الاتجاه فتأتي مع أفعال الحركة مثل الذهاب.","Onde fica o banco?","أين يقع المصرف؟"),
("النبر والكلمات المتشابهة","Porque você chegou tarde?","Por que você chegou tarde?","في أول السؤال تُكتب كلمتين منفصلتين، أما في الجواب والتعليل فتُكتب كلمة واحدة.","Cheguei tarde porque o ônibus atrasou.","وصلت متأخراً لأن الحافلة تأخرت."),
("النبر والكلمات المتشابهة","Estude, se não você reprova.","Estude, senão você reprova.","بمعنى وإلا تُكتب كلمة واحدة، أما النفي الشرطي فيُكتب كلمتين.","Saia cedo, senão perde o ônibus.","اخرج مبكراً وإلا فاتتك الحافلة."),
("النبر والكلمات المتشابهة","Agente vai sair agora.","A gente vai sair agora.","بمعنى نحن في الكلام اليومي تُكتب كلمتين ويأتي الفعل مفرداً، أما الكلمة الواحدة فتعني وكيلاً أو موظفاً.","A gente estuda junto.","ندرس معاً."),
("النبر والكلمات المتشابهة","A sessão de roupas fica ali.","A seção de roupas fica ali.","قسم المتجر يُكتب بصيغة، وجلسة الاجتماع أو العرض بصيغة أخرى قريبة النطق.","A seção de frutas é grande.","قسم الفواكه كبير."),
("الجنس النحوي","A problema é difícil.","O problema é difícil.","بعض الكلمات المنتهية بحرف يوحي بالتأنيث هي مذكرة، فيجب حفظ جنسها معها.","O problema tem solução.","للمشكلة حل."),
("الجنس النحوي","A mapa da cidade está aqui.","O mapa da cidade está aqui.","خريطة المدينة مذكرة رغم نهايتها، فتأخذ أداة المذكر وصفته.","O mapa mostra o centro.","تظهر الخريطة وسط المدينة."),
("الجنس النحوي","A dia está bonito.","O dia está bonito.","كلمة اليوم مذكرة، ويظهر ذلك في الأداة والصفة معاً.","O dia de hoje está fresco.","اليوم لطيف البرودة."),
("الجنس النحوي","O foto ficou bonita.","A foto ficou bonita.","الصورة مؤنثة رغم نهايتها، لأنها مختصرة من كلمة مؤنثة أطول.","A foto da família está na parede.","صورة العائلة على الجدار."),
("الجنس النحوي","O moto é nova.","A moto é nova.","الدراجة النارية مؤنثة رغم نهايتها، لأنها مختصرة من كلمة مؤنثة أطول.","A moto está na garagem.","الدراجة النارية في المرآب."),
("الجنس النحوي","O viagem foi longa.","A viagem foi longa.","الكلمات المنتهية بهذه النهاية مؤنثة في الغالب، ومنها كلمة الرحلة.","A viagem de trem foi calma.","كانت رحلة القطار هادئة."),
("الجنس النحوي","O ponte é antiga.","A ponte é antiga.","الجسر مؤنث في هذه اللغة خلافاً للعربية، فلا يُقاس جنسه على العربية.","A ponte liga as duas margens.","يربط الجسر بين الضفتين."),
("الجنس النحوي","A calor está forte hoje.","O calor está forte hoje.","الحر مذكر، أما الألم فمؤنث، فلا قاعدة واحدة من النهاية وحدها.","O calor aumenta ao meio-dia.","تزداد الحرارة عند الظهر."),
("الجنس النحوي","O dor nas costas passou.","A dor nas costas passou.","الألم مؤنث، ويجب أن توافق الأداة والصفة جنس الكلمة.","A dor no joelho diminuiu.","خف ألم الركبة."),
]
DATA += [
("المطابقة","Quero uma livro novo.","Quero um livro novo.","أداة النكرة توافق جنس الاسم، والكتاب مذكر فيأخذ أداة المذكر.","Um livro bom ajuda muito.","كتاب جيد يساعد كثيراً."),
("المطابقة","A casa é bonito.","A casa é bonita.","الصفة توافق الاسم في الجنس، فالبيت مؤنث وصفته مؤنثة.","A casa nova é bonita.","البيت الجديد جميل."),
("المطابقة","Obrigado! (dito por uma mulher)","Obrigada!","كلمة الشكر توافق جنس المتكلم، فتقولها المرأة بصيغة المؤنث والرجل بصيغة المذكر.","Muito obrigada pela ajuda.","شكراً جزيلاً على المساعدة."),
("فعل الكينونة والحال","Eu sou cansado hoje.","Eu estou cansado hoje.","التعب حال مؤقت فيُستعمل معه فعل الحال، أما فعل الكينونة فللهوية والصفات الثابتة.","Estou cansado depois do trabalho.","أنا متعب بعد العمل."),
("فعل الكينونة والحال","Ele está professor.","Ele é professor.","المهنة هوية ثابتة نسبياً فيُستعمل معها فعل الكينونة لا فعل الحال.","Ela é professora de matemática.","هي معلمة رياضيات."),
("فعل الكينونة والحال","Eu estou de São Paulo.","Eu sou de São Paulo.","الأصل والمنشأ بفعل الكينونة، أما فعل الحال فيدل على الوجود المؤقت في مكان.","Sou de São Paulo, mas moro no Rio.","أنا من ساو باولو لكنني أسكن في ريو."),
("فعل الكينونة والحال","A reunião está no escritório às nove.","A reunião é no escritório às nove.","مكان الحدث ووقته بفعل الكينونة، لأنهما تعريف بالحدث لا حال مؤقت لشخص.","A aula é na sala dois.","الدرس في القاعة الثانية."),
("فعل الكينونة والحال","Eu sou com fome.","Estou com fome.","الجوع والشبع والعطش أحوال مؤقتة تأتي مع فعل الحال وحرف المصاحبة، لا مع فعل الكينونة.","Estou com sede depois da corrida.","أنا عطشان بعد الجري."),
("فعل الكينونة والحال","Eu estou calor.","Estou com calor.","شعور الشخص بالحر يأتي مع فعل الحال وحرف المصاحبة، أما وصف الطقس نفسه فيأتي بفعل آخر.","Faz calor hoje.","الجو حار اليوم."),
("فعل الكينونة والحال","Fico professor no ano que vem.","Vou ser professor no ano que vem.","التحول إلى مهنة مستقبلاً يُقال بفعل الكينونة مع المستقبل القريب، لا بفعل البقاء وحده.","Vou ser médico um dia.","سأكون طبيباً يوماً ما."),
("أفعال متقاربة","Eu sei a Maria.","Eu conheço a Maria.","معرفة الأشخاص والأماكن بفعل المعرفة الشخصية، أما فعل العلم فللحقائق والمهارات.","Conheço bem esta cidade.","أعرف هذه المدينة جيداً."),
("أفعال متقاربة","Eu conheço nadar.","Eu sei nadar.","المهارة قبل فعل آخر تأتي مع فعل العلم، لا مع فعل المعرفة الشخصية.","Sei cozinhar arroz.","أعرف طبخ الأرز."),
("حروف جر الأفعال","Eu gosto futebol.","Eu gosto de futebol.","فعل الإعجاب يتطلب حرف جر ثابتاً قبل المفعول، وحذفه قياساً على العربية خطأ.","Gosto de estudar de manhã.","يعجبني أن أدرس في الصباح."),
("حروف جر الأفعال","Preciso ajuda hoje.","Preciso de ajuda hoje.","الحاجة إلى شيء تأتي مع حرف جر ثابت في الصياغة المعيارية.","Preciso de tempo para pensar.","أحتاج إلى وقت للتفكير."),
("حروف جر الأفعال","Assistimos o filme ontem.","Assistimos ao filme ontem.","المشاهدة في الصياغة الرسمية مع حرف جر مندمج مع الأداة، وإن شاع حذف الحرف في الكلام اليومي البرازيلي.","Assistimos ao jogo no sábado.","شاهدنا المباراة يوم السبت."),
("حروف جر الأفعال","Vou em São Paulo amanhã.","Vou para São Paulo amanhã.","الذهاب إلى مدينة بحرف الاتجاه لرحلة قصيرة أو حرف القصد لبقاء أطول، أما حرف الوجود في المكان فعامي غير معياري هنا.","Vou para o Rio na sexta.","أذهب إلى ريو يوم الجمعة."),
("حروف جر الأفعال","Moro na São Paulo.","Moro em São Paulo.","أسماء المدن غالباً بلا أداة تعريف، فيبقى حرف الجر وحده قبلها.","Moro em Curitiba há dois anos.","أسكن في كوريتيبا منذ سنتين."),
("حروف جر الأفعال","Moro em Brasil.","Moro no Brasil.","أسماء بلدان كثيرة تأخذ أداة تعريف تندمج مع حرف الجر، ومنها اسم هذا البلد.","Moro no Brasil e estudo português.","أسكن في البرازيل وأدرس البرتغالية."),
("حروف جر الأفعال","O que você pensa em mim?","O que você pensa de mim?","طلب الرأي في شخص بحرف، أما التفكير في شخص أو موضوع فبحرف آخر.","Penso em você todos os dias.","أفكر فيك كل يوم."),
("حروف جر الأفعال","Sonhei de você ontem.","Sonhei com você ontem.","الحلم بشخص يأتي مع حرف المصاحبة، لا مع حرف الإضافة.","Sonhei com a praia.","حلمت بالشاطئ."),
("حروف جر الأفعال","Isso depende você.","Isso depende de você.","فعل الاعتماد يتطلب حرف جر ثابتاً قبل ما يعتمد عليه.","O preço depende da qualidade.","يعتمد السعر على الجودة."),
("حروف جر الأفعال","Participei a reunião.","Participei da reunião.","المشاركة في حدث تأتي مع حرف جر مندمج مع أداة التعريف.","Participei da aula de ontem.","شاركت في درس أمس."),
("حروف جر الأفعال","Comecei estudar cedo.","Comecei a estudar cedo.","البدء بفعل آخر يتطلب حرف جر بين الفعلين.","Comecei a trabalhar às oito.","بدأت العمل في الثامنة."),
("حروف جر الأفعال","Parei correr de manhã.","Parei de correr de manhã.","التوقف عن فعل يتطلب حرف جر بين الفعلين، خلافاً للبدء الذي يأخذ حرفاً آخر.","Parei de estudar às dez.","توقفت عن الدراسة في العاشرة."),
]
DATA += [
("حروف جر الأفعال","Acabei chegar em casa.","Acabei de chegar em casa.","الانتهاء تواً من فعل يتطلب حرف جر بين الفعلين ويدل على حدث قريب جداً.","Acabei de almoçar agora.","انتهيت من الغداء الآن."),
("حروف جر الأفعال","Tentei de abrir a porta.","Tentei abrir a porta.","المحاولة يتبعها الفعل مباشرة بلا حرف جر، فإضافة الحرف قياس خاطئ.","Tentei ligar para você.","حاولت الاتصال بك."),
("تصريف الأفعال","Eu fazo o trabalho hoje.","Eu faço o trabalho hoje.","صيغة المتكلم من هذا الفعل غير منتظمة وتنتهي بحرف خاص، فلا تُبنى على قاعدة الأفعال المنتظمة.","Faço exercícios todos os dias.","أقوم بتمارين كل يوم."),
("تصريف الأفعال","Eu sabo a resposta.","Eu sei a resposta.","صيغة المتكلم من فعل العلم غير منتظمة تماماً وتحفظ كما هي.","Sei a resposta certa.","أعرف الجواب الصحيح."),
("تصريف الأفعال","Eu pedo ajuda ao professor.","Eu peço ajuda ao professor.","يتغير حرف في وسط الفعل مع ضمير المتكلم، فلا تبقى الصيغة منتظمة.","Peço licença para sair.","أطلب إذناً للخروج."),
("تصريف الأفعال","Eu dormo cedo todos os dias.","Eu durmo cedo todos os dias.","يتغير حرف العلة في الفعل مع ضمير المتكلم، وهو تغير صوتي ثابت في أفعال مشابهة.","Durmo oito horas por noite.","أنام ثماني ساعات في الليلة."),
("تصريف الأفعال","Nós vai ao mercado.","Nós vamos ao mercado.","الفعل يوافق الفاعل، فمع ضمير الجمع تأتي صيغة الجمع، أما التعبير اليومي بمعنى نحن فيأخذ المفرد.","Nós vamos à feira no sábado.","نذهب إلى السوق يوم السبت."),
("تصريف الأفعال","Você têm tempo agora?","Você tem tempo agora?","ضمير المخاطب الشائع يأخذ صيغة المفرد، وعلامة النبر في الفعل للجمع فقط.","Você tem um minuto?","هل عندك دقيقة؟"),
("تصريف الأفعال","Ele fazeu o trabalho ontem.","Ele fez o trabalho ontem.","ماضي هذا الفعل غير منتظم، فلا يُبنى بإضافة نهاية الماضي المنتظمة.","Ela fez um bolo ontem.","صنعت كعكة أمس."),
("صيغ الاحتمال والشرط","Se eu teria tempo, ajudaria você.","Se eu tivesse tempo, ajudaria você.","الشرط غير الواقعي في الحاضر يأتي بصيغة خاصة بعد أداة الشرط، لا بصيغة النتيجة نفسها.","Se eu tivesse dinheiro, viajaria.","لو كان عندي مال لسافرت."),
("صيغ الاحتمال والشرط","Quando eu chego amanhã, ligo para você.","Quando eu chegar amanhã, ligo para você.","بعد أداة الوقت مع حدث مستقبلي تأتي صيغة مستقبل خاصة، لا صيغة الحاضر.","Quando você chegar, me avisa.","عندما تصل أعلمني."),
("صيغ الاحتمال والشرط","Talvez ele vem hoje.","Talvez ele venha hoje.","كلمة الاحتمال في أول الجملة تطلب صيغة الاحتمال من الفعل.","Talvez ela venha amanhã.","ربما تأتي غداً."),
("صيغ الاحتمال والشرط","Quero que você vem cedo.","Quero que você venha cedo.","إرادة أن يفعل شخص آخر شيئاً تطلب صيغة الاحتمال في الجملة التابعة.","Quero que você estude mais.","أريد أن تدرس أكثر."),
("السجل البرازيلي","Estou a estudar agora.","Estou estudando agora.","الصيغة المستمرة في البرازيل بنهاية خاصة للفعل، أما الصيغة بحرف جر فأوروبية.","Estou trabalhando agora.","أعمل الآن."),
("الضمائر","Isso é para mim fazer.","Isso é para eu fazer.","قبل الفعل يأتي ضمير الفاعل، أما ضمير المفعول فيأتي بعد حرف الجر بلا فعل يتبعه.","É para eu sair agora?","هل علي أن أخرج الآن؟"),
("الضمائر","Vou com eu ao mercado.","Vou comigo ao mercado.","مع حرف المصاحبة يندمج ضمير المتكلم في صورة خاصة واحدة.","Você vem comigo?","هل تأتي معي؟"),
("ترتيب الكلمات","Meu o livro está na mesa.","Meu livro está na mesa.","الترتيب المحايد أن تأتي صفة الملكية قبل الاسم مباشرة دون أداة تعريف بينهما، وتأخير صفة الملكية بعد الاسم يفيد التوكيد.","Meu celular está na bolsa.","هاتفي في الحقيبة."),
("كلمات متقاربة","Tudo dia eu estudo português.","Todo dia eu estudo português.","كلمة كل قبل اسم مفرد تختلف عن كلمة كل شيء التي تقف وحدها.","Estudo um pouco todo dia.","أدرس قليلاً كل يوم."),
("المقارنة","Este livro é mais bom.","Este livro é melhor.","صفة الجودة في المقارنة صيغة خاصة، ولا تجمع مع كلمة أكثر.","Este caminho é melhor.","هذا الطريق أفضل."),
("المقارنة","Ele é o mais grande da turma.","Ele é o maior da turma.","صفة الكبر في التفضيل صيغة خاصة أيضاً، فلا تُبنى بكلمة أكثر.","Ela é a maior da turma.","هي الأكبر في الصف."),
("الوقت والعمر","Eu sou vinte anos.","Eu tenho vinte anos.","العمر يُقال بفعل الملكية، لا بفعل الكينونة كما في لغات أخرى.","Minha irmã tem quinze anos.","عمر أختي خمس عشرة سنة."),
("الوقت والعمر","É duas horas agora.","São duas horas agora.","الساعة من الثانية فصاعداً بفعل جمع، أما الواحدة والظهر ومنتصف الليل فبفعل مفرد.","São três horas da tarde.","الساعة الثالثة بعد الظهر."),
("الوقت والعمر","Chego em sábado de manhã.","Chego no sábado de manhã.","أيام الأسبوع تأخذ أداة تعريف تندمج مع حرف الجر في التعبير عن يوم محدد.","Viajo no domingo.","أسافر يوم الأحد."),
("الوقت والعمر","A dois anos moro aqui.","Há dois anos moro aqui.","المدة الماضية منذ زمن بصيغة فعل الوجود، أما حرف الاتجاه وحده فيفيد المستقبل مع تعبير آخر.","Há três meses estudo português.","منذ ثلاثة أشهر أدرس البرتغالية."),
("أصدقاء كاذبون","Atualmente, ele não mora aqui. (querendo dizer: na verdade)","Na verdade, ele não mora aqui.","الكلمة الأولى تعني في الوقت الحالي، أما معنى في الحقيقة فيُقال بتعبير آخر، والخلط بينهما من أثر الإنجليزية.","Atualmente, moro em Curitiba.","أسكن حالياً في كوريتيبا."),
("أصدقاء كاذبون","Ele pretende ser meu amigo, mas não é. (querendo dizer: finge)","Ele finge ser meu amigo, mas não é.","الفعل المشابه للإنجليزية يعني ينوي أو يعتزم، أما التظاهر فيُقال بفعل آخر.","Ele pretende viajar em janeiro.","ينوي السفر في كانون الثاني."),
]

def main():
    assert len(DATA) == 100, len(DATA)
    records = []
    for i, (cat, wrong, correct, expl, ex_pt, ex_ar) in enumerate(DATA, 1):
        records.append({
            "id": f"pt-ce-{i:03d}",
            "category_ar": cat,
            "wrong_pt": wrong,
            "correct_pt": correct,
            "explanation_ar": expl,
            "example_pt": ex_pt,
            "example_ar": ex_ar,
            "proprietary_safe": True,
            "native_reviewed": False,
        })
    out = {
        "meta": {
            "language": "pt", "locale": "pt-BR", "section": "common_errors",
            "schema_status": "SCHEMA_UNKNOWN_PENDING_AMAL", "schema_version": 1,
            "count": len(records), "proprietary_safe": True,
            "native_reviewed": False, "generated_by": "build_pt_common_errors.py",
        },
        "records": records,
    }
    path = Path(__file__).with_name("common_errors_pt.json")
    path.write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"wrote {path.name}: {len(records)} records")

if __name__ == "__main__":
    main()
