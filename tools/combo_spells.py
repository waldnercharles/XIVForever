import os
import sys

import wdc5
from dispel_spells import classes_of
from dot_spells import (APPLY_AURA, CHANNELED, CLASS_SPELL, DURATION, EFFECT, LEVELS, MISC, PERIODIC_DAMAGE,
                        PERIODIC_LEECH, SCHOOL_DAMAGE, STACKS, at_enemy, load, lua, number)
from proc_spells import load_more

FAMILY = {"WARRIOR": 4, "PALADIN": 10, "HUNTER": 9, "ROGUE": 8, "PRIEST": 6, "SHAMAN": 11, "MAGE": 3, "WARLOCK": 5,
          "DRUID": 7}
DEFAULT = {"WARRIOR": 26, "PALADIN": 184, "HUNTER": 163, "ROGUE": 38, "PRIEST": 78, "SHAMAN": 375, "MAGE": 6,
           "WARLOCK": 355, "DRUID": 574}
PASSIVE = 0x40
CATEGORY_RECAST, SPELL_RECAST = 1, 2
NEXT_SWING = 0x404
AURAS = {APPLY_AURA, 27, 35, 65, 119, 128, 129, 143}
PERIODIC = {PERIODIC_DAMAGE, PERIODIC_LEECH}
HEAL = 10
FLAT_MODIFIER, SHARE_MODIFIER = 107, 108
HEALING, LENGTH = 0, 1
CLASS_MASK, MODIFIES, TOUCHES = 3, 25, 27
CREATURES = 4
FRIENDLY = {1, 21, 45, 57}
BOOSTS = {(SHARE_MODIFIER, HEALING): "heal", (SHARE_MODIFIER, LENGTH): "stretch", (FLAT_MODIFIER, LENGTH): "seconds"}
CONFUSED, STUNNED = 5, 12
BROKEN_BY_DAMAGE = 0x2
LONGEST = 1200
WORDS = {"you lack": "youLack", "you have": "youHave", "you none": "youNone", "target lacks": "targetLacks",
         "target has": "targetHas", "target none": "targetNone", "enemies": "enemies", "points": "points",
         "elite": "elite", "boss": "boss", "short": "short", "kills": "kills", "dying": "dying",
         "health under": "healthUnder", "health": "health", "your health under": "yourHealthUnder",
         "your health": "yourHealth", "within": "near", "beyond": "beyond", "moving": "moving", "still": "still",
         "held": "held", "free": "free", "on you": "onYou", "lost": "lost", "group": "group", "fits": "fits",
         "ready": "ready", "cooling": "cooling", "unlearned": "unlearned"}
POWERS = {"mana": 0, "rage": 1, "energy": 3}
for power in POWERS:
    WORDS[power + " under"] = "powerUnder"
    WORDS[power] = "power"
COUNTED = {"enemies", "points", "dying", "health", "healthUnder", "yourHealth", "yourHealthUnder", "near", "beyond",
           "power", "powerUnder"}
NAMED = {"youLack", "youHave", "targetLacks", "targetHas"}
ABILITIES = {"ready", "cooling", "unlearned"}
ON_YOU = {"youLack", "youHave"}
NOT_FOR_FIGHTS = {"Activate Primary Spec", "Activate Secondary Spec", "Chest Rune Ability", "Hands Rune Ability",
                  "Legs Rune Ability", "Equip Transmog Outfit", "Jeff Dummy 1", "Soul Engraving"}
NOT_FOR_FIGHTS_STARTS = ("Engrave ", "Teleport: ", "Portal: ", "Conjure ", "Track ")
ONLY_EFFECTS = {"Blessed Recovery": "you", "Clearcasting": "you", "Elemental Devastation": "you", "Focused Casting": "you",
                "Chilled": "target", "Fire Vulnerability": "target", "Frostbite": "target", "Impact": "target",
                "Judgement of Justice": "target", "Judgement of Light": "target", "Judgement of Wisdom": "target",
                "Judgement of the Crusader": "target", "Pounce Bleed": "target"}
