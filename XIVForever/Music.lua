local _, xiv = ...

local tr = xiv.text

local music = {}
xiv.Music = music

music.FOLDER = "Interface\\AddOns\\XIVForever_Music\\Music\\"
music.VOLUME = "Sound_MusicVolume"
music.SILENCE = "Silence"
music.MAP_DEPTH = 8
music.ZONE_MAP = 3
music.CLOCK = 60
music.QUICK_FADE = 0.5
music.FADE_IN = 1
music.PREVIEW_DELAY = 0.3
music.MOUNT = "BGM_Ride_Chocobo"
music.INN = "BGM_Town_Rest_01"

music.PLACES = {
    {
        group = "La Noscea",
        { "limsa_lominsa", "Limsa Lominsa",
            "BGM_Town_Lim_Day", "BGM_Town_Lim_Night", "BGM_Battle_Lim_01", town = true },
        { "limsa_lominsa_maelstrom_command", "Limsa Lominsa: Maelstrom Command",
            "BGM_Company_Lim", nil, "BGM_Battle_Lim_01", town = true },
        { "middle_la_noscea", "Middle La Noscea", "BGM_Field_Lim_02", nil, "BGM_Battle_Lim_01" },
        { "lower_la_noscea", "Lower La Noscea", "BGM_Field_Lim_07", nil, "BGM_Battle_Lim_01" },
        { "lower_la_noscea_tempest_gate", "Lower La Noscea: Tempest Gate",
            "BGM_Field_Lim_01", nil, "BGM_Battle_Lim_01" },
        { "eastern_la_noscea", "Eastern La Noscea", "BGM_Field_Lim_03", nil, "BGM_Battle_Lim_01" },
        { "eastern_la_noscea_raincatcher_gully", "Eastern La Noscea: Raincatcher Gully",
            "BGM_Field_Lim_04", nil, "BGM_Battle_Lim_01" },
        { "eastern_la_noscea_bloodshore", "Eastern La Noscea: Bloodshore",
            "BGM_Field_Lim_Beach", nil, "BGM_Battle_Lim_01" },
        { "eastern_la_noscea_wineport", "Eastern La Noscea: Wineport", "BGM_Field_Lim_05", nil, "BGM_Battle_Lim_01" },
        { "eastern_la_noscea_raincatcher_gully_docks", "Eastern La Noscea: Raincatcher Gully Docks",
            "BGM_Field_Lim_Ninja", nil, "BGM_Battle_Lim_01" },
        { "western_la_noscea_sapsa_spawning_grounds", "Western La Noscea: Sapsa Spawning Grounds",
            "BGM_Field_BanFort_Sahagin", nil, "BGM_Field_BanFort_Sahagin" },
        { "western_la_noscea_the_ship_graveyard", "Western La Noscea: The Ship Graveyard",
            "BGM_Field_Danger3", nil, "BGM_Battle_Lim_01" },
        { "western_la_noscea_novvs_nursery", "Western La Noscea: Novv's Nursery",
            "BGM_Field_BanColony_Sahagin", nil, "BGM_Battle_Lim_01" },
        { "upper_la_noscea", "Upper La Noscea", "BGM_Field_Lim_06", nil, "BGM_Battle_Lim_01" },
        { "upper_la_noscea_camp_bronze_lake", "Upper La Noscea: Camp Bronze Lake",
            "BGM_Field_Safe1", nil, "BGM_Battle_Lim_01" },
        { "outer_la_noscea", "Outer La Noscea", "BGM_Field_Uru_06", nil, "BGM_Battle_Lim_01" },
        { "outer_la_noscea_ughamaro_mines", "Outer La Noscea: U'Ghamaro Mines",
            "BGM_Field_BanFort_Kobold", nil, "BGM_Field_BanFort_Kobold" },
        { "outer_la_noscea_789th_order_dig", "Outer La Noscea: 789th Order Dig",
            "BGM_Field_BanColony_Kobold", nil, "BGM_Battle_Lim_01" },
    },
    {
        group = "Thanalan",
        { "uldah", "Ul'dah", "BGM_Town_Uru_Day", "BGM_Town_Uru_Night", "BGM_Battle_Uru_01", town = true },
        { "uldah_hall_of_flames", "Ul'dah: Hall of Flames", "BGM_Company_Uru", nil, "BGM_Battle_Uru_01", town = true },
        { "western_thanalan_crescent_cove", "Western Thanalan: Crescent Cove",
            "BGM_Field_Safe1", nil, "BGM_Battle_Uru_01" },
        { "central_thanalan", "Central Thanalan", "BGM_Field_Uru_02", nil, "BGM_Battle_Uru_01" },
        { "central_thanalan_gate_of_nald", "Central Thanalan: Gate of Nald",
            "BGM_Field_Uru_01", nil, "BGM_Battle_Uru_01" },
        { "eastern_thanalan", "Eastern Thanalan", "BGM_Field_Uru_06", nil, "BGM_Battle_Uru_01" },
        { "eastern_thanalan_camp_drybone", "Eastern Thanalan: Camp Drybone",
            "BGM_Field_Uru_04", nil, "BGM_Battle_Uru_01" },
        { "southern_thanalan", "Southern Thanalan", "BGM_Field_Uru_03", nil, "BGM_Battle_Uru_01" },
        { "southern_thanalan_zaharak", "Southern Thanalan: Zahar'ak",
            "BGM_Field_BanFort_Amaruja", nil, "BGM_Field_BanFort_Amaruja" },
        { "southern_thanalan_ring_of_ash", "Southern Thanalan: Ring of Ash",
            "BGM_Field_BanColony_Amaruja", nil, "BGM_Battle_Uru_01" },
        { "northern_thanalan_abandoned_amajina_mythril_mine", "Northern Thanalan: Abandoned Amajina Mythril Mine",
            "BGM_Field_Danger3", nil, "BGM_Battle_Uru_01" },
        { "northern_thanalan_raubahns_push", "Northern Thanalan: Raubahn's Push",
            "BGM_Field_Danger1", nil, "BGM_Battle_Uru_01" },
    },
    {
        group = "The Black Shroud",
        { "gridania", "Gridania", "BGM_Town_Gri_Day", "BGM_Town_Gri_Night", "BGM_Battle_Gri_01", town = true },
        { "gridania_adders_nest", "Gridania: Adders' Nest", "BGM_Company_Gri", nil, "BGM_Battle_Gri_01", town = true },
        { "central_shroud", "Central Shroud", "BGM_Field_Gri_03", nil, "BGM_Battle_Gri_01" },
        { "central_shroud_jadeite_thick", "Central Shroud: Jadeite Thick",
            "BGM_Field_Gri_01", nil, "BGM_Battle_Gri_01" },
        { "east_shroud", "East Shroud", "BGM_Field_Gri_05", nil, "BGM_Battle_Gri_01" },
        { "east_shroud_sylphlands", "East Shroud: Sylphlands",
            "BGM_Field_BanFort_Sylph", nil, "BGM_Field_BanFort_Sylph" },
        { "east_shroud_larkscall", "East Shroud: Larkscall", "BGM_Field_Danger3", nil, "BGM_Battle_Gri_01" },
        { "east_shroud_little_solace", "East Shroud: Little Solace",
            "BGM_Field_BanColony_Sylph", nil, "BGM_Battle_Gri_01" },
        { "south_shroud", "South Shroud", "BGM_Field_Gri_06", nil, "BGM_Battle_Gri_01" },
        { "south_shroud_camp_tranquil", "South Shroud: Camp Tranquil", "BGM_Field_Gri_04", nil, "BGM_Battle_Gri_01" },
        { "north_shroud", "North Shroud", "BGM_Field_Gri_02", nil, "BGM_Battle_Gri_01" },
        { "north_shroud_treespeak_stables", "North Shroud: Treespeak Stables",
            "BGM_Field_Safe1", nil, "BGM_Battle_Gri_01" },
        { "north_shroud_ehcatl", "North Shroud: Ehcatl", "BGM_Field_BanColony_Ixal", nil, "BGM_Battle_Gri_01" },
    },
    {
        group = "Coerthas",
        { "ishgard_foundation", "Ishgard: Foundation",
            "BGM_EX1_Town_Ish02_Day", "BGM_EX1_Town_Ish02_Night", "BGM_EX1_Battle_IshSebu_01", town = true },
        { "ishgard_the_pillars", "Ishgard: The Pillars",
            "BGM_EX1_Town_Ish01_Day", "BGM_EX1_Town_Ish01_Night", "BGM_EX1_Battle_IshSebu_01", town = true },
        { "coerthas_central_highlands", "Coerthas Central Highlands", "BGM_Field_Ish_01", nil, "BGM_Battle_Ish_01" },
        { "coerthas_central_highlands_natalan", "Coerthas Central Highlands: Natalan",
            "BGM_Field_BanFort_Ixal", nil, "BGM_Field_BanFort_Ixal" },
        { "coerthas_central_highlands_whitebrim", "Coerthas Central Highlands: Whitebrim",
            "BGM_Field_Danger3", nil, "BGM_Battle_Ish_01" },
        { "coerthas_central_highlands_camp_dragonhead", "Coerthas Central Highlands: Camp Dragonhead",
            "BGM_Field_Ish_02", nil, "BGM_Battle_Ish_01" },
        { "coerthas_central_highlands_the_observatorium", "Coerthas Central Highlands: The Observatorium",
            "BGM_Field_Ish_03", nil, "BGM_Battle_Ish_01" },
        { "coerthas_western_highlands", "Coerthas Western Highlands",
            "BGM_EX1_Field_IshSebu02", "BGM_EX1_Field_IshSebu03", "BGM_EX1_Battle_IshSebu_01" },
        { "coerthas_western_highlands_falcons_nest", "Coerthas Western Highlands: Falcon's Nest",
            "BGM_EX1_Field_Safe1", nil, "BGM_EX1_Battle_IshSebu_01" },
    },
    {
        group = "Mor Dhona",
        { "mor_dhona", "Mor Dhona", "BGM_Field_Mor_01", nil, "BGM_Battle_Mor_01" },
        { "mor_dhona_fogfens", "Mor Dhona: Fogfens", "BGM_Con_Teikoku_01", nil, "BGM_Con_Teikoku_01" },
        { "mor_dhona_revenants_toll", "Mor Dhona: Revenant's Toll",
            "BGM_Field_Mor_03", "BGM_Field_Mor_04", "BGM_Battle_Mor_01" },
        { "mor_dhona_saint_coinachs_find", "Mor Dhona: Saint Coinach's Find",
            "BGM_Field_Mor_02", nil, "BGM_Battle_Mor_01" },
    },
    {
        group = "Dravania",
        { "idyllshire", "Idyllshire",
            "BGM_EX1_Rest_Sharean", "BGM_EX1_Rest_Sharean_Night", "BGM_EX1_Battle_DravaniaL_01", town = true },
        { "the_dravanian_forelands", "The Dravanian Forelands",
            "BGM_EX1_Field_DravaniaH02", "BGM_EX1_Field_DravaniaH03", "BGM_EX1_Battle_DravaniaH_01" },
        { "the_dravanian_forelands_anyx_trine", "The Dravanian Forelands: Anyx Trine",
            "BGM_EX1_Field_Safe2", nil, "BGM_EX1_Battle_DravaniaH_01" },
        { "the_dravanian_forelands_loth_ast_gnath", "The Dravanian Forelands: Loth ast Gnath",
            "BGM_EX1_BanFort_Gunasu_Bad", nil, "BGM_EX1_BanFort_Gunasu_Bad" },
        { "the_dravanian_forelands_tailfeather", "The Dravanian Forelands: Tailfeather",
            "BGM_EX1_Field_Safe1", nil, "BGM_EX1_Battle_DravaniaH_01" },
        { "the_dravanian_forelands_loth_ast_vath", "The Dravanian Forelands: Loth ast Vath",
            "BGM_EX1_BanFort_Gunasu_Good", nil, "BGM_EX1_BanFort_Gunasu_Good" },
        { "the_dravanian_hinterlands", "The Dravanian Hinterlands",
            "BGM_EX1_Field_DravaniaL02", "BGM_EX1_Field_DravaniaL03", "BGM_EX1_Battle_DravaniaL_01" },
        { "the_dravanian_hinterlands_bigwest_shortstop", "The Dravanian Hinterlands: Bigwest Shortstop",
            "BGM_EX1_Field_Safe2", nil, "BGM_EX1_Battle_DravaniaL_01" },
        { "the_churning_mists", "The Churning Mists",
            "BGM_EX1_Field_DravaniaC02", "BGM_EX1_Field_DravaniaC03", "BGM_EX1_Battle_DravaniaC_01" },
        { "the_churning_mists_moghome", "The Churning Mists: Moghome",
            "BGM_EX1_Field_Safe2", nil, "BGM_EX1_Battle_DravaniaC_01" },
    },
    {
        group = "Abalathia's Spine",
        { "the_sea_of_clouds", "The Sea of Clouds",
            "BGM_EX1_Field_Abaracia02", "BGM_EX1_Field_Abaracia03", "BGM_EX1_Battle_Abaracia_01" },
        { "the_sea_of_clouds_ok_vundu_vana", "The Sea of Clouds: Ok' Vundu Vana",
            "BGM_EX1_BanFort_Banu_Bad", nil, "BGM_EX1_BanFort_Banu_Bad" },
        { "the_sea_of_clouds_the_protector", "The Sea of Clouds: The Protector",
            "BGM_EX1_Field_Safe1", nil, "BGM_EX1_Battle_Abaracia_01" },
        { "the_sea_of_clouds_ok_zundu", "The Sea of Clouds: Ok' Zundu",
            "BGM_EX1_Field_Safe2", nil, "BGM_EX1_Battle_Abaracia_01" },
        { "the_sea_of_clouds_ok_gundu_nakki", "The Sea of Clouds: Ok' Gundu Nakki",
            "BGM_EX1_BanFort_Banu_Good", nil, "BGM_EX1_Battle_Abaracia_01" },
        { "azys_lla", "Azys Lla", "BGM_EX1_Field_MagicC02", nil, "BGM_EX1_Field_MagicC02" },
        { "azys_lla_helix", "Azys Lla: Helix", "BGM_EX1_Field_Safe2", nil, "BGM_EX1_Battle_MagicC_01" },
        { "azys_lla_antithesis", "Azys Lla: Antithesis", "BGM_Dungeon_Mor_02", nil, "BGM_EX1_Battle_MagicC_01" },
    },
    {
        group = "Gyr Abania",
        { "rhalgrs_reach", "Rhalgr's Reach",
            "BGM_EX2_Town_R_Day", "BGM_EX2_Town_R_Night", "BGM_EX2_Field_G_Battle", town = true },
        { "the_fringes", "The Fringes", "BGM_EX2_Field_G_Day", "BGM_EX2_Field_G_Night", "BGM_EX2_Field_G_Battle" },
        { "the_fringes_castrum_oriens", "The Fringes: Castrum Oriens",
            "BGM_EX2_Field_Safe_02", nil, "BGM_EX2_Field_G_Battle" },
        { "the_fringes_vira_nilya", "The Fringes: Vira Nilya", "BGM_EX2_Field_Safe_01", nil, "BGM_EX2_Field_G_Battle" },
        { "the_peaks", "The Peaks",
            "BGM_EX2_Field_G_mountain_Day", "BGM_EX2_Field_G_mountain_Night", "BGM_EX2_Field_G_mountain_Battle" },
        { "the_peaks_ala_gannha", "The Peaks: Ala Gannha",
            "BGM_EX2_Field_Safe_02", nil, "BGM_EX2_Field_G_mountain_Battle" },
        { "the_peaks_coldhearth", "The Peaks: Coldhearth",
            "BGM_EX2_Field_Safe_01", nil, "BGM_EX2_Field_G_mountain_Battle" },
        { "the_lochs", "The Lochs",
            "BGM_EX2_Field_G_Lake_Day", "BGM_EX2_Field_G_Lake_Night", "BGM_EX2_Field_G_Lake_Battle" },
    },
    {
        group = "Othard",
        { "the_doman_enclave", "The Doman Enclave",
            "BGM_EX2_Event_07", nil, "BGM_EX2_Field_Yansa_Battle", town = true },
        { "the_ruby_sea", "The Ruby Sea",
            "BGM_EX2_Field_Kohgyoku_Day", "BGM_EX2_Field_Kohgyoku_Night", "BGM_EX2_Field_Kohgyoku_Battle" },
        { "the_ruby_sea_onokoro", "The Ruby Sea: Onokoro",
            "BGM_EX2_Field_Safe_03", nil, "BGM_EX2_Field_Kohgyoku_Battle" },
        { "the_ruby_sea_the_isle_of_zekki", "The Ruby Sea: The Isle of Zekki",
            "BGM_EX2_BanFort_Koujin_Bad", nil, "BGM_EX2_BanFort_Koujin_Bad" },
        { "the_ruby_sea_sakazuki", "The Ruby Sea: Sakazuki",
            "BGM_EX2_Field_Safe_01", nil, "BGM_EX2_Field_Kohgyoku_Battle" },
        { "the_ruby_sea_tamamizu", "The Ruby Sea: Tamamizu",
            "BGM_EX2_BanFort_Kojin_Good", nil, "BGM_EX2_Field_Kohgyoku_Battle" },
        { "yanxia", "Yanxia", "BGM_EX2_Field_Yansa_Day", "BGM_EX2_Field_Yansa_Night", "BGM_EX2_Field_Yansa_Battle" },
        { "yanxia_namai", "Yanxia: Namai", "BGM_EX2_Field_Safe_01", nil, "BGM_EX2_Field_Yansa_Battle" },
        { "yanxia_the_house_of_the_fierce", "Yanxia: The House of the Fierce",
            "BGM_Field_Lim_Ninja", nil, "BGM_EX2_Field_Yansa_Battle" },
        { "yanxia_yuzuka_manor", "Yanxia: Yuzuka Manor", "BGM_EX2_Field_Safe_03", nil, "BGM_EX2_Field_Yansa_Battle" },
        { "the_azim_steppe", "The Azim Steppe",
            "BGM_EX2_Field_A_Day", "BGM_EX2_Field_A_Night", "BGM_EX2_Field_A_Battle" },
        { "the_azim_steppe_the_dawn_throne", "The Azim Steppe: The Dawn Throne",
            "BGM_EX2_Field_Safe_03", nil, "BGM_EX2_Field_A_Battle" },
        { "the_azim_steppe_dotharl_khaa", "The Azim Steppe: Dotharl Khaa",
            "BGM_EX2_Field_Safe_01", nil, "BGM_EX2_Field_A_Battle" },
    },
    {
        group = "Hingashi",
        { "kugane", "Kugane",
            "BGM_EX2_Town_K_Day", "BGM_EX2_Town_K_Night", "BGM_EX2_Field_Kohgyoku_Battle", town = true },
    },
    {
        group = "Norvrandt",
        { "the_crystarium", "The Crystarium",
            "BGM_EX3_Town_C_Day", "BGM_EX3_Town_C_Night", "BGM_EX3_Field_Lak_Battle", town = true },
        { "eulmore", "Eulmore", "BGM_EX3_Town_Y_Day", "BGM_EX3_Town_Y_Night", "BGM_EX3_Field_Kor_Battle", town = true },
        { "eulmore_the_derelicts", "Eulmore: The Derelicts",
            "BGM_EX3_Field_Safe_02", nil, "BGM_EX3_Field_Kor_Battle", town = true },
        { "lakeland", "Lakeland", "BGM_EX3_Field_Lak_Day", "BGM_EX3_Field_Lak_Night", "BGM_EX3_Field_Lak_Battle" },
        { "kholusia", "Kholusia", "BGM_EX3_Field_Kor_Day", "BGM_EX3_Field_Kor_Night", "BGM_EX3_Field_Kor_Battle" },
        { "kholusia_scree", "Kholusia: Scree", "BGM_EX3_Field_Kor_Day2", nil, "BGM_EX3_Field_Kor_Battle" },
        { "kholusia_tomra", "Kholusia: Tomra", "BGM_EX3_Field_Safe_01", nil, "BGM_EX3_Field_Kor_Battle" },
        { "kholusia_wright", "Kholusia: Wright", "BGM_EX3_Field_Safe_03", nil, "BGM_EX3_Field_Kor_Battle" },
        { "amh_araeng", "Amh Araeng", "BGM_EX3_Field_Ama_Day", "BGM_EX3_Field_Ama_Night", "BGM_EX3_Field_Ama_Battle" },
        { "amh_araeng_mord_souq", "Amh Araeng: Mord Souq", "BGM_EX3_Field_Safe_03", nil, "BGM_EX3_Field_Ama_Battle" },
        { "amh_araeng_twine", "Amh Araeng: Twine", "BGM_EX3_Field_Safe_02", nil, "BGM_EX3_Field_Ama_Battle" },
        { "il_mheg", "Il Mheg", "BGM_EX3_Field_Ilm_Day", "BGM_EX3_Field_Ilm_Night", "BGM_EX3_Field_Ilm_Battle" },
        { "il_mheg_pla_enni", "Il Mheg: Pla Enni", "BGM_EX3_Field_Safe_01", nil, "BGM_EX3_Field_Ilm_Battle" },
        { "il_mheg_wolekdorf", "Il Mheg: Wolekdorf", "BGM_EX3_Field_Safe_02", nil, "BGM_EX3_Field_Ilm_Battle" },
        { "il_mheg_the_bookmans_shelves", "Il Mheg: The Bookman's Shelves",
            "BGM_Field_Suna", nil, "BGM_EX3_Field_Ilm_Battle" },
        { "the_raktika_greatwood", "The Rak'tika Greatwood",
            "BGM_EX3_Field_Rak_Day", "BGM_EX3_Field_Rak_Night", "BGM_EX3_Field_Rak_Battle" },
        { "the_tempest", "The Tempest", "BGM_EX3_Field_Tem_Day", nil, "BGM_EX3_Field_Tem_Day" },
        { "the_tempest_amaurot", "The Tempest: Amaurot", "BGM_EX3_Field_Tem_Night", nil, "BGM_EX3_Field_Tem_Night" },
        { "the_tempest_the_ondo_cups", "The Tempest: The Ondo Cups",
            "BGM_EX3_Field_Safe_02", nil, "BGM_EX3_Field_Tem_Day" },
        { "the_tempest_the_workbench", "The Tempest: The Workbench", "BGM_Field_Safe2", nil, "BGM_EX3_Field_Tem_Day" },
    },
    {
        group = "Dungeons: A Realm Reborn",
        { "the_thousand_maws_of_toto_rak", "The Thousand Maws of Toto-Rak",
            "BGM_Dungeon_Gri_03", nil, "BGM_Battle_Dungeon_01", "BGM_Boss_01" },
        { "the_tam_tara_deepcroft", "The Tam-Tara Deepcroft",
            "BGM_Dungeon_Gri_01", nil, "BGM_Battle_Dungeon_01", "BGM_Boss_01" },
        { "copperbell_mines", "Copperbell Mines", "BGM_Dungeon_Uru_01", nil, "BGM_Battle_Dungeon_01", "BGM_Boss_01" },
        { "sastasha", "Sastasha", "BGM_Dungeon_Lim_01", nil, "BGM_Battle_Dungeon_01", "BGM_Boss_01" },
        { "the_aurum_vale", "The Aurum Vale", "BGM_Dungeon_Ish_03", nil, "BGM_Battle_Dungeon_02", "BGM_Boss_01" },
        { "haukke_manor", "Haukke Manor", "BGM_Dungeon_Gri_02", nil, "BGM_Battle_Dungeon_02", "BGM_Boss_01" },
        { "halatali", "Halatali", "BGM_Dungeon_Uru_02", nil, "BGM_Battle_Dungeon_01", "BGM_Boss_01" },
        { "brayfloxs_longstop", "Brayflox's Longstop",
            "BGM_Dungeon_Lim_02", nil, "BGM_Battle_Dungeon_02", "BGM_Boss_01" },
        { "the_sunken_temple_of_qarn", "The Sunken Temple of Qarn",
            "BGM_Dungeon_Uru_03", nil, "BGM_Battle_Dungeon_02", "BGM_Boss_01" },
        { "the_wanderers_palace", "The Wanderer's Palace",
            "BGM_Dungeon_Lim_03", nil, "BGM_Battle_Dungeon_02", "BGM_Boss_01" },
        { "the_stone_vigil", "The Stone Vigil", "BGM_Dungeon_Ish_01", nil, "BGM_Battle_Dungeon_02", "BGM_Boss_01" },
        { "cutters_cry", "Cutter's Cry", "BGM_Dungeon_Uru_04", nil, "BGM_Battle_Dungeon_02", "BGM_Boss_01" },
        { "dzemael_darkhold", "Dzemael Darkhold", "BGM_Dungeon_Ish_02", nil, "BGM_Battle_Dungeon_02", "BGM_Boss_01" },
        { "amdapor_keep", "Amdapor Keep", "BGM_Dungeon_Gri_04", nil, "BGM_Battle_Dungeon_02", "BGM_Boss_01" },
        { "castrum_meridianum", "Castrum Meridianum", "BGM_Con_Teikoku_01", nil, nil, "BGM_Con_Teikoku_Boss" },
        { "the_praetorium", "The Praetorium", "BGM_Con_Teikoku_02", nil, nil, "BGM_Con_Teikoku_Boss" },
        { "pharos_sirius", "Pharos Sirius", "BGM_Dungeon_Lim_04", nil, "BGM_Dungeon_Lim_04", "BGM_Boss_01" },
        { "copperbell_mines_hard", "Copperbell Mines (Hard)", "BGM_Rade_01", nil, nil, "BGM_Boss_01" },
        { "halatali_hard", "Halatali (Hard)", "BGM_Dungeon_Uru_05", nil, "BGM_Dungeon_Uru_05", "BGM_Boss_01" },
        { "the_lost_city_of_amdapor", "The Lost City of Amdapor",
            "BGM_Dungeon_Gri_05", nil, "BGM_Dungeon_Gri_05", "BGM_Boss_01" },
        { "hullbreaker_isle", "Hullbreaker Isle", "BGM_Dungeon_Lim_06", nil, nil, "BGM_Boss_01" },
        { "the_tam_tara_deepcroft_hard", "The Tam-Tara Deepcroft (Hard)",
            "BGM_Dungeon_Gri_07", nil, nil, "BGM_Boss_01" },
        { "the_sunken_temple_of_qarn_hard", "The Sunken Temple of Qarn (Hard)",
            "BGM_Dungeon_Uru_07", nil, nil, "BGM_Boss_01" },
        { "snowcloak", "Snowcloak", "BGM_Dungeon_Ish_04", nil, nil, "BGM_Boss_01" },
        { "sastasha_hard", "Sastasha (Hard)", "BGM_Dungeon_Lim_07", nil, nil, "BGM_Boss_01" },
        { "amdapor_keep_hard", "Amdapor Keep (Hard)", "BGM_Dungeon_Gri_08", nil, nil, "BGM_Boss_01" },
        { "the_wanderers_palace_hard", "The Wanderer's Palace (Hard)", "BGM_Dungeon_Lim_08", nil, nil, "BGM_Boss_01" },
        { "the_keeper_of_the_lake", "The Keeper of the Lake", "BGM_Dungeon_Mor_01", nil, nil, "BGM_Boss_01" },
    },
    {
        group = "Dungeons: Heavensward",
        { "the_great_gubal_library", "The Great Gubal Library",
            "BGM_EX1_Dungeon_DravaniaL_01", nil, nil, "BGM_EX1_Boss_01" },
        { "neverreap", "Neverreap", "BGM_EX1_Dungeon_Abaracia_01", nil, nil, "BGM_EX1_Boss_01" },
        { "the_fractal_continuum", "The Fractal Continuum", "BGM_EX1_Dungeon_MagicC_02", nil, nil, "BGM_EX1_Boss_01" },
        { "the_dusk_vigil", "The Dusk Vigil", "BGM_EX1_Dungeon_IshSebu_01", nil, nil, "BGM_EX1_Boss_01" },
        { "sohm_al", "Sohm Al", "BGM_EX1_Dungeon_DravaniaH_01", nil, nil, "BGM_EX1_Boss_01" },
        { "the_aetherochemical_research_facility", "The Aetherochemical Research Facility",
            "BGM_EX1_Dungeon_MagicC_01", nil, nil, "BGM_EX1_Boss_01" },
        { "the_aery", "The Aery", "BGM_EX1_Dungeon_DravaniaC_01", nil, nil, "BGM_EX1_Boss_01" },
        { "pharos_sirius_hard", "Pharos Sirius (Hard)",
            "BGM_EX1_Dungeon_Sirius_Lighthouse", nil, nil, "BGM_EX1_Boss_01" },
        { "saint_mociannes_arboretum", "Saint Mocianne's Arboretum",
            "BGM_EX1_Dungeon_botanical_gardens", nil, nil, "BGM_EX1_Boss_01" },
        { "the_lost_city_of_amdapor_hard", "The Lost City of Amdapor (Hard)",
            "BGM_EX1_Dungeon_Komuda2", nil, nil, "BGM_EX1_Boss_01" },
        { "the_antitower", "The Antitower", "BGM_EX1_Dungeon_DravaniaL_02", nil, nil, "BGM_EX1_Boss_01" },
        { "sohr_khai", "Sohr Khai", "BGM_EX1_Dungeon_DravaniaC_02", nil, nil, "BGM_EX1_Boss_01" },
        { "hullbreaker_isle_hard", "Hullbreaker Isle (Hard)",
            "BGM_EX1_Dungeon_Hullbreaker_Hard", nil, nil, "BGM_EX1_Boss_01" },
        { "xelphatol", "Xelphatol", "BGM_EX1_Dungeon_Xelphatol", nil, nil, "BGM_EX1_Boss_01" },
        { "the_great_gubal_library_hard", "The Great Gubal Library (Hard)",
            "BGM_EX1_Dungeon_DravaniaL_04", nil, nil, "BGM_EX1_Boss_01" },
        { "baelsars_wall", "Baelsar's Wall", "BGM_EX1_Dungeon_Gri_09", nil, nil, "BGM_EX1_Boss_01" },
        { "sohm_al_hard", "Sohm Al (Hard)", "BGM_EX1_Dungeon_DravaniaH_02", nil, nil, "BGM_EX1_Boss_01" },
    },
    {
        group = "Dungeons: Stormblood",
        { "shisui_of_the_violet_tides", "Shisui of the Violet Tides",
            "BGM_EX2_Dan_D02", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "the_temple_of_the_fist", "The Temple of the Fist", "BGM_EX2_Dan_D07", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "the_sirensong_sea", "The Sirensong Sea", "BGM_EX2_Dan_D01", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "bardams_mettle", "Bardam's Mettle", "BGM_EX2_Dan_D03", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "doma_castle", "Doma Castle", "BGM_EX2_Dan_D04", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "castrum_abania", "Castrum Abania", "BGM_EX2_Dan_D05", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "ala_mhigo", "Ala Mhigo", "BGM_EX2_Dan_D06", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "kugane_castle", "Kugane Castle", "BGM_EX2_Dan_D08", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "the_drowned_city_of_skalla", "The Drowned City of Skalla",
            "BGM_EX2_Dan_D09", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "hells_lid", "Hells' Lid", "BGM_EX2_Dan_D10", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "the_fractal_continuum_hard", "The Fractal Continuum (Hard)",
            "BGM_EX2_Dan_D11", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "the_swallows_compass", "The Swallow's Compass", "BGM_EX2_Dan_D12", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "saint_mociannes_arboretum_hard", "Saint Mocianne's Arboretum (Hard)",
            "BGM_EX2_Dan_D14", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "the_burn", "The Burn", "BGM_EX2_Dan_D13", nil, nil, "BGM_EX2_Boss_Battle_01" },
        { "the_ghimlyt_dark", "The Ghimlyt Dark", "BGM_EX2_Dan_D15", nil, nil, "BGM_EX2_Boss_Battle_01" },
    },
    {
        group = "Dungeons: Shadowbringers",
        { "dohn_mheg", "Dohn Mheg", "BGM_EX3_Dan_D02", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "the_qitana_ravel", "The Qitana Ravel", "BGM_EX3_Dan_D03", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "amaurot", "Amaurot", "BGM_EX3_Dan_D06", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "the_twinning", "The Twinning", "BGM_EX3_Dan_D08", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "malikahs_well", "Malikah's Well", "BGM_EX3_Dan_D04", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "mt_gulg", "Mt. Gulg", "BGM_EX3_Dan_D05", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "akadaemia_anyder", "Akadaemia Anyder", "BGM_EX3_Dan_D07", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "holminster_switch", "Holminster Switch", "BGM_EX3_Dan_D01", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "the_grand_cosmos", "The Grand Cosmos", "BGM_EX3_Dan_D09", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "anamnesis_anyder", "Anamnesis Anyder", "BGM_EX3_Dan_D10", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "the_heroes_gauntlet", "The Heroes' Gauntlet", "BGM_EX3_Dan_D11", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "matoyas_relict", "Matoya's Relict", "BGM_EX3_Dan_D12", nil, nil, "BGM_EX3_Boss_Battle01" },
        { "paglthan", "Paglth'an", "BGM_EX3_Dan_D13", nil, nil, "BGM_EX3_Boss_Battle01" },
    },
    {
        group = "Trials: A Realm Reborn",
        { "the_bowl_of_embers", "The Bowl of Embers", "BGM_Ban_Ifrit", nil, "BGM_Ban_Ifrit" },
        { "the_navel", "The Navel", "BGM_Ban_Titan_pre1", nil, "BGM_Ban_Titan_pre1" },
        { "the_howling_eye", "The Howling Eye", "BGM_Ban_Garuda", nil, "BGM_Ban_Garuda" },
        { "thornmarch_hard", "Thornmarch (Hard)", "BGM_Ban_Moogle_Nomal", nil, "BGM_Ban_Moogle_Nomal" },
        { "the_minstrels_ballad_ultimas_bane", "The Minstrel's Ballad: Ultima's Bane",
            "BGM_Con_Altima", nil, "BGM_Con_Altima" },
        { "the_whorleater_hard", "The Whorleater (Hard)", "BGM_Ban_Leviathan1", nil, "BGM_Ban_Leviathan1" },
        { "a_relic_reborn_the_chimera", "A Relic Reborn: the Chimera", "BGM_Boss_01", nil, "BGM_Boss_01" },
        { "battle_on_the_big_bridge", "Battle on the Big Bridge",
            "BGM_Event_ClashOnTheBigBridge", nil, "BGM_Event_ClashOnTheBigBridge" },
        { "the_striking_tree_hard", "The Striking Tree (Hard)", "BGM_Ban_Ramuh", nil, "BGM_Ban_Ramuh" },
        { "the_akh_afah_amphitheatre_hard", "The Akh Afah Amphitheatre (Hard)",
            "BGM_Ban_Shiva1", nil, "BGM_Ban_Shiva1" },
        { "the_dragons_neck", "The Dragon's Neck", "BGM_Event_Orthros", nil, "BGM_Event_Orthros" },
        { "urths_fount", "Urth's Fount", "BGM_Ban_Odin", nil, "BGM_Ban_Odin" },
        { "the_chrysalis", "The Chrysalis", "BGM_Con_Ascian", nil, "BGM_Con_Ascian" },
        { "battle_in_the_big_keep", "Battle in the Big Keep", "BGM_Event_Enkidu", nil, "BGM_Event_Enkidu" },
    },
    {
        group = "Trials: Heavensward",
        { "thok_ast_thok_hard", "Thok ast Thok (Hard)", "BGM_EX1_Ban_Ravana_01", nil, "BGM_EX1_Ban_Ravana_01" },
        { "the_limitless_blue_hard", "The Limitless Blue (Hard)",
            "BGM_EX1_Ban_Bismark_01", nil, "BGM_EX1_Ban_Bismark_01" },
        { "the_singularity_reactor", "The Singularity Reactor", "BGM_EX1_Boss02", nil, "BGM_EX1_Boss02" },
        { "the_minstrels_ballad_thordans_reign", "The Minstrel's Ballad: Thordan's Reign",
            "BGM_EX1_Boss03", nil, "BGM_EX1_Boss03" },
        { "containment_bay_s1t7", "Containment Bay S1T7", "BGM_EX1_Ban_Sephiroth01", nil, "BGM_EX1_Ban_Sephiroth01" },
        { "the_final_steps_of_faith", "The Final Steps of Faith",
            "BGM_EX1_Ban_Nidhogg_01", nil, "BGM_EX1_Ban_Nidhogg_01" },
    },
    {
        group = "Trials: Stormblood",
        { "the_royal_menagerie", "The Royal Menagerie", "BGM_EX2_Ban_03_1", nil, "BGM_EX2_Ban_03_1" },
        { "the_pool_of_tribute", "The Pool of Tribute", "BGM_EX2_Ban_01", nil, "BGM_EX2_Ban_01" },
        { "emanation", "Emanation", "BGM_EX2_Ban_02", nil, "BGM_EX2_Ban_02" },
        { "the_jade_stoa", "The Jade Stoa", "BGM_EX2_Ban_11", nil, "BGM_EX2_Ban_11" },
        { "the_great_hunt", "The Great Hunt", "BGM_EX2_Ban_14", nil, "BGM_EX2_Ban_14" },
        { "castrum_fluminis", "Castrum Fluminis", "BGM_EX2_Ban_16", nil, "BGM_EX2_Ban_16" },
        { "kugane_ohashi", "Kugane Ohashi", "BGM_EX2_Boss_Battle_01", nil, "BGM_EX2_Boss_Battle_01" },
    },
    {
        group = "Trials: Shadowbringers",
        { "the_dancing_plague", "The Dancing Plague", "BGM_EX3_Ban_01", nil, "BGM_EX3_Ban_01" },
        { "the_crown_of_the_immaculate", "The Crown of the Immaculate", "BGM_EX3_Ban_02", nil, "BGM_EX3_Ban_02" },
        { "the_dying_gasp", "The Dying Gasp", "BGM_EX3_Ban_03", nil, "BGM_EX3_Ban_03" },
        { "cinder_drift", "Cinder Drift", "BGM_EX3_Ban_09", nil, "BGM_EX3_Ban_09" },
        { "memoria_misera_extreme", "Memoria Misera (Extreme)", "BGM_EX3_Boss_Battle01", nil, "BGM_EX3_Boss_Battle01" },
        { "the_seat_of_sacrifice", "The Seat of Sacrifice", "BGM_EX3_Ban_11", nil, "BGM_EX3_Ban_11" },
        { "the_cloud_deck", "The Cloud Deck", "BGM_EX3_Ban_15", nil, "BGM_EX3_Ban_15" },
    },
    {
        group = "Raids: A Realm Reborn",
        { "the_labyrinth_of_the_ancients", "The Labyrinth of the Ancients",
            "BGM_Con_CrystalTower_01", nil, nil, "BGM_Con_CrystalTower_Boss_01" },
        { "the_binding_coil_of_bahamut_turn_1", "The Binding Coil of Bahamut - Turn 1",
            "BGM_Con_Bahamut", nil, "BGM_Con_Bahamut" },
        { "the_binding_coil_of_bahamut_turn_2", "The Binding Coil of Bahamut - Turn 2",
            "BGM_Con_Bahamut_Boss", nil, "BGM_Con_Bahamut_Boss" },
        { "the_second_coil_of_bahamut_turn_1", "The Second Coil of Bahamut - Turn 1",
            "BGM_Con_Bahamut_v2", nil, "BGM_Con_Bahamut_v2" },
        { "the_second_coil_of_bahamut_turn_4", "The Second Coil of Bahamut - Turn 4",
            "BGM_Con_Neal", nil, "BGM_Con_Neal" },
        { "syrcus_tower", "Syrcus Tower", "BGM_Con_CrystalTower_02", nil, nil, "BGM_Con_CrystalTower_Boss_02" },
        { "the_final_coil_of_bahamut_turn_3", "The Final Coil of Bahamut - Turn 3",
            "BGM_Con_Bahamut_Bigboss1", nil, "BGM_Con_Bahamut_Bigboss1" },
        { "the_final_coil_of_bahamut_turn_4", "The Final Coil of Bahamut - Turn 4",
            "BGM_Con_Bahamut_Bigboss0", nil, "BGM_Con_Bahamut_Bigboss0" },
        { "the_world_of_darkness", "The World of Darkness",
            "BGM_Con_CrystalTower_03", nil, nil, "BGM_Con_CrystalTower_Boss_03" },
    },
    {
        group = "Raids: Heavensward",
        { "alexander_the_fist_of_the_father", "Alexander - The Fist of the Father",
            "BGM_EX1_Alex01", nil, "BGM_EX1_Alex01" },
        { "alexander_the_burden_of_the_father", "Alexander - The Burden of the Father",
            "BGM_EX1_Alex03", nil, "BGM_EX1_Alex03" },
        { "the_void_ark", "The Void Ark", "BGM_EX1_Makosen_Nomal", nil, "BGM_EX1_Makosen_Nomal" },
        { "alexander_the_cuff_of_the_son_savage", "Alexander - The Cuff of the Son (Savage)",
            "BGM_EX1_Alex02", nil, "BGM_EX1_Alex02" },
        { "the_weeping_city_of_mhach", "The Weeping City of Mhach",
            "BGM_EX1_Makosen_Nomal02", nil, "BGM_EX1_Makosen_Nomal02" },
        { "alexander_the_soul_of_the_creator", "Alexander - The Soul of the Creator",
            "BGM_EX1_Alex07", nil, "BGM_EX1_Alex07" },
        { "alexander_the_heart_of_the_creator_savage", "Alexander - The Heart of the Creator (Savage)",
            "BGM_EX1_Alex06", nil, "BGM_EX1_Alex06" },
        { "dun_scaith", "Dun Scaith", "BGM_EX1_Makosen_Field01", nil, "BGM_EX1_Makosen_Field01" },
    },
    {
        group = "Raids: Stormblood",
        { "deltascape_v1_0", "Deltascape V1.0", "BGM_EX2_Omega_02", nil, "BGM_EX2_Omega_02" },
        { "deltascape_v4_0", "Deltascape V4.0", "BGM_EX2_Omega_03", nil, "BGM_EX2_Omega_03" },
        { "the_royal_city_of_rabanastre", "The Royal City of Rabanastre", "BGM_EX2_Rti_01", nil, "BGM_EX2_Rti_01" },
        { "sigmascape_v1_0", "Sigmascape V1.0", "BGM_EX2_Sigma_02", nil, "BGM_EX2_Sigma_02" },
        { "the_weapons_refrain_ultimate", "The Weapon's Refrain (Ultimate)", "BGM_EX2_Ban_19", nil, "BGM_EX2_Ban_19" },
        { "the_ridorana_lighthouse", "The Ridorana Lighthouse", "BGM_EX2_Rti_13", nil, "BGM_EX2_Rti_13" },
        { "alphascape_v1_0", "Alphascape V1.0", "BGM_EX2_alpha_01", nil, "BGM_EX2_alpha_01" },
        { "alphascape_v2_0", "Alphascape V2.0", "BGM_Dungeon_Mor_02", nil, "BGM_Dungeon_Mor_02" },
        { "alphascape_v3_0", "Alphascape V3.0", "BGM_EX2_alpha_02", nil, "BGM_EX2_alpha_02" },
        { "alphascape_v4_0", "Alphascape V4.0", "BGM_EX2_alpha_03", nil, "BGM_EX2_alpha_03" },
        { "the_orbonne_monastery", "The Orbonne Monastery", "BGM_EX2_Rti_26", nil, "BGM_EX2_Rti_26" },
    },
    {
        group = "Raids: Shadowbringers",
        { "edens_gate_resurrection", "Eden's Gate: Resurrection", "BGM_EX3_Raid_02", nil, "BGM_EX3_Raid_02" },
        { "edens_gate_inundation", "Eden's Gate: Inundation", "BGM_EX3_Raid_04", nil, "BGM_EX3_Raid_04" },
        { "edens_gate_sepulture", "Eden's Gate: Sepulture", "BGM_EX3_Raid_03", nil, "BGM_EX3_Raid_03" },
        { "the_epic_of_alexander_ultimate", "The Epic of Alexander (Ultimate)",
            "BGM_EX3_Boss_Battle02", nil, "BGM_EX3_Boss_Battle02" },
        { "edens_verse_fulmination", "Eden's Verse: Fulmination", "BGM_EX3_Raid_05", nil, "BGM_EX3_Raid_05" },
        { "edens_verse_furor", "Eden's Verse: Furor", "BGM_EX3_Raid_06", nil, "BGM_EX3_Raid_06" },
        { "edens_promise_litany", "Eden's Promise: Litany", "BGM_EX3_Raid_09", nil, "BGM_EX3_Raid_09" },
        { "edens_promise_anamorphosis", "Eden's Promise: Anamorphosis", "BGM_EX3_Raid_10", nil, "BGM_EX3_Raid_10" },
        { "edens_promise_eternity", "Eden's Promise: Eternity", "BGM_EX3_Raid_11", nil, "BGM_EX3_Raid_11" },
    },
}

