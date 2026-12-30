import os
import re
import sys

import wdc5

LINES = {
    "WARRIOR": (1, (26, 256, 257)),
    "PALADIN": (2, (594, 267, 184)),
    "HUNTER": (4, (50, 163, 51)),
    "ROGUE": (8, (253, 38, 39, 40)),
    "PRIEST": (16, (613, 56, 78)),
    "SHAMAN": (64, (375, 373, 374)),
    "MAGE": (128, (237, 8, 6)),
    "WARLOCK": (256, (355, 354, 593)),
    "DRUID": (1024, (574, 134, 573)),
}
PARRY, DUAL_WIELD, MAIL, PLATE, PICK_LOCK = 3127, 674, 8737, 750, 1804
GENERAL = {
    "WARRIOR": {PARRY: 6, DUAL_WIELD: 20, PLATE: 40},
    "PALADIN": {PARRY: 8, PLATE: 40},
    "HUNTER": {PARRY: 8, DUAL_WIELD: 20, MAIL: 40},
    "ROGUE": {DUAL_WIELD: 10, PARRY: 12, PICK_LOCK: 16},
    "SHAMAN": {MAIL: 40},
}
NOT_TAUGHT = {
    635,
    12355, 12484, 12494, 29077,
    28270, 28271, 28272,
    1010, 3674, 14296, 24118, 24119, 24120, 407632, 1214168, 1221404, 1297659, 1299332,
}
UNMARKED = {12051}
SEASON = range(390000, 480000)
KEPT = {401502, 402927, 408341, 408342, 408343, 408344, 408345, 412758, 414644, 437009, 437138}
EFFECTS = re.compile(r"^Judgement of | Effect$|^(Pounce Bleed|Lightwell Renew|Moonkin Aura|Felfire)$")
LINE, SPELL, CLASSES, ACQUIRE, RACES = 3, 4, 6, 8, 17
TAUGHT, GRANTED = 0, 3
LEVEL = 4
TALENT_SPELL = 4
PASSIVE, HIDDEN = 0x40, 0x80
EVERYONE = 0xffffffff
NUMERAL = re.compile(r" [IVX]+$")


def load(dbc):
    path = lambda name: os.path.join(dbc, name + ".db2")
    by_parent = lambda name: {row["parent"]: row["values"] for row in wdc5.read(path(name)).values()}
    return {
        "abilities": [row["values"] for row in wdc5.read(path("SkillLineAbility"), strings={0, 1}).values()],
        "names": {spell: row["values"][0] for spell, row in wdc5.read(path("SpellName"), strings={0}).items()},
        "levels": by_parent("SpellLevels"),
        "misc": by_parent("SpellMisc"),
        "paid": {row["parent"] for row in wdc5.read(path("SpellPower")).values()},
        "talents": {row["values"][TALENT_SPELL]
                    for row in wdc5.read(path("TraitDefinition"), strings={0, 1, 2}).values()},
    }


def level_of(data, spell):
    levels = data["levels"].get(spell)
    return levels[LEVEL] if levels else 0


def shown(data, spell):
    return data["misc"][spell][0][0] & (PASSIVE | HIDDEN) == 0


def taught(data, values):
    spell = values[SPELL]
    if spell in NOT_TAUGHT or not data["names"].get(spell) or spell not in data["misc"]:
        return False
    if EFFECTS.search(data["names"][spell]):
        return False
    level = level_of(data, spell)
    if spell in SEASON and spell not in KEPT and spell not in data["talents"]:
        return False
    if values[CLASSES] == 0 and spell not in data["paid"] and spell not in UNMARKED:
        return False
    if values[ACQUIRE] == TAUGHT:
        return level > 0 and shown(data, spell)
    return values[ACQUIRE] == GRANTED and level > 1 and shown(data, spell)


def drop_effects(data, spells):
    for level in set(spells.values()):
        twins = [spell for spell in spells if spells[spell] == level]
        paid = [spell for spell in twins if spell in data["paid"]]
        for spell in twins:
            if paid and spell not in paid:
                del spells[spell]


def chains(data, token):
    bit, lines = LINES[token]
    found = {}
    for values in data["abilities"]:
        if values[LINE] not in lines or not (values[CLASSES] == 0 or values[CLASSES] & bit) or not taught(data, values):
            continue
        spell, races = values[SPELL], values[RACES][0]
        name = NUMERAL.sub("", data["names"][spell])
        key = (lines.index(values[LINE]), name, 0 if races == EVERYONE else races)
        found.setdefault(key, {})[spell] = level_of(data, spell)
    for spells in found.values():
        drop_effects(data, spells)
    for key in [key for key, spells in found.items() if all(spell in data["talents"] for spell in spells)]:
        del found[key]
    return found


def row(line, spells, talent, races):
    parts = ["line = %d" % line] if line else []
    if talent:
        parts.append("talent = true")
    if races:
        parts.append("races = %d" % races)
    pairs = sorted((level, spell) for spell, level in spells.items())
    parts.append("spells = { %s }" % ", ".join("%d, %d" % pair for pair in pairs))
    return "        { %s }," % ", ".join(parts)


def write_lua(path, data):
    out = ["local _, xiv = ...", "", "xiv.CLASS_SPELLS = {"]
    for token in sorted(LINES):
        out.append("    %s = {" % token)
        for spell, level in GENERAL.get(token, {}).items():
            out.append(row(0, {spell: level}, False, 0))
        found = chains(data, token)
        for key in sorted(found):
            index, name, races = key
            talent = any(spell in data["talents"] for spell in found[key])
            out.append(row(LINES[token][1][index], found[key], talent, races))
            print(token, LINES[token][1][index], name, "talent" if talent else "", races or "",
                  sorted(found[key].values()))
        out.append("    },")
    out += ["}", ""]
    with open(path, "w") as file:
        file.write("\n".join(out))


if __name__ == "__main__":
    write_lua(sys.argv[2], load(sys.argv[1]))
