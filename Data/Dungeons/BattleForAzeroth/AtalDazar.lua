-------------------------------------------------------------------------------
-- RetroRuns Data -- Atal'Dazar
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Battle for Azeroth dungeon, Patch 8.0.1  |  instanceID: 1763  |  journalInstanceID: 968
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

RetroRuns_DungeonData[968] = {
    kind              = "dungeon",
    instanceID        = 1763,
    journalInstanceID = 968,
    name              = "Atal'Dazar",
    expansion         = "Battle for Azeroth",
    difficultyModel   = "dungeonTiered",
    availableDifficulties = { 14, 15, 16 },
    patch             = "8.0.1",
    routedIn          = "3.7.4",
    timewalking       = true,

    entrance = {
        mapID = 862,
        x     = 0.4331,
        y     = 0.3947,
    },

    gloryMeta = {
        id   = 12812,
        name = "Glory of the Wartorn Hero",
        rewardItemID       = 161215,
        rewardName         = "Reins of the Obsidian Krolusk",
    },

    -- Instance-wide achievements with no single boss; every boss lists them.
    raidAchievements = {
        { id = 12270, name = "Bringing Hexy Back", meta = true, soloable = "kinda" },
    },

    bosses = {
        {
            index              = 1,
            name               = "Priestess Alun'za",
            journalEncounterID = 2082,
            dungeonEncounterID = 2084,
            achievements       = {
                { id = 12272, name = "Gold Fever", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 155861, slot = "Feet", name = "Embellished Ritual Sabatons", sources = { [14]=92511, [15]=95616, [16]=95617 } },
                { id = 158313, slot = "Legs", name = "Legplates of Beaten Gold", sources = { [14]=94320, [15]=94321, [16]=95626 } },
                { id = 158322, slot = "Off-hand", name = "Aureus Vessel", sources = { [14]=95525, [15]=95526, [16]=95527 } },
                { id = 158321, slot = "Ranged", name = "Wand of Zealous Purification", sources = { [14]=94325, [15]=94326, [16]=95498 } },
                { id = 158306, slot = "Waist", name = "Belt of Gleaming Determination", sources = { [14]=94306, [15]=94307, [16]=95580 } },
                { id = 158347, slot = "Waist", name = "Cincture of Glittering Gold", sources = { [14]=94348, [15]=98388, [16]=98389 } },
                { id = 158309, slot = "Wrist", name = "Wristlinks of Alchemical Transfusion", sources = { [14]=94312, [15]=94313, [16]=98383 } },
            },
        },
        {
            index              = 2,
            name               = "Vol'kaal",
            journalEncounterID = 2036,
            dungeonEncounterID = 2085,
            achievements       = {
            },
            loot = {
                { id = 158375, slot = "Back", name = "Drape of the Loyal Vassal", sources = { [14]=94392, [15]=97055, [16]=97056 } },
                { id = 158317, slot = "Hands", name = "Gauntlets of Eternal Service", sources = { [14]=94324, [15]=98384, [16]=98385 } },
                { id = 159445, slot = "Hands", name = "Grips of the Everlasting Guardian", sources = { [14]=95254, [15]=95736, [16]=95737 } },
                { id = 155869, slot = "Legs", name = "Shambling Berserker's Leggings", sources = { [14]=92519, [15]=95577, [16]=95578 } },
                { id = 159632, slot = "Weapon", name = "Adulation Enforcer", sources = { [14]=95411, [15]=95490, [16]=95491 } },
                { id = 158348, slot = "Wrist", name = "Wraps of Everliving Fealty", sources = { [14]=94349, [15]=95544, [16]=95545 } },
            },
        },
        {
            index              = 3,
            name               = "Rezan",
            journalEncounterID = 2083,
            dungeonEncounterID = 2086,
            achievements       = {
            },
            loot = {
                { id = 158303, slot = "Feet", name = "Devilsaur Worshiper's Sandals", sources = { [14]=94300, [15]=94301, [16]=95541 } },
                { id = 155868, slot = "Legs", name = "Kilt of Fanatical Consumption", sources = { [14]=92518, [15]=98377, [16]=98378 } },
                { id = 158713, slot = "Off-hand", name = "Disc of Indomitable Will", sources = { [14]=94668, [15]=94669, [16]=94670 } },
                { id = 158711, slot = "Ranged", name = "Hallowed Ossein Longbow", sources = { [14]=94665, [15]=94666, [16]=94667 } },
                { id = 160269, slot = "Weapon", name = "Soulrending Claw", sources = { [14]=96264, [15]=96265, [16]=96266 } },
                { id = 160214, slot = "Wrist", name = "Venerated Raptorhide Bindings", sources = { [14]=96220, [15]=96221, [16]=96222 } },
            },
        },
        {
            index              = 4,
            name               = "Yazma",
            journalEncounterID = 2030,
            dungeonEncounterID = 2087,
            achievements       = {
                { id = 12273, name = "It's Lit!", meta = true, soloable = "no" },
            },
            loot = {
                { id = 159233, slot = "Chest", name = "Loa Betrayer's Vestments", sources = { [14]=94967, [15]=94968, [16]=95554 }, twSource = 287992 },
                { id = 155860, slot = "Chest", name = "Spymaster's Wrap", sources = { [14]=92510, [15]=95573, [16]=95574 }, twSource = 287980 },
                { id = 158308, slot = "Feet", name = "Souldrifting Sabatons", sources = { [14]=94310, [15]=94311, [16]=98382 } },
                { id = 159358, slot = "Head", name = "Coif of the Court Spider", sources = { [14]=95131, [15]=98398, [16]=98399 }, twSource = 287995 },
                { id = 158315, slot = "Head", name = "Secret Spinner's Miter", sources = { [14]=94322, [15]=95542, [16]=95543 }, twSource = 287989 },
                { id = 155866, slot = "Head", name = "Soulspun Casque", sources = { [14]=92516, [15]=95620, [16]=95621 }, twSource = 287983 },
                { id = 158304, slot = "Shoulder", name = "Mantle of Fastidious Machinations", sources = { [14]=94302, [15]=94303, [16]=95579 }, twSource = 287986 },
                { id = 158323, slot = "Weapon", name = "Soulrender's Fang", sources = { [14]=94328, [15]=94329, [16]=95469 } },
                { id = 160212, slot = "Wrist", name = "Shadowshroud Vambraces", sources = { [14]=96215, [15]=96216, [16]=96217 } },
            },
        },
    },

    exitNote    = "Backtrack straight to the east to reach the exit.",
    minExitNote = "Backtrack east to exit",

    routing = {
        -- 1. Priestess Alun'za (boss 1).
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "Priestess Alun'za",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 934 },
                    kind    = "path",
                    note    = "After zoning in, take the stairs on your left and follow the path south, then climb the stairs to the west to reach ^Priestess Alun'za^.",
                    minNote = "South, up stairs to Alun'za",
                    points  = {
                        { 0.748, 0.500 },
                        { 0.746, 0.515 },
                        { 0.700, 0.515 },
                        { 0.690, 0.522 },
                        { 0.690, 0.585 },
                        { 0.689, 0.655 },
                        { 0.687, 0.700 },
                        { 0.669, 0.713 },
                        { 0.668, 0.750 },
                        { 0.668, 0.780 },
                        { 0.655, 0.782 },
                        { 0.612, 0.782 },
                        { 0.585, 0.805 },
                    },
                },
            },
        },
        -- 2. Rezan (boss 3), down in the pit.
        {
            step      = 2,
            priority  = 1,
            bossIndex = 3,
            title     = "Rezan",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 934 },
                    kind    = "path",
                    note    = "After defeating ^Priestess Alun'za^, take the stairs north and click the ^Ancient Switch^ on your right to open the gate. Go through the gate and immediately jump over the ledge to reach ^Rezan^ down below.",
                    minNote = "North to switch, then down to pits",
                    points  = {
                        { 0.548, 0.792 },
                        { 0.549, 0.628 },
                        { 0.582, 0.597 },
                    },
                },
                {
                    -- Noteless, so the leg above keeps the pane.
                    when        = { mapID = 934 },
                    kind        = "poi",
                    poiSize     = 21,
                    mapLabel    = "Click Switch",
                    mapLabelPos = "lower-right",
                    points      = {
                        { 0.5614, 0.6553 },
                    },
                },
                {
                    -- He patrols the whole floor.
                    when      = { mapID = 935 },
                    kind      = "path",
                    bossRoams = true,
                    note      = "^Rezan^ patrols all of the ^Sacrificial Pits^. Find him and engage.",
                    minNote   = "Find Rezan",
                    points    = {
                        { 0.580, 0.757 },
                        { 0.520, 0.770 },
                        { 0.475, 0.768 },
                    },
                },
            },
        },
        -- 3. Vol'kaal (boss 2).
        {
            step      = 3,
            priority  = 1,
            bossIndex = 2,
            title     = "Vol'kaal",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 935 },
                    kind    = "path",
                    note    = "After defeating ^Rezan^, take the stairs in the southeast corner back up.",
                    minNote = "Southeast stairs up",
                    points  = {
                        { 0.475, 0.768 },
                        { 0.520, 0.770 },
                        { 0.580, 0.757 },
                        { 0.610, 0.760 },
                        { 0.635, 0.800 },
                        { 0.660, 0.842 },
                    },
                },
                {
                    when    = { mapID = 934 },
                    kind    = "path",
                    note    = "At the top of the stairs, follow the ramp back up and cross the bridge west to the middle. Then go north through the open gate and up the stairs to reach ^Vol'kaal^.",
                    minNote = "Back to middle, north to Vol'kaal",
                    points  = {
                        { 0.629, 0.606 },
                        { 0.640, 0.603 },
                        { 0.648, 0.580 },
                        { 0.648, 0.530 },
                        { 0.647, 0.487 },
                        { 0.635, 0.487 },
                        { 0.580, 0.487 },
                        { 0.549, 0.487 },
                        { 0.549, 0.440 },
                        { 0.549, 0.335 },
                        { 0.549, 0.260 },
                        { 0.549, 0.226 },
                        { 0.549, 0.195 },
                        { 0.549, 0.178 },
                    },
                },
            },
        },
        -- 4. Yazma (boss 4).
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "Yazma",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 934 },
                    kind    = "path",
                    note    = "After defeating ^Vol'kaal^, go back down the stairs south to the middle, then go west up the stairs and around the left side to reach ^Yazma^.",
                    minNote = "South to middle, west to Yazma",
                    points  = {
                        { 0.549, 0.185 },
                        { 0.549, 0.226 },
                        { 0.549, 0.260 },
                        { 0.549, 0.335 },
                        { 0.549, 0.440 },
                        { 0.548, 0.485 },
                        { 0.413, 0.484 },
                        { 0.413, 0.533 },
                        { 0.374, 0.533 },
                        { 0.358, 0.520 },
                    },
                },
            },
        },
    },
}
