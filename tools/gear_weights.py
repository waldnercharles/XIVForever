import collections
import json
import pathlib
import re
import subprocess
import sys

import gear_effects as effects
from gear_stats import HANDS, LETTERS, NAMES, SCHOOLS, SPEED, STATS, group_of, number, stats_of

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
MAIN_HAND, ONE_HAND, OFF_HAND, TWO_HAND = 1, 2, 3, 4
TANK, HEALER, MELEE, RANGED, MAGIC = "tank", "healer", "melee", "ranged", "magic"
ATTACKS = {TANK: ("AttackPower", "MeleeProcs"), MELEE: ("AttackPower", "MeleeProcs"), RANGED: ("RangedAttackPower", "RangedProcs"),
           MAGIC: ("SpellDamage", "SpellProcs")}
MELEE_CAP, SPELL_CAP, SHADOW_CAP, FROST_CAP = 8, 16, 10, 13
MEASURED = json.loads(pathlib.Path(__file__).with_name("gear_measured.json").read_text())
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


def trial(*names):
    return mean(*(MEASURED[name]["weights"] for name in names))


def hit(names, points):
    found = [MEASURED[name]["hits"][str(point)] for name in names for point in points]
    return sum(found) / len(found)


def finished(role, table, names, cap, both=False):
    if role == HEALER:
        return table, None
    ref, procs = ATTACKS[role]
    per = table[ref] / trial(*names)[ref]
    table = {**table, procs: per}
    if cap == MELEE_CAP:
        table["HitRating"] = per * hit(names, (4, 6))
        return table, {"at": cap, "past": per * hit(names, (11, 16, 22)) if both else 0}
    table["HitRating"] = per * hit(names, [point for point in (4, 8, 12) if point < cap])
    return table, {"at": cap, "spell": True}


def caster(*names):
    found = trial(*names)
    kept = ("Intellect", "Spirit", "MP5", "CritRating", "HasteRating", "SpellPiercing", "SpellDamage", *SCHOOLS)
    return {name: max(0, found.get(name, 0)) / found["SpellDamage"] for name in kept}


def shield(wall):
    guard, knight = trial("ProtectionWarrior-0"), trial("Protection-0")
    per = wall["AttackPower"] / guard["AttackPower"]
    table = dict(wall)
    for name in ("AttackPower", "Strength", "Agility", "Intellect", "SpellDamage", "HolyDamage", "CritRating", "HasteRating", "ExpertiseRating",
                 "ArmorPenetration", "BlockValue", "MainHandDps"):
        table[name] = max(0, wall.get(name, 0) - per * guard.get(name, 0)) + per * knight.get(name, 0)
    return table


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

    turret, weave = shoot(hunter["TurretEpWeights"], LONG_SPEED), shoot(hunter["MeleeEpWeights"], MELEE_SPEED)
    disc = mean(healer["DiscSingleTargetEpWeights"], healer["DiscRaidHealingEpWeights"])
    light = mean(healer["HolySingleTargetEpWeights"], healer["HolyRaidHealingEpWeights"])
    mender, wall = mean(disc, light), guard["PreBiSBalancedEpWeights"]

    def row(key, line, role, table, names=(), cap=MELEE_CAP, both=False, other=False):
        table, limit = finished(role, table, names, cap, both)
        return {"key": key, "line": line, "role": role, "stats": table, "cap": limit, "other": other}

    return {
        "WARRIOR": [row("arms", 26, MELEE, warrior["PreBiSArmsEpWeights"], ("DpsWarrior-0-Arms",)),
                    row("fury", 256, MELEE, warrior["PreBiSFuryEpWeights"], ("DpsWarrior-0", "DpsWarrior-0-Fury2H"), both=True),
                    row("protection", 257, TANK, wall, ("ProtectionWarrior-0", "ProtectionWarrior-0-Offensive"))],
        "PALADIN": [row("holy", 594, HEALER, without(mender, "Spirit")), row("protection", 267, TANK, shield(wall), ("Protection-0",)),
                    row("retribution", 184, MELEE, knight["UnsealedWrathEpWeights"], ("Retribution-0",)),
                    row("shock", 594, MELEE, knight["HolyShockEpWeights"], ("Retribution-1",), other=True)],
        "HUNTER": [row("beasts", 50, RANGED, turret, ("HunterPets-0",)), row("marksmanship", 163, RANGED, turret, ("Hunter-0",)),
                   row("survival", 51, RANGED, mean(turret, weave), ("Hunter-0-SV",))],
        "ROGUE": [row("assassination", 253, MELEE, rogue["EP_PRESET_ASSASSINATION"], ("Rogue-0", "Rogue-0-Mutilate"), both=True),
                  row("combat", 38, MELEE, rogue["EP_PRESET_COMBAT_SINISTER"], ("Rogue-0-Combat SS",), both=True),
                  row("subtlety", 39, MELEE, rogue["EP_PRESET_SUBTLETY"], ("Rogue-0", "Rogue-0-Combat SS", "Rogue-0-Mutilate"), both=True)],
        "PRIEST": [row("discipline", 613, HEALER, disc), row("holy", 56, HEALER, light),
                   row("shadow", 78, MAGIC, shadow["ShadowEpWeights"], ("ShadowPriest-0",), SHADOW_CAP),
                   row("smite", 56, MAGIC, shadow["SmiteEpWeights"], ("ShadowPriest-0",), SPELL_CAP, other=True)],
        "SHAMAN": [row("elemental", 375, MAGIC, storm["DefaultEpWeights"], ("Elemental-0",), SPELL_CAP),
                   row("enhancement", 373, MELEE, blades["PreRaidEpWeights"], ("Enhancement-0",)),
                   row("restoration", 374, HEALER, without(mender, "Spirit"))],
        "MAGE": [row("arcane", 237, MAGIC, caster("Arcane-0"), ("Arcane-0",), SPELL_CAP), row("fire", 8, MAGIC, caster("Fire-0"), ("Fire-0",), SPELL_CAP),
                 row("frost", 6, MAGIC, caster("Frost-0"), ("Frost-0",), FROST_CAP)],
        "WARLOCK": [row("affliction", 355, MAGIC, caster("AfflictionWrack-0"), ("AfflictionWrack-0",), SPELL_CAP),
                    row("demonology", 354, MAGIC, caster("DemonologyFireBrand-0", "DemonologyShadowBrand-0"),
                        ("DemonologyFireBrand-0", "DemonologyShadowBrand-0"), SPELL_CAP),
                    row("destruction", 593, MAGIC, caster("Destruction-0"), ("Destruction-0",), SPELL_CAP)],
        "DRUID": [row("balance", 574, MAGIC, moon["DefaultEpWeights"], ("Balance-0",), SPELL_CAP),
                  row("cat", 134, MELEE, cat["CatEp"], ("FeralCat-0", "FeralCat-0-Hybrid")), row("bear", 134, TANK, bear["BearEp"], ("FeralBear-0", "FeralBear-0-Hybrid")),
                  row("restoration", 573, HEALER, mender)],
    }


