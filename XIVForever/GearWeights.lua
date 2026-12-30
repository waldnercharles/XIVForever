local _, xiv = ...

xiv.GEAR_LEVELS = { first = 5, step = 5 }

xiv.GEAR_WEIGHTS = {
    [26] = {
        stats = { Strength = 2.2, Agility = 1.76, AttackPower = 1, HitRating = 5.03, CritRating = 2.32, HasteRating = 1.29, ArmorPenetration = 0.46, ExpertiseRating = 1.57, MainHandDps = 16.71 },
        curve = { 309.2, 396.7, 493.5, 594, 698.1, 807.1, 920, 1040, 1177, 1341, 1540, 1778, 2049, 2327, 2582, 2784, 2924, 3043, 3167 },
    },
    [256] = {
        stats = { Strength = 2.2, Agility = 1.7, AttackPower = 1, HitRating = 1.69, CritRating = 2.26, HasteRating = 1.76, ArmorPenetration = 0.39, ExpertiseRating = 2.35, MainHandDps = 12.59, OffHandDps = 2.66 },
        curve = { 265.4, 336.7, 415.7, 497.8, 583.1, 672.9, 766.2, 865.3, 976.5, 1106, 1260, 1438, 1638, 1844, 2035, 2194, 2313, 2407, 2505 },
    },
    [257] = {
        stats = { Strength = 0.62, Agility = 0.56, Stamina = 1.15, AttackPower = 0.27, HitRating = 0.04, CritRating = 0.44, HasteRating = 0.27, ArmorPenetration = 0.11, ExpertiseRating = 2.16, DefenseRating = 0.32, BlockValue = 0.74, DodgeRating = 0.09, ParryRating = 0.11, Armor = 0.07, HP5 = 0.07, MainHandDps = 1.39 },
        curve = { 99.49, 145.2, 202.9, 265.9, 329.3, 391.1, 452.5, 516.2, 585.8, 666.1, 760, 867.3, 985.7, 1109, 1227, 1333, 1421, 1495, 1561 },
    },
    [594] = {
        stats = { Intellect = 0.2625, HealingPower = 1, CritRating = 0.4275, HasteRating = 0.3075, MP5 = 0.4475 },
        curve = { 70.59, 89.13, 108.6, 125.2, 138.4, 148.2, 156.6, 167.9, 188.7, 224.8, 279.4, 353.9, 449.5, 566.6, 699.4, 835.7, 962.6, 1077, 1192 },
    },
    [267] = {
        stats = { Strength = 0.62, Agility = 0.56, Stamina = 1.15, Intellect = 0.2997, SpellDamage = 0.3942, HolyDamage = 0.3942, AttackPower = 0.27, HitRating = 0.04, CritRating = 0.44, HasteRating = 0.27, ArmorPenetration = 0.11, ExpertiseRating = 2.16, DefenseRating = 0.32, BlockValue = 0.74, DodgeRating = 0.09, ParryRating = 0.11, Armor = 0.07, HP5 = 0.07, MainHandDps = 1.39 },
        curve = { 113.3, 161.3, 219.2, 280.9, 343, 404.5, 467.2, 533, 605.8, 690.3, 788, 896.3, 1011, 1123, 1220, 1290, 1343, 1398, 1455 },
    },
    [184] = {
        stats = { Strength = 2.4, Agility = 1.79, Intellect = 1.11, SpellDamage = 1.46, HolyDamage = 1.46, SpellPiercing = 0.17, AttackPower = 1, HitRating = 6.726, CritRating = 2.458, HasteRating = 2.067, ArmorPenetration = 0.25, ExpertiseRating = 5.341, MP5 = 0.03, MainHandDps = 14.25 },
        curve = { 295.7, 380.9, 476.3, 576, 677.9, 782.5, 891.1, 1011, 1154, 1335, 1564, 1845, 2164, 2483, 2751, 2934, 3054, 3179, 3308 },
    },
    [50] = {
        stats = { Agility = 1, Intellect = 0.81, Spirit = 0.21, RangedAttackPower = 0.34, HitRating = 1.32, CritRating = 0.87, HasteRating = 0.84, ArmorPenetration = 0.12, MP5 = 0.66, RangedDps = 3.218 },
        curve = { 67.14, 89.13, 114.2, 140, 165.8, 191.7, 218.3, 247.1, 281.4, 324.8, 379.6, 446.8, 524.5, 607.9, 689.5, 763.8, 827.5, 880.3, 928 },
    },
    [163] = {
        stats = { Agility = 1, Intellect = 0.81, Spirit = 0.21, RangedAttackPower = 0.34, HitRating = 1.32, CritRating = 0.87, HasteRating = 0.84, ArmorPenetration = 0.12, MP5 = 0.66, RangedDps = 3.218 },
        curve = { 67.14, 89.13, 114.2, 140, 165.8, 191.7, 218.3, 247.1, 281.4, 324.8, 379.6, 446.8, 524.5, 607.9, 689.5, 763.8, 827.5, 880.3, 928 },
    },
    [51] = {
        stats = { Strength = 0.19, Agility = 1, Intellect = 0.75, Spirit = 0.105, AttackPower = 0.17, RangedAttackPower = 0.24, HitRating = 1.82, CritRating = 1, HasteRating = 0.99, ArmorPenetration = 0.135, ExpertiseRating = 0.92, MP5 = 0.44, MainHandDps = 2.076, OffHandDps = 0.555, RangedDps = 1.779 },
        curve = { 82.73, 106.6, 133.4, 161.3, 190, 220, 251.7, 286.6, 328.7, 382.2, 450.4, 534.2, 630.9, 732.7, 828.9, 910.8, 975.1, 1024, 1067 },
    },
    [253] = {
        stats = { Strength = 1.1, Agility = 2.06, Stamina = 0.01, SpellPiercing = 0.65, AttackPower = 1, HitRating = 2.8, CritRating = 2.02, HasteRating = 1.93, ArmorPenetration = 0.4, ExpertiseRating = 2.77, MainHandDps = 8.44, OffHandDps = 4.16 },
        curve = { 206.8, 266.6, 333.3, 402.8, 474.8, 549.8, 628, 710.7, 804.6, 918.6, 1061, 1238, 1452, 1685, 1919, 2137, 2329, 2493, 2647 },
    },
    [38] = {
        stats = { Strength = 1.1, Agility = 1.96, Stamina = 0.01, SpellPiercing = 0.19, AttackPower = 1, HitRating = 2.42, CritRating = 1.7, HasteRating = 1.72, ArmorPenetration = 0.41, ExpertiseRating = 2.55, MainHandDps = 10.57, OffHandDps = 2.93 },
        curve = { 219.2, 278.2, 343.8, 412.8, 485.3, 561.1, 640, 722.9, 815.4, 925.9, 1062, 1230, 1432, 1653, 1875, 2082, 2267, 2428, 2581 },
    },
    [39] = {
        stats = { Strength = 1.1, Agility = 1.93, Stamina = 0.01, SpellPiercing = 0.16, AttackPower = 1, HitRating = 2.12, CritRating = 1.63, HasteRating = 1.43, ArmorPenetration = 0.33, ExpertiseRating = 2.42, MainHandDps = 10.47, OffHandDps = 2.27 },
        curve = { 211, 267.8, 331, 397.3, 467, 539.7, 615.5, 695, 783.6, 889.4, 1019, 1178, 1369, 1577, 1789, 1988, 2168, 2326, 2477 },
    },
    [613] = {
        stats = { Intellect = 0.2, HealingPower = 1, Spirit = 0.125, CritRating = 0.59, HasteRating = 0.125, MP5 = 0.295 },
        curve = { 47.74, 74.39, 109.6, 148.2, 185.2, 216.9, 243.8, 270.2, 302.9, 347.6, 405.5, 477.8, 567.5, 674.6, 791.6, 908.8, 1016, 1112, 1206 },
    },
    [56] = {
        stats = { Intellect = 0.325, HealingPower = 1, Spirit = 0.275, CritRating = 0.265, HasteRating = 0.49, MP5 = 0.6 },
        curve = { 51.07, 79.12, 116.1, 156.9, 196.3, 230.8, 260.6, 289.5, 324.7, 371.8, 432.3, 506.9, 598.2, 707.3, 828.6, 953.3, 1070, 1178, 1284 },
    },
    [78] = {
        stats = { Intellect = 0.26, SpellDamage = 1, ShadowDamage = 1, SpellPiercing = 2.49, HitRating = 1.2, CritRating = 0.99, HasteRating = -0.09, MP5 = 0.01 },
        curve = { 43.17, 63.15, 88.66, 116.5, 143.5, 167.9, 190.6, 214.6, 243.8, 282, 331.9, 393.9, 465.9, 540.4, 605, 647.3, 673.7, 701.2, 729.8 },
    },
    [375] = {
        stats = { Intellect = 0.19, SpellDamage = 1, FireDamage = 0.31, NatureDamage = 0.69, SpellPiercing = 1.81, Spirit = 0.02, HitRating = 1.18, CritRating = 0.61, HasteRating = 1.23, MP5 = 0.04 },
        curve = { 42.23, 57.86, 76.61, 96.11, 114.8, 132.2, 149.1, 167.8, 191.6, 222.9, 263.6, 314.7, 375.9, 442.9, 505.9, 556, 588.7, 612.7, 637.7 },
    },
    [373] = {
        stats = { Strength = 2.2, Agility = 1.54, Intellect = 2.21, SpellDamage = 1.38, FireDamage = 0.69, NatureDamage = 0.69, SpellPiercing = 3.09, Spirit = 0.28, AttackPower = 1, HitRating = 7.7, CritRating = 2.91, HasteRating = 2.52, ArmorPenetration = 0.39, ExpertiseRating = 5.02, MainHandDps = 14.44 },
        curve = { 327.3, 406.3, 495.5, 591.8, 695.5, 806, 923.6, 1053, 1207, 1399, 1643, 1939, 2272, 2601, 2879, 3064, 3189, 3320, 3455 },
    },
    [374] = {
        stats = { Intellect = 0.2625, HealingPower = 1, CritRating = 0.4275, HasteRating = 0.3075, MP5 = 0.4475 },
        curve = { 58.88, 83.88, 113.6, 142.9, 167.3, 185.7, 200.3, 216.1, 239, 274.5, 325.7, 394.1, 481.1, 586.6, 706.6, 831.1, 949.4, 1058, 1167 },
    },
    [237] = {
        stats = { Intellect = 0.2267, SpellDamage = 1, ArcaneDamage = 1, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 },
        curve = { 43.16, 62.62, 87.08, 113.4, 139, 162.5, 184, 205.9, 232.4, 268, 316.1, 377.9, 452.6, 534.7, 616.9, 692.5, 753, 794.3, 826.8 },
    },
    [8] = {
        stats = { Intellect = 0.2267, SpellDamage = 1, FireDamage = 1, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 },
        curve = { 41.35, 60.14, 84.3, 111.2, 138.4, 163.7, 187.2, 211.3, 240.2, 278, 327.9, 390.7, 464.8, 546.2, 627.8, 701.9, 759.6, 797.4, 829.9 },
    },
    [6] = {
        stats = { Intellect = 0.2267, SpellDamage = 1, FrostDamage = 1, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 },
        curve = { 42.57, 61.53, 85.41, 111.4, 137, 160.8, 183.1, 206.7, 235.4, 273.5, 323.5, 386, 459.2, 538.9, 618.5, 692.2, 751.6, 792.5, 824.8 },
    },
    [355] = {
        stats = { Intellect = 0.2267, SpellDamage = 1, ShadowDamage = 1, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 },
        curve = { 42.67, 62.19, 87, 114.1, 140.5, 164.6, 187.2, 210.8, 239.3, 276.5, 324.8, 385.2, 457.3, 536.9, 617.4, 691.6, 748.4, 785, 817 },
    },
    [354] = {
        stats = { Intellect = 0.2267, SpellDamage = 1, FireDamage = 0.5, ShadowDamage = 0.5, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 },
        curve = { 39.56, 56.4, 77.93, 102.2, 127.3, 151.5, 174.4, 198.4, 226.9, 263.9, 312.8, 374.5, 448.4, 529.5, 610.9, 685.5, 744.1, 782.9, 814.9 },
    },
    [593] = {
        stats = { Intellect = 0.2267, SpellDamage = 1, FireDamage = 0.5, ShadowDamage = 0.5, SpellPiercing = 1.433, Spirit = 0.01333, HitRating = 1.177, CritRating = 0.7733, HasteRating = 0.7133, MP5 = 0.04333 },
        curve = { 39.56, 56.4, 77.93, 102.2, 127.3, 151.5, 174.4, 198.4, 226.9, 263.9, 312.8, 374.5, 448.4, 529.5, 610.9, 685.5, 744.1, 782.9, 814.9 },
    },
    [574] = {
        stats = { Intellect = 0.23, SpellDamage = 1, ArcaneDamage = 0.62, NatureDamage = 0.38, Spirit = 0.02, HitRating = 1.15, CritRating = 0.72, HasteRating = 1, MP5 = 0.08 },
        curve = { 41.34, 56.77, 75.39, 95.48, 115.8, 135.4, 154.4, 174.3, 198.4, 229.9, 270.1, 319.9, 379.4, 445.7, 510.6, 565.9, 604.4, 629.1, 654.7 },
    },
    [134] = {
        stats = { Strength = 0.5977, Agility = 0.6774, Intellect = 0.05121, Spirit = 0.02139, AttackPower = 0.2448, HitRating = 0.5751, CritRating = 0.5303, HasteRating = 0.2071, ArmorPenetration = 0.08257, ExpertiseRating = 0.5498, MP5 = 0.07172, MainHandDps = 2.168 },
        curve = { 56.31, 73.26, 92.06, 111.3, 130.3, 149.5, 169, 189.9, 214.2, 243.6, 279.3, 321.4, 368.5, 415.7, 454.4, 475.5, 494.9, 515.1, 536.1 },
    },
    [573] = {
        stats = { Intellect = 0.2625, HealingPower = 1, Spirit = 0.2, CritRating = 0.4275, HasteRating = 0.3075, MP5 = 0.4475 },
        curve = { 59.54, 85.08, 116.3, 148.2, 176.5, 199.7, 218.8, 238.1, 264.1, 302.7, 356.8, 427.6, 516.3, 624.7, 749.5, 880.7, 1005, 1117, 1229 },
    },
}