music.ZONES = {
    { id = 1438, name = "Teldrassil", music = "central_shroud" },
    { id = 1457, name = "Darnassus", music = "gridania" },
    { id = 1439, name = "Darkshore", music = "kholusia" },
    { id = 1440, name = "Ashenvale", music = "north_shroud" },
    { id = 1450, name = "Moonglade", music = "east_shroud" },
    { id = 1444, name = "Feralas", music = "the_raktika_greatwood" },
    { id = 1449, name = "Un'Goro Crater", music = "yanxia" },
    { id = 2482, name = "Mount Hyjal", music = "the_sea_of_clouds" },
    { id = 2652, name = "Shen'dralas", music = "il_mheg" },
    { id = 1425, name = "The Hinterlands", music = "the_dravanian_hinterlands" },
    { id = 1431, name = "Duskwood", music = "south_shroud" },

    { id = 1429, name = "Elwynn Forest", music = "middle_la_noscea" },
    { id = 1453, name = "Stormwind City", music = "limsa_lominsa" },
    { id = 1436, name = "Westfall", music = "eastern_la_noscea_wineport" },
    { id = 1433, name = "Redridge Mountains", music = "upper_la_noscea" },
    { id = 1437, name = "Wetlands", music = "eastern_la_noscea_raincatcher_gully" },
    { id = 1432, name = "Loch Modan", music = "the_lochs" },
    { id = 1434, name = "Stranglethorn Vale", music = "the_ruby_sea" },
    { id = 1424, name = "Hillsbrad Foothills", music = "the_fringes" },
    { id = 1417, name = "Arathi Highlands", music = "the_dravanian_forelands" },
    { id = 1447, name = "Azshara", music = "eastern_la_noscea" },
    { id = 1412, name = "Mulgore", music = "the_azim_steppe" },
    { id = 1456, name = "Thunder Bluff", music = "gridania" },
    { id = 2548, name = "Riverglades", music = "lower_la_noscea" },
    { id = 2524, name = "Darkspear Islands", music = "the_ruby_sea_onokoro" },
    { id = 2521, name = "Zephras Isle", music = "eastern_la_noscea_bloodshore" },
    { id = 2665, alias = 2521, music = "eastern_la_noscea_bloodshore" },

    { id = 1411, name = "Durotar", music = "central_thanalan" },
    { id = 1454, name = "Orgrimmar", music = "uldah" },
    { id = 1413, name = "The Barrens", music = "the_azim_steppe" },
    { id = 1441, name = "Thousand Needles", music = "outer_la_noscea" },
    { id = 1451, name = "Silithus", music = "amh_araeng" },
    { id = 1442, name = "Stonetalon Mountains", music = "the_peaks" },
    { id = 1418, name = "Badlands", music = "southern_thanalan" },
    { id = 1446, name = "Tanaris", music = "eastern_thanalan" },
    { id = 1427, name = "Searing Gorge", music = "outer_la_noscea_ughamaro_mines" },

    { id = 1426, name = "Dun Morogh", music = "coerthas_central_highlands" },
    { id = 1455, name = "Ironforge", music = "ishgard_foundation" },
    { id = 1452, name = "Winterspring", music = "coerthas_western_highlands" },
    { id = 1416, name = "Alterac Mountains", music = "coerthas_central_highlands_camp_dragonhead" },

    { id = 1420, name = "Tirisfal Glades", music = "mor_dhona_saint_coinachs_find" },
    { id = 1458, name = "Undercity", music = "mor_dhona_revenants_toll" },
    { id = 1421, name = "Silverpine Forest", music = "central_shroud_jadeite_thick" },
    { id = 1422, name = "Western Plaguelands", music = "mor_dhona" },
    { id = 1423, name = "Eastern Plaguelands", music = "the_tempest_amaurot" },
    { id = 1443, name = "Desolace", music = "northern_thanalan_abandoned_amajina_mythril_mine" },
    { id = 1445, name = "Dustwallow Marsh", music = "lakeland" },
    { id = 1448, name = "Felwood", music = "east_shroud_larkscall" },
    { id = 1435, name = "Swamp of Sorrows", music = "south_shroud_camp_tranquil" },
    { id = 1430, name = "Deadwind Pass", music = "azys_lla" },
    { id = 1419, name = "Blasted Lands", music = "mor_dhona_fogfens" },
    { id = 1428, name = "Burning Steppes", music = "northern_thanalan_raubahns_push" },
}

