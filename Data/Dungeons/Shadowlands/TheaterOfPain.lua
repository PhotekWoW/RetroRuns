-------------------------------------------------------------------------------
-- RetroRuns Data -- Theater of Pain
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Shadowlands dungeon, Patch 9.0.1  |  instanceID: 2293  |  journalInstanceID: 1187
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

RetroRuns_DungeonData[1187] = {
    kind              = "dungeon",
    instanceID        = 2293,
    journalInstanceID = 1187,
    name              = "Theater of Pain",
    expansion         = "Shadowlands",
    difficultyModel   = "dungeonBinary",
    availableDifficulties = { 14, 15, 16 },
    unsavedDifficulties = { 15 },
    patch             = "9.0.1",
    routedIn          = "3.7.6",

    entrance = {
        mapID = 1536,
        x     = 0.5311,
        y     = 0.5296,
    },

    gloryMeta = {
        id   = 14322,
        name = "Glory of the Shadowlands Hero",
        rewardItemID       = 184183,
        rewardMountSpellID = 344659,
        rewardName         = "Voracious Gorger",
    },

    bosses = {
        {
            index              = 1,
            name               = "An Affront of Challengers",
            journalEncounterID = 2397,
            dungeonEncounterID = 2391,
            scenarioCriteriaID = 48437,
            achievements       = {
                { id = 14297, name = "Three Choose One", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 178795, slot = "Chest", name = "Vest of Concealed Secrets", sources = { [14]=111503, [15]=111503, [16]=111503 } },
                { id = 178799, slot = "Head", name = "Amphitheater Stalker's Hood", sources = { [14]=111507, [15]=111507, [16]=111507 } },
                { id = 178800, slot = "Legs", name = "Galvanized Oxxein Legguards", sources = { [14]=111508, [15]=111508, [16]=111508 } },
                { id = 178803, slot = "Shoulder", name = "Plague-Licked Amice", sources = { [14]=111511, [15]=111511, [16]=111511 } },
                { id = 178866, slot = "Two-Hand", name = "Dessia's Decimating Decapitator", sources = { [14]=111561, [15]=111561, [16]=111561 } },
            },
        },
        {
            index              = 2,
            name               = "Gorechop",
            journalEncounterID = 2401,
            dungeonEncounterID = 2365,
            achievements       = {
                { id = 14607, name = "Fresh Meat!", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 178793, slot = "Chest", name = "Abdominal Securing Chestguard", sources = { [14]=111501, [15]=111501, [16]=111501 } },
                { id = 178798, slot = "Hands", name = "Grips of Overwhelming Beatings", sources = { [14]=111506, [15]=111506, [16]=111506 } },
                { id = 178806, slot = "Wrist", name = "Contaminated Gauze Wristwraps", sources = { [14]=111514, [15]=111514, [16]=111514 } },
            },
        },
        {
            index              = 3,
            name               = "Xav the Unfallen",
            journalEncounterID = 2390,
            dungeonEncounterID = 2366,
            achievements       = {
            },
            loot = {
                { id = 178794, slot = "Chest", name = "Triumphant Combatant's Chainmail", sources = { [14]=111502, [15]=111502, [16]=111502 } },
                { id = 178801, slot = "Legs", name = "Fearless Challenger's Leggings", sources = { [14]=111509, [15]=111509, [16]=111509 } },
                { id = 178865, slot = "Two-Hand", name = "Xav's Pike of Authority", sources = { [14]=111560, [15]=111560, [16]=111560 } },
                { id = 178789, slot = "Weapon", name = "Fleshcrafter's Knife", sources = { [14]=111499, [15]=111499, [16]=111499 } },
                { id = 178864, slot = "Weapon", name = "Gorebound Predator's Gavel", sources = { [14]=111559, [15]=111559, [16]=111559 } },
                { id = 178863, slot = "Weapon", name = "Gorestained Cleaver", sources = { [14]=111558, [15]=111558, [16]=111558 } },
                { id = 178807, slot = "Wrist", name = "Pit Fighter's Wristguards", sources = { [14]=111515, [15]=111515, [16]=111515 } },
            },
        },
        {
            index              = 4,
            name               = "Kul'tharok",
            journalEncounterID = 2389,
            dungeonEncounterID = 2364,
            achievements       = {
            },
            loot = {
                { id = 178792, slot = "Chest", name = "Soulsewn Vestments", sources = { [14]=111500, [15]=111500, [16]=111500 } },
                { id = 178796, slot = "Feet", name = "Boots of Shuddering Matter", sources = { [14]=111504, [15]=111504, [16]=111504 } },
                { id = 178805, slot = "Waist", name = "Girdle of Shattered Dreams", sources = { [14]=111513, [15]=111513, [16]=111513 } },
            },
        },
        {
            index              = 5,
            name               = "Mordretha, the Endless Empress",
            journalEncounterID = 2417,
            dungeonEncounterID = 2404,
            -- Where she stands, 70 yards from the game's own map icon.
            mapSpot            = { mapID = 1683, x = 0.507, y = 0.464 },
            aliases            = { "Mordretha" },
            scenarioCriteriaID = 48440,
            achievements       = {
                { id = 14533, name = "Royal Rumble", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 178797, slot = "Feet", name = "Vanquished Usurper's Footpads", sources = { [14]=111505, [15]=111505, [16]=111505 } },
                { id = 178867, slot = "Off-hand", name = "Barricade of the Endless Empire", sources = { [14]=111562, [15]=111562, [16]=111562 } },
                { id = 178868, slot = "Off-hand", name = "Deathwalker's Promise", sources = { [14]=111563, [15]=111563, [16]=111563 } },
                { id = 178802, slot = "Shoulder", name = "Unyielding Combatant's Pauldrons", sources = { [14]=111510, [15]=111510, [16]=111510 } },
                { id = 178804, slot = "Waist", name = "Fallen Empress's Cord", sources = { [14]=111512, [15]=111512, [16]=111512 } },
            },
        },
    },

    exitNote    = "Run up the south stairwell to exit.",
    minExitNote = "South stairs to exit",

    routing = {
        -- 1. An Affront of Challengers (boss 1).
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "An Affront of Challengers",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1683 },
                    kind    = "path",
                    note    = "After zoning in, go straight ahead to the middle of the arena to reach ^An Affront of Challengers^.",
                    minNote = "Ahead to Affront of Challengers",
                    points  = {
                        { 0.506, 0.740 },
                        { 0.506, 0.659 },
                        { 0.506, 0.576 },
                    },
                },
            },
        },
        -- 2. Gorechop (boss 2), in the west wing.
        {
            step      = 2,
            priority  = 1,
            bossIndex = 2,
            title     = "Gorechop",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1683 },
                    kind    = "path",
                    note    = "After defeating ^An Affront of Challengers^, you will be sent to the lower level after a brief dialog.",
                    minNote = "Wait for dialog",
                    points  = {
                        { 0.506, 0.576 },
                        { 0.505, 0.521 },
                    },
                },
                {
                    when    = { mapID = 1684 },
                    kind    = "path",
                    note    = "At the bottom, take the stairs west to enter the ^Barrow of Carnage^.",
                    minNote = "Take the west stairs",
                    points  = {
                        { 0.321, 0.341 },
                        { 0.267, 0.319 },
                        { 0.238, 0.305 },
                        { 0.222, 0.295 },
                        { 0.192, 0.280 },
                    },
                },
                {
                    when    = { mapID = 1686 },
                    kind    = "path",
                    note    = "Go west to the end of the hall and turn left. Follow the round room to the far side and take the ramp down.",
                    minNote = "West, left, then ramp down",
                    points  = {
                        { 0.820, 0.704 },
                        { 0.793, 0.681 },
                        { 0.753, 0.659 },
                        { 0.699, 0.621 },
                        { 0.639, 0.605 },
                        { 0.601, 0.587 },
                        { 0.574, 0.576 },
                        { 0.539, 0.554 },
                        { 0.469, 0.521 },
                        { 0.407, 0.516 },
                        { 0.385, 0.557 },
                        { 0.373, 0.606 },
                        { 0.361, 0.632 },
                        { 0.321, 0.636 },
                        { 0.299, 0.671 },
                        { 0.279, 0.699 },
                        { 0.250, 0.696 },
                        { 0.212, 0.674 },
                        { 0.185, 0.636 },
                        { 0.172, 0.584 },
                    },
                },
                {
                    when    = { mapID = 1687 },
                    kind    = "path",
                    note    = "At the bottom of the ramp, follow the hall east to reach ^Gorechop^.",
                    minNote = "East to Gorechop",
                    points  = {
                        { 0.170, 0.621 },
                        { 0.178, 0.554 },
                        { 0.205, 0.494 },
                        { 0.240, 0.467 },
                        { 0.299, 0.446 },
                        { 0.359, 0.461 },
                        { 0.439, 0.501 },
                        { 0.519, 0.542 },
                        { 0.579, 0.578 },
                        { 0.599, 0.587 },
                    },
                },
            },
        },
        -- 3. Xav the Unfallen (boss 3), in the southeast wing.
        {
            step      = 3,
            priority  = 1,
            bossIndex = 3,
            title     = "Xav the Unfallen",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1687 },
                    kind    = "path",
                    note    = "After defeating ^Gorechop^, take the door on the south side of the room and ride the lift up.",
                    minNote = "South door, lift up",
                    points  = {
                        { 0.689, 0.659 },
                        { 0.664, 0.734 },
                        { 0.656, 0.771 },
                        { 0.644, 0.838 },
                    },
                },
                {
                    when    = { mapID = 1686 },
                    kind    = "path",
                    note    = "At the top, go north into the main room, then east to leave the ^Barrow of Carnage^.",
                    minNote = "North, then east out",
                    points  = {
                        { 0.642, 0.835 },
                        { 0.659, 0.749 },
                        { 0.667, 0.725 },
                        { 0.689, 0.674 },
                        { 0.739, 0.659 },
                        { 0.793, 0.681 },
                        { 0.820, 0.704 },
                    },
                },
                {
                    when    = { mapID = 1684 },
                    kind    = "path",
                    note    = "Cross the middle and take the stairs southeast. In the ^Chamber of Conquest^, go left and follow the loop around to ^Xav the Unfallen^.",
                    minNote = "Southeast, loop left to Xav",
                    points  = {
                        { 0.192, 0.280 },
                        { 0.222, 0.295 },
                        { 0.238, 0.305 },
                        { 0.267, 0.319 },
                        { 0.321, 0.341 },
                        { 0.356, 0.419 },
                        { 0.381, 0.472 },
                        { 0.399, 0.509 },
                        { 0.424, 0.546 },
                        { 0.457, 0.621 },
                        { 0.509, 0.572 },
                        { 0.531, 0.542 },
                        { 0.554, 0.516 },
                        { 0.583, 0.487 },
                        { 0.611, 0.546 },
                        { 0.639, 0.599 },
                        { 0.674, 0.666 },
                        { 0.704, 0.734 },
                        { 0.669, 0.778 },
                        { 0.639, 0.808 },
                        { 0.604, 0.846 },
                        { 0.579, 0.879 },
                        { 0.562, 0.834 },
                    },
                },
            },
        },
        -- 4. Kul'tharok (boss 4), in the north wing.
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "Kul'tharok",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1684 },
                    kind    = "path",
                    note    = "After defeating ^Xav the Unfallen^, leave through the northwest side of the room and go back to the middle. Then take the stairs north.",
                    minNote = "Back to middle, north stairs",
                    points  = {
                        { 0.525, 0.765 },
                        { 0.504, 0.707 },
                        { 0.479, 0.686 },
                        { 0.457, 0.621 },
                        { 0.424, 0.546 },
                        { 0.399, 0.509 },
                        { 0.381, 0.472 },
                        { 0.356, 0.419 },
                        { 0.321, 0.341 },
                        { 0.319, 0.235 },
                        { 0.320, 0.187 },
                        { 0.320, 0.127 },
                        { 0.320, 0.108 },
                    },
                },
                {
                    -- The portals branch, so the Radar sits this leg out.
                    when      = { mapID = 1685 },
                    kind      = "path",
                    hideRadar = true,
                    note      = "In the ^Altars of Agony^, the goal is to use portals to reach the boss at the end. Kill a ^Portal Guardian^, pick up an ^Orb^, and place it in an ^Orb Holder^ to unlock each portal. Take whichever path you like; they all lead to ^Kul'tharok^.",
                    minNote   = "Portals to Kul'tharok",
                    points    = {
                        { 0.714, 0.910 },
                        { 0.713, 0.834 },
                        { 0.712, 0.801 },
                        { 0.679, 0.801 },
                        { 0.656, 0.783 },
                        { 0.637, 0.734 },
                        { 0.639, 0.689 },
                        { 0.606, 0.689 },
                        { 0.584, 0.689 },
                        { 0.559, 0.690 },
                        { 0.524, 0.693 },
                        { 0.517, 0.648 },
                        { 0.511, 0.626 },
                    },
                },
                {
                    -- Noteless and last, so the leg above keeps the pane and its line ends here.
                    when        = { mapID = 1685 },
                    kind        = "poi",
                    mapLabel    = "Take Portal",
                    mapLabelPos = "above",
                    points      = {
                        { 0.511, 0.626 },
                    },
                },
            },
        },
        -- 5. Mordretha, the Endless Empress (boss 5), back in the arena.
        {
            step      = 5,
            priority  = 1,
            bossIndex = 5,
            title     = "Mordretha, the Endless Empress",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1685 },
                    kind    = "path",
                    note    = "After defeating ^Kul'tharok^, leave through the south side of the room and take the stairs back to the middle.",
                    minNote = "South, stairs to middle",
                    points  = {
                        { 0.712, 0.686 },
                        { 0.712, 0.734 },
                        { 0.712, 0.786 },
                        { 0.713, 0.834 },
                        { 0.714, 0.910 },
                    },
                },
                {
                    when    = { mapID = 1684 },
                    kind    = "path",
                    note    = "Click the ^Teleporter^ in the middle of the room and ride it back up to the arena.",
                    minNote = "Click Teleporter",
                    points  = {
                        { 0.320, 0.108 },
                        { 0.320, 0.127 },
                        { 0.320, 0.187 },
                        { 0.319, 0.235 },
                        { 0.321, 0.341 },
                    },
                },
                {
                    when    = { mapID = 1683 },
                    kind    = "path",
                    note    = "Back in the arena, defeat ^Mordretha^.",
                    minNote = "Kill Mordretha",
                    points  = {
                        { 0.505, 0.521 },
                        { 0.506, 0.490 },
                    },
                },
            },
        },
    },
}
