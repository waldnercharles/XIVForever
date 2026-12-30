import collections
import json
import pathlib
import re
import subprocess
import sys

STATS = {
    "Strength": 0, "Agility": 1, "Stamina": 2, "Intellect": 3, "HealingPower": 4, "SpellDamage": 5, "ArcaneDamage": 6,
    "FireDamage": 7, "FrostDamage": 8, "HolyDamage": 9, "NatureDamage": 10, "ShadowDamage": 11, "SpellPiercing": 12,
    "Spirit": 13, "AttackPower": 14, "RangedAttackPower": 15, "HitRating": 17, "CritRating": 18, "HasteRating": 19,
    "ArmorPenetration": 20, "ExpertiseRating": 21, "DefenseRating": 22, "BlockRating": 23, "BlockValue": 24,
    "DodgeRating": 25, "ParryRating": 26, "Armor": 27, "MP5": 31, "HP5": 39,
}
SCHOOLS = ("ArcaneDamage", "FireDamage", "FrostDamage", "HolyDamage", "NatureDamage", "ShadowDamage")
HANDS = ("MainHandDps", "OffHandDps", "RangedDps")
LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijkl"
SPEED = "z"
BONUS_ARMOR = 28
RANGED_SPEED, MELEE_SPEED, LONG_SPEED = 2.8, 2.6, 3.4
SHARE = 10000

AXE, DAGGER, FIST, MACE, HELD, POLEARM, SHIELD, STAFF, SWORD = range(1, 10)
BOW, CROSSBOW, GUN, THROWN, WAND, IDOL, LIBRAM, TOTEM = range(1, 9)
CLASSES = {
    "WARRIOR": (4, {AXE, DAGGER, FIST, MACE, HELD, SHIELD, SWORD}, {AXE, MACE, POLEARM, STAFF, SWORD}, {BOW, CROSSBOW, GUN, THROWN}, True),
    "PALADIN": (4, {AXE, MACE, HELD, SHIELD, SWORD}, {AXE, MACE, POLEARM, SWORD}, {LIBRAM}, False),
    "HUNTER": (3, {AXE, DAGGER, FIST, HELD, SWORD}, {AXE, POLEARM, STAFF, SWORD}, {BOW, CROSSBOW, GUN}, True),
    "ROGUE": (2, {DAGGER, FIST, MACE, HELD, SWORD}, set(), {BOW, CROSSBOW, GUN, THROWN}, True),
    "PRIEST": (1, {DAGGER, MACE, HELD}, {STAFF}, {WAND}, False),
    "SHAMAN": (3, {AXE, DAGGER, FIST, MACE, HELD, SHIELD}, {AXE, MACE, STAFF}, {TOTEM}, False),
    "MAGE": (1, {DAGGER, HELD, SWORD}, {STAFF}, {WAND}, False),
    "WARLOCK": (1, {DAGGER, HELD, SWORD}, {STAFF}, {WAND}, False),
    "DRUID": (2, {DAGGER, FIST, MACE, HELD}, {MACE, STAFF}, {IDOL}, False),
}
ARMOR = {1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1, 8: 1, 9: 1, 10: 1, 11: 2, 12: 2}
WEAPON, RANGED = 13, 14
MAIN_HAND, ONE_HAND, OFF_HAND, TWO_HAND = 1, 2, 3, 4
CAT, BEAR, SMITE, HOLY_SHOCK = 768, 5487, 585, 20473
FIRST = {"WARRIOR": "arms", "PALADIN": "retribution", "HUNTER": "beasts", "ROGUE": "combat", "PRIEST": "shadow", "SHAMAN": "enhancement",
         "MAGE": "frost", "WARLOCK": "affliction", "DRUID": "cat"}


def presets(repo, path):
    text = re.sub(r"^\s*//.*$", "", (repo / "ui/specs" / path).read_text(), flags=re.M)
    found = {}
    for match in re.finditer(r"const (\w+) = (?:PresetUtils\.makePresetEpWeights\(|Stats\.fromMap\()", text):
        body = text[match.end():text.index(";", match.end())]
        table = {}
        for name, value in re.findall(r"\[(?:Stat\.Stat|PseudoStat\.PseudoStat)(\w+)\]:\s*(-?[\d.]+)\s*[,}]", body):
            table[name] = float(value)
        found[match.group(1)] = table
    return found


def mean(*tables):
    names = {name for table in tables for name in table}
    return {name: sum(table.get(name, 0) for table in tables) / len(tables) for name in names}


def without(table, *names):
    return {name: value for name, value in table.items() if name not in names}


