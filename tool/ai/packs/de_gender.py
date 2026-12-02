#!/usr/bin/env python3
"""Add German noun gender (der/die/das) to packs/built/de.json. Idempotent.

Bare 'n' nouns get the article in `target` (same convention as the existing 'noun' rows) and a
`gender_article` field. Plural-only nouns get `die` plus number=pl. Non-nouns (pronouns, numerals,
adverbs) are retagged and never receive an article. Usage: python3 tool/ai/packs/de_gender.py [--check]
"""
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
PATH = ROOT / 'packs' / 'built' / 'de.json'
SEED = ROOT / 'packs' / 'seed' / 'master_all.csv'
M = ('Kühlschrank Backofen Herd Ventilator Wasserkocher Fernseher Mixer Toaster Staubsauger Gefrierschrank '
     'Haartrockner Lichtschalter Stecker Wäschetrockner Luftreiniger Luftbefeuchter Thermostat Spiegel Kamm '
     'Schwamm Bademantel Handtuchhalter Duschvorhang Abfluss Kleiderschrank Wecker Kleiderbügel Kissenbezug '
     'Nachtschrank Schminktisch Garten Besen Eimer Mülleimer Baum Zaun Wischmopp Gartenschlauch Blumentopf '
     'Staubwedel Wäschekorb Rasenmäher Rechen Kompost Teller Löffel Topf Becher Wasserhahn Schöpflöffel '
     'Pfannenwender Sparschäler Wasserkrug Deckel Küchenschrank Schneebesen Seiher Dosenöffner Stuhl Tisch '
     'Teppich Vorhang Boden Schlüssel Sessel Couchtisch Vorleger Flur Balkon Kronleuchter Hocker Kopf Mund Zahn '
     'Finger Arm Fuß Hals Rücken Magen Ellbogen Knöchel Husten Kopfschmerz Verband Mantel Hut Rock Gürtel '
     'Pullover Schal Stiefel Anzug Pyjama Knopf Reißverschluss Kragen Ärmel Regenschirm Vater Bruder Sohn '
     'Großvater Freund Onkel Cousin Nachbar Käse Honig Tee Kaffee Saft Fisch Salat Kuchen Joghurt Keks Snack '
     'Teig Apfel Knoblauch Mais Pfirsich Granatapfel Spinat Kohl Brokkoli Blumenkohl Rettich Sellerie Reis '
     'Zucker Weizen Hafer Zimt Kreuzkümmel Thymian Ingwer Sesam Kardamom Koriander Tag Monat Morgen Abend '
     'Nachmittag Kalender Zeitplan Frühling Sommer Herbst Winter Computer Bildschirm Schreibtisch Laptop '
     'Drucker Ordner Kopfhörer Lautsprecher Hefter Kugelschreiber Bleistift Radiergummi Rucksack Lehrer '
     'Student Anspitzer Klebstoff Lehrplan Abschluss Hund Vogel Löwe Elefant Schmetterling Delfin Wal Adler '
     'Samen Pinguin Falke Ast Markt Park Norden Süden Osten Westen Gehweg Platz Parkplatz Tunnel Zebrastreifen '
     'Arzt Ingenieur Pfleger Landwirt Koch Pilot Tischler Schneider Sport Fußball Basketball Programmierer '
     'Wissenschaftler Architekt Zahnarzt Elektriker Klempner Trainer Volleyball Apotheker Übersetzer Stein '
     'Preis Meter Gummi Stahl Ton Sand Rabatt Kunde Verkäufer Marmor Mond Stern Himmel Regen Schnee Wind Fluss '
     'Berg Wald Ozean See Strand Sturm Nebel Donner Blitz Regenbogen Wasserfall Planet Horizont Bus Zug Koffer '
     'Flughafen Bahnhof LKW Reisepass Ausflug Fahrer Passagier Treibstoff Verkehr Hafen Abflug Kompass')
F = ('Waschmaschine Klimaanlage Glühbirne Mikrowelle Spülmaschine Heizung Steckdose Küchenmaschine Seife '
     'Zahnbürste Zahnpasta Dusche Haarbürste Badewanne Haarspülung Badematte Zahnseide Decke Tischlampe '
     'Matratze Steppdecke Kommode Schublade Bettdecke Tagesdecke Blume Erde Kehrschaufel Gießkanne Schaufel '
     'Gartenbank Wäscheklammer Schubkarre Gartenschere Küche Tasse Gabel Schüssel Pfanne Teekanne Spüle Reibe '
     'Schürze Serviette Zange Speisekammer Tür Wand Wanduhr Treppe Türklinke Jalousie Nase Hand Gesundheit '
     'Medizin Schulter Zunge Stirn Immunität Hose Socke Jacke Tasche Brille Krawatte Familie Mutter Schwester '
     'Tochter Großmutter Tante Milch Butter Suppe Marmelade Pasta Eiscreme Pastete Brühe Banane Wassermelone Erdbeere '
     'Zitrone Tomate Kartoffel Karotte Zwiebel Gurke Birne Mango Ananas Kirsche Aprikose Feige Mandarine '
     'Paprika Aubergine Zucchini Gerste Minze Mandel Walnuss Kurkuma Nelke Petersilie Zeit Sekunde Minute '
     'Stunde Woche Nacht Mitternacht Frist Tastatur Maus Datei Nachricht E-Mail Batterie Webseite Anwendung '
     'Kamera Büroklammer Software Hardware Datenbank Datensicherung Aktualisierung Schule Lektion Hausaufgabe '
     'Prüfung Bibliothek Universität Schere Seite Note Vorlesung Forschung Katze Kuh Ente Biene Pflanze '
     'Giraffe Schildkröte Taube Ameise Wurzel Palme Koralle Stadt Straße Apotheke Bäckerei Kreuzung Ampel '
     'Innenstadt Mannschaft Medaille Baumwolle Wolle Kiste Größe Länge Seide Quittung Qualität Garantie '
     'Rechnung Sonne Wolke Wüste Insel Luftfeuchtigkeit Brise Reise Karte U-Bahn Ankunft')