FRONT_WITH = {"Garrote": "Dirty Deeds"}
BEHIND = {"Shred", "Ravage", "Pounce", "Backstab", "Ambush", "Garrote"}
ATTACK_PER_POINT = {"Eviscerate": 0.0323}
PHYSICAL = 1
VARIANCE = 19
MOST_STACKS = 10
STING = ["Serpent Sting", "Scorpid Sting", "Viper Sting"]
KINDS = {
    "WARRIOR": {},
    "PALADIN": {"seal": lambda name: name.startswith("Seal of ")},
    "HUNTER": {"aspect": lambda name: name.startswith("Aspect of "), "sting": lambda name: name in STING},
    "ROGUE": {},
    "PRIEST": {},
    "SHAMAN": {"shield": lambda name: name in ("Lightning Shield", "Water Shield", "Earth Shield")},
    "MAGE": {"armor": lambda name: name in ("Frost Armor", "Ice Armor", "Mage Armor", "Molten Armor")},
    "WARLOCK": {"armor": lambda name: name in ("Demon Skin", "Demon Armor", "Fel Armor"),
                "curse": lambda name: name.startswith("Curse of "), "bane": lambda name: name.startswith("Bane of ")},
    "DRUID": {},
}
TOTEMS = {
    1: ["Searing Totem", "Magma Totem", "Fire Nova Totem", "Flametongue Totem", "Frost Resistance Totem"],
    2: ["Strength of Earth Totem", "Stoneskin Totem", "Earthbind Totem", "Stoneclaw Totem", "Tremor Totem"],
    3: ["Mana Spring Totem", "Healing Stream Totem", "Mana Tide Totem", "Poison Cleansing Totem",
        "Disease Cleansing Totem", "Fire Resistance Totem"],
    4: ["Windfury Totem", "Grace of Air Totem", "Windwall Totem", "Grounding Totem", "Nature Resistance Totem",
        "Sentry Totem", "Tranquil Air Totem"],
}


def talent_nodes(dbc):
    rows = lambda name: [(key, row["values"]) for key, row in wdc5.read(os.path.join(dbc, name + ".db2")).items()]
    trees = {values[1] for _, values in rows("SkillLineXTraitTree")}
    tree_of = {values[0]: values[1] for _, values in rows("TraitNode")}
    entries = {values[0]: values for _, values in rows("TraitNodeEntry")}
    spells = {values[3]: values[4] for _, values in rows("TraitDefinition")}

    curves = {}
    for _, (point, _, _, curve, order) in rows("CurvePoint"):
        curves.setdefault(curve, []).append((order, number(point[1])))
    points = {}
    for _, (_, definition, effect, _, curve) in rows("TraitDefinitionEffectPoints"):
        points[definition, effect] = [value for _, value in sorted(curves[curve])]

    nodes = []
    for _, (_, node, entry, _) in sorted(rows("TraitNodeXTraitNodeEntry")):
        if tree_of[node] in trees:
            _, definition, ranks = entries[entry][:3]
            nodes.append((node, spells[definition], ranks, lambda effect, of=definition: points.get((of, effect))))
    return nodes


class Book:
    def __init__(self, dbc):
        self.data = load(dbc)
        load_more(dbc, self.data)
        self.classes = classes_of(dbc)
        self.recasts = {row["parent"]: row["values"]
                        for row in wdc5.read(os.path.join(dbc, "SpellCooldowns.db2")).values()}
        self.interrupts = {row["parent"]: row["values"]
                           for row in wdc5.read(os.path.join(dbc, "SpellInterrupts.db2")).values()}
        self.masks = {row["values"][CLASS_SPELL]: row["values"][CLASS_MASK]
                      for row in wdc5.read(os.path.join(dbc, "SpellClassOptions.db2")).values()}
        self.picky = {row["parent"] for row in wdc5.read(os.path.join(dbc, "SpellTargetRestrictions.db2")).values()
                      if row["values"][CREATURES]}
        self.nodes = talent_nodes(dbc)
        self.by_name = {}
        for spell, name in self.data["names"].items():
            self.by_name.setdefault(name, []).append(spell)

    def flags(self, spell):
        misc = self.data["misc"].get(spell)
        return misc[MISC["attributes"]][0] if misc else PASSIVE

    def owned(self, token, spell):
        return self.data["families"].get(spell) == FAMILY[token] or token in self.classes.get(spell, ())

    def active(self, name):
        return [spell for spell in self.by_name.get(name, ()) if not self.flags(spell) & PASSIVE]

    def ranks(self, token, name):
        return sorted(spell for spell in self.active(name)
                      if spell in self.data["learned"] and self.owned(token, spell))

    def ability(self, token, name):
        ranks = self.ranks(token, name)
        if not ranks:
            sys.exit("%s has no ability named %s" % (token, name))
        level = lambda spell: (self.data["levels"].get(spell) or [0, 0, 0, 0])[3]
        return min(ranks, key=lambda spell: (level(spell) == 0, level(spell), spell))

    def talent(self, token, name):
        ranks = [spell for spell in self.by_name.get(name, ()) if self.flags(spell) & PASSIVE
                 and self.data["families"].get(spell) == FAMILY[token]]
        if not ranks:
            sys.exit("%s has no talent named %s" % (token, name))
        return min(ranks)

    def leaves_aura(self, spell):
        return any(values[EFFECT["effect"]] in AURAS for values in self.data["effects"].get(spell, ()))

    def periodic(self, spell):
        return any(values[EFFECT["effect"]] in AURAS and values[EFFECT["aura"]] in PERIODIC
                   for values in self.data["effects"].get(spell, ()))

    def stacks(self, spells):
        rows = [self.data["stacks"].get(spell) for spell in spells]
        return max([row[STACKS] for row in rows if row], default=0)

    def recast(self, spell):
        values = self.recasts.get(spell)
        return values is not None and max(values[CATEGORY_RECAST], values[SPELL_RECAST]) > 0

    def channeled(self, spell):
        return self.data["misc"][spell][MISC["attributes"]][1] & CHANNELED != 0

    def lasts(self, spell):
        row = self.data["durations"].get(self.data["misc"][spell][MISC["duration"]])
        if not row or not 0 < row[DURATION["base"]] <= LONGEST * 1000:
            return None
        return row[DURATION["base"]] / 1000, row[DURATION["per_point"]] / 1000

    def fragile(self):
        found = []
        for spell, values in self.interrupts.items():
            kinds = {row[EFFECT["aura"]] for row in self.data["effects"].get(spell, ())}
            if (values[2][0] & BROKEN_BY_DAMAGE and kinds & {CONFUSED, STUNNED}
                    and self.data["families"].get(spell) in FAMILY.values()):
                found.append(spell)
        return sorted(found)

    def auras(self, token, name):
        found = [spell for spell in self.active(name) if self.leaves_aura(spell)]
        return sorted(spell for spell in found if self.owned(token, spell)) or sorted(found)