music.KINDS = { party = "the_tam_tara_deepcroft", raid = "the_binding_coil_of_bahamut_turn_1" }

music.DUNGEONS = {
    { id = 389, name = "Ragefire Chasm", music = "copperbell_mines" },
    { id = 36, name = "Deadmines", music = "sastasha" },
    { id = 43, name = "Wailing Caverns", music = "the_tam_tara_deepcroft" },
    { id = 33, name = "Shadowfang Keep", music = "haukke_manor" },
    { id = 34, name = "Stormwind Stockade", music = "the_thousand_maws_of_toto_rak" },
    { id = 48, name = "Blackfathom Deeps", music = "the_sirensong_sea" },
    { id = 90, name = "Gnomeregan", music = "the_aetherochemical_research_facility" },
    { id = 47, name = "Razorfen Kraul", music = "the_aurum_vale" },
    { id = 189, name = "Scarlet Monastery", music = "the_dusk_vigil" },
    { id = 129, name = "Razorfen Downs", music = "amdapor_keep" },
    { id = 70, name = "Uldaman", music = "the_sunken_temple_of_qarn" },
    { id = 209, name = "Zul'Farrak", music = "halatali" },
    { id = 349, name = "Maraudon", music = "dohn_mheg" },
    { id = 109, name = "Sunken Temple", music = "the_drowned_city_of_skalla" },
    { id = 230, name = "Blackrock Depths", music = "the_burn" },
    { id = 229, name = "Blackrock Spire", music = "doma_castle" },
    { id = 429, name = "Dire Maul", music = "the_great_gubal_library" },
    { id = 289, name = "Scholomance", music = "akadaemia_anyder" },
    { id = 329, name = "Stratholme", music = "holminster_switch" },
    { id = 269, name = "Caverns of Time", music = "the_fractal_continuum" },
    { id = 2720, name = "The Searing Basin", music = "mt_gulg" },
    { id = 2784, name = "Demon Fall Canyon", music = "hells_lid" },
    { id = 2806, name = "Shadow Hold", music = "dzemael_darkhold" },
    { id = 2807, name = "Burning of Andorhal", music = "the_ghimlyt_dark" },
    { id = 2817, name = "Starfall Barrow Den", music = "saint_mociannes_arboretum" },
    { id = 2853, name = "Deadwind Pass", music = "the_grand_cosmos" },
    { id = 2875, name = "Karazhan Crypts", music = "the_tam_tara_deepcroft_hard" },
    { id = 2902, name = "The Scarab Dais", music = "the_sunken_temple_of_qarn_hard" },
    { id = 2921, name = "Naxxramas", music = "amaurot" },
    { id = 2959, name = "City of Dalaran", music = "the_antitower" },
    { id = 2998, name = "Excavation Site: Wetlands", music = "cutters_cry" },
    { id = 2999, name = "Ruins of Lordaeron", music = "the_lost_city_of_amdapor" },
    { id = 3065, name = "The Hall of Thanes", music = "the_stone_vigil" },
    { id = 3109, name = "Manor Mistmantle", music = "haukke_manor" },
}

