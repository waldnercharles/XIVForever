import collections
import struct

import wdc5
from gear_stats import BONUS_ARMOR, STATS as NUMBERS, group_of, written

USE, EQUIP, HIT = 0, 1, 2
DAMAGE, AURA, HEAL, EXTRA, ENERGIZE = 2, 6, 10, 19, 30
PERIODIC, REGEN, MANA_REGEN, PROC, CONTROLLED_PROC = 3, 84, 85, 42, 231
MANA, SELF, FRIEND = 0, 1, 21
STATS = {0: ("Strength",), 1: ("Agility",), 2: ("Stamina",), 3: ("Intellect",), 4: ("Spirit",),
         -1: ("Strength", "Agility", "Stamina", "Intellect", "Spirit")}
SCHOOLS = {2: "HolyDamage", 4: "FireDamage", 8: "NatureDamage", 16: "FrostDamage", 32: "ShadowDamage", 64: "ArcaneDamage"}
MAGIC = 126
RATINGS = {1: "DefenseRating", 2: "DodgeRating", 3: "ParryRating", 4: "BlockRating", 5: "HitRating", 6: "HitRating", 7: "HitRating",
           8: "CritRating", 9: "CritRating", 10: "CritRating", 17: "HasteRating", 18: "HasteRating", 19: "HasteRating", 23: "ExpertiseRating",
           24: "ArmorPenetration"}
PLAIN = {99: "AttackPower", 124: "RangedAttackPower", 135: "HealingPower", 161: "HP5", 158: "BlockValue"}
PERCENT = {54: ("HitRating", 10), 55: ("HitRating", 10), 52: ("CritRating", 14), 57: ("CritRating", 14), 71: ("CritRating", 14), 290: ("CritRating", 14),
           49: ("DodgeRating", 12), 47: ("ParryRating", 15), 51: ("BlockRating", 5), 65: ("HasteRating", 10), 138: ("HasteRating", 10),
           192: ("HasteRating", 10), 216: ("HasteRating", 10), 319: ("HasteRating", 10)}
SKILLS, DEFENSE = (30, 98), 95
MELEE_MASK, RANGED_MASK, SPELL_MASK, HEAL_MASK = 0x14, 0x140, 0x50000, 0x4000
EVENTS = {"MeleeProcs": 40, "RangedProcs": 35, "SpellProcs": 27}
SWING = 220
SPEEDS = {"one": 2.6, "two": 3.4, "ranged": 2.8}
LONGEST = 3600000
OWN = (0, 1, 20, 21, 30, 31, 33, 56)
HEALTH, POWER = 34, 35
HEALTH_POINTS, MANA_POINTS = 10, 15
MOST_HASTE = 100
RARELY = {5243: 1, 9483: 1}
SPECIAL = {10760, 18483, 21407, 22632, 273827, 276631, 278990}
SHOTS, WORN = 1, 3
SPLIT = ("HitRating", "CritRating", "HasteRating")


def real(value):
    return value if isinstance(value, float) else struct.unpack("<f", struct.pack("<I", value & 0xffffffff))[0]


def signed(value):
    return value - (1 << 32) if value >= 1 << 31 else value


class Tables:
    def __init__(self, folder):
        read = lambda name: wdc5.read(str(folder / (name + ".db2")))
        self.effects = collections.defaultdict(list)
        for row in read("SpellEffect").values():
            self.effects[row["parent"]].append(row["values"])
        times = {number: row["values"][0] for number, row in read("SpellDuration").items()}
        self.lasts, self.school = {}, {}
        for row in read("SpellMisc").values():
            self.lasts[row["parent"]] = signed(times.get(row["values"][3], 0))
            self.school[row["parent"]] = row["values"][6]
        rates = {number: real(row["values"][0]) for number, row in read("SpellProcsPerMinute").items()}
        self.procs = {}
        for row in read("SpellAuraOptions").values():
            _, _, rest, chance, charges, rate, mask = row["values"]
            self.procs[row["parent"]] = {"chance": chance & 0xff, "rest": rest, "rate": rates.get(rate), "mask": mask[0], "charges": charges}
        self.sets = collections.defaultdict(list)
        for row in read("ItemSetSpell").values():
            _, spell, _, count = row["values"]
            self.sets[row["parent"]].append((count & 0xff, spell))
        self.enchants = {number: (row["values"][4], row["values"][6]) for number, row in read("SpellItemEnchantment").items()}
        items = read("ItemEffect")
        self.items = collections.defaultdict(list)
        for row in read("ItemXItemEffect").values():
            effect = items.get(row["values"][0])
            if effect:
                _, kind, _, rest, group, _, spell, _, _ = effect["values"]
                rests = [value for value in (signed(rest), signed(group)) if value > 0]
                self.items[row["parent"]].append((kind & 0xff, spell, max(rests, default=0)))