def hit_of(book, name, spell):
    for values in book.data["effects"].get(spell, ()):
        if values[EFFECT["effect"]] != SCHOOL_DAMAGE or not at_enemy(values):
            continue
        base, per_point = number(values[EFFECT["base"]]), number(values[EFFECT["per_point"]])
        if base <= 1 and per_point <= 0:
            continue
        school = book.data["misc"][spell][MISC["school"]]
        levels = book.data["levels"].get(spell) or [0, 0, 0, 0, 0]
        return {
            "school": school,
            "base": base,
            "spread": base * number(values[VARIANCE]) / 2,
            "perPoint": per_point,
            "perLevel": number(values[EFFECT["per_level"]]),
            "baseLevel": levels[LEVELS["base"]],
            "maxLevel": levels[LEVELS["max"]],
            "power": 0.0 if school == PHYSICAL else number(values[EFFECT["power"]]),
            "attack": ATTACK_PER_POINT.get(name, 0.0),
        }
    return None


def heal_of(book, spell):
    for values in book.data["effects"].get(spell, ()):
        base = number(values[EFFECT["base"]])
        if values[EFFECT["effect"]] != HEAL or values[EFFECT["target"]][0] not in FRIENDLY or base <= 1:
            continue
        levels = book.data["levels"].get(spell) or [0, 0, 0, 0, 0]
        return {
            "base": base,
            "perLevel": number(values[EFFECT["per_level"]]),
            "baseLevel": levels[LEVELS["base"]],
            "maxLevel": levels[LEVELS["max"]],
            "power": number(values[EFFECT["power"]]),
        }
    return None


def parse_when(text, line):
    for words, kind in WORDS.items():
        if text != words and not text.startswith(words + " "):
            continue
        rest = text[len(words):].strip()
        count, left = None, None
        if kind in NAMED and rest.split()[-2:-1] == ["left"]:
            left = int(rest.split()[-1])
            rest = rest[:rest.rindex("left")].strip()
        if rest and rest.split()[-1].isdigit():
            count = int(rest.split()[-1])
            rest = rest[:-len(str(count))].strip()
        if ((kind in COUNTED) != (count is not None) and kind not in NAMED or rest and kind not in NAMED | ABILITIES
                or kind in ABILITIES and not rest):
            sys.exit("can't read %r in %r" % (text, line))
        return {"kind": kind, "count": count, "aura": rest or None, "left": left, "power": POWERS.get(words.split()[0])}
    sys.exit("can't read %r in %r" % (text, line))


def parse_step(line):
    name, _, when = line.partition(": ")
    if name in ("Shadow Word", "Power Word"):
        rest, _, when = when.partition(": ")
        name = name + ": " + rest
    talent = None
    if name.endswith("]"):
        name, _, talent = name[:-1].partition(" [")
    parts = [part.strip() for part in when.split(",")] if when else []
    return name, talent, "pull" in parts, [parse_when(part, line) for part in parts if part != "pull"]


