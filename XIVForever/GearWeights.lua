local _, xiv = ...

xiv.GEAR_BUILDS = {
    WARRIOR = {
        { key = "arms", line = 26, role = "melee", first = true, cap = { at = 8, past = 0 }, stats = { Strength = 2.2, Agility = 1.76, AttackPower = 1, HitRating = 3.72, CritRating = 2.32, HasteRating = 1.29, ArmorPenetration = 0.46, ExpertiseRating = 1.57, MeleeProcs = 4.198, MainHandDps = 16.71 } },
        { key = "fury", line = 256, role = "melee", cap = { at = 8, past = 1.624 }, stats = { Strength = 2.2, Agility = 1.7, AttackPower = 1, HitRating = 3.542, CritRating = 2.26, HasteRating = 1.76, ArmorPenetration = 0.39, ExpertiseRating = 2.35, MeleeProcs = 4.294, MainHandDps = 12.59, OffHandDps = 2.66 } },
        { key = "protection", line = 257, role = "tank", cap = { at = 8, past = 0 }, stats = { Strength = 0.62, Agility = 0.56, Stamina = 1.15, AttackPower = 0.27, HitRating = 1.089, CritRating = 0.44, HasteRating = 0.27, ArmorPenetration = 0.11, ExpertiseRating = 2.16, DefenseRating = 0.32, BlockValue = 0.74, DodgeRating = 0.09, ParryRating = 0.11, Armor = 0.07, HP5 = 0.07, MeleeProcs = 1.406, MainHandDps = 1.39 } },
    },
    PALADIN = {
        { key = "holy", line = 594, role = "healer", stats = { Intellect = 0.2625, HealingPower = 1, CritRating = 0.4275, HasteRating = 0.3075, MP5 = 0.4475 } },
        { key = "protection", line = 267, role = "tank", cap = { at = 8, past = 0 }, stats = { Strength = 0.2716, Agility = 0.4225, Stamina = 1.15, Intellect = 0.007591, SpellDamage = 0.3347, HolyDamage = 0.3347, AttackPower = 0.1124, HitRating = 0.7792, CritRating = 0.31, HasteRating = 0.263, ArmorPenetration = 0.0256, ExpertiseRating = 0.9606, DefenseRating = 0.32, BlockValue = 0.2883, DodgeRating = 0.09, ParryRating = 0.11, Armor = 0.07, HP5 = 0.07, MeleeProcs = 1.488, MainHandDps = 1.574 } },
        { key = "retribution", line = 184, role = "melee", first = true, cap = { at = 8, past = 0 }, stats = { Strength = 2.4, Agility = 1.79, Intellect = 1.11, SpellDamage = 1.46, HolyDamage = 1.46, SpellPiercing = 0.17, AttackPower = 1, HitRating = 7.025, CritRating = 2.458, HasteRating = 2.067, ArmorPenetration = 0.25, ExpertiseRating = 5.341, MP5 = 0.03, MeleeProcs = 5.018, MainHandDps = 14.25 } },
        { key = "shock", line = 594, role = "melee", other = true, cap = { at = 8, past = 0 }, stats = { Strength = 2.4, Agility = 1.64, Intellect = 0.97, SpellDamage = 1.76, HolyDamage = 1.76, SpellPiercing = 0.17, AttackPower = 1, HitRating = 6.537, CritRating = 2.457, HasteRating = 1.603, ArmorPenetration = 0.24, ExpertiseRating = 4.614, MP5 = 0.3, MeleeProcs = 5.659, MainHandDps = 14.36 } },
    },
    HUNTER = {
        { key = "beasts", line = 50, role = "ranged", first = true, cap = { at = 8, past = 0 }, stats = { Agility = 1, Intellect = 0.81, Spirit = 0.21, RangedAttackPower = 0.34, HitRating = 1.118, CritRating = 0.87, HasteRating = 0.84, ArmorPenetration = 0.12, MP5 = 0.66, RangedProcs = 1.885, RangedDps = 3.218 } },
        { key = "marksmanship", line = 163, role = "ranged", cap = { at = 8, past = 0 }, stats = { Agility = 1, Intellect = 0.81, Spirit = 0.21, RangedAttackPower = 0.34, HitRating = 1.876, CritRating = 0.87, HasteRating = 0.84, ArmorPenetration = 0.12, MP5 = 0.66, RangedProcs = 2.1, RangedDps = 3.218 } },
        { key = "survival", line = 51, role = "ranged", cap = { at = 8, past = 0 }, stats = { Strength = 0.19, Agility = 1, Intellect = 0.75, Spirit = 0.105, AttackPower = 0.17, RangedAttackPower = 0.24, HitRating = 1.673, CritRating = 1, HasteRating = 0.99, ArmorPenetration = 0.135, ExpertiseRating = 0.92, MP5 = 0.44, RangedProcs = 2.005, MainHandDps = 2.076, OffHandDps = 0.555, RangedDps = 1.779 } },
    },
    ROGUE = {
        { key = "assassination", line = 253, role = "melee", cap = { at = 8, past = 1.243 }, stats = { Strength = 1.1, Agility = 2.06, Stamina = 0.01, SpellPiercing = 0.65, AttackPower = 1, HitRating = 2.078, CritRating = 2.02, HasteRating = 1.93, ArmorPenetration = 0.4, ExpertiseRating = 2.77, MeleeProcs = 2.938, MainHandDps = 8.44, OffHandDps = 4.16 } },
        { key = "combat", line = 38, role = "melee", first = true, cap = { at = 8, past = 1.211 }, stats = { Strength = 1.1, Agility = 1.96, Stamina = 0.01, SpellPiercing = 0.19, AttackPower = 1, HitRating = 1.857, CritRating = 1.7, HasteRating = 1.72, ArmorPenetration = 0.41, ExpertiseRating = 2.55, MeleeProcs = 3.42, MainHandDps = 10.57, OffHandDps = 2.93 } },
        { key = "subtlety", line = 39, role = "melee", cap = { at = 8, past = 1.233 }, stats = { Strength = 1.1, Agility = 1.93, Stamina = 0.01, SpellPiercing = 0.16, AttackPower = 1, HitRating = 2.012, CritRating = 1.63, HasteRating = 1.43, ArmorPenetration = 0.33, ExpertiseRating = 2.42, MeleeProcs = 3.083, MainHandDps = 10.47, OffHandDps = 2.27 } },
    },
    PRIEST = {
        { key = "discipline", line = 613, role = "healer", stats = { Intellect = 0.2, HealingPower = 1, Spirit = 0.125, CritRating = 0.59, HasteRating = 0.125, MP5 = 0.295 } },
        { key = "holy", line = 56, role = "healer", stats = { Intellect = 0.325, HealingPower = 1, Spirit = 0.275, CritRating = 0.265, HasteRating = 0.49, MP5 = 0.6 } },
        { key = "shadow", line = 78, role = "magic", first = true, cap = { at = 10, spell = true }, stats = { Intellect = 0.26, SpellDamage = 1, ShadowDamage = 1, SpellPiercing = 2.49, HitRating = 0.9473, CritRating = 0.99, HasteRating = -0.09, MP5 = 0.01, SpellProcs = 1.662 } },
        { key = "smite", line = 56, role = "magic", other = true, cap = { at = 16, spell = true }, stats = { Intellect = 0.58, SpellDamage = 1, HolyDamage = 0.81, ShadowDamage = 0.19, Spirit = 0.57, HitRating = 0.6327, CritRating = 0.32, HasteRating = 0.43, MP5 = 1.46, SpellProcs = 1.662 } },
    },
    SHAMAN = {
        { key = "elemental", line = 375, role = "magic", cap = { at = 16, spell = true }, stats = { Intellect = 0.19, SpellDamage = 1, FireDamage = 0.31, NatureDamage = 0.69, SpellPiercing = 1.81, Spirit = 0.02, HitRating = 1.552, CritRating = 0.61, HasteRating = 1.23, MP5 = 0.04, SpellProcs = 1.366 } },
        { key = "enhancement", line = 373, role = "melee", first = true, cap = { at = 8, past = 0 }, stats = { Strength = 2.2, Agility = 1.54, Intellect = 2.21, SpellDamage = 1.38, FireDamage = 0.69, NatureDamage = 0.69, SpellPiercing = 3.09, Spirit = 0.28, AttackPower = 1, HitRating = 7.355, CritRating = 2.91, HasteRating = 2.52, ArmorPenetration = 0.39, ExpertiseRating = 5.02, MeleeProcs = 4.511, MainHandDps = 14.44 } },
        { key = "restoration", line = 374, role = "healer", stats = { Intellect = 0.2625, HealingPower = 1, CritRating = 0.4275, HasteRating = 0.3075, MP5 = 0.4475 } },
    },
    MAGE = {
        { key = "arcane", line = 237, role = "magic", cap = { at = 16, spell = true }, stats = { Intellect = 0.9056, SpellDamage = 1, ArcaneDamage = 0.8952, FireDamage = 0.1048, SpellPiercing = 3.263, Spirit = 0.2627, HitRating = 1.522, CritRating = 0.6911, HasteRating = 1.188, MP5 = 0.2901, SpellProcs = 1.808 } },
        { key = "fire", line = 8, role = "magic", cap = { at = 16, spell = true }, stats = { Intellect = 0.3949, SpellDamage = 1, ArcaneDamage = 0.1221, FireDamage = 0.878, SpellPiercing = 2.315, Spirit = 0.04518, HitRating = 1.67, CritRating = 0.7807, HasteRating = 0.5742, MP5 = 0.1083, SpellProcs = 1.382 } },
        { key = "frost", line = 6, role = "magic", first = true, cap = { at = 13, spell = true }, stats = { Intellect = 0.4551, SpellDamage = 1, FrostDamage = 1, SpellPiercing = 3.553, Spirit = 0.2247, HitRating = 1.422, CritRating = 0.5839, HasteRating = 0.9668, MP5 = 0.6618, SpellProcs = 1.389 } },
    },
    WARLOCK = {
        { key = "affliction", line = 355, role = "magic", first = true, cap = { at = 16, spell = true }, stats = { Intellect = 0.2147, SpellDamage = 1, ShadowDamage = 1, SpellPiercing = 0.3443, HitRating = 0.6882, CritRating = 0.7737, HasteRating = 0.4157, MP5 = 0.02755, SpellProcs = 1.098 } },
        { key = "demonology", line = 354, role = "magic", cap = { at = 16, spell = true }, stats = { Intellect = 0.4405, SpellDamage = 1, FireDamage = 0.4181, ShadowDamage = 0.5819, SpellPiercing = 1.625, Spirit = 0.0993, HitRating = 1.33, CritRating = 0.7864, HasteRating = 0.9509, MP5 = 0.3128, SpellProcs = 1.143 } },
        { key = "destruction", line = 593, role = "magic", cap = { at = 16, spell = true }, stats = { Intellect = 0.4201, SpellDamage = 1, FireDamage = 0.6924, ShadowDamage = 0.3076, SpellPiercing = 1.57, Spirit = 0.1637, HitRating = 1.022, CritRating = 0.7261, HasteRating = 0.6197, MP5 = 0.3732, SpellProcs = 1.155 } },
    },
    DRUID = {
        { key = "balance", line = 574, role = "magic", cap = { at = 16, spell = true }, stats = { Intellect = 0.23, SpellDamage = 1, ArcaneDamage = 0.62, NatureDamage = 0.38, Spirit = 0.02, HitRating = 1.036, CritRating = 0.72, HasteRating = 1, MP5 = 0.08, SpellProcs = 1.137 } },
        { key = "cat", line = 134, role = "melee", first = true, cap = { at = 8, past = 0 }, stats = { Strength = 0.5977, Agility = 0.6774, Intellect = 0.05121, Spirit = 0.02139, AttackPower = 0.2448, HitRating = 0.5005, CritRating = 0.5303, HasteRating = 0.2071, ArmorPenetration = 0.08257, ExpertiseRating = 0.5498, MP5 = 0.07172, MeleeProcs = 0.9813, MainHandDps = 2.168 } },
        { key = "bear", line = 134, role = "tank", cap = { at = 8, past = 0 }, stats = { Strength = 0.4593, Agility = 0.4398, Stamina = 1.111, AttackPower = 0.2088, HitRating = 0.649, CritRating = 0.345, HasteRating = 0.1492, ArmorPenetration = 0.07304, ExpertiseRating = 2.149, DefenseRating = 1.871, DodgeRating = 0.2225, Armor = 0.2021, HP5 = 0.05239, MeleeProcs = 0.9935, MainHandDps = 2.923 } },
        { key = "restoration", line = 573, role = "healer", stats = { Intellect = 0.2625, HealingPower = 1, Spirit = 0.2, CritRating = 0.4275, HasteRating = 0.3075, MP5 = 0.4475 } },
    },
}