def add(total, more, share=1):
    for name, value in more.items():
        total[name] = total.get(name, 0) + value * share
    return total


def join(total, more):
    for name, value in more.items():
        total[name] = max(total.get(name, 0), value) if name in SPLIT else total.get(name, 0) + value
    return total


def steady(tables, spell):
    found = {}
    for values in tables.effects[spell]:
        aura, effect, amount, misc = values[0], values[3], real(values[22]), values[25][0]
        if effect != AURA or values[28][0] not in OWN:
            continue
        if aura in PLAIN:
            found[PLAIN[aura]] = amount
        elif aura == 13 and misc & MAGIC == MAGIC:
            found["SpellDamage"] = amount
        elif aura == 13 and misc in SCHOOLS:
            found[SCHOOLS[misc]] = amount
        elif aura == 29:
            for name in STATS.get(signed(misc), ()):
                found[name] = amount
        elif aura == 22 and misc & 1:
            found["Armor"] = amount
        elif aura == HEALTH:
            found["Stamina"] = amount / HEALTH_POINTS
        elif aura == POWER and misc == MANA:
            found["Intellect"] = amount / MANA_POINTS
        elif aura in PERCENT and amount <= MOST_HASTE:
            name, rate = PERCENT[aura]
            found[name] = max(found.get(name, 0), amount * rate)
        elif aura == 189:
            for bit, name in RATINGS.items():
                if misc >> bit & 1:
                    found[name] = max(found.get(name, 0), amount)
        elif aura in SKILLS and misc == DEFENSE:
            found["DefenseRating"] = amount
        elif aura == MANA_REGEN and misc == MANA:
            found["MP5"] = amount
        elif aura == REGEN:
            found["HP5"] = amount
    return found


def struck(tables, spell):
    total, attacks = 0, 0
    for values in tables.effects[spell]:
        aura, effect, amount = values[0], values[3], real(values[22])
        if values[28][0] == SELF and effect == DAMAGE:
            continue
        if effect == DAMAGE:
            total += amount
        elif effect == AURA and aura == PERIODIC and values[6]:
            total += amount * max(0, tables.lasts.get(spell, 0)) / values[6]
        elif effect == EXTRA:
            attacks += amount
    return total + attacks * SWING


def restored(tables, spell):
    return sum(real(values[22]) for values in tables.effects[spell] if values[3] == ENERGIZE and values[25][0] == MANA)


def outcome(tables, spell, perMinute, kinds):
    found = {}
    share = min(1, perMinute * max(0, tables.lasts.get(spell, 0)) / 60000)
    add(found, steady(tables, spell), share)
    damage, mana = struck(tables, spell), restored(tables, spell)
    if mana:
        found["MP5"] = found.get("MP5", 0) + mana * perMinute / 12
    for kind in kinds:
        if damage:
            found[kind] = damage * perMinute / 60
    return found


def kinds_of(mask):
    return [kind for kind, bits in (("MeleeProcs", MELEE_MASK), ("RangedProcs", RANGED_MASK), ("SpellProcs", SPELL_MASK)) if mask & bits]


def rate_of(options, known, kind):
    if known and known["kind"] == 1:
        rate, rest = known["rate"], known.get("icdMs", 0)
    elif known:
        rate, rest = EVENTS[kind] * known["rate"] / 100, known.get("icdMs", 0)
    elif options.get("rate"):
        rate, rest = options["rate"], options.get("rest", 0)
    else:
        rate, rest = EVENTS[kind] * min(100, options.get("chance", 0)) / 100, options.get("rest", 0)
    return rate / (1 + rate * rest / 60000) if rate else 0


def triggered(tables, spell, known):
    found, options = {}, tables.procs.get(spell, {})
    for values in tables.effects[spell]:
        if values[3] != AURA or values[0] not in (PROC, CONTROLLED_PROC) or not values[15]:
            continue
        kinds = kinds_of(options.get("mask", 0))
        if options.get("mask", 0) & HEAL_MASK and not kinds:
            kinds = ["SpellProcs"]
        if kinds:
            add(found, outcome(tables, values[15], rate_of(options, known, kinds[0]), kinds))
    return found


