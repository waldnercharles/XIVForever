import os
import sys

import wdc5
from dot_spells import FAMILIES, EFFECT, MISC, STACKS, APPLY_AURA, number, load

ADD_FLAT_MODIFIER = 107
ADD_PCT_MODIFIER = 108
SPELLMOD_CASTING_TIME = 10
SPELLMOD_COST = 14
EFFECT_MISC = 25
EFFECT_MASK = 27
CAST_INDEX = 2
CASTER_STATE, TARGET_STATE = 1, 2
REACTIVE_CASTER = {1, 7, 10, 17}
REACTIVE_TARGET = {2}
REACTIVE_NAMES = {"Overpower"}
NARROW = 8
POWER_COST, POWER_PCT = 2, 7
CLASS_MASK = 3


def load_more(dbc, data):
    path = lambda name: os.path.join(dbc, name + ".db2")
    data["masks"] = {row["values"][0]: row["values"][CLASS_MASK]
                     for row in wdc5.read(path("SpellClassOptions")).values()}
    data["restrictions"] = {row["parent"]: row["values"]
                            for row in wdc5.read(path("SpellAuraRestrictions")).values()}
    data["cast_times"] = {key: row["values"][0] for key, row in wdc5.read(path("SpellCastTimes")).items()}
    costs = {}
    for row in wdc5.read(path("SpellPower")).values():
        values = row["values"]
        cost = costs.setdefault(row["parent"], [0, 0.0])
        cost[0] = max(cost[0], values[POWER_COST])
        cost[1] = max(cost[1], number(values[POWER_PCT]))
    data["costs"] = costs


def player_spells(data):
    return sorted(spell for spell in data["learned"]
                  if data["families"].get(spell) in FAMILIES and spell in data["misc"])


def cast_time(data, spell):
    return data["cast_times"].get(data["misc"][spell][CAST_INDEX], 0)


def costs_power(data, spell):
    cost = data["costs"].get(spell)
    return cost is not None and (cost[0] > 0 or cost[1] > 0)


def reactive(data, spells):
    found = set()
    for spell in spells:
        values = data["restrictions"].get(spell)
        if data["names"].get(spell) in REACTIVE_NAMES:
            found.add(spell)
        elif values and (values[CASTER_STATE] in REACTIVE_CASTER or values[TARGET_STATE] in REACTIVE_TARGET):
            found.add(spell)
    return found


def lasts(data, aura):
    misc = data["misc"].get(aura)
    if not misc:
        return False
    duration = data["durations"].get(misc[MISC["duration"]])
    return duration is not None and duration[0] > 0


def affected(data, spells, aura, mask):
    family = data["families"].get(aura)
    return [spell for spell in spells
            if data["families"][spell] == family
            and any(a & b for a, b in zip(data["masks"].get(spell, (0, 0, 0, 0)), mask))]


def boosted(data, spells):
    instant, free = set(), set()
    mine = set(spells)
    for aura, effects in data["effects"].items():
        if aura in mine or not lasts(data, aura):
            continue
        stacks = data["stacks"].get(aura)
        stacks = max(stacks[STACKS], 1) if stacks else 1
        for values in effects:
            kind = values[EFFECT_MISC][0]
            if values[EFFECT["effect"]] != APPLY_AURA or kind not in (SPELLMOD_CASTING_TIME, SPELLMOD_COST):
                continue
            aura_type = values[EFFECT["aura"]]
            if aura_type not in (ADD_FLAT_MODIFIER, ADD_PCT_MODIFIER):
                continue
            amount = number(values[EFFECT["base"]]) * stacks
            hits = affected(data, spells, aura, values[EFFECT_MASK])
            if not hits or len({data["names"].get(spell) for spell in hits}) > NARROW:
                continue
            for spell in hits:
                if kind == SPELLMOD_CASTING_TIME:
                    full = cast_time(data, spell)
                    if full > 0 and (amount <= -100 if aura_type == ADD_PCT_MODIFIER else amount <= -full):
                        instant.add(spell)
                elif costs_power(data, spell):
                    full = data["costs"][spell][0]
                    if amount <= -100 if aura_type == ADD_PCT_MODIFIER else (full > 0 and amount <= -full):
                        free.add(spell)
    return instant, free


def write_set(lines, name, spells):
    lines.append("xiv.%s = {" % name)
    for spell in sorted(spells):
        lines.append("    [%d] = true," % spell)
    lines += ["}", ""]


def write_lua(path, usable, instant, free):
    lines = ["local _, xiv = ...", ""]
    write_set(lines, "PROC_USABLE", usable)
    write_set(lines, "PROC_INSTANT", instant)
    write_set(lines, "PROC_FREE", free)
    with open(path, "w") as out:
        out.write("\n".join(lines))


def report(data, label, spells):
    names = sorted({data["names"].get(spell) for spell in spells})
    print(label, len(spells), "spells:", ", ".join(names))


if __name__ == "__main__":
    dbc, out = sys.argv[1], sys.argv[2]
    data = load(dbc)
    load_more(dbc, data)
    spells = player_spells(data)
    usable = reactive(data, spells)
    instant, free = boosted(data, spells)
    report(data, "usable", usable)
    report(data, "instant", instant)
    report(data, "free", free)
    write_lua(out, usable, instant, free)
