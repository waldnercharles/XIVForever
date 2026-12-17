local _, xiv = ...

xiv.DISPEL_SPELLS = {
    DRUID = {
        {
            help = { "Curse" },
            harm = {},
            spells = { 2782 },
        },
        {
            help = { "Poison" },
            harm = {},
            spells = { 2893, 3137, 8946 },
        },
    },
    MAGE = {
        {
            help = { "Curse" },
            harm = {},
            spells = { 475 },
        },
    },
    PALADIN = {
        {
            help = { "Disease", "Poison" },
            harm = {},
            spells = { 1152 },
        },
        {
            help = { "Disease", "Magic", "Poison" },
            harm = {},
            spells = { 4987 },
        },
    },
    PRIEST = {
        {
            help = { "Magic" },
            harm = { "Magic" },
            spells = { 527, 988 },
        },
        {
            help = { "Disease" },
            harm = {},
            spells = { 528, 552 },
        },
    },
    SHAMAN = {
        {
            help = {},
            harm = { "Magic" },
            spells = { 370, 8012 },
        },
        {
            help = { "Poison" },
            harm = {},
            spells = { 526 },
        },
        {
            help = { "Disease" },
            harm = {},
            spells = { 2870 },
        },
    },
}
