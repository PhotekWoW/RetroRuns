-------------------------------------------------------------------------------
-- RetroRuns Data -- Tol Dagor
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Battle for Azeroth dungeon, Patch 8.0.1  |  instanceID: 1771  |  journalInstanceID: 1002
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

RetroRuns_DungeonData[1002] = {
    kind              = "dungeon",
    instanceID        = 1771,
    journalInstanceID = 1002,
    name              = "Tol Dagor",
    expansion         = "Battle for Azeroth",
    difficultyModel   = "dungeonTiered",
    availableDifficulties = { 14, 15, 16 },
    patch             = "8.0.1",
    routedIn          = "3.6.1",

    entrance = {
        mapID = 1169,
        x     = 0.3971,
        y     = 0.6789,
    },

    gloryMeta = {
        id   = 12812,
        name = "Glory of the Wartorn Hero",
        rewardItemID       = 161215,
        rewardName         = "Reins of the Obsidian Krolusk",
    },

    pois = {
        { mapID = 975, poiKind = "key", mapLabel = "Discarded Cell Key", mapLabelPos = "legend-topleft",
          availableDifficulties = { 16 },
          hintNote = "A ^Discarded Cell Key^ can spawn at any of these spots. It opens the cell where ^Gol'than the Malodorous^ is summoned. Rogues, blacksmiths, engineers and mechagnomes can open the cell without one.",
          navPoint = { 0.645, 0.455 },
          points = { { 0.549, 0.262 }, { 0.522, 0.292 }, { 0.680, 0.358 }, { 0.493, 0.445 }, { 0.645, 0.455 }, { 0.390, 0.468 } } },
        { mapID = 976, poiKind = "key", mapLabel = "Discarded Cell Key", mapLabelPos = "legend-topleft",
          availableDifficulties = { 16 },
          hintNote = "A ^Discarded Cell Key^ can spawn at any of these spots. It opens the cell where ^Gol'than the Malodorous^ is summoned. Rogues, blacksmiths, engineers and mechagnomes can open the cell without one.",
          navPoint = { 0.494, 0.307 },
          points = { { 0.494, 0.307 }, { 0.458, 0.322 }, { 0.421, 0.361 }, { 0.493, 0.428 }, { 0.367, 0.582 }, { 0.425, 0.585 }, { 0.457, 0.712 } } },
        { mapID = 976, poiKind = "rare", rareNpc = "Gol'than the Malodorous", mapLabelPos = "legend-topleft",
          availableDifficulties = { 16 },
          hintNote = "Open this cell with a ^Discarded Cell Key^ or by picking the lock. Click the ^Filthy Bucket^ through the hole in its back wall to summon the rare. Mythic only, before ^Jes Howlis^ dies.",
          points = { { 0.376, 0.547 } } },
    },

    trashLoot = {
        { id = 160704, kind = "pet", name = "Filthy Bucket", mythicOnly = true, rareNpc = "Gol'than the Malodorous" },
    },

    bosses = {
        {
            index              = 1,
            name               = "The Sand Queen",
            journalEncounterID = 2097,
            dungeonEncounterID = 2101,
            achievements       = {
            },
            loot = {
                { id = 159392, slot = "Legs", name = "Gaoler's Chainmail Gaiters", sources = { [14]=95177, [15]=95871, [16]=95872 } },
                { id = 159668, slot = "Off-hand", name = "Rattling Jar of Eyes", sources = { [14]=96085, [15]=96308, [16]=96309 } },
                { id = 159656, slot = "Two-Hand", name = "Halberd of the Unwary Guard", sources = { [14]=95443, [15]=95501, [16]=95502 } },
                { id = 160215, slot = "Waist", name = "Sewer Grate Girdle", sources = { [14]=96223, [15]=96224, [16]=96225 } },
                { id = 160110, slot = "Weapon", name = "Warglaive of the Sand Queen", sources = { [14]=96121, [15]=96122, [16]=96123 } },
                { id = 159332, slot = "Wrist", name = "Wristguards of the Sandswimmer", sources = { [14]=95098, [15]=95099, [16]=98473 } },
            },
        },
        {
            index              = 2,
            name               = "Jes Howlis",
            journalEncounterID = 2098,
            dungeonEncounterID = 2102,
            achievements       = {
            },
            loot = {
                { id = 159293, slot = "Back", name = "Turncoat's Cape", sources = { [14]=95046, [15]=97051, [16]=97052 } },
                { id = 159363, slot = "Feet", name = "Gnawed Iron Fetters", sources = { [14]=95137, [15]=95138, [16]=96219 } },
                { id = 159266, slot = "Hands", name = "Claw-Slit Brawler's Handwraps", sources = { [14]=95012, [15]=95776, [16]=95777 } },
                { id = 159306, slot = "Legs", name = "Singe-Blotched Britches", sources = { [14]=95062, [15]=95598, [16]=95599 } },
                { id = 159666, slot = "Off-hand", name = "Improvised Riot Shield", sources = { [14]=95453, [15]=95519, [16]=95520 } },
                { id = 159131, slot = "Weapon", name = "Howlis' Crystal Shiv", sources = { [14]=94877, [15]=95480, [16]=95481 } },
            },
        },
        {
            index              = 3,
            name               = "Knight Captain Valyri",
            journalEncounterID = 2099,
            dungeonEncounterID = 2103,
            achievements       = {
                { id = 12457, name = "Remix to Ignition", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 159444, slot = "Feet", name = "Gunpowder-Scoured Sabatons", sources = { [14]=95253, [15]=95689, [16]=95690 } },
                { id = 159343, slot = "Feet", name = "Spark Dampening Footpads", sources = { [14]=95114, [15]=98484, [16]=98485 } },
                { id = 159390, slot = "Hands", name = "Sure-Grip Munition Handlers", sources = { [14]=95175, [15]=95867, [16]=95868 } },
                { id = 159277, slot = "Legs", name = "Wild Pyromancer's Trousers", sources = { [14]=95027, [15]=95028, [16]=95788 } },
                { id = 159333, slot = "Waist", name = "Cincture of the Azerite Arsenal", sources = { [14]=95100, [15]=95101, [16]=98474 } },
                { id = 159274, slot = "Waist", name = "Knight Captain's Waistcord", sources = { [14]=95023, [15]=95785, [16]=95786 } },
                { id = 159389, slot = "Wrist", name = "Flint-Linked Wristguards", sources = { [14]=95173, [15]=95174, [16]=95866 } },
                { id = 159441, slot = "Wrist", name = "Valyri's Fire-Proof Bracers", sources = { [14]=95247, [15]=95248, [16]=95688 } },
            },
        },
        {
            index              = 4,
            name               = "Overseer Korgus",
            journalEncounterID = 2096,
            dungeonEncounterID = 2104,
            achievements       = {
                { id = 12462, name = "Shot Through the Heart", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 159440, slot = "Chest", name = "Ashvane Warden's Cuirass", sources = { [14]=95245, [15]=95246, [16]=95687 } },
                { id = 159268, slot = "Chest", name = "Inmate's Straight Robe", sources = { [14]=95014, [15]=95015, [16]=95778 } },
                { id = 159334, slot = "Head", name = "Flashpowder Hood", sources = { [14]=95102, [15]=98475, [16]=98476 } },
                { id = 159391, slot = "Head", name = "Hood of the Dark Reaper", sources = { [14]=95176, [15]=95869, [16]=95870 } },
                { id = 159414, slot = "Head", name = "Overseer's Riot Helmet", sources = { [14]=95207, [15]=95636, [16]=95637 } },
                { id = 159657, slot = "Ranged", name = "Korgus' Blackpowder Rifle", sources = { [14]=95444, [15]=95465, [16]=95466 } },
                { id = 159393, slot = "Shoulder", name = "Cannoneer's Mantle", sources = { [14]=95178, [15]=95873, [16]=95874 } },
                { id = 159331, slot = "Shoulder", name = "Pistoleer's Spaulders", sources = { [14]=95096, [15]=95097, [16]=98472 } },
                { id = 159129, slot = "Two-Hand", name = "Flamecaster Botefeux", sources = { [14]=94875, [15]=95507, [16]=95508 } },
                { id = 159658, slot = "Weapon", name = "Cudgel of Correctional Oversight", sources = { [14]=95445, [15]=95486, [16]=95487 } },
            },
        },
    },

    exitNote    = "Talk to ^Taelia^ to exit.",
    minExitNote = "Talk to Taelia to exit",

    routing = {
        -- 1. The Sand Queen (boss 1).
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "The Sand Queen",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 974 },
                    kind    = "path",
                    note    = "After zoning in, proceed ahead towards the building to spawn the encounter with ^The Sand Queen^.",
                    minNote = "Ahead to spawn The Sand Queen",
                    points  = {
                        { 0.725, 0.582 },
                        { 0.537, 0.534 },
                    },
                },
            },
        },
        -- 2. Jes Howlis (boss 2), through the sewer and up into the prison.
        {
            step      = 2,
            priority  = 1,
            bossIndex = 2,
            title     = "Jes Howlis",
            requires  = { },
            segments  = {
                {
                    when            = { mapID = 974 },
                    kind            = "poi",
                    note            = "After killing ^The Sand Queen^, enter the sewer behind her.",
                    minNote         = "Enter sewer behind boss",
                    noMarker        = true,
                    highlightCircle = true,
                    points          = {
                        { 0.513, 0.477 },
                    },
                },
                {
                    when    = { mapID = 975 },
                    kind    = "path",
                    note    = "Inside ^The Drain^, follow the linear path to a door and up the stairs at the northeast end of the room.",
                    minNote = "Linear path to stairs",
                    points  = {
                        { 0.639, 0.498 },
                        { 0.466, 0.868 },
                        { 0.324, 0.723 },
                        { 0.373, 0.629 },
                        { 0.520, 0.332 },
                        { 0.626, 0.435 },
                        { 0.666, 0.348 },
                        { 0.521, 0.199 },
                    },
                },
                {
                    when    = { mapID = 976 },
                    kind    = "path",
                    note    = "Inside ^The Brig^, follow the linear path to the southwest map exit labeled ^Detention Block^.",
                    minNote = "Southwest to Detention Block",
                    points  = {
                        { 0.664, 0.541 },
                        { 0.693, 0.470 },
                        { 0.544, 0.326 },
                        { 0.512, 0.323 },
                        { 0.418, 0.524 },
                        { 0.504, 0.617 },
                        { 0.478, 0.738 },
                        { 0.432, 0.755 },
                        { 0.294, 0.611 },
                        { 0.250, 0.692 },
                        { 0.350, 0.801 },
                    },
                },
                {
                    -- Noteless, so the leg above keeps the pane.
                    when            = { mapID = 976 },
                    kind            = "poi",
                    noMarker        = true,
                    highlightCircle = true,
                    points          = {
                        { 0.376, 0.836 },
                    },
                },
                {
                    when    = { mapID = 977 },
                    kind    = "path",
                    note    = "Inside the ^Detention Block^, follow the linear path west until you reach ^Jes Howlis^.",
                    minNote = "West to Jes Howlis",
                    points  = {
                        { 0.406, 0.819 },
                        { 0.595, 0.406 },
                        { 0.478, 0.297 },
                        { 0.351, 0.594 },
                        { 0.372, 0.643 },
                    },
                },
            },
        },
        -- 3. Knight Captain Valyri (boss 3), up into the Officer's Quarters.
        {
            step      = 3,
            priority  = 1,
            bossIndex = 3,
            title     = "Knight Captain Valyri",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 977 },
                    kind    = "path",
                    note    = "After killing ^Jes Howlis^, exit northwest to the ^Officer's Quarters^.",
                    minNote = "Northwest to Officer's Quarters",
                    points  = {
                        { 0.398, 0.639 },
                        { 0.274, 0.541 },
                        { 0.235, 0.616 },
                        { 0.238, 0.637 },
                    },
                },
                {
                    -- Noteless, so the leg above keeps the pane.
                    when            = { mapID = 977 },
                    kind            = "poi",
                    noMarker        = true,
                    highlightCircle = true,
                    points          = {
                        { 0.254, 0.660 },
                    },
                },
                {
                    when    = { mapID = 978 },
                    kind    = "path",
                    note    = "In the ^Officer Quarters^, follow the linear path to the northeast map exit labeled ^Overseer's Redoubt^.",
                    minNote = "Northeast to Overseer's Redoubt",
                    points  = {
                        { 0.276, 0.717 },
                        { 0.405, 0.851 },
                        { 0.517, 0.594 },
                        { 0.410, 0.483 },
                        { 0.480, 0.332 },
                        { 0.540, 0.391 },
                        { 0.568, 0.325 },
                    },
                },
                {
                    -- Noteless, so the leg above keeps the pane.
                    when            = { mapID = 978 },
                    kind            = "poi",
                    noMarker        = true,
                    highlightCircle = true,
                    points          = {
                        { 0.581, 0.264 },
                    },
                },
                {
                    when    = { mapID = 979 },
                    kind    = "path",
                    note    = "Follow the path southwest until you reach ^Knight Captain Valyri^.",
                    minNote = "Follow path southwest to Valyri",
                    points  = {
                        { 0.496, 0.222 },
                        { 0.442, 0.240 },
                        { 0.264, 0.618 },
                        { 0.487, 0.833 },
                    },
                },
            },
        },
        -- 4. Overseer Korgus (boss 4), up to the Overseer's Summit.
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "Overseer Korgus",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 979 },
                    kind    = "path",
                    note    = "After defeating ^Knight Captain Valyri^, continue northeast to ^Overseer's Summit^.",
                    minNote = "Northeast to Overseer's Summit",
                    points  = {
                        { 0.524, 0.777 },
                        { 0.673, 0.473 },
                        { 0.668, 0.444 },
                    },
                },
                {
                    -- Noteless, so the leg above keeps the pane.
                    when            = { mapID = 979 },
                    kind            = "poi",
                    noMarker        = true,
                    highlightCircle = true,
                    points          = {
                        { 0.659, 0.401 },
                    },
                },
                {
                    when    = { mapID = 980 },
                    kind    = "path",
                    note    = "You will find ^Overseer Korgus^ patrolling around the far end of ^Overseer's Summit^.",
                    minNote = "Overseer Korgus ahead",
                    points  = {
                        { 0.605, 0.282 },
                        { 0.613, 0.339 },
                        { 0.573, 0.411 },
                        { 0.573, 0.482 },
                        { 0.463, 0.708 },
                        { 0.433, 0.704 },
                    },
                },
            },
        },
    },
}
