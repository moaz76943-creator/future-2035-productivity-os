#!/usr/bin/env python3
"""Guard: every word-image index key must be a shipped concept pictureKey.

The picture key is branch + slug(English name) of the shared concept
(Concept.pictureKey), so one picture serves the same meaning in all 81
languages. An index key that matches no shipped concept
(content-v2/shared/concepts.jsonl.gz) is a picture that never displays.
Audit 2027-01-02 found 105 such orphans of 2,519; 41 unambiguous ones
(branch moves, truncated phrase slugs) were rebound, then leg/tongue
(life.body_health -> world.common_02, the only shipped concepts with
those slugs; shipped Arabic ساق/لسان confirms the body sense). The 62
below are known and deliberately kept: their concepts were dropped
from the shipped catalog, or the slug is ambiguous across senses
(bench, lemon, tablet) and guessing would show a wrong picture.
Any NEW orphan fails, as does a stale allow-list entry, a NEW
pictureKey collision (two shipped concepts, one key), or a NEW
locale_holds key with no index item.

Usage: check_index_keys.py <concepts.jsonl.gz> [index.json ...]
Defaults to the two app indexes beside this tool's repo root.
"""
import gzip, json, re, sys
from pathlib import Path

KNOWN_ORPHANS = {
    "world.farm.pesticide",
    "home.appliances.bread_maker",
    "home.appliances.clothes_steamer",
    "home.appliances.security_camera",
    "home.appliances.stove",
    "home.appliances.thermostat",
    "home.appliances.three_d_printer",
    "home.bathroom.bath_plug",
    "home.bathroom.towel_rack",
    "home.bathroom.washbasin",
    "home.bedroom.bassinet",
    "home.bedroom.bedroom_bench",
    "home.bedroom.bedspread",
    "home.bedroom.blackout_curtains",
    "home.bedroom.headboard",
    "home.furniture.canopy_bed",
    "home.furniture.drafting_table",
    "home.furniture.filing_cabinet",
    "home.garden_clean.aerator",
    "home.garden_clean.bedding_plant",
    "home.garden_clean.bench",
    "home.garden_clean.clothespin",
    "home.garden_clean.clutter",
    "home.garden_clean.drip_irrigation",
    "home.garden_clean.dustpan",
    "home.garden_clean.espalier",
    "home.garden_clean.germination",
    "home.garden_clean.hydroponics",
    "home.garden_clean.lawnmower",
    "home.garden_clean.limescale",
    "home.garden_clean.mulch",
    "home.garden_clean.overgrown",
    "home.garden_clean.raised_bed",
    "home.garden_clean.rockery",
    "home.garden_clean.rubber_gloves",
    "home.garden_clean.squeegee",
    "home.garden_clean.topiary",
    "home.garden_clean.xeriscape",
    "home.house_rooms.archway",
    "home.house_rooms.awning",
    "home.kitchen.bouquet_garni",
    "home.kitchen.cloche",
    "home.living.blackout_curtain",
    "home.living.crown_molding",
    "life.clothing.slippers",
    "life.dairy_bakery.brie",
    "life.dairy_bakery.crumpet",
    "life.drinks.bubble_tea",
    "life.meat_fish.caviar",
    "life.personal_care.flossing",
    "life.produce.bell_pepper",
    "life.produce.lemon",
    "life.sweets_snacks.flan",
    "study.office_tech.headphones",
    "study.office_tech.paperclip",
    "study.office_tech.tablet",
    "study.school.sharpener",
    "world.farm_pets.fish_pet",
    "world.farm_pets.goat_farm",
    "world.farm_pets.lamb_animal",
    "world.farm_pets.rabbit_pet",
    "world.farm_pets.turtle_pet",
}

# Shipped concepts colliding on one pictureKey (phrases differing only
# by a comma). Fixing them is a content rebuild across 81 languages,
# not an index edit; any NEW collision fails here.
KNOWN_COLLISIONS = {
    "phrases.call.hello_who_is_this",
    "phrases.eat_table.a_table_for_two_please",
    "phrases.transport.one_ticket_please",
}

# locale_holds keys with no index item (13 holds): kept on purpose, a
# hold may precede its picture; any NEW one fails here.
KNOWN_HOLDS_WITHOUT_ITEM = {
    "home.tools_repair.pole",
    "study.verbs_daily.block",
    "world.birds_insects.termite",
}

def slug(name):
    return re.sub(r"^_+|_+$", "", re.sub(r"[^a-z0-9]+", "_", (name or "").strip().lower()))

def picture_keys(concepts_gz):
    keys = set()
    collisions = set()
    with gzip.open(concepts_gz, "rt", encoding="utf8") as f:
        for line in f:
            if line.strip():
                r = json.loads(line)
                if r.get("branch") and slug(r.get("en")):
                    key = f"{r['branch']}.{slug(r['en'])}"
                    if key in keys:
                        collisions.add(key)
                    keys.add(key)
    return keys, collisions

def check(concepts_gz, index_paths):
    shipped, collisions = picture_keys(concepts_gz)
    problems = []
    for key in sorted(collisions - KNOWN_COLLISIONS):
        problems.append(f"new pictureKey collision {key}")
    for key in sorted(KNOWN_COLLISIONS - collisions):
        problems.append(f"stale known collision {key}")
    for path in index_paths:
        data = json.loads(Path(path).read_text(encoding="utf8"))
        items = data["items"]
        if len(set(items.values())) != len(items):
            problems.append(f"{path}: duplicate image id")
        orphans = set(items) - shipped
        for key in sorted(orphans - KNOWN_ORPHANS):
            problems.append(f"{path}: orphan key {key}")
        for key in sorted(KNOWN_ORPHANS - orphans):
            problems.append(f"{path}: stale known orphan {key}")
        held = {k for ks in data.get("locale_holds", {}).values() for k in ks}
        for key in sorted(held - set(items) - KNOWN_HOLDS_WITHOUT_ITEM):
            problems.append(f"{path}: locale hold without item {key}")
        for key in sorted(KNOWN_HOLDS_WITHOUT_ITEM - (held - set(items))):
            problems.append(f"{path}: stale known hold {key}")
    return problems

if __name__ == "__main__":
    root = Path(__file__).resolve().parents[2]
    indexes = sys.argv[2:] or [
        str(root / "content-packs/vocabulary/app_media_index.json"),
        str(root / "content-packs/vocabulary/app_media_index_512.json"),
    ]
    problems = check(sys.argv[1], indexes)
    for p in problems:
        print(p)
    print(f"{'FAIL' if problems else 'OK'}: {len(problems)} problem(s), "
          f"{len(KNOWN_ORPHANS)} known orphans allow-listed")
    sys.exit(1 if problems else 0)
