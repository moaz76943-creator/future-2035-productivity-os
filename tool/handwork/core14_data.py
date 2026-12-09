"""Fourteenth batch: numbers 0-1000 for widely spoken non-UI packs (only cells we are sure of; blank = skipped)."""
from core3_data import EN as _E3
EN = {'numbers': _E3['numbers']}
N = {
 'la': 'nihil|unus|duo|tres|quattuor|quinque|sex|septem|octo|novem|decem|undecim|duodecim|tredecim|quattuordecim|quindecim|sedecim|septendecim|duodeviginti|undeviginti|viginti|centum|mille',
 'mt': 'żero|wieħed|tnejn|tlieta|erbgħa|ħamsa|sitta|sebgħa|tmienja|disgħa|għaxra|ħdax|tnax|tlettax|erbatax|ħmistax|sittax|sbatax|tmintax|dsatax|għoxrin|mitt|elf',
 'lb': 'null|eent|zwee|dräi|véier|fënnef|sechs|siwen|aacht|néng|zéng|eelef|zwielef|dräizéng|véierzéng|fofzéng|siechzéng|siwwenzéng|uechtzéng|nonzéng|zwanzeg|honnert|dausend',
 'fy': 'nul|ien|twa|trije|fjouwer|fiif|seis|sân|acht|njoggen|tsien|alve|tolve|trettjin|fjirtjin|fyftjin|sechstjin|santjin|achttjin|njoggentjin|twintich|hûndert|tûzen',
 'gd': 'neoni|a h-aon|a dhà|a trì|a ceithir|a còig|a sia|a seachd|a h-ochd|a naoi|a deich|a h-aon deug|a dhà dheug|a trì deug|a ceithir deug|a còig deug|a sia deug|a seachd deug|a h-ochd deug|a naoi deug|fichead|ceud|mìle',
 'ht': 'zewo|youn|de|twa|kat|senk|sis|sèt|uit|nèf|dis|onz|douz|trèz|katoz|kenz|sèz|disèt|dizwit|diznèf|vennsan|san|mil',
 'mi': 'kore|tahi|rua|toru|whā|rima|ono|whitu|waru|iwa|tekau|tekau mā tahi|tekau mā rua|tekau mā toru|tekau mā whā|tekau mā rima|tekau mā ono|tekau mā whitu|tekau mā waru|tekau mā iwa|rua tekau|kotahi rau|kotahi mano',
 'mg': 'aotra|iray|roa|telo|efatra|dimy|enina|fito|valo|sivy|folo|iraika ambin\'ny folo|roa ambin\'ny folo|telo ambin\'ny folo|efatra ambin\'ny folo|dimy ambin\'ny folo|enina ambin\'ny folo|fito ambin\'ny folo|valo ambin\'ny folo|sivy ambin\'ny folo|roapolo|zato|arivo',
 'so': 'eber|hal|laba|saddex|afar|shan|lix|toddobo|siddeed|sagaal|toban|kow iyo toban|laba iyo toban|saddex iyo toban|afar iyo toban|shan iyo toban|lix iyo toban|toddobo iyo toban|siddeed iyo toban|sagaal iyo toban|labaatan|boqol|kun',
 'ha': 'sifili|ɗaya|biyu|uku|huɗu|biyar|shida|bakwai|takwas|tara|goma|goma sha ɗaya|goma sha biyu|goma sha uku|goma sha huɗu|goma sha biyar|goma sha shida|goma sha bakwai|goma sha takwas|goma sha tara|ashirin|ɗari|dubu',
 'yo': 'òdo|ọ̀kan|èjì|ẹ̀ta|ẹ̀rin|àrún|ẹ̀fà|èje|ẹ̀jọ|ẹ̀sàn|ẹ̀wá|ọ̀kanlá|ẹ̀jìlá|ẹ̀tàlá|ẹ̀rìnlá|ẹ̀ẹ́dógún|ẹ̀rìndínlógún|ẹ̀tàdínlógún|méjìdínlógún|ọ̀kàndínlógún|ogún|ọgọ́rùn|ẹgbẹ̀rún',
 'zu': 'iziro|kunye|kubili|kuthathu|kune|kuhlanu|isithupha|isikhombisa|isishiyagalombili|isishiyagalolunye|ishumi|ishumi nanye|ishumi nambili|ishumi nantathu|ishumi nane|ishumi nanhlanu|ishumi nesithupha|ishumi nesikhombisa|ishumi nesishiyagalombili|ishumi nesishiyagalolunye|amashumi amabili|ikhulu|inkulungwane',
 'xh': 'zero|nye|bini|ntathu|ne|ntlanu|tshumi elinye|ntlanu elinye|nesithandathu|isixhenxe|isibhozo|alithoba|alishumi|alishumi elinanye|alishumi elinesibini|alishumi elinesithathu|alishumi elinesine|alishumi elinesihlanu|alishumi elinesithandathu|alishumi elinesixhenxe|alishumi elinesibhozo|alishumi elinesithoba|ashumi amabini|ikhulu|iwaka',
}
for k in ('xh',):
    N[k] = '|'.join(['', 'nye', 'bini', 'ntathu', 'ne', 'ntlanu', 'isithandathu', 'isixhenxe', 'isibhozo', 'lithoba', 'ishumi', 'ishumi elinanye', 'ishumi elinesibini', 'ishumi elinesithathu', 'ishumi elinesine', 'ishumi elinesihlanu', 'ishumi elinesithandathu', 'ishumi elinesixhenxe', 'ishumi elinesibhozo', 'ishumi elinesithoba', 'amashumi amabini', 'ikhulu', 'iwaka'])
DATA = {c: ('Latn', {'numbers': v}) for c, v in N.items()}
