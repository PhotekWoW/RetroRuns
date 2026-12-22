-------------------------------------------------------------------------------
-- RetroRuns Data -- Shrine of the Storm
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Battle for Azeroth dungeon, Patch 8.0.1  |  instanceID: 1864  |  journalInstanceID: 1036
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

-- The guide inside differs by faction; the path is the same.
local isHorde = (UnitFactionGroup and UnitFactionGroup("player")) == "Horde"

RetroRuns_DungeonData[1036] = {
    kind              = "dungeon",
    instanceID        = 1864,
    journalInstanceID = 1036,
    name              = "Shrine of the Storm",
    expansion         = "Battle for Azeroth",
    difficultyModel   = "dungeonTiered",
    availableDifficulties = { 14, 15, 16 },
    patch             = "8.0.1",
    routedIn          = "3.7.2",
    timewalking       = true,

    entrance = {
        mapID = 942,
        x     = 0.7899,
        y     = 0.2647,
    },

    gloryMeta = {
        id   = 12812,
        name = "Glory of the Wartorn Hero",
        rewardItemID       = 161215,
        rewardName         = "Reins of the Obsidian Krolusk",
    },

    bosses = {
        {
            index              = 1,
            name               = "Aqu'sirr",
            journalEncounterID = 2153,
            dungeonEncounterID = 2130,
            achievements       = {
            },
            loot = {
                { id = 159420, slot = "Feet", name = "Stormsurger's Sabatons", sources = { [14]=95217, [15]=95670, [16]=95671 } },
                { id = 159321, slot = "Hands", name = "Gloves of Corrupted Waters", sources = { [14]=95083, [15]=98466, [16]=98467 } },
                { id = 159366, slot = "Hands", name = "Water Shapers", sources = { [14]=95142, [15]=95850, [16]=95851 } },
                { id = 159239, slot = "Waist", name = "Aqu'sirr's Swirling Sash", sources = { [14]=94976, [15]=95757, [16]=95758 } },
            },
        },
        {
            index              = 2,
            name               = "Tidesage Council",
            journalEncounterID = 2154,
            dungeonEncounterID = 2131,
            achievements       = {
            },
            loot = {
                { id = 159311, slot = "Feet", name = "Blessing Bearer's Waders", sources = { [14]=95070, [15]=98457, [16]=98458 } },
                { id = 159295, slot = "Feet", name = "Footpads of the Serene Wake", sources = { [14]=95048, [15]=98446, [16]=98447 } },
                { id = 159419, slot = "Legs", name = "Ironhull's Reinforced Legplates", sources = { [14]=95215, [15]=95216, [16]=95669 } },
                { id = 159359, slot = "Legs", name = "Sea Priest's Greaves", sources = { [14]=95132, [15]=95844, [16]=95845 } },
                { id = 158371, slot = "Two-Hand", name = "Seabreeze", sources = { [14]=94384, [15]=94385, [16]=94386 } },
                { id = 159426, slot = "Waist", name = "Belt of the Unrelenting Gale", sources = { [14]=95225, [15]=95226, [16]=95674 } },
                -- Teaches seven looks at once; the robe's stands for them all.
                { id = 162598, slot = "Chest", name = "Ensemble: Vestments of the Tidesages", sources = { [16]=98553 }, classes = { 5, 8, 9 } },
            },
        },
        {
            index              = 3,
            name               = "Lord Stormsong",
            journalEncounterID = 2155,
            dungeonEncounterID = 2132,
            achievements       = {
                { id = 12600, name = "Breath of the Shrine", meta = true, soloable = "yes" },
                { id = 12601, name = "The Void Lies Sleeping", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 159289, slot = "Back", name = "Void-Drenched Cape", sources = { [14]=95042, [15]=97045, [16]=97046 } },
                { id = 159421, slot = "Hands", name = "Gauntlets of Total Subservience", sources = { [14]=95218, [15]=95672, [16]=95673 } },
                { id = 159242, slot = "Legs", name = "Leggings of the Drowned Lord", sources = { [14]=94980, [15]=94981, [16]=95760 } },
                { id = 159646, slot = "Weapon", name = "Aq'mar, the Tidecaller", sources = { [14]=95431, [15]=95513, [16]=95514 } },
                { id = 159364, slot = "Wrist", name = "Bindings of the Calling Depths", sources = { [14]=95139, [15]=95140, [16]=95847 } },
                { id = 159308, slot = "Wrist", name = "Bracers of the Sacred Fleet", sources = { [14]=95065, [15]=95066, [16]=98453 } },
                -- Teaches seven looks at once; the robe's stands for them all.
                { id = 162598, slot = "Chest", name = "Ensemble: Vestments of the Tidesages", sources = { [16]=98553 }, classes = { 5, 8, 9 } },
            },
        },
        {
            index              = 4,
            name               = "Vol'zith the Whisperer",
            journalEncounterID = 2156,
            dungeonEncounterID = 2133,
            achievements       = {
                { id = 12602, name = "Trust No One", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 159408, slot = "Chest", name = "Chestguard of the Deep Denizen", sources = { [14]=95197, [15]=95198, [16]=95666 }, twSource = 287945 },
                { id = 159354, slot = "Chest", name = "Hauberk of Sunken Despair", sources = { [14]=95124, [15]=95125, [16]=95843 }, twSource = 287942 },
                { id = 159302, slot = "Head", name = "Cowl of Fluid Machinations", sources = { [14]=95058, [15]=98450, [16]=98451 }, twSource = 287936 },
                { id = 159430, slot = "Head", name = "Helm of Abyssal Malevolence", sources = { [14]=95231, [15]=95680, [16]=95681 } },
                { id = 239044, slot = "Head", name = "Helm of Abyssal Malevolence", sources = { [14]=287948, [15]=287949, [16]=287950 } },
                { id = 159244, slot = "Head", name = "Stormlurker's Cowl", sources = { [14]=94984, [15]=95761, [16]=95762 }, twSource = 287933 },
                { id = 159238, slot = "Shoulder", name = "Mantle of Void-Touched Waters", sources = { [14]=94975, [15]=95755, [16]=95756 }, twSource = 287930 },
                { id = 159307, slot = "Shoulder", name = "Tentacle-Laced Spaulders", sources = { [14]=95063, [15]=95064, [16]=98452 }, twSource = 287939 },
                { id = 159377, slot = "Waist", name = "Chain of Consummate Power", sources = { [14]=95156, [15]=95860, [16]=95861 } },
                { id = 159135, slot = "Weapon", name = "Deep Fathom's Bite", sources = { [14]=94881, [15]=95470, [16]=95471 } },
            },
            specialLoot = {
                { id = 245681, kind = "decor", name = "Tidesage's Fireplace", decorID = 1880 },
            },
        },
    },

    exitNote    = isHorde
        and "After some dialog, ^Rexxar^ will appear. Talk to him to exit."
        or  "After some dialog, ^Brother Pike^ will appear. Talk to him to exit.",
    minExitNote = isHorde
        and "After dialog, talk to Rexxar to exit"
        or  "After dialog, talk to Brother Pike to exit",

    routing = {
        -- 1. Aqu'sirr (boss 1).
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "Aqu'sirr",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1039 },
                    kind    = "path",
                    note    = "After zoning in, go down the stairs and west to trigger some dialog before facing ^Aqu'sirr^.",
                    minNote = "Southwest to Aqu'sirr",
                    points  = {
                        { 0.478, 0.081 },
                        { 0.504, 0.125 },
                        { 0.504, 0.173 },
                        { 0.477, 0.174 },
                        { 0.473, 0.202 },
                        { 0.482, 0.239 },
                        { 0.503, 0.284 },
                        { 0.502, 0.324 },
                        { 0.451, 0.347 },
                        { 0.457, 0.373 },
                    },
                },
            },
        },
        -- 2. Tidesage Council (boss 2).
        {
            step      = 2,
            priority  = 1,
            bossIndex = 2,
            title     = "Tidesage Council",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1039 },
                    kind    = "path",
                    note    = "After defeating ^Aqu'sirr^, go northwest through the ^Tidewater Sanctum^. Continue ahead until you reach ^Tidesage Council^.",
                    minNote = "Northwest path towards Tidesage Council",
                    points  = {
                        { 0.435, 0.374 },
                        { 0.394, 0.323 },
                        { 0.389, 0.280 },
                        { 0.398, 0.259 },
                        { 0.386, 0.246 },
                        { 0.378, 0.222 },
                        { 0.310, 0.344 },
                        { 0.296, 0.373 },
                        { 0.290, 0.398 },
                        { 0.269, 0.403 },
                    },
                },
            },
        },
        -- 3. Lord Stormsong (boss 3).
        {
            step      = 3,
            priority  = 1,
            bossIndex = 3,
            title     = "Lord Stormsong",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1039 },
                    kind    = "path",
                    note    = "After killing the ^Tidesage Council^, go south and cross the bridge pathway into ^Storm's End^.",
                    minNote = "South into Storm's End",
                    points  = {
                        { 0.256, 0.434 },
                        { 0.285, 0.462 },
                        { 0.336, 0.520 },
                        { 0.341, 0.560 },
                        { 0.313, 0.621 },
                        { 0.550, 0.807 },
                    },
                },
                {
                    when    = { mapID = 1040 },
                    kind    = "path",
                    note    = "Continue straight ahead to trigger a dialog, and then defeat ^Lord Stormsong^.",
                    minNote = "Ahead to Lord Stormsong",
                    points  = {
                        { 0.213, 0.387 },
                        { 0.379, 0.520 },
                    },
                },
            },
        },
        -- 4. Vol'zith the Whisperer (boss 4).
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "Vol'zith the Whisperer",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1040 },
                    kind    = "path",
                    note    = "After defeating ^Lord Stormsong^, jump in the water behind him and swim through the path until you resurface to find ^Vol'zith the Whisperer^.",
                    minNote = "Jump in water, swim to Vol'zith",
                    points  = {
                        { 0.415, 0.590 },
                        { 0.416, 0.648 },
                        { 0.443, 0.718 },
                        { 0.495, 0.752 },
                        { 0.547, 0.709 },
                        { 0.680, 0.388 },
                    },
                },
            },
        },
    },
}
