import os
import struct
import sys
from collections import defaultdict

import wdc5

CONSUMABLE, TRADE_GOODS = 0, 7
POTION, FOOD, DRINK, STONE, BANDAGE, BOMB = 4, 11, 59, 1153, 150, 24
HEAL, ENERGIZE, DAMAGE, AURA = 10, 30, 2, 6
PERIODIC_HEAL, REGEN, POWER_REGEN, PERCENT_REGEN, PERCENT_POWER = 8, 84, 85, 20, 21
MANA = 0
SELF = 1
NOT_WANTED = {12662, 20520, 4381, 18637, 1165}
KINDS = ("stone", "heal", "gem", "mana", "bandage", "food", "drink", "bomb")


def number(value):
    if isinstance(value, float):
        return value
    return struct.unpack("<f", struct.pack("<I", value & 0xffffffff))[0]


def load(dbc):
    path = lambda name: os.path.join(dbc, name + ".db2")
    effects = wdc5.read(path("ItemEffect"))
    spells, uses = defaultdict(list), defaultdict(list)
    for row in wdc5.read(path("SpellEffect")).values():
        spells[row["parent"]].append(row["values"])
    for row in wdc5.read(path("ItemXItemEffect")).values():
        effect = effects.get(row["values"][0])
        if effect:
            uses[row["parent"]].append((effect["values"][6], effect["values"][5] & 0xffff))
    return wdc5.read(path("Item")), uses, spells


def kind_of(family, group, effect, aura, power):
    if family == CONSUMABLE and group == POTION and effect == HEAL:
        return "heal"
    if family == CONSUMABLE and group == POTION and effect == ENERGIZE and power == MANA:
        return "mana"
    if family == CONSUMABLE and group == STONE and effect == HEAL:
        return "stone"
    if group == STONE and effect == ENERGIZE and power == MANA:
        return "gem"
    if group == BANDAGE and effect == AURA and aura == PERIODIC_HEAL:
        return "bandage"
    if family == CONSUMABLE and group == BOMB and effect == DAMAGE:
        return "bomb"
    if group == FOOD and effect == AURA and aura in (REGEN, PERCENT_REGEN):
        return "food"
    if group in (FOOD, DRINK) and effect == AURA and aura in (POWER_REGEN, PERCENT_POWER):
        return "drink"
    return None


def hurts_user(effects):
    return any(values[3] == DAMAGE and values[28][0] == SELF for values in effects)


def sort_items(items, uses, spells):
    found = {kind: {} for kind in KINDS}
    for item, row in items.items():
        family = row["values"][0]
        if family not in (CONSUMABLE, TRADE_GOODS, 4) or item in NOT_WANTED:
            continue
        for spell, group in uses[item]:
            for values in spells[spell]:
                kind = kind_of(family, group, values[3], values[0], values[25][0])
                amount = max(1, round(number(values[22])))
                if kind and not (kind == "bomb" and hurts_user(spells[spell])):
                    found[kind][item] = max(found[kind].get(item, 0), amount)
    return found


def write_lua(path, found):
    out = ["local _, xiv = ...", "", "xiv.OWN_ITEMS = {"]
    for kind in KINDS:
        pairs = ["[%d] = %d" % pair for pair in sorted(found[kind].items())]
        out.append("    %s = {" % kind)
        for at in range(0, len(pairs), 10):
            out.append("        %s," % ", ".join(pairs[at:at + 10]))
        out.append("    },")
        print(kind, len(pairs))
    out += ["}", ""]
    with open(path, "w") as file:
        file.write("\n".join(out))


if __name__ == "__main__":
    write_lua(sys.argv[2], sort_items(*load(sys.argv[1])))