N = ('Papiertaschentuch Bügeleisen Badezimmer Handtuch Shampoo Waschbecken Mundwasser Schlafzimmer Bett Kissen Bettlaken '
     'Etagenbett Babybett Kopfteil Gras Tor Waschmittel Glas Messer Tablett Schneidebrett Sieb Nudelholz '
     'Wohnzimmer Sofa Fenster Regal Bücherregal Sofakissen Schloss Gesicht Auge Ohr Haar Bein Herz Knie '
     'Handgelenk Fieber Vitamin Hemd Kleid Kind Wasser Brot Ei Hähnchen Rindfleisch Sandwich Lammfleisch '
     'Frühstück Mittagessen Abendessen Salz Mehl Jahr Jahrzehnt Jahrhundert Telefon Internet Papier Ladegerät '
     'Tablet Passwort Buch Heft Lineal Klassenzimmer Whiteboard Wörterbuch Schulfach Zertifikat Labor Pferd '
     'Schaf Kamel Kaninchen Blatt Reh Dorf Haus Gebäude Krankenhaus Geschäft Restaurant Museum Postamt '
     'Wohnviertel Schwimmen Laufen Stadion Tennis Radfahren Wandern Bogenschießen Holz Metall Plastik Leder '
     'Geld Gewicht Kilogramm Kupfer Aluminium Meer Wetter Tal Klima Auto Flugzeug Fahrrad Schiff Boot Taxi '
     'Ticket Hotel Rad Reiseziel')
PLURAL = 'Schuhe Handschuhe Turnschuhe Hausschuhe Sandalen Trauben Bohnen Linsen Kichererbsen Verdunklungsvorhänge'.split()
# 'Brücke' (small rug) and 'Heftemaschine' were not natural German; fixed to the common words.
RENAME = {'Brücke': 'Vorleger', 'Heftemaschine': 'Hefter'}
RETAG = {'ich': 'pronoun', 'du': 'pronoun', 'wir': 'pronoun', 'er': 'pronoun', 'sie': 'pronoun',
         'Null': 'num', 'Eins': 'num', 'Zehn': 'num', 'Hundert': 'num', 'Tausend': 'num',
         'rechts': 'adv', 'links': 'adv'}
SPECIAL = {'schwarzer Pfeffer': ('der', 'der schwarze Pfeffer')}
ART = {**{w: 'der' for w in M.split()}, **{w: 'die' for w in F.split()}, **{w: 'das' for w in N.split()},
       **{w: 'die' for w in PLURAL}}


def apply(items):
    changed = 0
    for x in items:
        t = x['target']
        t = RENAME.get(t, t)
        if x['pos'] == 'n':
            if t in RETAG:
                x['pos'], x['target'] = RETAG[t], t.lower()
            elif t in SPECIAL:
                x['gender_article'], x['target'] = SPECIAL[t]
                x['pos'] = 'noun'
            elif t in ART:
                x['gender_article'], x['target'] = ART[t], f'{ART[t]} {t}'
                x['pos'] = 'noun'
                if t in PLURAL:
                    x['number'] = 'pl'
            else:
                raise SystemExit(f'no gender for {t!r} ({x["id"]})')
            changed += 1
        elif x['pos'] == 'noun' and 'gender_article' not in x:
            art = t.split()[0]
            if art not in ('der', 'die', 'das'):
                raise SystemExit(f'noun without article: {t!r}')
            x['gender_article'] = art
            changed += 1
        elif t != x['target']:
            x['target'] = t
    return changed


def violations(items):
    bad = []
    for x in items:
        if x['pos'] == 'noun':
            ok = re.match(r'^(der|die|das) \S', x['target']) and x.get('gender_article') == x['target'].split()[0]
            if not ok:
                bad.append(x['id'])
        elif x['pos'] == 'n':
            bad.append(x['id'])
    return bad


def sync_seed():
    """Same fix for the de rows of the seed master (built packs are generated from it); also blanks `pron`."""
    with SEED.open(encoding='utf-8', newline='') as f:
        rd = csv.DictReader(f)
        fields, rows = rd.fieldnames, list(rd)
    de = [r for r in rows if r['lang'] == 'de']
    apply(de)
    for r in rows:
        r['pron'] = ''
    with SEED.open('w', encoding='utf-8', newline='') as f:
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        w.writerows([{k: r[k] for k in fields} for r in rows])
    return len(de)


if __name__ == '__main__':
    if '--seed' in sys.argv:
        print('seed de rows processed:', sync_seed())
        raise SystemExit(0)
    d = json.loads(PATH.read_text(encoding='utf-8'))
    if '--check' in sys.argv:
        b = violations(d['items'])
        print('German gender check:', 'OK' if not b else f'FAILED {b[:10]}')
        raise SystemExit(1 if b else 0)
    n = apply(d['items'])
    b = violations(d['items'])
    if b:
        raise SystemExit(f'violations: {b[:10]}')
    PATH.write_text(json.dumps(d, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print('updated', n, 'items;', sum(1 for x in d['items'] if x['pos'] == 'noun'), 'nouns with article')