def scaled(table, factor):
    return {name: value * factor for name, value in table.items()}


def builds(repo):
    warrior, guard = presets(repo, "warrior/dps/presets.ts"), presets(repo, "warrior/protection/presets.ts")
    hunter, rogue = presets(repo, "hunter/dps/presets.ts"), presets(repo, "rogue/dps/presets.ts")
    shadow, healer = presets(repo, "priest/dps/presets.ts"), presets(repo, "priest/healer/presets.ts")
    blades, storm = presets(repo, "shaman/enhancement/presets.ts"), presets(repo, "shaman/elemental/presets.ts")
    moon, cat, bear = presets(repo, "druid/balance/presets.ts"), presets(repo, "druid/feral_ep.ts"), presets(repo, "druid/feralbear/ep.ts")
    knight = presets(repo, "paladin/retribution/presets.ts")

    def shoot(table, speed):
        table["RangedDps"] = table["RangedDps"] + table["RangedAverageHit"] * RANGED_SPEED
        table["MainHandDps"] = table.get("MainHandDps", 0) + table.get("MainHandAverageHit", 0) * speed
        return table

    turret, melee = shoot(hunter["TurretEpWeights"], LONG_SPEED), shoot(hunter["MeleeEpWeights"], MELEE_SPEED)
    casters = [without(table, *SCHOOLS) for table in (shadow["ShadowEpWeights"], storm["DefaultEpWeights"], moon["DefaultEpWeights"])]
    caster = mean(*casters)
    disc = mean(healer["DiscSingleTargetEpWeights"], healer["DiscRaidHealingEpWeights"])
    light = mean(healer["HolySingleTargetEpWeights"], healer["HolyRaidHealingEpWeights"])
    mender = mean(disc, light)
    wall, sword = guard["PreBiSBalancedEpWeights"], knight["UnsealedWrathEpWeights"]
    threat = scaled({name: sword[name] for name in ("SpellDamage", "HolyDamage", "Intellect")}, wall["AttackPower"] / sword["AttackPower"])

    def school(*names):
        return {**caster, **{name: 1 / len(names) for name in names}}

    return {
        "WARRIOR": [("arms", 26, None, warrior["PreBiSArmsEpWeights"]), ("fury", 256, None, warrior["PreBiSFuryEpWeights"]),
                    ("protection", 257, None, wall)],
        "PALADIN": [("holy", 594, None, without(mender, "Spirit")), ("protection", 267, None, {**wall, **threat}),
                    ("retribution", 184, None, sword), ("shock", None, HOLY_SHOCK, knight["HolyShockEpWeights"])],
        "HUNTER": [("beasts", 50, None, turret), ("marksmanship", 163, None, turret), ("survival", 51, None, mean(turret, melee))],
        "ROGUE": [("assassination", 253, None, rogue["EP_PRESET_ASSASSINATION"]), ("combat", 38, None, rogue["EP_PRESET_COMBAT_SINISTER"]),
                  ("subtlety", 39, None, rogue["EP_PRESET_SUBTLETY"])],
        "PRIEST": [("discipline", 613, None, disc), ("holy", 56, None, light), ("shadow", 78, None, shadow["ShadowEpWeights"]),
                   ("smite", None, SMITE, shadow["SmiteEpWeights"])],
        "SHAMAN": [("elemental", 375, None, storm["DefaultEpWeights"]), ("enhancement", 373, None, blades["PreRaidEpWeights"]),
                   ("restoration", 374, None, without(mender, "Spirit"))],
        "MAGE": [("arcane", 237, None, school("ArcaneDamage")), ("fire", 8, None, school("FireDamage")), ("frost", 6, None, school("FrostDamage"))],
        "WARLOCK": [("affliction", 355, None, school("ShadowDamage")), ("demonology", 354, None, school("ShadowDamage", "FireDamage")),
                    ("destruction", 593, None, school("ShadowDamage", "FireDamage"))],
        "DRUID": [("balance", 574, None, moon["DefaultEpWeights"]), ("cat", 134, CAT, cat["CatEp"]), ("bear", 134, BEAR, bear["BearEp"]),
                  ("restoration", 573, None, mender)],
    }


CLASS_IDS = {"WARRIOR": 1, "PALADIN": 2, "HUNTER": 3, "ROGUE": 4, "PRIEST": 5, "SHAMAN": 7, "MAGE": 8, "WARLOCK": 9, "DRUID": 11}


def number(value):
    return f"{value:.4g}"