music.RAIDS = {
    { id = 409, name = "Molten Core", music = "the_bowl_of_embers" },
    { id = 249, name = "Onyxia's Lair", music = "the_final_steps_of_faith" },
    { id = 469, name = "Blackwing Lair", music = "the_binding_coil_of_bahamut_turn_1" },
    { id = 309, name = "Zul'Gurub", music = "the_qitana_ravel" },
    { id = 509, name = "Ruins of Ahn'Qiraj", music = "the_labyrinth_of_the_ancients" },
    { id = 531, name = "Ahn'Qiraj Temple", music = "syrcus_tower" },
    { id = 533, name = "Naxxramas", music = "the_world_of_darkness" },
    { id = 169, name = "Emerald Dream", music = "the_dancing_plague" },
    { id = 2789, name = "The Tainted Scar", music = "the_void_ark" },
    { id = 2791, name = "Storm Cliffs", music = "the_striking_tree_hard" },
    { id = 2804, name = "The Crystal Vale", music = "the_akh_afah_amphitheatre_hard" },
    { id = 2832, name = "Nightmare Grove", music = "the_weeping_city_of_mhach" },
    { id = 2856, name = "Scarlet Enclave", music = "the_minstrels_ballad_thordans_reign" },
}

music.zoneById = {}
music.instanceById = {}
music.placeByKey = {}
music.tracks = {}
music.others = {}
music.choices = {
    { value = "game", label = tr("Usual music"), text = tr("The game's own music.") },
    { value = "none", label = tr("Silent"), text = tr("No music.") },
}
music.row = nil
music.clock = nil
music.fighting = false
music.boss = false
music.playing = nil
music.wanted = nil
music.level = 1
music.base = nil
music.fadeOut = 0
music.fadeIn = 0
music.pending = nil
music.pendingAt = 0
music.previewing = nil
music.previewTrack = nil
music.previewPicker = false
music.spoken = nil

