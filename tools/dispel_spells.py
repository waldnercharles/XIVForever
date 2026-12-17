import os
import sys

import wdc5
from dot_spells import EFFECT, load

DISPEL = 38
EFFECT_MISC = 25
DAMAGE = {2, 17, 31, 58, 121}
ALLY, ENEMY, ANY = 21, 6, 25
TYPES = {1: "Magic", 2: "Curse", 3: "Disease", 4: "Poison"}
CLASSES = {1: "WARRIOR", 2: "PALADIN", 4: "HUNTER", 8: "ROGUE", 16: "PRIEST", 64: "SHAMAN",
           128: "MAGE", 256: "WARLOCK", 1024: "DRUID"}
SKILL_SPELL, SKILL_CLASSES = 4, 6


def classes_of(dbc):
    found = {}
    for row in wdc5.read(os.path.join(dbc, "SkillLineAbility.db2"), strings={0, 1}).values():
        values = row["values"]
        for bit, token in CLASSES.items():
            if values[SKILL_CLASSES] & bit:
                found.setdefault(values[SKILL_SPELL], set()).add(token)
    return found


def dispels(data, spell):
    help, harm = set(), set()
    for values in data["effects"].get(spell, []):
        if values[EFFECT["effect"]] in DAMAGE:
            return None
        if values[EFFECT["effect"]] != DISPEL or values[EFFECT_MISC][0] not in TYPES:
            continue
        kind = TYPES[values[EFFECT_MISC][0]]
        target = values[EFFECT["target"]][0]
        if target in (ALLY, ANY):
            help.add(kind)
        if target in (ENEMY, ANY):
            harm.add(kind)
    if not help and not harm:
        return None
    return tuple(sorted(help)), tuple(sorted(harm))


def groups(data, classes):
    found = {}
    for spell, tokens in classes.items():
        kinds = dispels(data, spell)
        if not kinds:
            continue
        for token in tokens:
            found.setdefault(token, {}).setdefault(kinds, []).append(spell)
    return found


def write_kinds(lines, key, kinds):
    if kinds:
        lines.append("            %s = { %s }," % (key, ", ".join('"%s"' % kind for kind in kinds)))
    else:
        lines.append("            %s = {}," % key)


def write_lua(path, data, found):
    lines = ["local _, xiv = ...", "", "xiv.DISPEL_SPELLS = {"]
    for token in sorted(found):
        lines.append("    %s = {" % token)
        for (help, harm), spells in sorted(found[token].items(), key=lambda item: min(item[1])):
            lines.append("        {")
            write_kinds(lines, "help", help)
            write_kinds(lines, "harm", harm)
            lines.append("            spells = { %s }," % ", ".join(str(spell) for spell in sorted(spells)))
            lines.append("        },")
            print(token, help, harm, sorted({data["names"].get(spell) for spell in spells}))
        lines.append("    },")
    lines += ["}", ""]
    with open(path, "w") as out:
        out.write("\n".join(lines))


if __name__ == "__main__":
    dbc, out = sys.argv[1], sys.argv[2]
    data = load(dbc)
    write_lua(out, data, groups(data, classes_of(dbc)))
