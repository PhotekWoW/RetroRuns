-------------------------------------------------------------------------------
-- RetroRuns Data -- The MOTHERLODE!!
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Battle for Azeroth dungeon, Patch 8.0.1  |  instanceID: 1594  |  journalInstanceID: 1012
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

RetroRuns_DungeonData[1012] = {
    kind              = "dungeon",
    instanceID        = 1594,
    journalInstanceID = 1012,
    name              = "The MOTHERLODE!!",
    expansion         = "Battle for Azeroth",
    difficultyModel   = "dungeonTiered",
    availableDifficulties = { 14, 15, 16 },
    unsavedDifficulties = { 15 },
    patch             = "8.0.1",
    routedIn          = "3.6.3",

    entrance = {
        alliance = {
            mapID = 862,
            x     = 0.3920,
            y     = 0.7140,
        },
        horde = {
            mapID = 1165,
            x     = 0.4460,
            y     = 0.9270,
        },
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
            name               = "Coin-Operated Crowd Pummeler",
            journalEncounterID = 2109,
            dungeonEncounterID = 2105,
            achievements       = {
                { id = 12855, name = "Pitch Invasion", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 159357, slot = "Hands", name = "Linked Pummeler Grips", sources = { [14]=95130, [15]=98396, [16]=98397 } },
                { id = 155864, slot = "Hands", name = "Power-Assisted Vicegrips", sources = { [14]=92514, [15]=95618, [16]=95619 } },
                { id = 158350, slot = "Legs", name = "Rowdy Reveler's Legwraps", sources = { [14]=94352, [15]=94353, [16]=95547 } },
                { id = 159663, slot = "Off-hand", name = "G0-4W4Y Crowd Repeller", sources = { [14]=95450, [15]=95517, [16]=95518 } },
                { id = 159638, slot = "Two-Hand", name = "Electro-Arm Bludgeoner", sources = { [14]=95422, [15]=95889, [16]=95890 } },
                { id = 158353, slot = "Wrist", name = "Servo-Arm Bindings", sources = { [14]=94358, [15]=94359, [16]=95584 } },
            },
        },
        {
            index              = 2,
            name               = "Azerokk",
            journalEncounterID = 2114,
            dungeonEncounterID = 2106,
            achievements       = {
            },
            loot = {
                { id = 159336, slot = "Feet", name = "Mercenary Miner's Boots", sources = { [14]=95104, [15]=95727, [16]=95728 } },
                { id = 159679, slot = "Feet", name = "Sabatons of Rampaging Elements", sources = { [14]=95531, [15]=95653, [16]=95654 } },
                { id = 159231, slot = "Hands", name = "Mine Rat's Handwarmers", sources = { [14]=94965, [15]=95550, [16]=95551 } },
                { id = 159226, slot = "Waist", name = "Excavator's Safety Belt", sources = { [14]=94960, [15]=95548, [16]=95549 } },
                { id = 159361, slot = "Waist", name = "Shalebiter Interlinked Chain", sources = { [14]=95134, [15]=98402, [16]=98403 } },
                { id = 159725, slot = "Waist", name = "Unscrupulous Geologist's Belt", sources = { [14]=95534, [15]=95614, [16]=95615 } },
                { id = 158357, slot = "Wrist", name = "Bindings of Enraged Earth", sources = { [14]=94366, [15]=94367, [16]=98391 } },
                { id = 158359, slot = "Wrist", name = "Stonefury Vambraces", sources = { [14]=94370, [15]=94371, [16]=95628 } },
            },
        },
        {
            index              = 3,
            name               = "Rixxa Fluxflame",
            journalEncounterID = 2115,
            dungeonEncounterID = 2107,
            aliases            = { "Rixxa Fluxfume" },
            achievements       = {
            },
            loot = {
                { id = 159287, slot = "Back", name = "Cloak of Questionable Intent", sources = { [14]=95040, [15]=98375, [16]=98376 } },
                { id = 159235, slot = "Feet", name = "Deranged Alchemist's Slippers", sources = { [14]=94971, [15]=94972, [16]=95556 } },
                { id = 159305, slot = "Hands", name = "Corrosive Handler's Gloves", sources = { [14]=95061, [15]=95596, [16]=95597 } },
                { id = 158341, slot = "Legs", name = "Chemical Blaster's Legguards", sources = { [14]=94342, [15]=98386, [16]=98387 } },
                { id = 159451, slot = "Legs", name = "Leadplate Legguards", sources = { [14]=95263, [15]=95264, [16]=95696 } },
                { id = 159639, slot = "Ranged", name = "P.A.C.I.F.I.S.T. Mk7", sources = { [14]=95423, [15]=95460, [16]=95461 } },
                { id = 159240, slot = "Wrist", name = "Rixxa's Sweat-Wicking Cuffs", sources = { [14]=94977, [15]=95559, [16]=95560 } },
            },
        },
        {
            index              = 4,
            name               = "Mogul Razdunk",
            journalEncounterID = 2116,
            dungeonEncounterID = 2108,
            achievements       = {
                { id = 12854, name = "Ready for Raiding VI", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 158349, slot = "Chest", name = "Petticoat of the Self-Stylized Azerite Baron", sources = { [14]=94350, [15]=94351, [16]=95546 } },
                { id = 158307, slot = "Chest", name = "Shrapnel-Dampening Chestguard", sources = { [14]=94308, [15]=94309, [16]=98381 } },
                { id = 159298, slot = "Chest", name = "Venture Co. Plenipotentiary Vest", sources = { [14]=95051, [15]=95587, [16]=95588 } },
                { id = 158364, slot = "Head", name = "High Altitude Turban", sources = { [14]=94377, [15]=95585, [16]=95586 } },
                { id = 159360, slot = "Shoulder", name = "Crashguard Spaulders", sources = { [14]=95133, [15]=98400, [16]=98401 } },
                { id = 159232, slot = "Shoulder", name = "Exquisitely Aerodynamic Shoulderpads", sources = { [14]=94966, [15]=95552, [16]=95553 } },
                { id = 159415, slot = "Shoulder", name = "Skyscorcher Pauldrons", sources = { [14]=95208, [15]=95638, [16]=95639 } },
                { id = 159641, slot = "Weapon", name = "G3T-00t", sources = { [14]=95424, [15]=95492, [16]=95493 } },
            },
        },
    },

    exitNote    = "Behind the boss area, hop in ^Razdunk's Ride^ for a shortcut to the exit.",
    minExitNote = "Behind boss area, ride car to exit",

    routing = {
        -- 1. Coin-Operated Crowd Pummeler (boss 1).
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "Coin-Operated Crowd Pummeler",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1010 },
                    kind    = "path",
                    note    = "After zoning in, follow the path straight ahead all the way to ^Coin-Operated Crowd Pummeler^.",
                    minNote = "Ahead to Crowd Pummeler",
                    points  = {
                        { 0.525, 0.819 },
                        { 0.552, 0.738 },
                        { 0.541, 0.639 },
                        { 0.495, 0.631 },
                        { 0.498, 0.561 },
                        { 0.493, 0.527 },
                        { 0.478, 0.508 },
                    },
                },
            },
        },
        -- 2. Azerokk (boss 2).
        {
            step      = 2,
            priority  = 1,
            bossIndex = 2,
            title     = "Azerokk",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1010 },
                    kind    = "path",
                    note    = "After defeating ^Crowd Pummeler^, continue northwest until you reach ^Azerokk^.",
                    minNote = "Northwest to Azerokk",
                    points  = {
                        { 0.424, 0.461 },
                        { 0.378, 0.471 },
                        { 0.337, 0.461 },
                        { 0.360, 0.436 },
                        { 0.342, 0.405 },
                        { 0.305, 0.357 },
                        { 0.300, 0.294 },
                    },
                },
            },
        },
        -- 3. Rixxa Fluxflame (boss 3).
        {
            step      = 3,
            priority  = 1,
            bossIndex = 3,
            title     = "Rixxa Fluxflame",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1010 },
                    kind    = "path",
                    note    = "After killing ^Azerokk^, continue east until you reach ^Rixxa Fluxflame^. You can skip the mine cart ride.",
                    minNote = "East to Rixxa",
                    points  = {
                        { 0.320, 0.240 },
                        { 0.351, 0.198 },
                        { 0.376, 0.219 },
                        { 0.392, 0.250 },
                        { 0.535, 0.205 },
                    },
                },
            },
        },
        -- 4. Mogul Razdunk (boss 4).
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "Mogul Razdunk",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1010 },
                    kind    = "path",
                    note    = "After defeating ^Rixxa Fluxflame^, continue east and go up the long hill to reach the final boss, ^Mogul Razdunk^.",
                    minNote = "East up hill to Razdunk",
                    points  = {
                        { 0.588, 0.198 },
                        { 0.659, 0.205 },
                        { 0.734, 0.299 },
                        { 0.728, 0.330 },
                        { 0.713, 0.353 },
                    },
                },
            },
        },
    },
}
