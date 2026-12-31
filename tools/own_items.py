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

ELIXIR, FLASK, SCROLL = 2, 3, 4
ENCHANT, POISON = 54, 360
STAT, SPELL_DAMAGE, HEALTH, ARMOR, BASE_ARMOR, HEALING, ATTACK = 29, 13, 34, 674, 22, 135, 99
CRIT, SPELL_CRIT, WEAPON_CRIT, HEALTH_REGEN, MANA_REGEN, MAX_MANA, FOOD_AURA = 290, 57, 52, 161, 85, 418, 227
STATS = ("strength", "agility", "stamina", "intellect", "spirit")
SCHOOLS = {126: "spell", 2: "holy", 4: "fire", 8: "nature", 16: "frost", 32: "shadow"}
PLAIN = {HEALTH: "health", ARMOR: "armor", HEALING: "healing", ATTACK: "attack", CRIT: "crit", SPELL_CRIT: "crit", WEAPON_CRIT: "crit",
         HEALTH_REGEN: "healthRegen", MANA_REGEN: "manaRegen", MAX_MANA: "mana"}
BORROWED = range(190000, 246000)
ENDLESS = range(289000, 290000)
LASTS = 600
PERCENT_WORTH = 2.5
ALSO_ELIXIRS = (8410, 8411, 8412, 8423, 8424, 12451, 12458, 12460, 20079)
HYJAL_FLASKS = {274273: "hit", 274274: "crit", 274275: "expertise", 274276: "haste"}
COATINGS = {
    "stone": (2862, 2863, 2871, 7964, 12404, 3239, 3240, 3241, 7965, 12643, 287978),
    "keen": (18262, 287980),
    "consecrated": (23122,),
    "blessed": (23123,),
    "wizard": (20744, 20746, 20750, 20749, 287979),
    "mana": (20745, 20747, 20748),
    "frost": (3829,),
    "shadow": (3824,),
    "instant": (6947, 6949, 6950, 8926, 8927, 8928),
    "deadly": (2892, 2893, 8984, 8985, 20844),
    "crippling": (3775,),
    "numbing": (5237, 6951, 9186),
    "wound": (10918, 10920, 10921, 10922),
    "lure": (6529, 6530, 6811, 6532, 7307, 6533),
}
CAMPFIRES = (279981, 279961, 279974)
CAMP = {
    1230587: (279956, 279970, 279990),
    1230172: (279944, 279988, 279955),
    1230653: (279976, 279985, 279987),
    1230124: (279968, 279940, 279951),
    1230098: (279967, 279965, 279966),
    1229513: (279962, 279947, 279964),
    1230164: (279960, 279948, 279952),
    1229519: (279979, 279969, 279938),
    1229718: (279972, 279973, 279943, 279959),
    None: (279978, 279941, 279945, 279950, 279949, 279982, 279957),
}
PERCENT_STATS = 137
CAMP_BUFFS = {24: "manaRegen", PERCENT_STATS: "all", **{aura: name for aura, name in PLAIN.items() if name in ("armor", "attack", "crit")}}


def number(value):
    if isinstance(value, float):
        return value
    return struct.unpack("<f", struct.pack("<I", value & 0xffffffff))[0]


def load(dbc):
    path = lambda name: os.path.join(dbc, name + ".db2")
    fits, lasts = {}, {}
    effects = wdc5.read(path("ItemEffect"))
    spells, uses = defaultdict(list), defaultdict(list)
    for row in wdc5.read(path("SpellEffect")).values():
        spells[row["parent"]].append(row["values"])
    for row in wdc5.read(path("ItemXItemEffect")).values():
        effect = effects.get(row["values"][0])
        if effect:
            uses[row["parent"]].append((effect["values"][6], effect["values"][5] & 0xffff))
    for row in wdc5.read(path("SpellEquippedItems")).values():
        fits[row["values"][0]] = row["values"][3]
    spans = wdc5.read(path("SpellDuration"))
    for row in wdc5.read(path("SpellMisc")).values():
        span = spans.get(row["values"][3])
        lasts[row["parent"]] = span["values"][0] // 1000 if span else 0
    return wdc5.read(path("Item")), uses, spells, fits, lasts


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


