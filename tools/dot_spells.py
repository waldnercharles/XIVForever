import os
import struct
import sys

import wdc5

FAMILIES = {4, 10, 9, 8, 6, 11, 3, 5, 7}
APPLY_AURA = 6
SCHOOL_DAMAGE = 2
TRIGGER_SPELL = 64
PERIODIC_DAMAGE = 3
PERIODIC_LEECH = 53
ENEMY = 6
CHANNELED = 0x44
RAMPS = {"Curse of Agony", "Bane of Agony"}
EFFECT = {"aura": 0, "index": 2, "effect": 3, "period": 6, "power": 7, "per_point": 12, "per_level": 14,
          "trigger": 15, "base": 22, "target": 28}
MISC = {"attributes": 0, "duration": 3, "school": 6, "speed": 7}
DURATION = {"base": 0, "per_point": 3}
LEVELS = {"max": 1, "base": 3}
SKILL_SPELL = 4
CLASS_SPELL, CLASS_FAMILY = 0, 2
STACKS = 1


def number(bits):
    return struct.unpack("<f", struct.pack("<I", bits & 0xffffffff))[0]


def load(dbc):
    path = lambda name: os.path.join(dbc, name + ".db2")
    effects = {}
    for row in wdc5.read(path("SpellEffect"), {28: 16}).values():
        effects.setdefault(row["parent"], []).append(row["values"])
    by_parent = lambda name: {row["parent"]: row["values"] for row in wdc5.read(path(name)).values()}
    return {
        "effects": effects,
        "names": {spell: row["values"][0] for spell, row in wdc5.read(path("SpellName"), strings={0}).items()},
        "misc": by_parent("SpellMisc"),
        "levels": by_parent("SpellLevels"),
        "stacks": by_parent("SpellAuraOptions"),
        "durations": {key: row["values"] for key, row in wdc5.read(path("SpellDuration")).items()},
        "families": {row["values"][CLASS_SPELL]: row["values"][CLASS_FAMILY]
                     for row in wdc5.read(path("SpellClassOptions")).values()},
        "learned": {row["values"][SKILL_SPELL]
                    for row in wdc5.read(path("SkillLineAbility"), strings={0, 1}).values()},
    }


def at_enemy(values):
    return values[EFFECT["target"]][0] == ENEMY


def periodic(data, spell):
    for values in data["effects"].get(spell, []):
        if values[EFFECT["effect"]] != APPLY_AURA or not at_enemy(values):
            continue
        if values[EFFECT["aura"]] in (PERIODIC_DAMAGE, PERIODIC_LEECH) and values[EFFECT["period"]] > 0:
            return values
    return None


def direct(data, spell):
    for values in data["effects"].get(spell, []):
        if values[EFFECT["effect"]] == SCHOOL_DAMAGE and at_enemy(values):
            return number(values[EFFECT["base"]]), number(values[EFFECT["power"]])
    return 0, 0


def aura_of(data, spell):
    if periodic(data, spell):
        return spell
    for values in data["effects"].get(spell, []):
        trigger = values[EFFECT["trigger"]]
        if values[EFFECT["effect"]] == TRIGGER_SPELL and at_enemy(values) and periodic(data, trigger):
            return trigger
    return None


def describe(data, spell):
    aura = aura_of(data, spell)
    if aura is None:
        return None
    misc = data["misc"][spell]
    if misc[MISC["attributes"]][1] & CHANNELED:
        return None
    values = periodic(data, aura)
    every = values[EFFECT["period"]]
    tick = number(values[EFFECT["base"]])
    per_point = number(values[EFFECT["per_point"]])
    if tick <= 0 and per_point <= 0:
        return None

    duration = data["durations"][data["misc"][aura][MISC["duration"]]]
    ticks = round(duration[DURATION["base"]] / every)
    if ticks < 1:
        return None
    levels = data["levels"].get(spell) or [0, 0, 0, 0, 0]
    stacks = data["stacks"].get(aura)
    hit, hit_power = direct(data, spell)
    return {
        "aura": aura,
        "school": data["misc"][aura][MISC["school"]],
        "every": every / 1000,
        "ticks": ticks,
        "tick": tick,
        "power": number(values[EFFECT["power"]]),
        "perPoint": per_point,
        "pointTicks": round(duration[DURATION["per_point"]] / every),
        "perLevel": number(values[EFFECT["per_level"]]),
        "baseLevel": levels[LEVELS["base"]],
        "maxLevel": levels[LEVELS["max"]],
        "hit": hit,
        "hitPower": hit_power,
        "stacks": max(stacks[STACKS], 1) if stacks else 1,
        "flies": number(misc[MISC["speed"]]) > 0,
        "ramp": data["names"].get(spell) in RAMPS,
    }


def collect(data):
    spells = {}
    for spell in sorted(data["learned"]):
        if data["families"].get(spell) not in FAMILIES or spell not in data["misc"]:
            continue
        found = describe(data, spell)
        if found:
            spells[spell] = found
    return spells


def lua(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, float):
        return ("%.4f" % value).rstrip("0").rstrip(".")
    return str(value)


def write_lua(path, spells):
    lines = ["local _, xiv = ...", "", "xiv.DOT_SPELLS = {"]
    for spell, fields in spells.items():
        body = ", ".join("%s = %s" % (key, lua(value)) for key, value in fields.items())
        lines.append("    [%d] = { %s }," % (spell, body))
    lines += ["}", ""]
    with open(path, "w") as out:
        out.write("\n".join(lines))


if __name__ == "__main__":
    dbc, out = sys.argv[1], sys.argv[2]
    data = load(dbc)
    spells = collect(data)
    print(len(spells), "DoT spells")
    write_lua(out, spells)
