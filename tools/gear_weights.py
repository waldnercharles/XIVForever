import json
import math
import pathlib
import re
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
BONUS_ARMOR = 28
RANGED_SPEED, MELEE_SPEED, LONG_SPEED = 2.8, 2.6, 3.4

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

LEVELS = range(5, 96, 5)
REACH = 5
SUITED = 0.9
STIFFNESS = 8
LEAST = 0.04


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


def trees(repo):
    warrior, guard = presets(repo, "warrior/dps/presets.ts"), presets(repo, "warrior/protection/presets.ts")
    hunter, rogue = presets(repo, "hunter/dps/presets.ts"), presets(repo, "rogue/dps/presets.ts")
    shadow, healer = presets(repo, "priest/dps/presets.ts"), presets(repo, "priest/healer/presets.ts")
    blades, storm = presets(repo, "shaman/enhancement/presets.ts"), presets(repo, "shaman/elemental/presets.ts")
    moon, cat = presets(repo, "druid/balance/presets.ts"), presets(repo, "druid/feral_ep.ts")
    knight = presets(repo, "paladin/retribution/presets.ts")["UnsealedWrathEpWeights"]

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
    wall = guard["PreBiSBalancedEpWeights"]
    threat = scaled({name: knight[name] for name in ("SpellDamage", "HolyDamage", "Intellect")}, wall["AttackPower"] / knight["AttackPower"])

    def school(*names):
        return {**caster, **{name: 1 / len(names) for name in names}}

    return {
        "WARRIOR": {26: warrior["PreBiSArmsEpWeights"], 256: warrior["PreBiSFuryEpWeights"], 257: wall},
        "PALADIN": {594: without(mender, "Spirit"), 267: {**wall, **threat}, 184: knight},
        "HUNTER": {50: turret, 163: turret, 51: mean(turret, melee)},
        "ROGUE": {253: rogue["EP_PRESET_ASSASSINATION"], 38: rogue["EP_PRESET_COMBAT_SINISTER"], 39: rogue["EP_PRESET_SUBTLETY"]},
        "PRIEST": {613: disc, 56: light, 78: shadow["ShadowEpWeights"]},
        "SHAMAN": {375: storm["DefaultEpWeights"], 373: blades["PreRaidEpWeights"], 374: without(mender, "Spirit")},
        "MAGE": {237: school("ArcaneDamage"), 8: school("FireDamage"), 6: school("FrostDamage")},
        "WARLOCK": {355: school("ShadowDamage"), 354: school("ShadowDamage", "FireDamage"), 593: school("ShadowDamage", "FireDamage")},
        "DRUID": {574: moon["DefaultEpWeights"], 134: cat["CatEp"], 573: mender},
    }


def facts(item):
    scaling = item["scalingOptions"]["0"]
    stats = {int(key): value for key, value in scaling.get("stats", {}).items()}
    stats[STATS["Armor"]] = stats.get(STATS["Armor"], 0) + stats.pop(BONUS_ARMOR, 0)
    return scaling.get("ilvl", 0), stats, scaling.get("unroundedDps", 0)


def worth(item, weights, hand=None):
    _, stats, dps = facts(item)
    return sum(weights.get(name, 0) * stats.get(key, 0) for name, key in STATS.items()) + (weights.get(hand, 0) * dps if hand else 0)


def suited(items, level, value):
    marks = []
    for item in items:
        away = abs(facts(item)[0] - level) / REACH
        if away < 3:
            marks.append((value(item), math.exp(-away * away / 2)))
    marks.sort()
    total, run = sum(weight for _, weight in marks), 0
    for mark, weight in marks:
        run += weight
        if run >= SUITED * total:
            return max(0, mark)
    return 0


def usable(item, name):
    return item.get("quality", 0) in (2, 3, 4) and (not item.get("classAllowlist") or CLASS_IDS[name] in item["classAllowlist"])


