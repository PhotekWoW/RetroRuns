-------------------------------------------------------------------------------
-- RetroRuns Data -- Freehold
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Battle for Azeroth dungeon, Patch 8.0.1  |  instanceID: 1754  |  journalInstanceID: 1001
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

RetroRuns_DungeonData[1001] = {
    kind              = "dungeon",
    instanceID        = 1754,
    journalInstanceID = 1001,
    name              = "Freehold",
    expansion         = "Battle for Azeroth",
    difficultyModel   = "dungeonTiered",
    availableDifficulties = { 14, 15, 16 },
    patch             = "8.0.1",
    routedIn          = "3.7.3",
    timewalking       = true,

    entrance = {
        mapID = 895,
        x     = 0.845,
        y     = 0.789,
    },

    gloryMeta = {
        id   = 12812,
        name = "Glory of the Wartorn Hero",
        rewardItemID       = 161215,
        rewardName         = "Reins of the Obsidian Krolusk",
    },

    -- Instance-wide achievements with no single boss; every boss lists them.
    raidAchievements = {
        { id = 12550, name = "Pecking Order", meta = true, soloable = "yes" },
    },

    bosses = {
        {
            index              = 1,
            name               = "Skycap'n Kragg",
            journalEncounterID = 2102,
            dungeonEncounterID = 2093,
            achievements       = {
                { id = 12548, name = "I'm in Charge Now!", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 155884, slot = "Back", name = "Parrotfeather Cloak", sources = { [14]=92528, [15]=99294, [16]=99295 } },
                { id = 155862, slot = "Feet", name = "Kragg's Rigging Scalers", sources = { [14]=92512, [15]=95575, [16]=95576 } },
                { id = 159353, slot = "Waist", name = "Chain-Linked Safety Cord", sources = { [14]=95123, [15]=95841, [16]=95842 } },
                { id = 158360, slot = "Waist", name = "Sharkbait Harness Girdle", sources = { [14]=94372, [15]=94373, [16]=95660 } },
                { id = 159633, slot = "Weapon", name = "Sharkbait's Fishhook", sources = { [14]=95412, [15]=95413, [16]=95797 } },
                { id = 159227, slot = "Wrist", name = "Silk Cuffs of the Skycap'n", sources = { [14]=94961, [15]=95751, [16]=95752 } },
            },
        },
        {
            index              = 2,
            name               = "Council o' Captains",
            journalEncounterID = 2093,
            dungeonEncounterID = 2094,
            achievements       = {
            },
            loot = {
                { id = 158351, slot = "Feet", name = "Dashing Bilge Rat Shoes", sources = { [14]=94354, [15]=94355, [16]=95750 } },
                { id = 159297, slot = "Legs", name = "Silver-Trimmed Breeches", sources = { [14]=95050, [15]=98448, [16]=98449 } },
                { id = 159130, slot = "Ranged", name = "Captain's Diplomacy", sources = { [14]=94876, [15]=95463, [16]=95464 } },
                { id = 158346, slot = "Waist", name = "Sailcloth Waistband", sources = { [14]=94347, [15]=95748, [16]=95749 } },
                { id = 159132, slot = "Weapon", name = "Jolly's Boot Dagger", sources = { [14]=94878, [15]=95482, [16]=95483 } },
                { id = 158311, slot = "Wrist", name = "Concealed Fencing Plates", sources = { [14]=94316, [15]=94317, [16]=95659 } },
                { id = 159356, slot = "Wrist", name = "Raoul's Barrelhook Bracers", sources = { [14]=95128, [15]=95129, [16]=98395 } },
            },
        },
        {
            index              = 3,
            name               = "Ring of Booty",
            journalEncounterID = 2094,
            dungeonEncounterID = 2095,
            soloTip            = "When the greased pig is thrown in, keep clicking it until you catch it. Then defeat ^Ludwig Von Tortollan^ and ^Trothak^.",
            achievements       = {
            },
            loot = {
                { id = 158356, slot = "Feet", name = "Shell-Kickers", sources = { [14]=94364, [15]=94365, [16]=95836 } },
                { id = 155892, slot = "Hands", name = "Bite-Resistant Chain Gloves", sources = { [14]=92536, [15]=95834, [16]=95835 } },
                { id = 155891, slot = "Hands", name = "Greasy Bacon-Grabbers", sources = { [14]=92535, [15]=95742, [16]=95743 } },
                { id = 155889, slot = "Hands", name = "Sharkhide Grips", sources = { [14]=92533, [15]=98440, [16]=98441 } },
                { id = 155890, slot = "Hands", name = "Sharktooth-Knuckled Grips", sources = { [14]=92534, [15]=95657, [16]=95658 } },
                { id = 158302, slot = "Legs", name = "Chum-Coated Leggings", sources = { [14]=94298, [15]=94299, [16]=95745 } },
                { id = 158361, slot = "Legs", name = "Sharkwater Waders", sources = { [14]=94374, [15]=94375, [16]=95661 } },
                { id = 159634, slot = "Two-Hand", name = "Jeweled Sharksplitter", sources = { [14]=95414, [15]=95515, [16]=95516 } },
                { id = 158305, slot = "Wrist", name = "Sea Dog's Cuffs", sources = { [14]=94304, [15]=94305, [16]=98442 } },
            },
        },
        {
            index              = 4,
            name               = "Harlan Sweete",
            journalEncounterID = 2095,
            dungeonEncounterID = 2096,
            aliases            = { "Lord Harlan Sweete" },
            achievements       = {
                { id = 12998, name = "That Sweete Booty", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 158301, slot = "Chest", name = "Ruffled Poet Blouse", sources = { [14]=94296, [15]=94297, [16]=95744 }, twSource = 287970 },
                { id = 155888, slot = "Head", name = "Irontide Captain's Hat", sources = { [14]=92532, [15]=98438, [16]=98439 }, twSource = 287967 },
                { id = 155885, slot = "Head", name = "Sea-Brawler's Greathelm", sources = { [14]=92529, [15]=95655, [16]=95656 }, twSource = 287958 },
                { id = 155886, slot = "Head", name = "Smartly Plumed Cap", sources = { [14]=92530, [15]=95740, [16]=95741 }, twSource = 287961 },
                { id = 155887, slot = "Head", name = "Sweete's Jeweled Headgear", sources = { [14]=92531, [15]=95832, [16]=95833 }, twSource = 287964 },
                { id = 159352, slot = "Shoulder", name = "Gaping Maw Shoulderguard", sources = { [14]=95122, [15]=95122, [16]=95122 }, twSource = 287976 },
                { id = 159299, slot = "Shoulder", name = "Gold-Tasseled Epaulets", sources = { [14]=95052, [15]=95053, [16]=95589 }, twSource = 287973 },
                { id = 159407, slot = "Shoulder", name = "Lockjaw Shoulderplate", sources = { [14]=95196, [15]=95196, [16]=95196 }, twSource = 287977 },
                { id = 159635, slot = "Weapon", name = "Bloody Tideturner", sources = { [14]=95415, [15]=95416, [16]=95417 } },
            },
            specialLoot = {
                { id = 246421, kind = "decor", name = "Stolen Ironforge Seat", decorID = 2238 },
                { id = 159842, kind = "mount", name = "Sharkbait's Favorite Crackers", mythicOnly = true },
            },
        },
    },

    exitNote    = "Talk to ^Flynn Fairwind^ to exit.",
    minExitNote = "Talk to Flynn to exit",

    routing = {
        -- 1. Skycap'n Kragg (boss 1).
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "Skycap'n Kragg",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 936 },
                    kind    = "path",
                    note    = "After zoning in, follow the path south through ^Smuggler's Run^ until you reach ^Skycap'n Kragg^.",
                    minNote = "South to Skycap'n Kragg",
                    points  = {
                        { 0.707, 0.370 },
                        { 0.697, 0.382 },
                        { 0.688, 0.409 },
                        { 0.688, 0.436 },
                        { 0.700, 0.449 },
                        { 0.705, 0.455 },
                        { 0.710, 0.482 },
                        { 0.724, 0.506 },
                        { 0.722, 0.548 },
                    },
                },
            },
        },
        -- 2. Council o' Captains (boss 2), over the bridge.
        {
            step      = 2,
            priority  = 1,
            bossIndex = 2,
            title     = "Council o' Captains",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 936 },
                    kind    = "path",
                    note    = "After defeating ^Skycap'n Kragg^, cross the bridge to the west into ^The Rum Quarter^, then follow the path northwest to ^Council o' Captains^.",
                    minNote = "West bridge to Council",
                    points  = {
                        { 0.685, 0.586 },
                        { 0.638, 0.571 },
                        { 0.534, 0.692 },
                        { 0.510, 0.709 },
                        { 0.474, 0.719 },
                        { 0.466, 0.677 },
                        { 0.455, 0.644 },
                    },
                },
            },
        },
        -- 3. Ring of Booty (boss 3). Optional, and left out once nothing is
        -- left to collect.
        {
            step      = 3,
            priority  = 1,
            bossIndex = 3,
            optional  = true,
            skipWhenCollected = true,
            title     = "Ring of Booty",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 936 },
                    kind    = "path",
                    note    = "After defeating ^Council o' Captains^, take the path west to reach the ^Ring of Booty^. Talk to ^Davey \"Two Eyes\"^ to begin the encounter.",
                    minNote = "West to Ring of Booty",
                    points  = {
                        { 0.430, 0.640 },
                        { 0.409, 0.644 },
                        { 0.389, 0.643 },
                        { 0.373, 0.641 },
                        { 0.351, 0.633 },
                        { 0.340, 0.648 },
                        { 0.320, 0.646 },
                    },
                },
            },
        },
        -- 4. Harlan Sweete (boss 4), over the north bridge.
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "Harlan Sweete",
            requires  = { },
            segments  = {
                {
                    when         = { mapID = 936 },
                    kind         = "path",
                    note         = "After completing the ^Ring of Booty^, backtrack east and take the small path up the hill on your left. Cross the long bridge north to reach ^Harlan Sweete^.",
                    minNote      = "East, north bridge to Harlan",
                    skipWhenBoss = 3,
                    skipNote     = "After defeating ^Council o' Captains^, take the path west, then the small path up the hill on your right. Cross the long bridge north to reach ^Harlan Sweete^.",
                    skipMinNote  = "West, north bridge to Harlan",
                    points       = {
                        { 0.320, 0.646 },
                        { 0.340, 0.648 },
                        { 0.351, 0.633 },
                        { 0.373, 0.641 },
                        { 0.386, 0.640 },
                        { 0.390, 0.625 },
                        { 0.391, 0.610 },
                        { 0.396, 0.587 },
                        { 0.397, 0.397 },
                        { 0.397, 0.333 },
                        { 0.387, 0.335 },
                    },
                    skipPoints   = {
                        { 0.430, 0.640 },
                        { 0.396, 0.587 },
                        { 0.397, 0.397 },
                        { 0.397, 0.333 },
                        { 0.387, 0.335 },
                    },
                },
            },
        },
    },
}