local function addTrack(track)
    if track then
        music.tracks[track] = true
    end
end

for _, group in ipairs(music.PLACES) do
    for _, row in ipairs(group) do
        local place = { key = row[1], label = tr(row[2]), day = row[3], night = row[4] or row[3], battle = row[5],
            boss = row[6] or row[5], town = row.town }
        music.placeByKey[place.key] = place
        music.choices[#music.choices + 1] = { value = place.key, label = place.label, group = tr(group.group) }
        addTrack(place.day)
        addTrack(place.night)
        addTrack(place.battle)
        addTrack(place.boss)
    end
end
addTrack(music.MOUNT)
addTrack(music.INN)
addTrack(music.SILENCE)

for _, zone in ipairs(music.ZONES) do
    assert(music.placeByKey[zone.music], zone.music)
    zone.key = "musicZone" .. (zone.alias or zone.id)
    music.zoneById[zone.id] = zone
    if zone.alias then
        zone.name = music.zoneById[zone.alias].name
    else
        zone.name = tr(zone.name)
        xiv.DEFAULTS[zone.key] = zone.music
    end
end
for _, list in ipairs({ music.DUNGEONS, music.RAIDS }) do
    for _, duty in ipairs(list) do
        assert(music.placeByKey[duty.music], duty.music)
        duty.key = "musicDuty" .. duty.id
        duty.name = tr(duty.name)
        music.instanceById[duty.id] = duty
        xiv.DEFAULTS[duty.key] = duty.music
    end
end

function music.installed()
    return type(XIVForeverMusicTracks) == "table" and next(XIVForeverMusicTracks) ~= nil
end

function music.missing()
    local count = 0
    for track in pairs(music.tracks) do
        if not XIVForeverMusicTracks[track] then
            count = count + 1
        end
    end
    return count
end

function music.values()
    return music.choices
end

local function have(track)
    if track and XIVForeverMusicTracks[track] then
        return track
    end
    return nil
end

local function isNight()
    local hour = GetGameTime()
    local from, to = xiv.setting("musicNightFrom"), xiv.setting("musicNightUntil")
    if from <= to then
        return hour >= from and hour < to
    end
    return hour >= from or hour < to
end

local function own(chosen)
    if chosen == "none" then
        return have(music.SILENCE)
    end
    local place = music.placeByKey[chosen]
    return isNight() and have(place.night) or have(place.day)
end

local function other(prefix, id, name, default)
    local key = prefix .. id
    local record = music.others[key]
    if not record then
        record = { id = id, key = key, music = default }
        music.others[key] = record
        xiv.DEFAULTS[key] = default
    end
    record.name = name
    return record
end

local function zone()
    local map = xiv.ask(C_Map.GetBestMapForUnit, "player")
    local found = nil
    for _ = 1, music.MAP_DEPTH do
        if not map then
            break
        end
        local record = music.zoneById[map]
        if record then
            return record
        end
        local info = xiv.ask(C_Map.GetMapInfo, map)
        if type(info) ~= "table" then
            break
        end
        if not found and info.mapType == music.ZONE_MAP then
            found = other("musicZone", map, info.name, "game")
        end
        map = info.parentMapID
    end
    return found
end

function music.place()
    local name, kind, _, _, _, _, _, id = GetInstanceInfo()
    local default = music.KINDS[kind]
    if default then
        return music.instanceById[id] or other("musicDuty", id, name, default), true
    end
    return zone(), false
end

function music.choice(record)
    local value = xiv.db()[record.key]
    if value == "game" or value == "none" or music.placeByKey[value] then
        return value
    end
    return record.music
end

local function placeTrack(place, inside)
    local battle = xiv.setting("musicBattle")
    if music.boss and battle then
        local track = have(place.boss)
        if track then
            return track
        end
    end
    if music.fighting and battle then
        local track = have(place.battle)
        if track then
            return track
        end
    end
    if not inside and xiv.setting("musicMount") and IsMounted() then
        local track = have(music.MOUNT)
        if track then
            return track
        end
    end
    if not inside and not place.town and IsResting() then
        local track = have(music.INN)
        if track then
            return track
        end
    end
    return isNight() and have(place.night) or have(place.day)
end

local function syncRow(record)
    local row = music.row
    if not row or not record or row.key == record.key then
        return
    end
    row.key = record.key
    row.label = record.name
    row.default = record.music
    if xiv.Menu.isOpen() then
        xiv.Menu.render()
    end
end

function music.pick()
    local record, inside = music.place()
    syncRow(record)
    if not music.installed() then
        return nil
    end
    if music.previewing then
        return music.previewTrack
    end
    if not record or not xiv.setting("music") then
        return nil
    end
    local chosen = music.choice(record)
    if chosen == "game" then
        return nil
    end
    if chosen == "none" then
        return have(music.SILENCE)
    end
    return placeTrack(music.placeByKey[chosen], inside)
end

local function setLevel(level)
    music.level = level
    if xiv.Sounds.ducked then
        return
    end
    if level >= 1 then
        if music.base then
            music.base = nil
            xiv.db().musicFading = nil
            xiv.clearTempCVar(music.VOLUME)
        end
        return
    end
    if not music.base then
        music.base = tonumber(xiv.readCVar(music.VOLUME))
        xiv.db().musicFading = true
    end
    xiv.setTempCVar(music.VOLUME, string.format("%.3f", music.base * level))
end

local function switch()
    music.playing = music.wanted
    if music.playing then
        PlayMusic(music.FOLDER .. music.playing .. ".ogg")
    else
        StopMusic()
    end
end

local function settle()
    if music.wanted ~= music.playing then
        switch()
    end
    if music.level < 1 then
        setLevel(1)
    end
end

local function previewDone()
    if music.previewPicker then
        return not xiv.Menu.isOpen() or not xiv.Menu.state.picker
    end
    return not xiv.Menu.isOpen()
end

local fader = CreateFrame("Frame")
music.fader = fader
fader:Hide()

local function startPreview()
    local value = music.pending
    music.pending = nil
    music.previewing = value
    if value == "game" then
        music.previewTrack = nil
    else
        music.previewTrack = own(value)
    end
    music.update(0, 0)
end

fader:SetScript("OnUpdate", function(_, elapsed)
    if (music.pending or music.previewing) and previewDone() then
        music.changed()
    elseif music.pending and GetTime() >= music.pendingAt then
        startPreview()
    end
    if music.spoken and music.spoken.fadeTimer then
        settle()
    end
    if music.wanted ~= music.playing then
        if music.level <= 0 or music.fadeOut <= 0 then
            switch()
            setLevel(music.fadeIn <= 0 and 1 or 0)
        else
            setLevel(math.max(0, music.level - elapsed / music.fadeOut))
        end
        return
    end
    if music.level < 1 then
        setLevel(music.fadeIn <= 0 and 1 or math.min(1, music.level + elapsed / music.fadeIn))
        return
    end
    if not music.previewing and not music.pending then
        fader:Hide()
    end
end)

function music.update(fadeOut, fadeIn)
    if not music.clock and music.installed() then
        music.clock = C_Timer.NewTicker(music.CLOCK, music.refresh)
    end
    local track = music.pick()
    if track ~= music.wanted then
        music.wanted = track
        music.fadeOut = fadeOut
        music.fadeIn = fadeIn
    end
    if music.wanted ~= music.playing or music.level < 1 or music.previewing or music.pending then
        fader:Show()
    end
end

function music.refresh()
    music.update(xiv.setting("musicFade"), music.FADE_IN)
end

function music.changed()
    music.pending = nil
    music.previewing = nil
    music.refresh()
end

function music.preview(value)
    if not music.installed() then
        return
    end
    music.pending = value
    music.pendingAt = GetTime() + music.PREVIEW_DELAY
    music.previewPicker = xiv.Menu.state.picker ~= nil
    fader:Show()
end

local function arrive()
    if xiv.db().musicFading and not music.base then
        xiv.db().musicFading = nil
        xiv.clearTempCVar(music.VOLUME)
    end
    music.update(0, music.FADE_IN)
end

local function fightStarts()
    music.fighting = true
    music.update(music.QUICK_FADE, 0)
end

local function fightEnds()
    music.fighting = false
    music.boss = false
    music.refresh()
end

local function bossStarts()
    music.boss = true
    music.update(music.QUICK_FADE, 0)
end

local function bossEnds()
    music.boss = false
    music.refresh()
end

local function settleBefore(volumes, name)
    local original = volumes[name]
    volumes[name] = function(...)
        settle()
        return original(...)
    end
end

local function shareWithSpoken()
    local env = rawget(_G, "SpokenEnv")
    local volumes = type(env) == "table" and rawget(env, "OtherSounds")
    if type(volumes) ~= "table" or type(volumes.Lower) ~= "function" or type(volumes.FadeTo) ~= "function"
        or type(volumes.Restore) ~= "function" then
        return
    end
    music.spoken = volumes
    settleBefore(volumes, "Lower")
    settleBefore(volumes, "FadeTo")
    settleBefore(volumes, "Restore")
end

xiv.on("PLAYER_LOGIN", shareWithSpoken)
xiv.on("PLAYER_ENTERING_WORLD", arrive)
xiv.on("ZONE_CHANGED_NEW_AREA", music.refresh)
xiv.on("ZONE_CHANGED", music.refresh)
xiv.on("ZONE_CHANGED_INDOORS", music.refresh)
xiv.on("PLAYER_UPDATE_RESTING", music.refresh)
xiv.on("PLAYER_MOUNT_DISPLAY_CHANGED", music.refresh)
xiv.on("PLAYER_REGEN_DISABLED", fightStarts)
xiv.on("PLAYER_REGEN_ENABLED", fightEnds)
xiv.on("ENCOUNTER_START", bossStarts)
xiv.on("ENCOUNTER_END", bossEnds)