def parse(path):
    lists, heals, steps = [], {}, None
    for line in open(path):
        line = line.strip()
        if not line:
            continue
        token = line.split()[0]
        if token in FAMILY and line.split()[1] == "heal":
            steps = heals.setdefault(token, [])
        elif token in FAMILY:
            steps = None
            lists.append((token, int(line.split()[1]), {"prepull": [], "priority": []}))
        else:
            name, talent, pull, when = parse_step(line)
            into = steps if steps is not None else lists[-1][2]["prepull" if pull else "priority"]
            into.append((name, talent, when))
    for token, _, parts in lists:
        parts["heal"] = heals.get(token, [])
    return lists


def resolve(book, token, step, used):
    name, talent, when = step
    fields = ["spell = %d" % book.ability(token, name)]
    if talent:
        fields.append('{ is = "talent", spell = %d }' % book.talent(token, talent))
    for entry in when:
        kind, count, aura = entry["kind"], entry["count"], entry["aura"]
        parts = ['is = "%s"' % kind]
        if entry["power"] is not None:
            parts.append("power = %d" % entry["power"])
        if count:
            parts.append("count = %d" % count)
        if entry["left"]:
            parts.append("left = %d" % entry["left"])
        if kind in ABILITIES:
            parts.append("aura = %d" % book.ability(token, aura))
        elif aura:
            ids = book.auras(token, aura)
            if not ids:
                sys.exit("no aura named %s" % aura)
            used[aura] = (ids, kind in ON_YOU)
            owned = book.ranks(token, aura)
            parts.append("aura = %d" % (book.ability(token, aura) if owned else ids[0]))
        elif kind == "kills" and not all(hit_of(book, name, spell) for spell in book.ranks(token, name)):
            sys.exit("%s has no hit to weigh" % name)
        elif kind == "fits" and not any(heal_of(book, spell) for spell in book.ranks(token, name)):
            sys.exit("%s has no healing to weigh" % name)
        elif kind in NAMED and not book.auras(token, name):
            sys.exit("%s leaves no aura" % name)
        fields.append("{ %s }" % ", ".join(parts))
    return "{ %s }" % ", ".join(fields)


def class_spells(book, token, used):
    names = {book.data["names"].get(spell) for spell, tokens in book.classes.items() if token in tokens}
    names |= {book.data["names"].get(spell) for spell in book.data["learned"]
              if book.data["families"].get(spell) == FAMILY[token]}
    table = {}
    for name in names:
        ranks = book.ranks(token, name) if name else []
        if ranks and name not in NOT_FOR_FIGHTS and not name.startswith(NOT_FOR_FIGHTS_STARTS):
            table[book.ability(token, name)] = (name, [] if name in ONLY_EFFECTS else ranks, book.auras(token, name))
    for name, (ids, _) in used.items():
        if not book.ranks(token, name):
            table[ids[0]] = (name, [], ids)
    return table


def spell_fields(book, token, name, ranks, auras, used):
    fields = []
    if ranks:
        fields.append("ranks = { %s }" % ", ".join(map(str, ranks)))
    if auras and auras == ranks:
        fields.append("auras = true")
    elif auras:
        fields.append("auras = { %s }" % ", ".join(map(str, auras)))
    if not ranks:
        fields.append('on = "%s"' % (ONLY_EFFECTS.get(name) or ("you" if used[name][1] else "target")))
    if 1 < book.stacks(auras) <= MOST_STACKS:
        fields.append("stacks = %d" % book.stacks(auras))
    if any(book.periodic(spell) for spell in auras):
        fields.append("mine = true")
    if any(book.channeled(spell) for spell in ranks):
        fields.append("channel = true")
    if any(book.recast(spell) for spell in ranks):
        fields.append("recast = true")
    if any(book.flags(spell) & NEXT_SWING for spell in ranks):
        fields.append("swing = true")
    if name in BEHIND:
        fields.append("behind = true")
    if any(spell in book.picky for spell in ranks):
        fields.append("picky = true")
    if name in FRONT_WITH:
        fields.append("front = %d" % book.talent(token, FRONT_WITH[name]))
    for kind, belongs in KINDS[token].items():
        if auras and belongs(name):
            fields.append('kind = "%s"' % kind)
    for slot, names in TOTEMS.items():
        if name in names:
            fields.append("totem = %d" % slot)
    return ", ".join(fields)