CLASS_IDS = {"WARRIOR": 1, "PALADIN": 2, "HUNTER": 3, "ROGUE": 4, "PRIEST": 5, "SHAMAN": 7, "MAGE": 8, "WARLOCK": 9, "DRUID": 11}


def suffixes(data):
    return {entry["id"]: stats_of({at: value / SHARE for at, value in enumerate(entry["unitStats"]["stats"]) if value})
            for entry in data["randomSuffixes"]}


def listed(items, endings, found):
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
        body += found[item["id"]]
        groups[group].append((scaling.get("ilvl", 0), text + ":" + body))
    return {group: " ".join(text for _, text in sorted(rows)) for group, rows in sorted(groups.items())}, sets


def members(values):
    return "{ " + ", ".join(f"[{value}] = true" for value in sorted(values)) + " }"


def write_items(path, groups, sets, newline):
    lines = ["local _, xiv = ...", "", "xiv.GEAR_STATS = { " + ", ".join(f'{LETTERS[at]} = "{name}"' for at, name in enumerate(NAMES)) + " }",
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
        for row in rows:
            kept = [(stat, row["stats"][stat]) for stat in (*NAMES, *HANDS) if abs(row["stats"].get(stat, 0)) >= 0.005]
            parts = [f'key = "{row["key"]}"', f'line = {row["line"]}', f'role = "{row["role"]}"']
            parts += ["first = true"] if row["key"] == FIRST[name] else []
            parts += ["other = true"] if row["other"] else []
            if row["cap"]:
                cap = [f'at = {row["cap"]["at"]}'] + (["spell = true"] if row["cap"].get("spell") else [f'past = {number(row["cap"]["past"])}'])
                parts.append("cap = { " + ", ".join(cap) + " }")
            lines.append(f'        {{ {", ".join(parts)}, stats = {{ ' + ", ".join(f"{stat} = {number(value)}" for stat, value in kept) + " } },")
        lines.append("    },")
    path.write_text("\n".join(lines + ["}", ""]), newline=newline)


def main():
    repo, folder, addon = (pathlib.Path(value) for value in sys.argv[1:4])
    data = [json.loads((repo / "assets/database" / name).read_text()) for name in ("db.json", "leftover_db.json")]
    newline = "\r\n" if b"\r\n" in (addon / "OwnActions.lua").read_bytes() else "\n"
    items, tables = [item for part in data for item in part["items"]], effects.Tables(folder)
    found = effects.of_items(tables, items)
    effects.write(addon / "GearEffects.lua", tables, data, found, newline)
    groups, sets = listed(items, suffixes(data[0]), found)
    write_items(addon / "GearItems.lua", groups, sets, newline)
    write_weights(addon / "GearWeights.lua", builds(repo), newline)
    subprocess.run(["luajit", str(pathlib.Path(__file__).with_name("gear_curves.lua")), str(addon)], check=True)


if __name__ == "__main__":
    main()
