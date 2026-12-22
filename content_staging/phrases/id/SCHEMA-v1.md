# Schema v1 — id mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl/sw/af counts
(mistakes 50, phrases 60, prepositions 40), awaiting Amal's
approval; not claimed to be her schema. No approved shared schema
exists (agent1 states SCHEMA_UNKNOWN_PENDING_AMAL), so group
consistency is kept.

Delta for id: Indonesian (standard Bahasa Indonesia), Latin script
(Latn). Indonesian is not Malay: kereta is a train (car is mobil),
percuma means futile (free of charge is gratis), pejabat is an
official (office is kantor), kursi is a chair, sendok is a spoon,
jadwal is a schedule. Negation: tidak before verbs and adjectives,
bukan before nouns, belum for not yet, jangan for prohibition.
Aspect particles precede the verb: sudah already, sedang in
progress, akan future, pernah ever, masih still. The meN- prefix
assimilates to the root-initial consonant (memukul, menulis,
membaca, mengambil, mengirim, menyapu, memasak); ber- forms
intransitives and activities (belajar study versus ajar teach,
bekerja, bermain); ter- marks accidental or superlative (terjatuh,
terbesar, never paling terbesar); di- marks the passive (dibaca)
while a pronoun agent takes no di- (buku ini saya baca). Suffix
-kan is causative/benefactive (membersihkan, membelikan), suffix
-i is locative (mengunjungi); ke-...-an marks the involuntary
(kehabisan run out) against meN-...-kan deliberate (menghabiskan
spend); pelajaran is a lesson, pembelajaran is learning. Classifiers
seorang (people), seekor (animals), sebuah (things); reduplication
marks plurality and drops after numerals (tiga buku). Adjectives
follow nouns (rumah besar), possessors follow the possessed (buku
saya), demonstratives follow nouns (buku ini), yang introduces
relative clauses, ada marks existence, and there is no copula
before adjectives (dia lelah). kami excludes the listener, kita
includes them; dia is gender-neutral; Anda is formal you, saya is
neutral I; bisa is ability, boleh is permission; kenal is knowing
a person, tahu is knowing a fact; tinggal is residing, hidup is
being alive. Preposition delta: Indonesian governs no nominal
case, so `governed_case` carries the construction type
(preposition_simple / preposition_compound), declared here rather
than inventing case government. Field names use the _id suffix.
The common greeting built on the selamat root is excluded by
design under the filter; Halo and Apa kabar are used instead.

Common fields (every record): `id` sequential unique (ID-MIS/ID-PHR/
ID-PREP), `section`, `lang` = "id", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_id`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_id`, `correct_id`, `error_type`.
- phrases adds: `phrase_id`, `category`.
- prepositions adds: `preposition_id`, `governed_case` (construction).

Arabic fields contain Arabic script only. Indonesian fields contain
standard Indonesian letters only (a-z, no Arabic, no IPA — Indonesian
is natively written in Latin script). Frequency is editorial
judgement, not a corpus statistic.