def boosts(book, token, table):
    lasting = {key: ranks or [key] for key, (_, ranks, auras) in table.items()
               if auras and any(book.lasts(spell) or book.lasts(auras[0]) for spell in ranks or [key])}
    timed = lambda key, spell: spell if book.lasts(spell) else table[key][2][0]
    healing = {key: [spell for spell in ranks if heal_of(book, spell)] for key, (_, ranks, _) in table.items()}

    for node, talent, ranks, points in book.nodes:
        if book.data["families"].get(talent) != FAMILY[token]:
            continue
        for values in book.data["effects"].get(talent, ()):
            kind, modifies = values[EFFECT["aura"]], values[MODIFIES][0]
            if values[EFFECT["effect"]] != APPLY_AURA or (kind, modifies) not in BOOSTS:
                continue
            touched = lambda spell: any(a & b for a, b in zip(values[TOUCHES], book.masks.get(spell, ())))
            if modifies == HEALING:
                keys = [key for key, spells in healing.items() if spells and all(map(touched, spells))]
            else:
                keys = [key for key, spells in lasting.items() if all(touched(timed(key, spell)) for spell in spells)]
            if not keys:
                continue
            amounts = (points(values[EFFECT["index"]]) or [number(values[EFFECT["base"]])] * ranks)[:ranks]
            by = [amount / 1000 if kind == FLAT_MODIFIER else round(1 + amount / 100, 4) for amount in amounts]
            yield '{ node = %d, is = "%s", by = { %s }, spells = { %s } }' % (
                node, BOOSTS[kind, modifies], ", ".join(map(lua, by)), ", ".join(map(str, sorted(keys))))


def write_lua(path, book, lists):
    out = ["local _, xiv = ...", "", "xiv.COMBO_LISTS = {"]
    used = {token: {} for token in FAMILY}
    for token in FAMILY:
        out.append("    %s = {" % token)
        out.append("        default = %d," % DEFAULT[token])
        for owner, line, parts in lists:
            if owner != token:
                continue
            out.append("        [%d] = {" % line)
            for part, steps in parts.items():
                if part == "heal" and not steps:
                    continue
                out.append("            %s = {" % part)
                out += ["                %s," % resolve(book, token, step, used[token]) for step in steps]
                out.append("            },")
            out.append("        },")
        out.append("    },")
    out += ["}", "", "xiv.COMBO_SPELLS = {"]
    hits, heals, seconds, per_point, talents = {}, {}, {}, {}, {}
    for token in FAMILY:
        out.append("    %s = {" % token)
        table = class_spells(book, token, used[token])
        talents[token] = list(boosts(book, token, table))
        for key, (name, ranks, auras) in sorted(table.items()):
            out.append("        [%d] = { %s }," % (key, spell_fields(book, token, name, ranks, auras, used[token])))
            for spell in (ranks or [key]) if auras else ():
                lasts = book.lasts(spell) or book.lasts(auras[0])
                if lasts:
                    seconds[spell] = lasts[0]
                    if lasts[1]:
                        per_point[spell] = lasts[1]
            for spell in ranks:
                hit = hit_of(book, name, spell)
                if hit:
                    hits[spell] = "family = %d, " % key + ", ".join("%s = %s" % (field, lua(value))
                                                                    for field, value in hit.items())
                heal = heal_of(book, spell)
                if heal:
                    heals[spell] = ", ".join("%s = %s" % (field, lua(value)) for field, value in heal.items())
        out.append("    },")
    out += ["}", "", "xiv.HIT_SPELLS = {"]
    out += ["    [%d] = { %s }," % (spell, fields) for spell, fields in sorted(hits.items())]
    out += ["}", "", "xiv.HEAL_SPELLS = {"]
    out += ["    [%d] = { %s }," % (spell, fields) for spell, fields in sorted(heals.items())]
    for name, table in (("EFFECT_SECONDS", seconds), ("EFFECT_SECONDS_PER_POINT", per_point)):
        out += ["}", "", "xiv.%s = {" % name]
        out += ["    [%d] = %s," % (spell, lua(value)) for spell, value in sorted(table.items())]
    out += ["}", "", "xiv.TALENT_BOOSTS = {"]
    for token, rows in talents.items():
        out += ["    %s = {" % token] + ["        %s," % row for row in rows] + ["    },"]
    out += ["}", "", "xiv.FRAGILE_AURAS = {"]
    out += ["    [%d] = true," % spell for spell in book.fragile()]
    out += ["}", ""]
    with open(path, "w") as file:
        file.write("\n".join(out))


if __name__ == "__main__":
    dbc, source, target = sys.argv[1:4]
    lists = parse(source)
    write_lua(target, Book(dbc), lists)
    print(len(lists), "lists,", sum(len(steps) for _, _, parts in lists for steps in parts.values()), "steps")