def active(tables, spell):
    lasts, charges = tables.lasts[spell], tables.procs.get(spell, {}).get("charges", 0)
    return min(lasts, charges * 60000 / EVENTS["SpellProcs"]) if charges else lasts


def of_item(tables, item, listed):
    found, known = {}, item.get("procRate")
    if item["id"] in SPECIAL:
        return found
    if item["id"] in RARELY:
        known = {"kind": 1, "rate": RARELY[item["id"]]}
    for kind, spell, rest in tables.items[item["id"]]:
        if kind == HIT:
            add(found, outcome(tables, spell, known["rate"] if known and known["kind"] == 1 else 1, ["MeleeProcs"]))
        elif kind == EQUIP:
            join(found, {name: value for name, value in steady(tables, spell).items() if name not in listed})
            add(found, triggered(tables, spell, known))
        elif kind == USE and 0 < tables.lasts.get(spell, 0) < LONGEST and rest:
            add(found, steady(tables, spell), min(1, active(tables, spell) / rest))
            if struck(tables, spell):
                found["MeleeProcs"] = found["RangedProcs"] = found["SpellProcs"] = found.get("SpellProcs", 0) + struck(tables, spell) * 1000 / rest
        elif kind == USE and rest and struck(tables, spell):
            for name in ("MeleeProcs", "RangedProcs", "SpellProcs"):
                found[name] = found.get(name, 0) + struck(tables, spell) * 1000 / rest
    return found


def of_enchant(tables, entry):
    listed = {}
    for at, value in enumerate(entry["unitStats"]["stats"]):
        for name, number in NUMBERS.items():
            if value and (number == at or name == "Armor" and at == BONUS_ARMOR):
                listed[name] = listed.get(name, 0) + value
    if listed:
        return listed
    if entry.get("weaponDamage"):
        ranged = "cope" in entry["name"]
        speed = SPEEDS["ranged" if ranged else "two" if "2H" in entry["name"] else "one"]
        return {"Speed": entry["weaponDamage"] / speed}
    found, known = {}, entry.get("procRate")
    kinds, spells = tables.enchants.get(entry["effectId"], ((), ()))
    for kind, spell in zip(kinds, spells):
        if kind == WORN:
            join(found, steady(tables, spell))
            if SHOTS not in kinds:
                add(found, triggered(tables, spell, known))
        elif kind == SHOTS:
            rate = rate_of({}, known, "MeleeProcs") if known else 1
            add(found, outcome(tables, spell, rate, ["MeleeProcs"]))
    return found


def table(name, rows):
    return ["", f"xiv.{name} = {{"] + [f'    [{key}] = "{text}",' for key, text in sorted(rows.items()) if text] + ["}"]


def of_items(tables, items):
    names = {number: name for name, number in NUMBERS.items()}
    found = {}
    for item in items:
        if group_of(item) is not None:
            listed = {names.get(int(key)) for key in item["scalingOptions"]["0"].get("stats", {})}
            found[item["id"]] = written(of_item(tables, item, listed))
    return found


def of_sets(tables, items, rates):
    known = {(rate["setId"], rate["pieces"]): rate["rate"] for rate in rates}
    bonuses = {}
    for number in {item["setId"] for item in items if item.get("setId")}:
        steps = collections.defaultdict(dict)
        for count, spell in sorted(tables.sets[number]):
            join(steps[count], steady(tables, spell))
            add(steps[count], triggered(tables, spell, known.get((number, count))))
        texts = {count: written(found) for count, found in steps.items()}
        bonuses[number] = " ".join(f"{count}:{text}" for count, text in texts.items() if text)
    return bonuses


def write(path, tables, data, found, newline):
    enchants = {entry["effectId"]: written(of_enchant(tables, entry)) for entry in data[0]["enchants"]}
    bonuses = of_sets(tables, [item for part in data for item in part["items"]], data[0].get("setBonusProcRates", ()))
    lines = ["local _, xiv = ..."] + table("GEAR_ENCHANTS", enchants) + table("GEAR_BONUSES", bonuses) + table("GEAR_EFFECTS", found)
    path.write_text("\n".join(lines + [""]), newline=newline)
