import os
import sys

import wdc5

FAMILIES = {4: "WARRIOR", 10: "PALADIN", 9: "HUNTER", 8: "ROGUE", 6: "PRIEST", 11: "SHAMAN", 3: "MAGE",
            5: "WARLOCK", 7: "DRUID"}
POTION_FAMILY = 13
ORDER = ["WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST", "SHAMAN", "MAGE", "WARLOCK", "DRUID", "consumable", "world"]
AURA_EFFECTS = {6, 35, 65, 119, 128, 129, 143}
CONSUMABLE_CLASS = 0
ON_USE = 0
TRIGGER_DEPTH = 3
WORLD_NAMES = [
    "Rallying Cry of the Dragonslayer", "Warchief's Blessing", "Spirit of Zandalar", "Songflower Serenade",
    "Fengus' Ferocity", "Mol'dar's Moxie", "Slip'kik's Savvy", "Sayge's Dark Fortune of Damage",
    "Sayge's Dark Fortune of Agility", "Sayge's Dark Fortune of Intelligence", "Sayge's Dark Fortune of Spirit",
    "Sayge's Dark Fortune of Stamina", "Sayge's Dark Fortune of Strength", "Sayge's Dark Fortune of Armor",
    "Sayge's Dark Fortune of Resistance", "Boon of Blackfathom", "Spark of Inspiration",
    "Fervor of the Temple Explorer", "Might of Stormwind", "Valor of Azeroth", "Dragonslayer's Banner",
]
EFFECT = {"aura": 0, "effect": 3, "trigger": 15}
ITEM_EFFECT_SPELL = 6
ITEM_EFFECT_TRIGGER = 1
ITEM_CLASS = 0
WRAP = 16


def load(dbc):
    path = lambda name: os.path.join(dbc, name + ".db2")
    options = wdc5.read(path("SpellClassOptions"))
    effects = wdc5.read(path("SpellEffect"), {28: 16})
    names = wdc5.read(path("SpellName"), strings={0})
    item_effects = wdc5.read(path("ItemEffect"))
    links = wdc5.read(path("ItemXItemEffect"))
    items = wdc5.read(path("Item"))
    return options, effects, names, item_effects, links, items


def spell_effects(effects):
    auras, triggers = set(), {}
    for row in effects.values():
        spell, values = row["parent"], row["values"]
        if values[EFFECT["effect"]] in AURA_EFFECTS:
            auras.add(spell)
        trigger = values[EFFECT["trigger"]]
        if trigger:
            triggers.setdefault(spell, set()).add(trigger)
    return auras, triggers


def reach(spells, triggers):
    found = set(spells)
    frontier = set(spells)
    for _ in range(TRIGGER_DEPTH):
        frontier = {t for s in frontier for t in triggers.get(s, ())} - found
        found |= frontier
    return found


def consumable_spells(item_effects, links, items):
    spells = set()
    for link in links.values():
        effect = item_effects.get(link["values"][0])
        item = items.get(link["parent"])
        if not effect or not item:
            continue
        if item["values"][ITEM_CLASS] != CONSUMABLE_CLASS or effect["values"][ITEM_EFFECT_TRIGGER] != ON_USE:
            continue
        spells.add(effect["values"][ITEM_EFFECT_SPELL])
    return spells


def classify(options, effects, names, item_effects, links, items):
    auras, triggers = spell_effects(effects)
    groups = {key: set() for key in ORDER}
    taken = set()

    world = {spell for spell, row in names.items() if row["values"][0] in WORLD_NAMES}
    groups["world"] = world & auras
    taken |= groups["world"]

    by_class = {}
    potions = set()
    for row in options.values():
        spell, family = row["values"][0], row["values"][2]
        if family in FAMILIES:
            by_class.setdefault(FAMILIES[family], set()).add(spell)
        elif family == POTION_FAMILY:
            potions.add(spell)
    for token, spells in by_class.items():
        groups[token] = (reach(spells, triggers) & auras) - taken
        taken |= groups[token]

    used = consumable_spells(item_effects, links, items) | potions
    groups["consumable"] = (reach(used, triggers) & auras) - taken
    return groups


def write_lua(path, groups):
    lines = ["local _, xiv = ...", "", "xiv.BUFF_CATEGORIES = {"]
    lines.append("    order = { %s }," % ", ".join('"%s"' % key for key in ORDER))
    lines.append("    spells = {")
    for key in ORDER:
        ids = sorted(groups[key])
        lines.append("        %s = {" % key)
        for i in range(0, len(ids), WRAP):
            lines.append("            " + ", ".join(str(spell) for spell in ids[i:i + WRAP]) + ",")
        lines.append("        },")
    lines += ["    },", "}", ""]
    with open(path, "w") as out:
        out.write("\n".join(lines))


if __name__ == "__main__":
    dbc, out = sys.argv[1], sys.argv[2]
    groups = classify(*load(dbc))
    for key in ORDER:
        print(key, len(groups[key]))
    write_lua(out, groups)
