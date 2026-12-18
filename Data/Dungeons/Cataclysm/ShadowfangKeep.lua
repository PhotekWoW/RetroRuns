-------------------------------------------------------------------------------
-- RetroRuns Data -- Shadowfang Keep
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Cataclysm dungeon, Patch 4.0.3  |  instanceID: 33  |  journalInstanceID: 64
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

RetroRuns_DungeonData[64] = {
    kind              = "dungeon",
    instanceID        = 33,
    journalInstanceID = 64,
    name              = "Shadowfang Keep",
    expansion         = "Cataclysm",
    difficultyModel   = "dungeonBinary",
    availableDifficulties = { 14, 15 },
    patch             = "4.0.3",
    routedIn          = "3.3.3",

    entrance = {
        mapID = 21,
        x     = 0.4480,
        y     = 0.6780,
    },

    gloryMeta = {
        id   = 4845,
        name = "Glory of the Cataclysm Hero",
        rewardItemID       = 62900,
        rewardMountSpellID = 88331,
        rewardName         = "Volcanic Stone Drake",
    },

    pois = {
        { mapID = 316, poiKind = "rare", rareNpc = "Deathsworn Captain", mapLabelPos = "above", points = { { 0.230, 0.744 }, { 0.284, 0.756 }, { 0.342, 0.760 }, { 0.396, 0.788 }, { 0.402, 0.438 }, { 0.436, 0.846 }, { 0.446, 0.308 }, { 0.448, 0.186 }, { 0.454, 0.412 }, { 0.454, 0.470 }, { 0.456, 0.244 }, { 0.504, 0.826 }, { 0.508, 0.500 }, { 0.522, 0.884 }, { 0.544, 0.940 }, { 0.560, 0.832 }, { 0.586, 0.532 }, { 0.614, 0.822 }, { 0.616, 0.874 }, { 0.638, 0.522 }, { 0.668, 0.846 }, { 0.678, 0.578 }, { 0.688, 0.788 }, { 0.706, 0.688 }, { 0.712, 0.628 } } },
    },

    trashLoot = {
        { id = 2292, slot = "Chest", name = "Necrology Robes", sources = { [14]=728 }, bind = "BoE" },
        { id = 6642, slot = "Chest", name = "Phantom Armor", sources = { [14]=2550 }, bind = "BoP", rareNpc = "Deathsworn Captain" },
        { id = 3194, slot = "Two-Hand", name = "Black Malice", sources = { [14]=1118 }, bind = "BoE" },
        { id = 2205, slot = "Two-Hand", name = "Duskbringer", sources = { [14]=668 }, bind = "BoE" },
        { id = 6641, slot = "Two-Hand", name = "Haunting Blade", sources = { [14]=2549 }, bind = "BoP", rareNpc = "Deathsworn Captain" },
        { id = 1318, slot = "Two-Hand", name = "Night Reaver", sources = { [14]=237 }, bind = "BoE" },
        { id = 1484, slot = "Two-Hand", name = "Witching Stave", sources = { [14]=307 }, bind = "BoE" },
        { id = 1935, slot = "Weapon", name = "Assassin's Blade", sources = { [14]=500 }, bind = "BoE" },
        { id = 1483, slot = "Weapon", name = "Face Smasher", sources = { [14]=306 }, bind = "BoE" },
        { id = 2807, slot = "Weapon", name = "Guillotine Axe", sources = { [14]=955 }, bind = "BoE" },
        { id = 1482, slot = "Weapon", name = "Shadowfang", sources = { [14]=305 }, bind = "BoE" },
        { id = 1974, slot = "Wrist", name = "Mindthrust Bracers", sources = { [14]=514 }, bind = "BoE" },
    },

    -- Love is in the Air's Crown Chemical Co., shown in the browser's event section.
    eventLabel       = "Love is in the Air",
    eventNote        = "During Love is in the Air, queue for the Crown Chemical Co. in the Dungeon Finder. These come from the {item} they drop.",
    eventHoliday     = true,
    eventNoteItemID  = 54537,
    eventBossName    = "The Crown Chemical Co.",
    eventEncounterID = 2879,
    eventLoot = {
        { id = 49715, slot = "Head", name = "Forever-Lovely Rose", sources = { [14]=24329, [15]=24329 } },
        { id = 50741, slot = "Head", name = "Vile Fumigator's Mask", sources = { [14]=24841, [15]=24841 } },
        { id = 50250, kind = "mount", name = "X-45 Heartbreaker" },
        { id = 232926, kind = "mount", name = "Love Witch's Sweeper" },
        { id = 50446, kind = "pet", name = "Toxic Wasteling" },
        { id = 50471, kind = "toy", name = "The Heartbreaker" },
    },

    bosses = {
        {
            index              = 1,
            name               = "Baron Ashbury",
            journalEncounterID = 96,
            dungeonEncounterID = 1069,
            achievements       = {
                { id = 5503, name = "Pardon Denied", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 6314, slot = "Back", name = "Wolfmaster Cape", sources = { [14]=2340 } },
                { id = 6324, slot = "Chest", name = "Robes of Arugal", sources = { [14]=2347, [15]=31799 } },
                { id = 63435, slot = "Feet", name = "Boots of the Predator", sources = { [15]=31801 } },
                { id = 63434, slot = "Hands", name = "Gloves of the Greymane Wall", sources = { [15]=31800 } },
                { id = 63436, slot = "Hands", name = "Traitor's Grips", sources = { [15]=31802 } },
                { id = 6323, slot = "Weapon", name = "Baron's Scepter", sources = { [14]=2346 } },
                { id = 63437, slot = "Wrist", name = "Baron Ashbury's Cuffs", sources = { [15]=31803 } },
            },
        },
        {
            index              = 2,
            name               = "Baron Silverlaine",
            journalEncounterID = 97,
            dungeonEncounterID = 1070,
            achievements       = {
            },
            loot = {
                { id = 63444, slot = "Feet", name = "Baron Silverlaine's Greaves", sources = { [15]=31806 } },
                { id = 63440, slot = "Feet", name = "Boots of Lingering Sorrow", sources = { [15]=31805 } },
                { id = 63439, slot = "Hands", name = "Gloves of the Uplifted Cup", sources = { [15]=31804 } },
                { id = 5254, slot = "Shoulder", name = "Rugged Spaulders", sources = { [14]=2021 } },
                { id = 132568, slot = "Shoulder", name = "Shadowfang Pauldrons", sources = { [14]=76401 } },
                { id = 132567, slot = "Waist", name = "Blindwatcher's Chain", sources = { [14]=76400 } },
                { id = 6319, slot = "Waist", name = "Girdle of the Blindwatcher", sources = { [14]=2343 } },
                { id = 5943, slot = "Wrist", name = "Rift Bracers", sources = { [14]=2209 } },
            },
        },
        {
            index              = 3,
            name               = "Commander Springvale",
            journalEncounterID = 98,
            dungeonEncounterID = 1071,
            achievements       = {
                { id = 5504, name = "To the Ground!", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 63448, slot = "Back", name = "Springvale's Cloak", sources = { [15]=31810 } },
                { id = 151069, slot = "Chest", name = "Breastplate of the Stilled Heart", sources = { [14]=89255, [15]=31809 } },
                { id = 151067, slot = "Feet", name = "Boots of Lingering Sorrow", sources = { [14]=89253 } },
                { id = 151068, slot = "Feet", name = "Boots of the Predator", sources = { [14]=89254 } },
                { id = 63446, slot = "Feet", name = "Haunting Footfalls", sources = { [15]=31808 } },
                { id = 151070, slot = "Hands", name = "Gloves of the Greymane Wall", sources = { [14]=89256 } },
                { id = 6320, slot = "Off-hand", name = "Commander's Crest", sources = { [14]=2344 } },
                { id = 63449, slot = "Shoulder", name = "Thieving Spaulders", sources = { [15]=31811 } },
                { id = 3191, slot = "Two-Hand", name = "Arced War Axe", sources = { [14]=1115, [15]=31807 } },
            },
        },
        {
            index              = 4,
            name               = "Lord Walden",
            journalEncounterID = 99,
            dungeonEncounterID = 1073,
            achievements       = {
            },
            loot = {
                { id = 6642, slot = "Chest", name = "Phantom Armor", sources = { [14]=2550, [15]=31812 } },
                { id = 63455, slot = "Head", name = "Blinders of the Follower", sources = { [15]=31816 } },
                { id = 6341, slot = "Off-hand", name = "Eerie Stable Lantern", sources = { [14]=2356 } },
                { id = 63452, slot = "Shoulder", name = "Burden of Lost Humanity", sources = { [15]=31813 } },
                { id = 63453, slot = "Waist", name = "Iron Will Girdle", sources = { [15]=31814 } },
                { id = 1292, slot = "Weapon", name = "Butcher's Cleaver", sources = { [14]=225 } },
                { id = 3230, slot = "Wrist", name = "Black Wolf Bracers", sources = { [14]=1148 } },
                { id = 132566, slot = "Wrist", name = "Dark Lupine Wraps", sources = { [14]=76399 } },
                { id = 63454, slot = "Wrist", name = "Double Dealing Bracers", sources = { [15]=31815 } },
            },
        },
        {
            index              = 5,
            name               = "Lord Godfrey",
            journalEncounterID = 100,
            dungeonEncounterID = 1072,
            scenarioCriteriaID = 34406,
            achievements       = {
                { id = 5505, name = "Bullet Time", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 63458, slot = "Chest", name = "Lord Walden's Breastplate", sources = { [15]=31819 } },
                { id = 157617, slot = "Chest", name = "Wolfshide Vest", sources = { [15]=93803 } },
                { id = 151071, slot = "Hands", name = "Gloves of the Uplifted Cup", sources = { [14]=89257 } },
                { id = 63462, slot = "Head", name = "Helm of Untold Stories", sources = { [15]=31822 } },
                { id = 151072, slot = "Head", name = "Worgen Hunter's Helm", sources = { [14]=89258, [15]=31820 } },
                { id = 151073, slot = "Legs", name = "Greaves of the Misguided", sources = { [14]=89259, [15]=31824 } },
                { id = 3748, slot = "Shoulder", name = "Feline Mantle", sources = { [14]=1388 } },
                { id = 63465, slot = "Shoulder", name = "Mantle of Loss", sources = { [15]=31825 } },
                { id = 63463, slot = "Shoulder", name = "Mantle of the Eastern Lords", sources = { [15]=31823 } },
                { id = 6641, slot = "Two-Hand", name = "Haunting Blade", sources = { [14]=2549 } },
                { id = 6318, slot = "Two-Hand", name = "Odo's Ley Staff", sources = { [14]=2342 } },
                { id = 63461, slot = "Two-Hand", name = "Staff of Isolation", sources = { [15]=31821 } },
                { id = 6220, slot = "Weapon", name = "Meteor Shard", sources = { [14]=2303, [15]=31817 } },
                { id = 63457, slot = "Wrist", name = "Shackles of Undeath", sources = { [15]=31818 } },
            },
            specialLoot = {
                { id = 244655, kind = "decor", name = "Gilnean Circular Rug", decorID = 1445 },
            },
        },
    },

    exitNote    = "None available",
    minExitNote = "None available",

    routing = {
        -- 1. Baron Ashbury (boss 1).
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "Baron Ashbury",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 310 },
                    kind    = "path",
                    note    = "After zoning in, take a hard right and follow the path to ^Baron Ashbury^.",
                    minNote = "Hard right path to Baron",
                    points  = {
                        { 0.701, 0.576 },
                        { 0.726, 0.497 },
                        { 0.711, 0.485 },
                        { 0.699, 0.527 },
                        { 0.680, 0.512 },
                        { 0.621, 0.441 },
                        { 0.610, 0.451 },
                        { 0.596, 0.508 },
                        { 0.615, 0.529 },
                        { 0.585, 0.641 },
                        { 0.613, 0.655 },
                        { 0.604, 0.697 },
                        { 0.640, 0.720 },
                    },
                },
            },
        },

        -- 2. Baron Silverlaine (boss 2). Ivar opens the door after Ashbury's
        -- dialog; the stairwell down is marked.
        {
            step      = 2,
            priority  = 1,
            bossIndex = 2,
            title     = "Baron Silverlaine",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 310 },
                    kind    = "path",
                    note    = "After defeating ^Baron Ashbury^ and witnessing some dialog, follow the packleader around the corner and he will open a door for you. Follow the long path to a stairwell leading down to ^Baron Silverlaine^.",
                    minNote = "Follow packleader, path to Silverlaine's stairs",
                    points  = {
                        { 0.639, 0.719 },
                        { 0.604, 0.699 },
                        { 0.615, 0.662 },
                        { 0.594, 0.649 },
                        { 0.569, 0.669 },
                        { 0.444, 0.595 },
                        { 0.399, 0.433 },
                        { 0.398, 0.377 },
                        { 0.378, 0.320 },
                        { 0.356, 0.306 },
                        { 0.333, 0.311 },
                        { 0.300, 0.346 },
                        { 0.261, 0.468 },
                        { 0.193, 0.430 },
                        { 0.080, 0.855 },
                        { 0.131, 0.889 },
                    },
                },
                {
                    when        = { mapID = 310 },
                    kind        = "poi",
                    mapLabel    = "Downstairs to Silverlaine",
                    mapLabelPos = "upper-right",
                    points      = {
                        { 0.151, 0.858 },
                    },
                },
            },
        },

        -- 3. Commander Springvale (boss 3).
        {
            step      = 3,
            priority  = 1,
            bossIndex = 3,
            title     = "Commander Springvale",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 310 },
                    kind    = "path",
                    note    = "After killing ^Baron Silverlaine^, go back upstairs and take a left. Follow this path until you reach ^Commander Springvale^.",
                    minNote = "Upstairs, left to Springvale",
                    points  = {
                        { 0.155, 0.843 },
                        { 0.142, 0.895 },
                        { 0.202, 0.926 },
                        { 0.257, 0.715 },
                        { 0.273, 0.694 },
                        { 0.278, 0.641 },
                    },
                },
            },
        },

        -- 4. Lord Walden (boss 4). Down the east stairwell, along the wall
        -- on 316, then up the spiral staircase on 312.
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "Lord Walden",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 310 },
                    kind    = "path",
                    note    = "After defeating ^Springvale^, go down the stairs on the east side of the room.",
                    minNote = "Take east stairwell",
                    points  = {
                        { 0.292, 0.659 },
                        { 0.304, 0.717 },
                        { 0.337, 0.706 },
                        { 0.354, 0.688 },
                        { 0.359, 0.661 },
                    },
                },
                {
                    when    = { mapID = 316 },
                    kind    = "path",
                    note    = "Follow the path along the wall to reach the other side of the keep.",
                    minNote = "Follow path along wall",
                    points  = {
                        { 0.243, 0.740 },
                        { 0.312, 0.759 },
                        { 0.463, 0.827 },
                        { 0.485, 0.863 },
                        { 0.495, 0.868 },
                        { 0.510, 0.830 },
                        { 0.516, 0.837 },
                        { 0.524, 0.869 },
                        { 0.548, 0.889 },
                        { 0.533, 0.937 },
                        { 0.561, 0.954 },
                        { 0.586, 0.873 },
                        { 0.666, 0.872 },
                        { 0.734, 0.636 },
                        { 0.446, 0.459 },
                        { 0.420, 0.467 },
                        { 0.409, 0.449 },
                        { 0.414, 0.425 },
                        { 0.429, 0.410 },
                        { 0.445, 0.419 },
                        { 0.500, 0.203 },
                        { 0.467, 0.192 },
                        { 0.422, 0.324 },
                        { 0.438, 0.334 },
                        { 0.445, 0.316 },
                    },
                },
                {
                    when    = { mapID = 312 },
                    kind    = "path",
                    note    = "Continue following the path through ^The Vacant Den^ and climb a long, spiral staircase. You will find ^Lord Walden^ in a small room at the top.",
                    minNote = "Continue through The Vacant Den to Walden",
                    points  = {
                        { 0.514, 0.652 },
                        { 0.447, 0.614 },
                        { 0.562, 0.188 },
                        { 0.676, 0.253 },
                        { 0.532, 0.806 },
                        { 0.486, 0.793 },
                        { 0.447, 0.808 },
                        { 0.434, 0.873 },
                        { 0.461, 0.930 },
                        { 0.514, 0.913 },
                        { 0.526, 0.869 },
                    },
                },
            },
        },

        -- 5. Lord Godfrey (boss 5). Through the gate Ivar opens, up the
        -- stairwell across 313 and 314, then his chamber on 315.
        {
            step      = 5,
            priority  = 1,
            bossIndex = 5,
            title     = "Lord Godfrey",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 313 },
                    kind    = "path",
                    note    = "After defeating ^Lord Walden^, the packleader will open the gate. Proceed up the stairwell.",
                    minNote = "Through gate, up stairwell",
                    points  = {
                        { 0.572, 0.450 },
                        { 0.607, 0.303 },
                        { 0.552, 0.267 },
                        { 0.466, 0.276 },
                        { 0.387, 0.363 },
                        { 0.356, 0.466 },
                        { 0.351, 0.564 },
                        { 0.374, 0.672 },
                        { 0.518, 0.812 },
                    },
                },
                {
                    when    = { mapID = 314 },
                    kind    = "path",
                    note    = "Continue climbing the stairwell.",
                    minNote = "Continue climbing stairwell",
                    points  = {
                        { 0.401, 0.712 },
                        { 0.435, 0.755 },
                        { 0.481, 0.780 },
                        { 0.511, 0.676 },
                        { 0.466, 0.630 },
                        { 0.446, 0.553 },
                        { 0.457, 0.475 },
                        { 0.494, 0.411 },
                        { 0.542, 0.394 },
                        { 0.590, 0.380 },
                        { 0.608, 0.299 },
                        { 0.535, 0.267 },
                        { 0.453, 0.280 },
                        { 0.392, 0.352 },
                        { 0.358, 0.437 },
                    },
                },
                {
                    when    = { mapID = 315 },
                    kind    = "path",
                    note    = "When you arrive at the top of the stairwell, you will be in ^Lord Godfrey's Chamber^. Clear the trash and the packleader will enter the room and open the door. Go through it to find the final boss, ^Lord Godfrey^.",
                    minNote = "Clear trash then Godfrey",
                    points  = {
                        { 0.527, 0.759 },
                        { 0.611, 0.445 },
                        { 0.724, 0.516 },
                        { 0.741, 0.451 },
                        { 0.706, 0.379 },
                    },
                },
            },
        },
    },
}