def aspects_of(effects):
    found = {}

    def give(name, amount):
        if amount > 0:
            found[name] = max(found.get(name, 0), amount)

    for values in effects:
        aura, misc, amount = values[0], values[25][0], round(number(values[22]))
        if values[3] != AURA and values[3] != 35:
            continue
        if aura == STAT and misc < len(STATS):
            give(STATS[misc], amount)
        elif aura == STAT:
            give("all", amount)
        elif aura == SPELL_DAMAGE and misc in SCHOOLS:
            give(SCHOOLS[misc], amount)
        elif aura == BASE_ARMOR and misc == 1:
            give("armor", amount)
        elif aura == BASE_ARMOR and misc == 126:
            give("resist", amount)
        elif aura in PLAIN and aura != BASE_ARMOR:
            give(PLAIN[aura], amount)
    return found


def food_of(effects, spells):
    for values in effects:
        if values[0] == FOOD_AURA and values[15]:
            amount = max(1, round(number(values[22])))
            aspects = {name: max(amount, given) for name, given in aspects_of(spells[values[15]]).items()}
            return values[15], aspects
        if values[0] == 23 and values[15]:
            return values[15], aspects_of(spells[values[15]])
    return None, {}


def sort_buffs(items, uses, spells, fits, lasts):
    found = {"elixir": {}, "flask": {}, "scroll": {}, "meal": {}, "coating": {}, "campfire": {}, "camp": {}}
    for item, row in items.items():
        family, kind = row["values"][0], row["values"][1]
        if item in BORROWED or item in ENDLESS or item in NOT_WANTED:
            continue
        for spell, _ in uses[item]:
            aspects = aspects_of(spells[spell])
            if item in HYJAL_FLASKS:
                aspects[HYJAL_FLASKS[item]] = 2
            aura, given = food_of(spells[spell], spells)
            if given and family in (CONSUMABLE, 5):
                found["meal"][item] = dict(aura=aura, eating=spell, **given)
            elif not aspects or lasts.get(spell, 0) < LASTS:
                continue
            elif family == CONSUMABLE and kind == ELIXIR or item in ALSO_ELIXIRS:
                found["elixir"][item] = dict(aura=spell, **aspects)
            elif family == CONSUMABLE and kind == FLASK:
                found["flask"][item] = dict(aura=spell, **aspects)
            elif family == CONSUMABLE and kind == SCROLL:
                found["scroll"][item] = dict(aura=spell, **aspects)
    for kind, group in COATINGS.items():
        ranks = {}
        for item in group:
            for spell, _ in uses[item]:
                if any(values[3] in (ENCHANT, POISON) for values in spells[spell]):
                    rank = ranks.setdefault(spell, len(ranks) + 1)
                    found["coating"][item] = dict(kind='"%s"' % kind, rank=rank, fits=fits[spell])
    for rank, item in enumerate(CAMPFIRES, 1):
        found["campfire"][item] = dict(rank=rank)
    for aura, group in CAMP.items():
        given = {}
        for values in spells[aura] if aura else ():
            amount = round(number(values[22]) * (PERCENT_WORTH if values[0] == PERCENT_STATS else 1))
            if values[0] in CAMP_BUFFS and amount > 0:
                given[CAMP_BUFFS[values[0]]] = amount
        for name, amount in aspects_of(spells[aura]).items() if aura else ():
            given.setdefault(name, amount)
        for item in group:
            found["camp"][item] = dict(rank=group.index(item) + 1, **given)
    return found


def write_buffs(path, found):
    out = ["local _, xiv = ...", "", "xiv.OWN_BUFFS = {"]
    for kind, group in found.items():
        out.append("    %s = {" % kind)
        for item, fields in sorted(group.items()):
            out.append("        [%d] = { %s }," % (item, ", ".join("%s = %s" % pair for pair in fields.items())))
        out.append("    },")
        print(kind, len(group))
    out += ["}", ""]
    with open(path, "w") as file:
        file.write("\n".join(out))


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
    tables = load(sys.argv[1])
    write_lua(sys.argv[2], sort_items(*tables[:3]))
    write_buffs(sys.argv[3], sort_buffs(*tables))