def stats_of(table):
    table = dict(table)
    table[STATS["Armor"]] = table.get(STATS["Armor"], 0) + table.pop(BONUS_ARMOR, 0)
    return "".join(f"{LETTERS[at]}{number(table[key])}" for at, key in enumerate(STATS.values()) if table.get(key))


def group_of(item):
    kind = item.get("type")
    if kind in ARMOR:
        return f"{kind}.{item.get('armorType', 0)}"
    if kind == WEAPON:
        return f"h{item.get('handType')}.{item.get('weaponType')}"
    if kind == RANGED:
        return f"r{item.get('rangedWeaponType')}"
    return None


def suffixes(data):
    return {entry["id"]: stats_of({at: value / SHARE for at, value in enumerate(entry["unitStats"]["stats"]) if value})
            for entry in data["randomSuffixes"]}


def listed(items, endings):
    groups, sets = collections.defaultdict(list), {}
    for item in items:
        group = group_of(item)
        if group is None or item.get("quality") not in (2, 3, 4):
            continue
        scaling = item["scalingOptions"]["0"]
        text = str(scaling.get("ilvl", 0))
        choices = tuple(sorted({endings[ending] for ending in item.get("randomSuffixOptions", ()) if endings.get(ending)}))
        if choices and scaling.get("randPropPoints"):
            text += f"*{sets.setdefault(choices, len(sets) + 1)}x{scaling['randPropPoints']}"
        if item.get("classAllowlist"):
            text += "!%x" % sum(1 << number for number in item["classAllowlist"])
        body = stats_of({int(key): value for key, value in scaling.get("stats", {}).items()})
        if scaling.get("unroundedDps"):
            body += SPEED + f"{scaling['unroundedDps']:.1f}"
        groups[group].append((scaling.get("ilvl", 0), text + ":" + body))
    return {group: " ".join(text for _, text in sorted(rows)) for group, rows in sorted(groups.items())}, sets


def members(values):
    return "{ " + ", ".join(f"[{value}] = true" for value in sorted(values)) + " }"


def write_items(path, groups, sets, newline):
    lines = ["local _, xiv = ...", "", "xiv.GEAR_STATS = { " + ", ".join(f'{LETTERS[at]} = "{name}"' for at, name in enumerate(STATS)) + " }",
             f'xiv.GEAR_SPEED = "{SPEED}"', "", "xiv.GEAR_CLASSES = {"]
    for name, (armor, held, long, ranged, both) in CLASSES.items():
        lines.append(f"    {name} = {{ id = {CLASS_IDS[name]}, armor = {armor}, held = {members(held)}, long = {members(long) if long else '{}'}, "
                     f"ranged = {members(ranged)}, both = {str(both).lower()} }},")
    lines += ["}", "", "xiv.GEAR_SUFFIXES = {"]
    lines += [f'    "{" ".join(choices)}",' for choices in sets]
    lines += ["}", "", "xiv.GEAR_ITEMS = {"]
    lines += [f'    ["{group}"] = "{text}",' for group, text in groups.items()]
    path.write_text("\n".join(lines + ["}", ""]), newline=newline)


def write_weights(path, found, newline):
    lines = ["local _, xiv = ...", "", "xiv.GEAR_BUILDS = {"]
    for name, rows in found.items():
        lines.append(f"    {name} = {{")
        for key, line, spell, weights in rows:
            kept = [(stat, weights[stat]) for stat in (*STATS, *HANDS) if abs(weights.get(stat, 0)) >= 0.005]
            place = "".join(f"{field} = {value}, " for field, value in (("line", line), ("spell", spell)) if value)
            place += "first = true, " if key == FIRST[name] else ""
            lines.append(f'        {{ key = "{key}", {place}stats = {{ ' + ", ".join(f"{stat} = {number(value)}" for stat, value in kept) + " } },")
        lines.append("    },")
    path.write_text("\n".join(lines + ["}", ""]), newline=newline)


def main():
    repo, addon = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
    data = [json.loads((repo / "assets/database" / name).read_text()) for name in ("db.json", "leftover_db.json")]
    newline = "\r\n" if b"\r\n" in (addon / "OwnActions.lua").read_bytes() else "\n"
    groups, sets = listed([item for part in data for item in part["items"]], suffixes(data[0]))
    write_items(addon / "GearItems.lua", groups, sets, newline)
    write_weights(addon / "GearWeights.lua", builds(repo), newline)
    subprocess.run(["luajit", str(pathlib.Path(__file__).with_name("gear_curves.lua")), str(addon)], check=True)


if __name__ == "__main__":
    main()
