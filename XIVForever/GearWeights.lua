local _, xiv = ...

xiv.GEAR_BUILDS = {
    WARRIOR = {
        { key = "arms", line = 26, first = true, stats = { Strength = 2.2, Agility = 1.76, AttackPower = 1, HitRating = 5.03, CritRating = 2.32, HasteRating = 1.29, ArmorPenetration = 0.46, ExpertiseRating = 1.57, MainHandDps = 16.71 } },
        { key = "fury", line = 256, stats = { Strength = 2.2, Agility = 1.7, AttackPower = 1, HitRating = 1.69, CritRating = 2.26, HasteRating = 1.76, ArmorPenetration = 0.39, ExpertiseRating = 2.35, MainHandDps = 12.59, OffHandDps = 2.66 } },
        { key = "protection", line = 257, stats = { Strength = 0.62, Agility = 0.56, Stamina = 1.15, AttackPower = 0.27, HitRating = 0.04, CritRating = 0.44, HasteRating = 0.27, ArmorPenetration = 0.11, ExpertiseRating = 2.16, DefenseRating = 0.32, BlockValue = 0.74, DodgeRating = 0.09, ParryRating = 0.11, Armor = 0.07, HP5 = 0.07, MainHandDps = 1.39 } },
    },
    PALADIN = {
        { key = "holy", line = 594, stats = { Intellect = 0.2625, HealingPower = 1, CritRating = 0.4275, HasteRating = 0.3075, MP5 = 0.4475 } },
        { key = "protection", line = 267, stats = { Strength = 0.62, Agility = 0.56, Stamina = 1.15, Intellect = 0.2997, SpellDamage = 0.3942, HolyDamage = 0.3942, AttackPower = 0.27, HitRating = 0.04, CritRating = 0.44, HasteRating = 0.27, ArmorPenetration = 0.11, ExpertiseRating = 2.16, DefenseRating = 0.32, BlockValue = 0.74, DodgeRating = 0.09, ParryRating = 0.11, Armor = 0.07, HP5 = 0.07, MainHandDps = 1.39 } },
        { key = "retribution", line = 184, first = true, stats = { Strength = 2.4, Agility = 1.79, Intellect = 1.11, SpellDamage = 1.46, HolyDamage = 1.46, SpellPiercing = 0.17, AttackPower = 1, HitRating = 6.726, CritRating = 2.458, HasteRating = 2.067, ArmorPenetration = 0.25, ExpertiseRating = 5.341, MP5 = 0.03, MainHandDps = 14.25 } },
        { key = "shock", spell = 20473, stats = { Strength = 2.4, Agility = 1.64, Intellect = 0.97, SpellDamage = 1.76, HolyDamage = 1.76, SpellPiercing = 0.17, AttackPower = 1, HitRating = 5.958, CritRating = 2.457, HasteRating = 1.603, ArmorPenetration = 0.24, ExpertiseRating = 4.614, MP5 = 0.3, MainHandDps = 14.36 } },
    },
    HUNTER = {
        { key = "beasts", line = 50, first = true, stats = { Agility = 1, Intellect = 0.81, Spirit = 0.21, RangedAttackPower = 0.34, HitRating = 1.32, CritRating = 0.87, HasteRating = 0.84, ArmorPenetration = 0.12, MP5 = 0.66, RangedDps = 3.218 } },
        { key = "marksmanship", line = 163, stats = { Agility = 1, Intellect = 0.81, Spirit = 0.21, RangedAttackPower = 0.34, HitRating = 1.32, CritRating = 0.87, HasteRating = 0.84, ArmorPenetration = 0.12, MP5 = 0.66, RangedDps = 3.218 } },
        { key = "survival", line = 51, stats = { Strength = 0.19, Agility = 1, Intellect = 0.75, Spirit = 0.105, AttackPower = 0.17, RangedAttackPower = 0.24, HitRating = 1.82, CritRating = 1, HasteRating = 0.99, ArmorPenetration = 0.135, ExpertiseRating = 0.92, MP5 = 0.44, MainHandDps = 2.076, OffHandDps = 0.555, RangedDps = 1.779 } },
    },
    ROGUE = {
        { key = "assassination", line = 253, stats = { Strength = 1.1, Agility = 2.06, Stamina = 0.01, SpellPiercing = 0.65, AttackPower = 1, HitRating = 2.8, CritRating = 2.02, HasteRating = 1.93, ArmorPenetration = 0.4, ExpertiseRating = 2.77, MainHandDps = 8.44, OffHandDps = 4.16 } },
        { key = "combat", line = 38, first = true, stats = { Strength = 1.1, Agility = 1.96, Stamina = 0.01, SpellPiercing = 0.19, AttackPower = 1, HitRating = 2.42, CritRating = 1.7, HasteRating = 1.72, ArmorPenetration = 0.41, ExpertiseRating = 2.55, MainHandDps = 10.57, OffHandDps = 2.93 } },
        { key = "subtlety", line = 39, stats = { Strength = 1.1, Agility = 1.93, Stamina = 0.01, SpellPiercing = 0.16, AttackPower = 1, HitRating = 2.12, CritRating = 1.63, HasteRating = 1.43, ArmorPenetration = 0.33, ExpertiseRating = 2.42, MainHandDps = 10.47, OffHandDps = 2.27 } },
    },
    PRIEST = {
        { key = "discipline", line = 613, stats = { Intellect = 0.2, HealingPower = 1, Spirit = 0.125, CritRating = 0.59, HasteRating = 0.125, MP5 = 0.295 } },
        { key = "holy", line = 56, stats = { Intellect = 0.325, HealingPower = 1, Spirit = 0.275, CritRating = 0.265, HasteRating = 0.49, MP5 = 0.6 } },
        { key = "shadow", line = 78, first = true, stats = { Intellect = 0.26, SpellDamage = 1, ShadowDamage = 1, SpellPiercing = 2.49, HitRating = 1.2, CritRating = 0.99, HasteRating = -0.09, MP5 = 0.01 } },
        { key = "smite", spell = 585, stats = { Intellect = 0.58, SpellDamage = 1, HolyDamage = 0.81, ShadowDamage = 0.19, Spirit = 0.57, HitRating = 0.37, CritRating = 0.32, HasteRating = 0.43, MP5 = 1.46 } },
    },
    SHAMAN = {
        { key = "elemental", line = 375, stats = { Intellect = 0.19, SpellDamage = 1, FireDamage = 0.31, NatureDamage = 0.69, SpellPiercing = 1.81, Spirit = 0.02, HitRating = 1.18, CritRating = 0.61, HasteRating = 1.23, MP5 = 0.04 } },
        { key = "enhancement", line = 373, first = true, stats = { Strength = 2.2, Agility = 1.54, Intellect = 2.21, SpellDamage = 1.38, FireDamage = 0.69, NatureDamage = 0.69, SpellPiercing = 3.09, Spirit = 0.28, AttackPower = 1, HitRating = 7.7, CritRating = 2.91, HasteRating = 2.52, ArmorPenetration = 0.39, ExpertiseRating = 5.02, MainHandDps = 14.44 } },
        { key = "restoration", line = 374, stats = { Intellect = 0.2625, HealingPower = 1, CritRating = 0.4275, HasteRating = 0.3075, MP5 = 0.4475 } },
    },
    MAGE = {
        { key = "arcane", line = 237, stats = { Intellect = 0.2267, SpellDamage = 1, ArcaneDamage = 1, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 } },
        { key = "fire", line = 8, stats = { Intellect = 0.2267, SpellDamage = 1, FireDamage = 1, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 } },
        { key = "frost", line = 6, first = true, stats = { Intellect = 0.2267, SpellDamage = 1, FrostDamage = 1, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 } },
    },
    WARLOCK = {
        { key = "affliction", line = 355, first = true, stats = { Intellect = 0.2267, SpellDamage = 1, ShadowDamage = 1, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 } },
        { key = "demonology", line = 354, stats = { Intellect = 0.2267, SpellDamage = 1, FireDamage = 0.5, ShadowDamage = 0.5, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 } },
        { key = "destruction", line = 593, stats = { Intellect = 0.2267, SpellDamage = 1, FireDamage = 0.5, ShadowDamage = 0.5, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 } },
    },
    DRUID = {
        { key = "balance", line = 574, stats = { Intellect = 0.23, SpellDamage = 1, ArcaneDamage = 0.62, NatureDamage = 0.38, Spirit = 0.02, HitRating = 1.15, CritRating = 0.72, HasteRating = 1, MP5 = 0.08 } },
        { key = "cat", line = 134, spell = 768, first = true, stats = { Strength = 0.5977, Agility = 0.6774, Intellect = 0.05121, Spirit = 0.02139, AttackPower = 0.2448, HitRating = 0.5751, CritRating = 0.5303, HasteRating = 0.2071, ArmorPenetration = 0.08257, ExpertiseRating = 0.5498, MP5 = 0.07172, MainHandDps = 2.168 } },
        { key = "bear", line = 134, spell = 5487, stats = { Strength = 0.4593, Agility = 0.4398, Stamina = 1.111, AttackPower = 0.2088, HitRating = 0.7335, CritRating = 0.345, HasteRating = 0.1492, ArmorPenetration = 0.07304, ExpertiseRating = 2.149, DefenseRating = 1.871, DodgeRating = 0.2225, Armor = 0.2021, HP5 = 0.05239, MainHandDps = 2.923 } },
        { key = "restoration", line = 573, stats = { Intellect = 0.2625, HealingPower = 1, Spirit = 0.2, CritRating = 0.4275, HasteRating = 0.3075, MP5 = 0.4475 } },
    },
}