CLASS_IDS = {"WARRIOR": 1, "PALADIN": 2, "HUNTER": 3, "ROGUE": 4, "PRIEST": 5, "SHAMAN": 7, "MAGE": 8, "WARLOCK": 9, "DRUID": 11}


def outfit(items, name, weights, level):
    armor, held, long, ranged, both = CLASSES[name]
    mine = [item for item in items if usable(item, name)]
    total = 0
    for kind, count in ARMOR.items():
        total += count * suited([i for i in mine if i.get("type") == kind and i.get("armorType", 0) <= armor], level, lambda i: worth(i, weights))

    weapons = [i for i in mine if i.get("type") == WEAPON]
    main = [i for i in weapons if i.get("handType") in (MAIN_HAND, ONE_HAND) and i.get("weaponType") in held]
    off = [i for i in weapons if i.get("weaponType") in held and (i.get("handType") == OFF_HAND or both and i.get("handType") == ONE_HAND)]
    two = [i for i in weapons if i.get("handType") == TWO_HAND and i.get("weaponType") in long]
    pair = suited(main, level, lambda i: worth(i, weights, "MainHandDps")) + suited(off, level, lambda i: worth(i, weights, "OffHandDps"))
    total += max(pair, suited(two, level, lambda i: worth(i, weights, "MainHandDps")))
    bows = [i for i in mine if i.get("type") == RANGED and i.get("rangedWeaponType") in ranged]
    return total + suited(bows, level, lambda i: worth(i, weights, "RangedDps"))


def solve(matrix, values):
    size = len(values)
    rows = [row[:] + [value] for row, value in zip(matrix, values)]
    for i in range(size):
        for j in range(i + 1, size):
            factor = rows[j][i] / rows[i][i]
            rows[j] = [x - factor * y for x, y in zip(rows[j], rows[i])]
    found = [0] * size
    for i in reversed(range(size)):
        found[i] = (rows[i][size] - sum(rows[i][j] * found[j] for j in range(i + 1, size))) / rows[i][i]
    return found


def smooth(values):
    size = len(values)
    matrix = [[float(i == j) for j in range(size)] for i in range(size)]
    for i in range(size - 2):
        for j, first in ((i, 1), (i + 1, -2), (i + 2, 1)):
            for k, second in ((i, 1), (i + 1, -2), (i + 2, 1)):
                matrix[j][k] += STIFFNESS * first * second
    return solve(matrix, values)


def curve(items, name, weights):
    marks = smooth([math.log(outfit(items, name, weights, level)) for level in LEVELS])
    for i in range(1, len(marks)):
        marks[i] = max(marks[i], marks[i - 1] + LEAST)
    return [math.exp(mark) for mark in marks]


def number(value):
    return f"{value:.4g}"


def write(path, repo, items):
    lines = ["local _, xiv = ...", "", "xiv.GEAR_LEVELS = { first = %d, step = %d }" % (LEVELS[0], LEVELS.step), "", "xiv.GEAR_WEIGHTS = {"]
    for name, lists in trees(repo).items():
        for line, weights in lists.items():
            kept = {key: weights[key] for key in (*STATS, *HANDS) if abs(weights.get(key, 0)) >= 0.005}
            stats = ", ".join(f"{key} = {number(value)}" for key, value in kept.items())
            marks = ", ".join(number(value) for value in curve(items, name, weights))
            lines += [f"    [{line}] = {{", f"        stats = {{ {stats} }},", f"        curve = {{ {marks} }},", "    },"]
    lines += ["}", ""]
    path.write_text("\n".join(lines), newline="\r\n" if b"\r\n" in path.with_name("OwnActions.lua").read_bytes() else "\n")


def main():
    repo = pathlib.Path(sys.argv[1])
    items = json.loads((repo / "assets/database/db.json").read_text())["items"]
    write(pathlib.Path(sys.argv[2]), repo, items)


if __name__ == "__main__":
    main()
