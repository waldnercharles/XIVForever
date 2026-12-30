STATS = {
    "Strength": 0, "Agility": 1, "Stamina": 2, "Intellect": 3, "HealingPower": 4, "SpellDamage": 5, "ArcaneDamage": 6,
    "FireDamage": 7, "FrostDamage": 8, "HolyDamage": 9, "NatureDamage": 10, "ShadowDamage": 11, "SpellPiercing": 12,
    "Spirit": 13, "AttackPower": 14, "RangedAttackPower": 15, "HitRating": 17, "CritRating": 18, "HasteRating": 19,
    "ArmorPenetration": 20, "ExpertiseRating": 21, "DefenseRating": 22, "BlockRating": 23, "BlockValue": 24,
    "DodgeRating": 25, "ParryRating": 26, "Armor": 27, "MP5": 31, "HP5": 39,
}
SCHOOLS = ("ArcaneDamage", "FireDamage", "FrostDamage", "HolyDamage", "NatureDamage", "ShadowDamage")
HANDS = ("MainHandDps", "OffHandDps", "RangedDps")
PROCS = ("MeleeProcs", "RangedProcs", "SpellProcs")
NAMES = (*STATS, *PROCS)
LETTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijkl"
SPEED = "z"
BONUS_ARMOR = 28
WEAPON, RANGED = 13, 14
ARMOR = {1: 1, 2: 1, 3: 1, 4: 1, 5: 1, 6: 1, 7: 1, 8: 1, 9: 1, 10: 1, 11: 2, 12: 2}


def number(value):
    return f"{value:.4g}"


def written(found):
    letters = dict(zip(NAMES, LETTERS)) | {"Speed": SPEED}
    return "".join(f"{letters[name]}{number(found[name])}" for name in letters if abs(found.get(name, 0)) >= 0.05)


def stats_of(table):
    table = dict(table)
    table[STATS["Armor"]] = table.get(STATS["Armor"], 0) + table.pop(BONUS_ARMOR, 0)
    return "".join(f"{LETTERS[at]}{number(table[key])}" for at, key in enumerate(STATS.values()) if table.get(key))


def group_of(item):
    kind = item.get("type")
    if kind in ARMOR:
        return f"{kind}.{item.get('armorType', 0)}"
    if kind == WEAPON:
        return f"h{item.get('handType')}.{item.get('weaponType')}"
    if kind == RANGED:
        return f"r{item.get('rangedWeaponType')}"
    return None
