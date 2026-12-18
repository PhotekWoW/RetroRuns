-------------------------------------------------------------------------------
-- RetroRuns Data -- Dragon Soul
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Cataclysm, Patch 4.3.0  |  instanceID: 967  |  journalInstanceID: 187
-------------------------------------------------------------------------------

RetroRuns_Data = RetroRuns_Data or {}

RetroRuns_Data[967] = {
    instanceID        = 967,
    journalInstanceID = 187,
    name              = "Dragon Soul",
    expansion         = "Cataclysm",
    patch             = "4.3.0",

    exitNote = "Jump off the back of the platform to die and respawn at the entrance.",
    minExitNote = "Jump off Platform",

    -- Dragon Soul introduced Raid Finder. Normal and Heroic share one
    -- weekly lockout, with 10 and 25 dropping the same loot and folding
    -- together; Raid Finder stands alone. This tells the difficulty
    -- engine to fold that way instead of the independent scheme.
    difficultyModel   = "sharedLfr",

    entrance = {
        mapID = 75,
        x     = 0.6190,
        y     = 0.2720,
    },

    -- mapID -> world-map dropdown label.
    maps = {
        [409] = "Dragon Soul",
        [410] = "Maw of Go'rath",
        [411] = "Maw of Shu'ma",
        [412] = "Eye of Eternity",
        [413] = "Skyfire Airship",
        [414] = "Spine of Deathwing",
        [415] = "The Maelstrom",
    },

    tierSets = {
        tokenSources = {
            [78862] = { 1, 2, 3, 4, 5, 6 },  -- Chest of the Corrupted Vanquisher
            [78863] = { 1, 2, 3, 4, 5, 6 },  -- Chest of the Corrupted Conqueror
            [78864] = { 1, 2, 3, 4, 5, 6 },  -- Chest of the Corrupted Protector
            [78865] = { 1, 2, 3, 4, 5, 6 },  -- Gauntlets of the Corrupted Vanquisher
            [78866] = { 1, 2, 3, 4, 5, 6 },  -- Gauntlets of the Corrupted Conqueror
            [78867] = { 1, 2, 3, 4, 5, 6 },  -- Gauntlets of the Corrupted Protector
            [78868] = { 1, 2, 3, 4, 5, 6 },  -- Crown of the Corrupted Vanquisher
            [78869] = { 1, 2, 3, 4, 5, 6 },  -- Crown of the Corrupted Conqueror
            [78870] = { 1, 2, 3, 4, 5, 6 },  -- Crown of the Corrupted Protector
            [78871] = { 1, 2, 3, 4, 5, 6 },  -- Leggings of the Corrupted Vanquisher
            [78872] = { 1, 2, 3, 4, 5, 6 },  -- Leggings of the Corrupted Conqueror
            [78873] = { 1, 2, 3, 4, 5, 6 },  -- Leggings of the Corrupted Protector
            [78874] = { 1, 2, 3, 4, 5, 6 },  -- Shoulders of the Corrupted Vanquisher
            [78875] = { 1, 2, 3, 4, 5, 6 },  -- Shoulders of the Corrupted Conqueror
            [78876] = { 1, 2, 3, 4, 5, 6 },  -- Shoulders of the Corrupted Protector
            [78173] = 2,  -- Gauntlets of the Corrupted Vanquisher
            [78178] = 2,  -- Gauntlets of the Corrupted Protector
            [78183] = 2,  -- Gauntlets of the Corrupted Conqueror
            [78853] = 2,  -- Gauntlets of the Corrupted Conqueror
            [78854] = 2,  -- Gauntlets of the Corrupted Protector
            [78855] = 2,  -- Gauntlets of the Corrupted Vanquisher
            [78171] = 3,  -- Leggings of the Corrupted Vanquisher
            [78176] = 3,  -- Leggings of the Corrupted Protector
            [78181] = 3,  -- Leggings of the Corrupted Conqueror
            [78856] = 3,  -- Leggings of the Corrupted Conqueror
            [78857] = 3,  -- Leggings of the Corrupted Protector
            [78858] = 3,  -- Leggings of the Corrupted Vanquisher
            [78170] = 4,  -- Shoulders of the Corrupted Vanquisher
            [78175] = 4,  -- Shoulders of the Corrupted Protector
            [78180] = 4,  -- Shoulders of the Corrupted Conqueror
            [78859] = 4,  -- Shoulders of the Corrupted Conqueror
            [78860] = 4,  -- Shoulders of the Corrupted Protector
            [78861] = 4,  -- Shoulders of the Corrupted Vanquisher
            [78174] = 5,  -- Chest of the Corrupted Vanquisher
            [78179] = 5,  -- Chest of the Corrupted Protector
            [78184] = 5,  -- Chest of the Corrupted Conqueror
            [78847] = 5,  -- Chest of the Corrupted Conqueror
            [78848] = 5,  -- Chest of the Corrupted Protector
            [78849] = 5,  -- Chest of the Corrupted Vanquisher
            [78172] = 6,  -- Crown of the Corrupted Vanquisher
            [78177] = 6,  -- Crown of the Corrupted Protector
            [78182] = 6,  -- Crown of the Corrupted Conqueror
            [78850] = 6,  -- Crown of the Corrupted Conqueror
            [78851] = 6,  -- Crown of the Corrupted Protector
            [78852] = 6,  -- Crown of the Corrupted Vanquisher
        },
    },

    gloryMeta = {
        id   = 6169,
        name = "Glory of the Dragon Soul Raider",
        rewardItemID       = 77068,
        rewardMountSpellID = 107844,
        rewardName         = "Reins of the Twilight Harbinger",
    },


    -- Trash drops. The Encounter Journal indexes boss loot only,
    -- so these carry no journal rows and belong to no encounter.
    trashLoot = {
        { id = 77938, slot = "Held In Off-hand", name = "Dragonfire Orb", sources = { [14]=39511, [15]=39511 }, bind = "BoP" },
        { id = 77192, slot = "Ranged", name = "Ruinblaster Shotgun", sources = { [14]=38927, [15]=38927 }, bind = "BoP" },
        { id = 78886, slot = "Waist", name = "Belt of Ghostly Graces", sources = { [14]=40189, [15]=40189 }, bind = "BoE" },
        { id = 78885, slot = "Waist", name = "Dragoncarver Belt", sources = { [14]=40188, [15]=40188 }, bind = "BoE" },
        { id = 78884, slot = "Waist", name = "Girdle of Fungal Dreams", sources = { [14]=40187, [15]=40187 }, bind = "BoE" },
        { id = 78887, slot = "Waist", name = "Girdle of Soulful Mending", sources = { [14]=40190, [15]=40190 }, bind = "BoE" },
        { id = 78882, slot = "Waist", name = "Nightblind Cinch", sources = { [14]=40186, [15]=40186 }, bind = "BoE" },
        { id = 78879, slot = "Waist", name = "Sash of Relentless Truth", sources = { [14]=40185, [15]=40185 }, bind = "BoE" },
        { id = 78888, slot = "Waist", name = "Waistguard of Bleeding Bone", sources = { [14]=40191, [15]=40191 }, bind = "BoE" },
        { id = 78889, slot = "Waist", name = "Waistplate of the Desecrated Future", sources = { [14]=40192, [15]=40192 }, bind = "BoE" },
        { id = 78878, slot = "Weapon", name = "Spine of the Thousand Cuts", sources = { [14]=40184, [15]=40184 }, bind = "BoP" },
    },
    bosses = {
        {
            index              = 1,
            name               = "Morchok",
            journalEncounterID = 311,
            dungeonEncounterID = 1292,
            tierNote           = "On LFR Difficulty, this boss can also drop any LFR token for any gear slot.",
            aliases            = {},
            achievements       = {
                { id = 6174, name = "Don't Stand So Close to Me", meta = true, soloable = "yes" },
                { id = 6109, name = "Heroic: Morchok", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 77263, slot = "Chest", name = "Robe of Glowing Stone", sources = { [17]=39764, [14]=38976, [15]=39749 } },
                { id = 77265, slot = "Feet", name = "Pillarfoot Greaves", sources = { [17]=39769, [14]=38977, [15]=39746 } },
                { id = 77269, slot = "Hands", name = "Sporebeard Gauntlets", sources = { [17]=39760, [14]=38981, [15]=39747 } },
                { id = 77268, slot = "Shoulder", name = "Brackenshell Shoulderplates", sources = { [17]=39762, [14]=38980, [15]=39751 } },
                { id = 77267, slot = "Shoulder", name = "Mosswrought Shoulderguards", sources = { [17]=39765, [14]=38979, [15]=39750 } },
                { id = 77271, slot = "Shoulder", name = "Underdweller's Spaulders", sources = { [17]=39759, [14]=38983, [15]=39752 } },
                { id = 77266, slot = "Waist", name = "Girdle of Shattered Stone", sources = { [17]=39768, [14]=38978, [15]=39754 } },
                { id = 77212, slot = "Weapon", name = "Hand of Morchok", sources = { [17]=39763, [14]=38932, [15]=39755 } },
                { id = 77214, slot = "Weapon", name = "Vagaries of Time", sources = { [17]=39766, [14]=38934, [15]=39748 } },
                { id = 77261, slot = "Wrist", name = "Mycosynth Wristguards", sources = { [17]=39767, [14]=38975, [15]=39756 } },
                { id = 77270, slot = "Wrist", name = "Rockhide Bracers", sources = { [17]=39761, [14]=38982, [15]=39757 } },
            },
        },
        {
            index              = 2,
            name               = "Warlord Zon'ozz",
            journalEncounterID = 324,
            dungeonEncounterID = 1294,
            tierNote           = "On LFR Difficulty, this boss can also drop any LFR token for any gear slot.",
            aliases            = { "Warlord Zon'ozz (lockout)" },
            achievements       = {
                { id = 6128, name = "Ping Pong Champion", meta = true, soloable = "yes" },
                { id = 6110, name = "Heroic: Warlord Zon'ozz", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 77259, slot = "Feet", name = "Treads of Crushed Flesh", sources = { [17]=39779, [14]=38973, [15]=39772 } },
                { id = 77216, slot = "Ranged", name = "Finger of Zon'ozz", sources = { [17]=39782, [14]=38936, [15]=39775 } },
                { id = 77215, slot = "Ranged", name = "Horrifying Horn Arbalest", sources = { [17]=39777, [14]=38935, [15]=39770 } },
                { id = 77260, slot = "Waist", name = "Belt of Flayed Skin", sources = { [17]=39778, [14]=38974, [15]=39771 } },
                { id = 77255, slot = "Waist", name = "Cord of the Slain Champion", sources = { [17]=39781, [14]=38969, [15]=39774 } },
                { id = 77258, slot = "Wrist", name = "Graveheart Bracers", sources = { [17]=39780, [14]=38972, [15]=39773 } },
                { id = 77257, slot = "Wrist", name = "Grotesquely Writhing Bracers", sources = { [17]=39783, [14]=38971, [15]=39776 } },
                { id = 78763, slot = "Hands", name = "Colossal Dragonplate Gauntlets", sources = { [17]=38816, [14]=40100, [15]=40005 }, classes = { 1 } },
                { id = 78764, slot = "Hands", name = "Colossal Dragonplate Handguards", sources = { [17]=38820, [14]=40101, [15]=40006 }, classes = { 1 } },
                { id = 78768, slot = "Hands", name = "Gloves of Radiant Glory", sources = { [17]=38673, [14]=40105, [15]=40010 }, classes = { 2 } },
                { id = 78770, slot = "Hands", name = "Gauntlets of Radiant Glory", sources = { [17]=38743, [14]=40107, [15]=40012 }, classes = { 2 } },
                { id = 78772, slot = "Hands", name = "Handguards of Radiant Glory", sources = { [17]=38825, [14]=40109, [15]=40014 }, classes = { 2 } },
                { id = 78769, slot = "Hands", name = "Wyrmstalker's Gloves", sources = { [17]=38850, [14]=40106, [15]=40011 }, classes = { 3 } },
                { id = 78774, slot = "Hands", name = "Blackfang Battleweave Gloves", sources = { [17]=38845, [14]=40111, [15]=40016 }, classes = { 4 } },
                { id = 78777, slot = "Hands", name = "Gloves of Dying Light", sources = { [17]=38569, [14]=40114, [15]=40019 }, classes = { 5 } },
                { id = 78778, slot = "Hands", name = "Handwraps of Dying Light", sources = { [17]=38571, [14]=40115, [15]=40020 }, classes = { 5 } },
                { id = 78765, slot = "Hands", name = "Necrotic Boneplate Gauntlets", sources = { [17]=38806, [14]=40102, [15]=40007 }, classes = { 6 } },
                { id = 78773, slot = "Hands", name = "Necrotic Boneplate Handguards", sources = { [17]=38830, [14]=40110, [15]=40015 }, classes = { 6 } },
                { id = 78767, slot = "Hands", name = "Spiritwalker's Handwraps", sources = { [17]=38668, [14]=40104, [15]=40009 }, classes = { 7 } },
                { id = 78761, slot = "Hands", name = "Spiritwalker's Gloves", sources = { [17]=38857, [14]=40098, [15]=40003 }, classes = { 7 } },
                { id = 78762, slot = "Hands", name = "Spiritwalker's Grips", sources = { [17]=38860, [14]=40099, [15]=40004 }, classes = { 7 } },
                { id = 78766, slot = "Hands", name = "Time Lord's Gloves", sources = { [17]=38462, [14]=40103, [15]=40008 }, classes = { 8 } },
                { id = 78776, slot = "Hands", name = "Gloves of the Faceless Shroud", sources = { [17]=38564, [14]=40113, [15]=40018 }, classes = { 9 } },
                { id = 78775, slot = "Hands", name = "Deep Earth Handwraps", sources = { [17]=38662, [14]=40112, [15]=40017 }, classes = { 11 } },
                { id = 78779, slot = "Hands", name = "Deep Earth Grips", sources = { [17]=38835, [14]=40116, [15]=40021 }, classes = { 11 } },
                { id = 78771, slot = "Hands", name = "Deep Earth Gloves", sources = { [17]=38839, [14]=40108, [15]=40013 }, classes = { 11 } },
            },
        },
        {
            index              = 3,
            name               = "Yor'sahj the Unsleeping",
            journalEncounterID = 325,
            dungeonEncounterID = 1295,
            tierNote           = "On LFR Difficulty, this boss can also drop any LFR token for any gear slot.",
            aliases            = { "Yor'sahj the Unsleeping (lockout)" },
            achievements       = {
                { id = 6129, name = "Taste the Rainbow!", meta = true, soloable = "yes" },
                { id = 6111, name = "Heroic: Yor'sahj the Unsleeping", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 77254, slot = "Feet", name = "Interrogator's Bloody Footpads", sources = { [17]=39791, [14]=38968, [15]=39785 } },
                { id = 77252, slot = "Feet", name = "Mindstrainer Treads", sources = { [17]=39794, [14]=38966, [15]=39788 } },
                { id = 77217, slot = "Two-Hand", name = "Experimental Specimen Slicer", sources = { [17]=39792, [14]=38937, [15]=39786 } },
                { id = 77218, slot = "Two-Hand", name = "Spire of Coagulated Globules", sources = { [17]=39790, [14]=38938, [15]=39784 } },
                { id = 77219, slot = "Weapon", name = "Scalpel of Unrelenting Agony", sources = { [17]=39793, [14]=38939, [15]=39787 } },
                { id = 77253, slot = "Wrist", name = "Heartblood Wristplates", sources = { [17]=39795, [14]=38967, [15]=39789 } },
                { id = 78801, slot = "Legs", name = "Colossal Dragonplate Legplates", sources = { [17]=38817, [14]=40138, [15]=40043 }, classes = { 1 } },
                { id = 78800, slot = "Legs", name = "Colossal Dragonplate Legguards", sources = { [17]=38822, [14]=40137, [15]=40042 }, classes = { 1 } },
                { id = 78812, slot = "Legs", name = "Greaves of Radiant Glory", sources = { [17]=38675, [14]=40149, [15]=40054 }, classes = { 2 } },
                { id = 78807, slot = "Legs", name = "Legplates of Radiant Glory", sources = { [17]=38745, [14]=40144, [15]=40049 }, classes = { 2 } },
                { id = 78810, slot = "Legs", name = "Legguards of Radiant Glory", sources = { [17]=38827, [14]=40147, [15]=40052 }, classes = { 2 } },
                { id = 78804, slot = "Legs", name = "Wyrmstalker's Legguards", sources = { [17]=38852, [14]=40141, [15]=40046 }, classes = { 3 } },
                { id = 78803, slot = "Legs", name = "Blackfang Battleweave Legguards", sources = { [17]=38847, [14]=40140, [15]=40045 }, classes = { 4 } },
                { id = 78817, slot = "Legs", name = "Leggings of Dying Light", sources = { [17]=38567, [14]=40154, [15]=40059 }, classes = { 5 } },
                { id = 78814, slot = "Legs", name = "Legwraps of Dying Light", sources = { [17]=38573, [14]=40151, [15]=40056 }, classes = { 5 } },
                { id = 78802, slot = "Legs", name = "Necrotic Boneplate Greaves", sources = { [17]=38808, [14]=40139, [15]=40044 }, classes = { 6 } },
                { id = 78811, slot = "Legs", name = "Necrotic Boneplate Legguards", sources = { [17]=38832, [14]=40148, [15]=40053 }, classes = { 6 } },
                { id = 78813, slot = "Legs", name = "Spiritwalker's Legwraps", sources = { [17]=38670, [14]=40150, [15]=40055 }, classes = { 7 } },
                { id = 78806, slot = "Legs", name = "Spiritwalker's Kilt", sources = { [17]=38855, [14]=40143, [15]=40048 }, classes = { 7 } },
                { id = 78799, slot = "Legs", name = "Spiritwalker's Legguards", sources = { [17]=38862, [14]=40136, [15]=40041 }, classes = { 7 } },
                { id = 78815, slot = "Legs", name = "Time Lord's Leggings", sources = { [17]=38464, [14]=40152, [15]=40057 }, classes = { 8 } },
                { id = 78816, slot = "Legs", name = "Leggings of the Faceless Shroud", sources = { [17]=38562, [14]=40153, [15]=40058 }, classes = { 9 } },
                { id = 78805, slot = "Legs", name = "Deep Earth Legwraps", sources = { [17]=38664, [14]=40142, [15]=40047 }, classes = { 11 } },
                { id = 78808, slot = "Legs", name = "Deep Earth Legguards", sources = { [17]=38837, [14]=40145, [15]=40050 }, classes = { 11 } },
                { id = 78809, slot = "Legs", name = "Deep Earth Leggings", sources = { [17]=38841, [14]=40146, [15]=40051 }, classes = { 11 } },
            },
            specialLoot = {
                { id = 152979, kind = "pet", name = "Puddle of Black Liquid" },
            },
        },
        {
            index              = 4,
            name               = "Hagara the Stormbinder",
            journalEncounterID = 317,
            dungeonEncounterID = 1296,
            tierNote           = "On LFR Difficulty, this boss can also drop any LFR token for any gear slot.",
            aliases            = { "Hagara", "Hagara the Stormbinder (lockout)" },
            achievements       = {
                { id = 6175, name = "Holding Hands", meta = false, soloable = "yes" },
                { id = 6112, name = "Heroic: Hagara the Stormbinder", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 77251, slot = "Feet", name = "Treads of Dormant Dreams", sources = { [17]=39803, [14]=38965, [15]=39797 } },
                { id = 77221, slot = "Two-Hand", name = "Lightning Rod", sources = { [17]=39806, [14]=38941, [15]=39800 } },
                { id = 77248, slot = "Waist", name = "Girdle of the Grotesque", sources = { [17]=39807, [14]=38962, [15]=39801 } },
                { id = 77250, slot = "Waist", name = "Runescriven Demon Collar", sources = { [17]=39804, [14]=38964, [15]=39798 } },
                { id = 77220, slot = "Weapon", name = "Electrowing Dagger", sources = { [17]=39802, [14]=38940, [15]=39796 } },
                { id = 77249, slot = "Wrist", name = "Bracers of the Banished", sources = { [17]=39805, [14]=38963, [15]=39799 } },
                { id = 78830, slot = "Shoulder", name = "Colossal Dragonplate Pauldrons", sources = { [17]=38818, [14]=40167, [15]=40072 }, classes = { 1 } },
                { id = 78829, slot = "Shoulder", name = "Colossal Dragonplate Shoulderguards", sources = { [17]=38823, [14]=40166, [15]=40071 }, classes = { 1 } },
                { id = 78841, slot = "Shoulder", name = "Mantle of Radiant Glory", sources = { [17]=38676, [14]=40178, [15]=40083 }, classes = { 2 } },
                { id = 78837, slot = "Shoulder", name = "Pauldrons of Radiant Glory", sources = { [17]=38746, [14]=40174, [15]=40079 }, classes = { 2 } },
                { id = 78840, slot = "Shoulder", name = "Shoulderguards of Radiant Glory", sources = { [17]=38828, [14]=40177, [15]=40082 }, classes = { 2 } },
                { id = 78832, slot = "Shoulder", name = "Wyrmstalker's Spaulders", sources = { [17]=38853, [14]=40169, [15]=40074 }, classes = { 3 } },
                { id = 78833, slot = "Shoulder", name = "Blackfang Battleweave Spaulders", sources = { [17]=38848, [14]=40170, [15]=40075 }, classes = { 4 } },
                { id = 78842, slot = "Shoulder", name = "Mantle of Dying Light", sources = { [17]=38565, [14]=40179, [15]=40084 }, classes = { 5 } },
                { id = 78831, slot = "Shoulder", name = "Necrotic Boneplate Pauldrons", sources = { [17]=38809, [14]=40168, [15]=40073 }, classes = { 6 } },
                { id = 78846, slot = "Shoulder", name = "Necrotic Boneplate Shoulderguards", sources = { [17]=38833, [14]=40183, [15]=40088 }, classes = { 6 } },
                { id = 78834, slot = "Shoulder", name = "Spiritwalker's Mantle", sources = { [17]=38671, [14]=40171, [15]=40076 }, classes = { 7 } },
                { id = 78836, slot = "Shoulder", name = "Spiritwalker's Shoulderwraps", sources = { [17]=38854, [14]=40173, [15]=40078 }, classes = { 7 } },
                { id = 78828, slot = "Shoulder", name = "Spiritwalker's Spaulders", sources = { [17]=38863, [14]=40165, [15]=40070 }, classes = { 7 } },
                { id = 78843, slot = "Shoulder", name = "Time Lord's Mantle", sources = { [17]=38466, [14]=40180, [15]=40085 }, classes = { 8 } },
                { id = 78844, slot = "Shoulder", name = "Mantle of the Faceless Shroud", sources = { [17]=38560, [14]=40181, [15]=40086 }, classes = { 9 } },
                { id = 78835, slot = "Shoulder", name = "Deep Earth Mantle", sources = { [17]=38666, [14]=40172, [15]=40077 }, classes = { 11 } },
                { id = 78838, slot = "Shoulder", name = "Deep Earth Spaulders", sources = { [17]=38838, [14]=40175, [15]=40080 }, classes = { 11 } },
                { id = 78839, slot = "Shoulder", name = "Deep Earth Shoulderwraps", sources = { [17]=38843, [14]=40176, [15]=40081 }, classes = { 11 } },
            },
            -- Pickpocketing her opens the Rogue legendary chain. The daggers
            -- themselves are listed under Madness of Deathwing, per the
            -- convention for legendaries that no boss actually drops.
            tmogFootnote = {
                text = "Pickpocketing Hagara starts a long Rogue chain that eventually rewards {item1} and {item2}. Both are listed under Madness of Deathwing.",
                itemIDs = { 77949, 77950 },
            },
        },
        {
            index              = 5,
            name               = "Ultraxion",
            journalEncounterID = 331,
            dungeonEncounterID = 1297,
            tierNote           = "On LFR Difficulty, this boss can also drop any LFR token for any gear slot.",
            aliases            = {},
            achievements       = {
                { id = 6084, name = "Minutes to Midnight", meta = true, soloable = "yes" },
                { id = 6113, name = "Heroic: Ultraxion", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 77246, slot = "Feet", name = "Stillheart Warboots", sources = { [17]=39817, [14]=38960, [15]=39810 } },
                { id = 77243, slot = "Feet", name = "Treads of Sordid Screams", sources = { [17]=39819, [14]=38957, [15]=39812 } },
                { id = 77245, slot = "Held In Off-hand", name = "Ledger of Revolting Rituals", sources = { [17]=39818, [14]=38959, [15]=39811 } },
                { id = 77242, slot = "Shoulder", name = "Imperfect Specimens 27 and 28", sources = { [17]=39820, [14]=38956, [15]=39813 } },
                { id = 77244, slot = "Waist", name = "Dragonfracture Belt", sources = { [17]=39821, [14]=38958, [15]=39814 } },
                { id = 77223, slot = "Weapon", name = "Morningstar of Heroic Will", sources = { [17]=39815, [14]=38942, [15]=39808 } },
                { id = 77247, slot = "Wrist", name = "Bracers of Looming Darkness", sources = { [17]=39816, [14]=38961, [15]=39809 } },
                { id = 78752, slot = "Chest", name = "Colossal Dragonplate Battleplate", sources = { [17]=38815, [14]=40089, [15]=39994 }, classes = { 1 } },
                { id = 78753, slot = "Chest", name = "Colossal Dragonplate Chestguard", sources = { [17]=38819, [14]=40090, [15]=39995 }, classes = { 1 } },
                { id = 78821, slot = "Chest", name = "Breastplate of Radiant Glory", sources = { [17]=38672, [14]=40158, [15]=40063 }, classes = { 2 } },
                { id = 78822, slot = "Chest", name = "Battleplate of Radiant Glory", sources = { [17]=38742, [14]=40159, [15]=40064 }, classes = { 2 } },
                { id = 78827, slot = "Chest", name = "Chestguard of Radiant Glory", sources = { [17]=38824, [14]=40164, [15]=40069 }, classes = { 2 } },
                { id = 78756, slot = "Chest", name = "Wyrmstalker's Tunic", sources = { [17]=38849, [14]=40093, [15]=39998 }, classes = { 3 } },
                { id = 78759, slot = "Chest", name = "Blackfang Battleweave Tunic", sources = { [17]=38844, [14]=40096, [15]=40001 }, classes = { 4 } },
                { id = 78823, slot = "Chest", name = "Robes of Dying Light", sources = { [17]=38566, [14]=40160, [15]=40065 }, classes = { 5 } },
                { id = 78754, slot = "Chest", name = "Necrotic Boneplate Breastplate", sources = { [17]=38805, [14]=40091, [15]=39996 }, classes = { 6 } },
                { id = 78758, slot = "Chest", name = "Necrotic Boneplate Chestguard", sources = { [17]=38829, [14]=40095, [15]=40000 }, classes = { 6 } },
                { id = 78820, slot = "Chest", name = "Spiritwalker's Tunic", sources = { [17]=38667, [14]=40157, [15]=40062 }, classes = { 7 } },
                { id = 78818, slot = "Chest", name = "Spiritwalker's Hauberk", sources = { [17]=38858, [14]=40155, [15]=40060 }, classes = { 7 } },
                { id = 78819, slot = "Chest", name = "Spiritwalker's Cuirass", sources = { [17]=38859, [14]=40156, [15]=40061 }, classes = { 7 } },
                { id = 78824, slot = "Chest", name = "Time Lord's Robes", sources = { [17]=38465, [14]=40161, [15]=40066 }, classes = { 8 } },
                { id = 78825, slot = "Chest", name = "Robes of the Faceless Shroud", sources = { [17]=38561, [14]=40162, [15]=40067 }, classes = { 9 } },
                { id = 78755, slot = "Chest", name = "Deep Earth Robes", sources = { [17]=38665, [14]=40092, [15]=39997 }, classes = { 11 } },
                { id = 78760, slot = "Chest", name = "Deep Earth Raiment", sources = { [17]=38834, [14]=40097, [15]=40002 }, classes = { 11 } },
                { id = 78757, slot = "Chest", name = "Deep Earth Vestment", sources = { [17]=38842, [14]=40094, [15]=39999 }, classes = { 11 } },
            },
            specialLoot = {
                { id = 78919, kind = "mount", name = "Experiment 12-B" },
            },
        },
        {
            index              = 6,
            name               = "Warmaster Blackhorn",
            journalEncounterID = 332,
            dungeonEncounterID = 1298,
            tierNote           = "On LFR Difficulty, this boss can also drop any LFR token for any gear slot.",
            aliases            = { "Warmaster Blackhorn (lockout)" },
            achievements       = {
                { id = 6105, name = "Deck Defender", meta = true, soloable = "yes" },
                { id = 6114, name = "Heroic: Warmaster Blackhorn", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 77234, slot = "Feet", name = "Janglespur Jackboots", sources = { [17]=39834, [14]=38948, [15]=39826 } },
                { id = 77226, slot = "Off-hand", name = "Blackhorn's Mighty Bulwark", sources = { [17]=39833, [14]=38945, [15]=39825 } },
                { id = 77227, slot = "Off-hand", name = "Timepiece of the Bronze Flight", sources = { [17]=39835, [14]=38946, [15]=39827 } },
                { id = 77224, slot = "Two-Hand", name = "Ataraxis, Cudgel of the Warmaster", sources = { [17]=39830, [14]=38943, [15]=39822 } },
                { id = 77225, slot = "Two-Hand", name = "Visage of the Destroyer", sources = { [17]=39836, [14]=38944, [15]=39828 } },
                { id = 77241, slot = "Waist", name = "Belt of the Beloved Companion", sources = { [17]=39832, [14]=38955, [15]=39824 } },
                { id = 77239, slot = "Waist", name = "Goriona's Collar", sources = { [17]=39837, [14]=38953, [15]=39829 } },
                { id = 77240, slot = "Wrist", name = "Shadow Wing Armbands", sources = { [17]=39831, [14]=38954, [15]=39823 } },
                { id = 78783, slot = "Head", name = "Colossal Dragonplate Helmet", sources = { [17]=38814, [14]=40120, [15]=40025 }, classes = { 1 } },
                { id = 78784, slot = "Head", name = "Colossal Dragonplate Faceguard", sources = { [17]=38821, [14]=40121, [15]=40026 }, classes = { 1 } },
                { id = 78787, slot = "Head", name = "Headguard of Radiant Glory", sources = { [17]=38674, [14]=40124, [15]=40029 }, classes = { 2 } },
                { id = 78788, slot = "Head", name = "Helmet of Radiant Glory", sources = { [17]=38744, [14]=40125, [15]=40030 }, classes = { 2 } },
                { id = 78790, slot = "Head", name = "Faceguard of Radiant Glory", sources = { [17]=38826, [14]=40127, [15]=40032 }, classes = { 2 } },
                { id = 78793, slot = "Head", name = "Wyrmstalker's Headguard", sources = { [17]=38851, [14]=40130, [15]=40035 }, classes = { 3 } },
                { id = 78794, slot = "Head", name = "Blackfang Battleweave Helmet", sources = { [17]=38846, [14]=40131, [15]=40036 }, classes = { 4 } },
                { id = 78798, slot = "Head", name = "Hood of Dying Light", sources = { [17]=38568, [14]=40135, [15]=40040 }, classes = { 5 } },
                { id = 78795, slot = "Head", name = "Cowl of Dying Light", sources = { [17]=38572, [14]=40132, [15]=40037 }, classes = { 5 } },
                { id = 78782, slot = "Head", name = "Necrotic Boneplate Helmet", sources = { [17]=38807, [14]=40119, [15]=40024 }, classes = { 6 } },
                { id = 78792, slot = "Head", name = "Necrotic Boneplate Faceguard", sources = { [17]=38831, [14]=40129, [15]=40034 }, classes = { 6 } },
                { id = 78786, slot = "Head", name = "Spiritwalker's Faceguard", sources = { [17]=38669, [14]=40123, [15]=40028 }, classes = { 7 } },
                { id = 78780, slot = "Head", name = "Spiritwalker's Headpiece", sources = { [17]=38856, [14]=40117, [15]=40022 }, classes = { 7 } },
                { id = 78781, slot = "Head", name = "Spiritwalker's Helmet", sources = { [17]=38861, [14]=40118, [15]=40023 }, classes = { 7 } },
                { id = 78796, slot = "Head", name = "Time Lord's Hood", sources = { [17]=38463, [14]=40133, [15]=40038 }, classes = { 8 } },
                { id = 78797, slot = "Head", name = "Hood of the Faceless Shroud", sources = { [17]=38563, [14]=40134, [15]=40039 }, classes = { 9 } },
                { id = 78785, slot = "Head", name = "Deep Earth Helm", sources = { [17]=38663, [14]=40122, [15]=40027 }, classes = { 11 } },
                { id = 78789, slot = "Head", name = "Deep Earth Headpiece", sources = { [17]=38836, [14]=40126, [15]=40031 }, classes = { 11 } },
                { id = 78791, slot = "Head", name = "Deep Earth Cover", sources = { [17]=38840, [14]=40128, [15]=40033 }, classes = { 11 } },
            },
        },
        {
            index              = 7,
            name               = "Spine of Deathwing",
            journalEncounterID = 318,
            dungeonEncounterID = 1291,
            aliases            = {},
            achievements       = {
                { id = 6133, name = "Maybe He'll Get Dizzy...", meta = true, soloable = "yes" },
            },
            soloTip            = "1. When he's threatening to roll left, strafe right (and vice versa). You get 8-10 seconds after he emotes. 2. Stand by the front (armor plate), pulling enemies to you and killing them near the armor plate. 3. Kill ^Hideous Amalgamation^ on the armor to pry up the armor plates. 4. Prying up an armor plate exposes a ^Burning Tendon^. Kill it to advance. Doing this 3x will end the fight.",
            loot = {
                { id = 77238, slot = "Feet", name = "Molten Blood Footpads", sources = { [17]=39844, [14]=38952, [15]=39839 } },
                { id = 77235, slot = "Hands", name = "Gauntlets of the Golden Thorn", sources = { [17]=39846, [14]=38949, [15]=39841 } },
                { id = 78357, slot = "Hands", name = "Gloves of Liquid Smoke", sources = { [17]=39843, [14]=39743, [15]=39838 } },
                { id = 77236, slot = "Shoulder", name = "Backbreaker Spaulders", sources = { [17]=39847, [14]=38950, [15]=39842 } },
                { id = 77237, slot = "Waist", name = "Belt of Shattered Elementium", sources = { [17]=39845, [14]=38951, [15]=39840 } },
            },
            specialLoot = {
                { id = 152980, kind = "pet", name = "Elementium Back Plate" },
                { id = 122198, kind = "musicroll", name = "Music Roll: The Shattering", questID = 38066 },
            },
        },
        {
            index              = 8,
            name               = "Madness of Deathwing",
            journalEncounterID = 333,
            dungeonEncounterID = 1299,
            aliases            = {},
            achievements       = {
                { id = 6180, name = "Chromatic Champion", meta = true, soloable = "yes" },
            },
            soloTip            = "Jump between platforms, killing each of his limbs.",
            loot = {
                { id = 77950, slot = "Off-hand", name = "Tiriosh, Nightmare of Ages", sources = { [14]=39517, [15]=39517 }, restrictedToClass = 4,
                  acquisitionNote = "Awarded together at the end of a long Rogue chain that begins by pickpocketing Hagara the Stormbinder." },
                { id = 78359, slot = "Ranged", name = "Vishanka, Jaws of the Earth", sources = { [17]=39857, [14]=39744, [15]=39848 } },
                { id = 77191, slot = "Two-Hand", name = "Gurthalak, Voice of the Deeps", sources = { [17]=39864, [14]=38926, [15]=39855 } },
                { id = 77194, slot = "Two-Hand", name = "Kiril, Fury of Beasts", sources = { [17]=39859, [14]=38929, [15]=39850 } },
                { id = 77190, slot = "Two-Hand", name = "Ti'tahk, the Steps of Time", sources = { [17]=39863, [14]=38925, [15]=39854 } },
                { id = 77189, slot = "Weapon", name = "Blade of the Unmaker", sources = { [17]=39860, [14]=38924, [15]=39851 } },
                { id = 77949, slot = "Weapon", name = "Golad, Twilight of Aspects", sources = { [14]=39516, [15]=39516 }, restrictedToClass = 4,
                  acquisitionNote = "Awarded together at the end of a long Rogue chain that begins by pickpocketing Hagara the Stormbinder." },
                { id = 77196, slot = "Weapon", name = "Maw of the Dragonlord", sources = { [17]=39862, [14]=38931, [15]=39853 } },
                { id = 77188, slot = "Weapon", name = "No'Kaled, the Elements of Death", sources = { [17]=39858, [14]=38923, [15]=39849 } },
                { id = 77195, slot = "Weapon", name = "Rathrak, the Poisonous Mind", sources = { [17]=39861, [14]=38930, [15]=39852 } },
                { id = 77193, slot = "Weapon", name = "Souldrinker", sources = { [17]=39865, [14]=38928, [15]=39856 } },
            },
            specialLoot = {
                { id = 77069, kind = "mount", name = "Life-Binder's Handmaiden", heroicOnly = true },
                { id = 77067, kind = "mount", name = "Reins of the Blazing Drake" },
                { id = 152981, kind = "pet", name = "Severed Tentacle" },
                { id = 122198, kind = "musicroll", name = "Music Roll: The Shattering", questID = 38066 },
            },
        },
    },

    routing = {

        -- 1. Morchok
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "Morchok",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 409, subZone = "Path of the Titans" },
                    kind    = "path",
                    note    = "After zoning in, proceed straight ahead to engage ^Morchok^.",
                    minNote = "Ahead to Morchok",
                    points  = {
                        { 0.505, 0.814 },
                        { 0.504, 0.770 },
                        { 0.503, 0.728 },
                    },
                },
            },
        },

        -- 2. Warlord Zon'ozz
        {
            step      = 2,
            priority  = 2,
            bossIndex = 2,
            title     = "Warlord Zon'ozz",
            requires  = { },
            segments  = {
                {
                    when     = { mapID = 409, subZone = "Wyrmrest Temple" },
                    kind     = "poi",
                    note     = "After defeating ^Morchok^, continue ahead into ^Wyrmrest Temple^. Interact with ^Valeera^, the dragon on the left.",
                    minNote  = "Valeera on Left",
                    mapLabel = "Click Valeera",
                    mapLabelPos = "above",
                    points   = {
                        { 0.4915, 0.5899 },
                    },
                },
                {
                    when    = { mapID = 410, subZone = "Maw of Go'rath" },
                    kind    = "path",
                    note    = "After landing, kill ^Warlord Zon'ozz^ right in front of you.",
                    minNote = "Kill Warlord Zon'ozz",
                    points  = {
                        { 0.372, 0.475 },
                        { 0.479, 0.520 },
                    },
                },
            },
        },

        -- 3. Yor'sahj the Unsleeping
        {
            step      = 3,
            priority  = 3,
            bossIndex = 3,
            title     = "Yor'sahj the Unsleeping",
            requires  = { },
            segments  = {
                {
                    when        = { mapID = 410, subZone = "Maw of Go'rath" },
                    kind        = "poi",
                    note        = "After defeating ^Warlord Zon'ozz^, return to ^Wyrmrest Temple^ by clicking the ^Portal^.",
                    minNote     = "Portal to Wyrmrest",
                    mapLabel    = "Return Portal",
                    mapLabelPos = "above",
                    points      = {
                        { 0.229, 0.398 },
                    },
                },
                {
                    when     = { mapID = 409, subZone = "Wyrmrest Temple" },
                    kind     = "poi",
                    note     = "After returning to ^Wyrmrest Temple^, click on ^Eiendormi^, the dragon on the right.",
                    minNote  = "Eiendormi on Right",
                    mapLabel = "Click Eiendormi",
                    mapLabelPos = "above",
                    points   = {
                        { 0.5127, 0.5928 },
                    },
                },
                {
                    when    = { mapID = 411, subZone = "Maw of Shu'ma" },
                    kind    = "path",
                    note    = "After landing, kill ^Yor'sahj^ in the middle of the room.",
                    minNote = "Kill Yor'sahj",
                    points  = {
                        { 0.537, 0.758 },
                        { 0.478, 0.544 },
                    },
                },
            },
        },

        -- 4. Hagara the Stormbinder
        {
            step      = 4,
            priority  = 4,
            bossIndex = 4,
            title     = "Hagara the Stormbinder",
            requires  = { },
            segments  = {
                {
                    when        = { mapID = 411, subZone = "Maw of Shu'ma" },
                    kind        = "poi",
                    note        = "After defeating ^Yor'sahj^, return to ^Wyrmrest Temple^ by clicking the ^Portal^.",
                    minNote     = "Portal to Wyrmrest",
                    mapLabel    = "Return Portal",
                    points      = {
                        { 0.5774, 0.8904 },
                    },
                },
                {
                    when            = { mapID = 409, subZone = "Wyrmrest Temple" },
                    kind            = "poi",
                    note            = "After returning to ^Wyrmrest Temple^, click ^Nethestrasz^, the dragon in front of you.",
                    minNote         = "Nethestrasz in Front",
                    mapLabel        = "Click Nethestrasz",
                    mapLabelPos     = "above",
                    completionCheck = true,
                    points          = {
                        { 0.5027, 0.5764 },
                    },
                },
                {
                    -- Nethestrasz is a vehicle: this opens, and draws, on boarding.
                    when         = { mapID = 409, subZone = "Wyrmrest Summit" },
                    kind         = "poi",
                    note         = "Once you reach the top, wait on a lengthy dialog and click the portal to ^Travel to the Eye of Eternity^.",
                    minNote      = "Wait for dialog, click Portal",
                    mapLabel     = "Click Portal",
                    triggeredBy  = { vehicle = true },
                    drawWhenOpen = true,
                    points       = {
                        { 0.5069, 0.6061 },
                    },
                },
                {
                    when     = { mapID = 412, subZone = "Eye of Eternity" },
                    kind     = "poi",
                    noMarker = true,
                    note     = "Once you arrive in the ^Eye of Eternity^, click ^The Focusing Iris^ to start the encounter with ^Hagara the Stormbinder^.",
                    minNote  = "Click Focusing Iris",
                    points   = {
                        { 0.525, 0.478 },
                    },
                },
            },
        },

        -- 5. Ultraxion
        {
            step      = 5,
            priority  = 5,
            bossIndex = 5,
            title     = "Ultraxion",
            requires  = { },
            segments  = {
                {
                    when        = { mapID = 412, subZone = "Eye of Eternity" },
                    kind        = "poi",
                    note        = "After defeating ^Hagara^, click the ^portal^ to return to ^Wyrmrest Summit^.",
                    minNote     = "Portal to Summit",
                    mapLabel    = "Return Portal",
                    mapLabelPos = "above",
                    points      = {
                        { 0.520, 0.137 },
                    },
                },
                {
                    when            = { mapID = 409, subZone = "Wyrmrest Summit" },
                    kind            = "poi",
                    note            = "After arriving back on the ^Wyrmrest Summit^, talk to ^Kalecgos^ to advance.",
                    minNote         = "Talk to Kalecgos",
                    mapLabel        = "Kalecgos",
                    completionCheck = true,
                    points          = {
                        { 0.5041, 0.5948 },
                    },
                },
                {
                    -- Opens, and draws, on the answer to Kalecgos's talk.
                    when         = { mapID = 409, subZone = "Wyrmrest Summit" },
                    kind         = "poi",
                    note         = "After the dialog, talk to ^Thrall^ to begin the fight with ^Ultraxion^. Kill the drakes to begin.",
                    minNote      = "Talk to Thrall",
                    mapLabel     = "Thrall",
                    mapLabelPos  = "above",
                    triggeredBy  = { dialog = { npc = "Ysera the Awakened", match = "Praise the Titans, they have returned" } },
                    drawWhenOpen = true,
                    points       = {
                        { 0.5002, 0.5953 },
                    },
                },
            },
        },

        -- 6. Warmaster Blackhorn
        {
            step      = 6,
            priority  = 6,
            bossIndex = 6,
            title     = "Warmaster Blackhorn",
            requires  = { },
            segments  = {
                {
                    when        = { mapID = 409, subZone = "Wyrmrest Temple" },
                    kind        = "poi",
                    note        = "After defeating ^Ultraxion^, wait for the cutscene, then board the ship and talk to ^Sky Captain Swayze^ to advance.",
                    minNote     = "Talk to Sky Captain on Ship",
                    mapLabel    = "Sky Captain Swayze",
                    mapLabelPos = "above",
                    points      = {
                        { 0.4893, 0.5479 },
                    },
                },
                {
                    when    = { mapID = 413, subZone = "Above the Frozen Sea" },
                    kind    = "poi",
                    note    = "Once you're in mid-flight, talk to ^Sky Captain Swayze^ again to begin the encounter with ^Warmaster Blackhorn^.",
                    minNote = "Sky Captain Starts Blackhorn",
                    points  = {},
                },
            },
        },

        -- 7. Spine of Deathwing
        {
            step      = 7,
            priority  = 7,
            bossIndex = 7,
            title     = "Spine of Deathwing",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 413, subZone = "Above the Frozen Sea" },
                    kind    = "poi",
                    note    = "After killing ^Warmaster Blackhorn^, talk to ^Sky Captain Swayze^ to begin the encounter with ^Spine of Deathwing^.",
                    minNote = "Sky Captain Starts Spine",
                    points  = {},
                },
            },
        },

        -- 8. Madness of Deathwing
        {
            step      = 8,
            priority  = 8,
            bossIndex = 8,
            title     = "Madness of Deathwing",
            requires  = { },
            segments  = {
                {
                    when        = { mapID = 415, subZone = "The Maelstrom" },
                    kind        = "poi",
                    note        = "After defeating the ^Spine of Deathwing^, talk to ^Thrall^ (twice) to begin the final battle with ^Madness of Deathwing^.",
                    minNote     = "Talk to Thrall twice",
                    mapLabel    = "Thrall",
                    mapLabelPos = "above",
                    points      = {
                        { 0.337, 0.745 },
                    },
                },
            },
        },
    },

    lfrWings = {

        -- The Siege of Wyrmrest Temple: Morchok, Warlord Zon'ozz,
        -- Yor'sahj the Unsleeping, Hagara the Stormbinder.
        [843] = {
            name   = "The Siege of Wyrmrest Temple",
            bosses = { 1, 2, 3, 4 },
            lockoutBits = { [1] = 2, [2] = 3, [3] = 4, [4] = 5 },
            routing = {

                -- 1. Morchok
                {
                    step      = 1,
                    priority  = 1,
                    bossIndex = 1,
                    title     = "Morchok",
                    requires  = { },
                    segments  = {
                        {
                            when    = { mapID = 409, subZone = "Path of the Titans" },
                            kind    = "path",
                            note    = "After zoning in, proceed straight ahead to engage ^Morchok^.",
                            minNote = "Ahead to Morchok",
                            points  = {
                                { 0.505, 0.814 },
                                { 0.504, 0.770 },
                                { 0.503, 0.728 },
                            },
                        },
                    },
                },

                -- 2. Warlord Zon'ozz
                {
                    step      = 2,
                    priority  = 2,
                    bossIndex = 2,
                    title     = "Warlord Zon'ozz",
                    requires  = { },
                    segments  = {
                        {
                            when        = { mapID = 409, subZone = "Wyrmrest Temple" },
                            kind        = "poi",
                            note        = "After defeating ^Morchok^, continue ahead into ^Wyrmrest Temple^. Interact with ^Valeera^, the dragon on the left.",
                            minNote     = "Valeera on Left",
                            mapLabel    = "Click Valeera",
                            mapLabelPos = "above",
                            points      = {
                                { 0.4915, 0.5899 },
                            },
                        },
                        {
                            when    = { mapID = 410, subZone = "Maw of Go'rath" },
                            kind    = "path",
                            note    = "After landing, kill ^Warlord Zon'ozz^ right in front of you.",
                            minNote = "Kill Zon'ozz",
                            points  = {
                                { 0.372, 0.475 },
                                { 0.479, 0.520 },
                            },
                        },
                    },
                },

                -- 3. Yor'sahj the Unsleeping
                {
                    step      = 3,
                    priority  = 3,
                    bossIndex = 3,
                    title     = "Yor'sahj the Unsleeping",
                    requires  = { },
                    segments  = {
                        {
                            when        = { mapID = 410, subZone = "Maw of Go'rath" },
                            kind        = "poi",
                            note        = "After defeating ^Warlord Zon'ozz^, return to ^Wyrmrest Temple^ by clicking the ^Portal^.",
                            minNote     = "Portal to Wyrmrest",
                            mapLabel    = "Return Portal",
                            mapLabelPos = "above",
                            points      = {
                                { 0.229, 0.398 },
                            },
                        },
                        {
                            when     = { mapID = 409, subZone = "Wyrmrest Temple" },
                            kind     = "poi",
                            note     = "After returning to ^Wyrmrest Temple^, click on ^Eiendormi^, the dragon on the right.",
                            minNote  = "Eiendormi on Right",
                            mapLabel = "Click Eiendormi",
                            mapLabelPos = "above",
                            points   = {
                                { 0.5127, 0.5928 },
                            },
                        },
                        {
                            when    = { mapID = 411, subZone = "Maw of Shu'ma" },
                            kind    = "path",
                            note    = "After landing, kill ^Yor'sahj^ in the middle of the room.",
                            minNote = "Kill Yor'sahj",
                            points  = {
                                { 0.537, 0.758 },
                                { 0.478, 0.544 },
                            },
                        },
                    },
                },

                -- 4. Hagara the Stormbinder
                {
                    step      = 4,
                    priority  = 4,
                    bossIndex = 4,
                    title     = "Hagara the Stormbinder",
                    requires  = { },
                    segments  = {
                        {
                            when        = { mapID = 411, subZone = "Maw of Shu'ma" },
                            kind        = "poi",
                            note        = "After defeating ^Yor'sahj^, return to ^Wyrmrest Temple^ by clicking the ^Portal^.",
                            minNote     = "Portal to Wyrmrest",
                            mapLabel    = "Return Portal",
                            points      = {
                                { 0.5774, 0.8904 },
                            },
                        },
                        {
                            when            = { mapID = 409, subZone = "Wyrmrest Temple" },
                            kind            = "poi",
                            note            = "After returning to ^Wyrmrest Temple^, click ^Nethestrasz^, the dragon in front of you.",
                            minNote         = "Nethestrasz in Front",
                            mapLabel        = "Click Nethestrasz",
                            mapLabelPos     = "above",
                            completionCheck = true,
                            points          = {
                                { 0.5027, 0.5764 },
                            },
                        },
                        {
                            -- Nethestrasz is a vehicle: this opens, and draws, on boarding.
                            when         = { mapID = 409, subZone = "Wyrmrest Summit" },
                            kind         = "poi",
                            note         = "Once you reach the top, wait on a lengthy dialog and click the portal to ^Travel to the Eye of Eternity^.",
                            minNote      = "Wait for dialog, click Portal",
                            mapLabel     = "Click Portal",
                            triggeredBy  = { vehicle = true },
                            drawWhenOpen = true,
                            points       = {
                                { 0.5069, 0.6061 },
                            },
                        },
                        {
                            when     = { mapID = 412, subZone = "Eye of Eternity" },
                            kind     = "poi",
                            noMarker = true,
                            note     = "Once you arrive in the ^Eye of Eternity^, click ^The Focusing Iris^ to start the encounter with ^Hagara the Stormbinder^.",
                            minNote  = "Click Focusing Iris",
                            points   = {
                                { 0.525, 0.478 },
                            },
                        },
                    },
                },
            },
        },

        -- Fall of Deathwing: Ultraxion, Warmaster Blackhorn,
        -- Spine of Deathwing, Madness of Deathwing.
        [844] = {
            name   = "Fall of Deathwing",
            bosses = { 5, 6, 7, 8 },
            lockoutBits = { [5] = 6, [6] = 7, [7] = 1, [8] = 8 },
            routing = {

                -- 1. Ultraxion
                {
                    step      = 1,
                    priority  = 1,
                    bossIndex = 5,
                    title     = "Ultraxion",
                    requires  = { },
                    segments  = {
                        {
                            when            = { mapID = 409, subZone = "Path of the Titans" },
                            kind            = "poi",
                            note            = "After zoning in, click the portal to ^Wyrmrest Summit^ right in front of you.",
                            minNote         = "Portal to Summit",
                            mapLabel        = "Click Portal",
                            mapLabelPos     = "above",
                            completionCheck = true,
                            points          = {
                                { 0.5078, 0.8229 },
                            },
                        },
                        {
                            when            = { mapID = 409, subZone = "Wyrmrest Summit" },
                            kind            = "poi",
                            note            = "After arriving on ^Wyrmrest Summit^, talk to ^Kalecgos^ to advance.",
                            minNote         = "Talk to Kalecgos",
                            mapLabel        = "Kalecgos",
                            completionCheck = true,
                            points          = {
                                { 0.5041, 0.5948 },
                            },
                        },
                        {
                            -- Opens, and draws, on the answer to Kalecgos's talk.
                            when         = { mapID = 409, subZone = "Wyrmrest Summit" },
                            kind         = "poi",
                            mapLabel     = "Thrall",
                            mapLabelPos  = "above",
                            triggeredBy  = { dialog = { npc = "Ysera the Awakened", match = "Praise the Titans, they have returned" } },
                            drawWhenOpen = true,
                            points       = {
                                { 0.5002, 0.5953 },
                            },
                        },
                        {
                            when    = { mapID = 409, subZone = "Wyrmrest Summit" },
                            kind    = "path",
                            note    = "After the dialog, talk to ^Thrall^ to begin the fight with ^Ultraxion^. Kill the drakes to begin.",
                            minNote = "Talk to Thrall",
                            points  = { },
                        },
                    },
                },

                -- 2. Warmaster Blackhorn
                {
                    step      = 2,
                    priority  = 2,
                    bossIndex = 6,
                    title     = "Warmaster Blackhorn",
                    requires  = { },
                    segments  = {
                        {
                            when        = { mapID = 409, subZone = "Wyrmrest Temple" },
                            kind        = "poi",
                            note        = "After defeating ^Ultraxion^, wait for the cutscene, then board the ship and talk to ^Sky Captain Swayze^ to advance.",
                            minNote     = "Talk to Sky Captain on Ship",
                            mapLabel    = "Sky Captain Swayze",
                            mapLabelPos = "above",
                            points      = {
                                { 0.4893, 0.5479 },
                            },
                        },
                        {
                            when    = { mapID = 413, subZone = "Above the Frozen Sea" },
                            kind    = "poi",
                            note    = "Once you're in mid-flight, talk to ^Sky Captain Swayze^ again to begin the encounter with ^Warmaster Blackhorn^.",
                            minNote = "Sky Captain Starts Blackhorn",
                            points  = {},
                        },
                    },
                },

                -- 3. Spine of Deathwing
                {
                    step      = 3,
                    priority  = 3,
                    bossIndex = 7,
                    title     = "Spine of Deathwing",
                    requires  = { },
                    segments  = {
                        {
                            when    = { mapID = 413, subZone = "Above the Frozen Sea" },
                            kind    = "poi",
                            note    = "After killing ^Warmaster Blackhorn^, talk to ^Sky Captain Swayze^ to begin the encounter with ^Spine of Deathwing^.",
                            minNote = "Sky Captain Starts Spine",
                            points  = {},
                        },
                    },
                },

                -- 4. Madness of Deathwing
                {
                    step      = 4,
                    priority  = 4,
                    bossIndex = 8,
                    title     = "Madness of Deathwing",
                    requires  = { },
                    segments  = {
                        {
                            when        = { mapID = 415, subZone = "The Maelstrom" },
                            kind        = "poi",
                            note        = "After defeating the ^Spine of Deathwing^, talk to ^Thrall^ (twice) to begin the final battle with ^Madness of Deathwing^.",
                            minNote     = "Talk to Thrall twice",
                            mapLabel    = "Thrall",
                            mapLabelPos = "above",
                            points      = {
                                { 0.337, 0.745 },
                            },
                        },
                    },
                },
            },
        },
    },
}
