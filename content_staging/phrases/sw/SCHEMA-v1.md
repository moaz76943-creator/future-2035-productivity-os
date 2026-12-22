# Schema v1 — sw mistakes / phrases / prepositions (awaiting Amal approval)

Same muse-agent3 schema v1 and sq/bs/mk/be/is/eu/gl counts (mistakes 50,
phrases 60, prepositions 40), awaiting Amal's approval; not claimed to
be her schema. No approved shared schema exists (agent1 states
SCHEMA_UNKNOWN_PENDING_AMAL), so group consistency is kept.

Delta for sw: Swahili (Kiswahili sanifu, standard), Latin script
(Latn). Noun classes drive concord everywhere: class 1/2 m-/wa-
(mtu/watu, mtoto/watoto), 3/4 m-/mi- (mti/miti, mji/miji), 5/6
ji-/ma- (jicho/macho, gari/magari), 7/8 ki-/vi- (kitabu/vitabu,
chakula/vyakula), 9/10 n-/n- (nyumba, shule), 11/10 u- (ukuta/kuta),
14 u- abstract, 15 ku- infinitive, 16/17/18 pa/ku/mu locative.
Adjectives, possessives (-angu/-ako/-ake/-etu/-enu/-ao), demonstratives
(huyu/hawa, hiki/hivi, hii/hizi), numbers (-wili, -ngapi), -ingi and
-ote, subject prefixes (ni-/u-/a-/tu-/m-/wa-), object infixes,
relative infixes (-cho-, -yo-) and locative copulas (-ko/-po/-mo:
niko, yuko, kiko, viko, iko, yako) all agree with the noun class.
Tenses: -na- present, -li- past, -ta- future, -me- perfect, -ki-
simultaneous/conditional, -nge- conditional, hu- habitual; negative
present changes the final vowel (sisomi), negative past -ku-
(sikusoma), negative future keeps -ta- (sitaenda), not-yet -ja-
(sijasoma). Subjunctive final -e after ni vizuri, lazima and wanting
another person's action. Monosyllabic stems keep ku- (ninakula,
ninakunywa, ninakuja). Applied extension -ia/-ea replaces a separate
preposition (ninamwandikia = I write to him/her).

Preposition delta: Swahili has few simple prepositions (na, kwa,
katika, kwenye, tangu, mpaka, bila, kuhusu, kama, kuliko, kutoka,
kupitia, kuelekea); most relations use compound prepositions with
ya/na (juu ya, chini ya, mbele ya, nyuma ya, ndani ya, nje ya, kando
ya, kati ya, katikati ya, baada ya, kabla ya, badala ya, dhidi ya,
upande wa, karibu na, mbali na, pamoja na, kwa ajili ya, kwa sababu
ya) or the locative suffix -ni (nyumbani, shuleni, sokoni, kazini,
mjini, mezani, mlangoni, jikoni). Going to a person takes kwa, never
-ni. No nominal case is governed, so `governed_case` carries the
construction type (preposition_simple, preposition_compound,
locative_suffix), declared here rather than inventing case government.
Field names use the _sw suffix.

Common fields (every record): `id` sequential unique (SW-MIS/SW-PHR/
SW-PREP), `section`, `lang` = "sw", `script` = "Latn", `register`
(neutral/formal/informal), `ar_meaning`, `en_meaning`, `example_sw`
(original), `example_ar`, `note_ar`, `native_reviewed` = false,
`proprietary_safe` = true, `source` = "original_authored_v1".
- mistakes adds: `wrong_sw`, `correct_sw`, `error_type`.
- phrases adds: `phrase_sw`, `category`.
- prepositions adds: `preposition_sw`, `governed_case` (construction).

Arabic fields contain Arabic script only. Swahili fields contain
standard Swahili letters only (a-z; no Arabic, no IPA/romanization —
Swahili is natively written in Latin script). Frequency is editorial
judgement, not a corpus statistic.
