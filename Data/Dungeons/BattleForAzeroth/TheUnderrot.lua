-------------------------------------------------------------------------------
-- RetroRuns Data -- The Underrot
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Battle for Azeroth dungeon, Patch 8.0.1  |  instanceID: 1841  |  journalInstanceID: 1022
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

RetroRuns_DungeonData[1022] = {
    kind              = "dungeon",
    instanceID        = 1841,
    journalInstanceID = 1022,
    name              = "The Underrot",
    expansion         = "Battle for Azeroth",
    difficultyModel   = "dungeonTiered",
    availableDifficulties = { 14, 15, 16 },
    patch             = "8.0.1",
    routedIn          = "3.6.2",

    entrance = {
        mapID = 863,
        x     = 0.5140,
        y     = 0.6490,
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
            name               = "Elder Leaxa",
            journalEncounterID = 2157,
            dungeonEncounterID = 2111,
            achievements       = {
                { id = 12498, name = "Taint Nobody Got Time For That", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 159443, slot = "Legs", name = "Legplates of Profane Sacrifice", sources = { [14]=95251, [15]=95252, [16]=95735 } },
                { id = 159402, slot = "Waist", name = "Waistguard of Sanguine Fervor", sources = { [14]=95190, [15]=98427, [16]=98428 } },
                { id = 159652, slot = "Weapon", name = "Leaxa's Thought-Piercer", sources = { [14]=95439, [15]=95496, [16]=95497 } },
                { id = 159324, slot = "Wrist", name = "Blood Elder's Bindings", sources = { [14]=95087, [15]=95088, [16]=95721 } },
            },
        },
        {
            index              = 2,
            name               = "Cragmaw the Infested",
            journalEncounterID = 2131,
            dungeonEncounterID = 2118,
            achievements       = {
            },
            loot = {
                { id = 159436, slot = "Feet", name = "Fluorescent Flora Stompers", sources = { [14]=95241, [15]=95733, [16]=95734 } },
                { id = 159396, slot = "Feet", name = "Waders of the Infested", sources = { [14]=95182, [15]=95183, [16]=98426 } },
                { id = 159382, slot = "Hands", name = "Blood Tick Crushers", sources = { [14]=95164, [15]=98417, [16]=98418 } },
                { id = 159344, slot = "Hands", name = "Underrot Grotto Tenders", sources = { [14]=95115, [15]=98486, [16]=98487 } },
                { id = 159269, slot = "Legs", name = "Darklight Legwarmers", sources = { [14]=95016, [15]=95017, [16]=95716 } },
                { id = 159325, slot = "Waist", name = "Bloodfeaster Belt", sources = { [14]=95089, [15]=95090, [16]=95722 } },
                { id = 159653, slot = "Weapon", name = "Bile-Stained Crawg Tusks", sources = { [14]=96087, [15]=96490, [16]=96491 } },
                { id = 159134, slot = "Weapon", name = "Heart-Piercing Stalactite", sources = { [14]=94880, [15]=95478, [16]=95479 } },
                { id = 159433, slot = "Wrist", name = "Phosphorescent Armplates", sources = { [14]=95235, [15]=95236, [16]=95732 } },
                { id = 159275, slot = "Wrist", name = "Wristwraps of Twined Morels", sources = { [14]=95024, [15]=95718, [16]=95719 } },
            },
        },
        {
            index              = 3,
            name               = "Sporecaller Zancha",
            journalEncounterID = 2130,
            dungeonEncounterID = 2112,
            achievements       = {
                { id = 12549, name = "Not a Fun Guy", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 159292, slot = "Back", name = "Sporecaller's Shroud", sources = { [14]=95045, [15]=98373, [16]=98374 } },
                { id = 159270, slot = "Feet", name = "Blood Warder's Moccasins", sources = { [14]=95018, [15]=95019, [16]=95717 } },
                { id = 159384, slot = "Legs", name = "Corpuscular Greaves", sources = { [14]=95166, [15]=98419, [16]=98420 } },
                { id = 159338, slot = "Legs", name = "Pustule Bearer's Pants", sources = { [14]=95106, [15]=95729, [16]=95730 } },
                { id = 159665, slot = "Off-hand", name = "Targe of the Ancient Warder", sources = { [14]=95452, [15]=95523, [16]=95524 } },
                { id = 159654, slot = "Two-Hand", name = "Corruption Borne Headlopper", sources = { [14]=95441, [15]=95467, [16]=95468 } },
                { id = 159410, slot = "Waist", name = "Zancha's Venerated Greatbelt", sources = { [14]=95201, [15]=95202, [16]=95630 } },
            },
        },
        {
            index              = 4,
            name               = "Unbound Abomination",
            journalEncounterID = 2158,
            dungeonEncounterID = 2123,
            soloTip            = "Kill adds to keep advancing the fight until he's dead.",
            achievements       = {
                { id = 12499, name = "Sporely Alive", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 159241, slot = "Chest", name = "Blood-Drenched Robes", sources = { [14]=94978, [15]=94979, [16]=95759 } },
                { id = 159432, slot = "Chest", name = "Breastplate of Arterial Protection", sources = { [14]=95233, [15]=95234, [16]=95731 } },
                { id = 159330, slot = "Chest", name = "Gore-Splattered Vest", sources = { [14]=95095, [15]=95725, [16]=95726 } },
                { id = 159253, slot = "Hands", name = "Gloves of Staunched Wounds", sources = { [14]=94996, [15]=95708, [16]=95709 } },
                { id = 159446, slot = "Head", name = "Greathelm of the Putrid Path", sources = { [14]=95255, [15]=95738, [16]=95739 } },
                { id = 159381, slot = "Head", name = "Visage of Bloody Horrors", sources = { [14]=95163, [15]=98415, [16]=98416 } },
                { id = 159385, slot = "Shoulder", name = "Amalgamated Abomination Spaulders", sources = { [14]=95167, [15]=98421, [16]=98422 } },
                { id = 159267, slot = "Shoulder", name = "Pauldrons of Vile Corruption", sources = { [14]=95013, [15]=95714, [16]=95715 } },
                { id = 159323, slot = "Shoulder", name = "Shoulders of the Sanguine Monstrosity", sources = { [14]=95085, [15]=95086, [16]=95720 } },
                { id = 159655, slot = "Two-Hand", name = "Vile Exsanguinator", sources = { [14]=95442, [15]=95505, [16]=95506 } },
            },
            specialLoot = {
                { id = 160829, kind = "mount", name = "Underrot Crawg Harness", mythicOnly = true },
            },
        },
    },

    exitNote    = "Talk to ^Brann Bronzebeard^ to be teleported back to the entrance.",
    minExitNote = "Talk to Brann for teleport",

    routing = {
        -- 1. Elder Leaxa (boss 1).
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "Elder Leaxa",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1041 },
                    kind    = "path",
                    note    = "After zoning in, take either path ahead to reach ^Elder Leaxa^.",
                    minNote = "Ahead to Elder Leaxa",
                    points  = {
                        { 0.454, 0.880 },
                        { 0.457, 0.844 },
                        { 0.452, 0.790 },
                        { 0.442, 0.756 },
                        { 0.425, 0.715 },
                        { 0.418, 0.677 },
                        { 0.431, 0.636 },
                        { 0.426, 0.594 },
                        { 0.458, 0.555 },
                    },
                },
            },
        },
        -- 2. Cragmaw the Infested (boss 2).
        {
            step      = 2,
            priority  = 1,
            bossIndex = 2,
            title     = "Cragmaw the Infested",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1041 },
                    kind    = "path",
                    note    = "After killing ^Elder Leaxa^, exit east and continue until you reach ^Cragmaw the Infested^.",
                    minNote = "East to Cragmaw",
                    points  = {
                        { 0.506, 0.526 },
                        { 0.547, 0.530 },
                        { 0.615, 0.606 },
                        { 0.704, 0.557 },
                    },
                },
            },
        },
        -- 3. Sporecaller Zancha (boss 3).
        {
            step      = 3,
            priority  = 1,
            bossIndex = 3,
            title     = "Sporecaller Zancha",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1041 },
                    kind    = "path",
                    note    = "After defeating ^Cragmaw the Infested^, continue north to ^Sporecaller Zancha^.",
                    minNote = "North to Sporecaller",
                    points  = {
                        { 0.753, 0.504 },
                        { 0.773, 0.457 },
                        { 0.766, 0.338 },
                        { 0.676, 0.289 },
                    },
                },
            },
        },
        -- 4. Unbound Abomination (boss 4), past the dead end and down to
        --    Ruin's Descent.
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "Unbound Abomination",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1041 },
                    kind    = "path",
                    note    = "After killing ^Sporecaller Zancha^, follow the path west and kill the two ^Faceless Corruptor^ at the dead end. Walk ahead to be transported to ^Ruin's Descent^.",
                    minNote = "West to dead end, kill Faceless Corruptors",
                    points  = {
                        { 0.613, 0.279 },
                        { 0.572, 0.288 },
                        { 0.554, 0.354 },
                        { 0.469, 0.337 },
                        { 0.437, 0.237 },
                        { 0.402, 0.207 },
                    },
                },
                {
                    when    = { mapID = 1042 },
                    kind    = "path",
                    note    = "After teleporting, kill ^Unbound Abomination^.",
                    minNote = "Kill Unbound Abomination",
                    points  = { },
                },
            },
        },
    },
}
