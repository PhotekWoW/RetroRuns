-------------------------------------------------------------------------------
-- RetroRuns Data -- Waycrest Manor
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Battle for Azeroth dungeon, Patch 8.0.1  |  instanceID: 1862  |  journalInstanceID: 1021
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

-- Every door ends the same way: the Catacombs walk to the Waycrests, then
-- Gorak Tul.
local catacombsLeg = {
    when    = { mapID = 1018 },
    kind    = "path",
    note    = "Continue down into the ^Catacombs^ and pull ^Lord Waycrest^ from across the barricade. This will trigger the boss encounter with ^Lord and Lady Waycrest^.",
    minNote = "In Catacombs, use range pull on Waycrest",
    points  = {
        { 0.341, 0.510 },
        { 0.334, 0.596 },
        { 0.344, 0.690 },
        { 0.381, 0.777 },
        { 0.436, 0.849 },
        { 0.516, 0.865 },
        { 0.514, 0.544 },
    },
}

-- 5. Gorak Tul (boss 5), down the crevice.
local gorakTulStep = {
    step      = 5,
    priority  = 1,
    bossIndex = 5,
    title     = "Gorak Tul",
    requires  = { },
    segments  = {
        {
            when    = { mapID = 1018 },
            kind    = "path",
            note    = "After defeating ^Lord and Lady Waycrest^, jump into the crevice and go east down a ramp that leads to the final boss, ^Gorak Tul^.",
            minNote = "Jump in crevice, east to Gorak",
            points  = {
                { 0.511, 0.551 },
                { 0.516, 0.467 },
                { 0.573, 0.455 },
                { 0.657, 0.388 },
            },
        },
    },
}

-- The upper left door's route: Heartsbane Triad first.
local upperLeftRoute = {
    -- 1. Heartsbane Triad (boss 1), over the ballroom ledge.
    {
        step      = 1,
        priority  = 1,
        bossIndex = 1,
        title     = "Heartsbane Triad",
        requires  = { },
        segments  = {
            {
                when    = { mapID = 1016 },
                kind    = "path",
                note    = "Following the ^upper left^ route, go west and jump over the ledge to reach the ^Heartsbane Triad^.",
                minNote = "Upper left path leads to Heartsbane Triad",
                points  = {
                    { 0.513, 0.530 },
                    { 0.487, 0.542 },
                    { 0.464, 0.598 },
                    { 0.314, 0.601 },
                    { 0.237, 0.640 },
                },
            },
        },
    },
    -- 2. Soulbound Goliath (boss 2).
    {
        step      = 2,
        priority  = 1,
        bossIndex = 2,
        title     = "Soulbound Goliath",
        requires  = { },
        segments  = {
            {
                when    = { mapID = 1015 },
                kind    = "path",
                note    = "After defeating the ^Heartsbane Triad^, exit the room to the east. Go north down the hallway and take a right to reach ^Soulbound Goliath^.",
                minNote = "North down hallway then right to Goliath",
                points  = {
                    { 0.333, 0.698 },
                    { 0.380, 0.697 },
                    { 0.379, 0.523 },
                    { 0.489, 0.523 },
                    { 0.488, 0.337 },
                    { 0.518, 0.300 },
                    { 0.517, 0.240 },
                },
            },
        },
    },
    -- 3. Raal the Gluttonous (boss 3).
    {
        step      = 3,
        priority  = 1,
        bossIndex = 3,
        title     = "Raal the Gluttonous",
        requires  = { },
        segments  = {
            {
                when    = { mapID = 1015 },
                kind    = "path",
                note    = "After defeating ^Soulbound Goliath^, exit east and find the open door to ^Raal the Gluttonous^.",
                minNote = "Exit east and find door to Raal",
                points  = {
                    { 0.516, 0.263 },
                    { 0.516, 0.324 },
                    { 0.556, 0.395 },
                    { 0.604, 0.395 },
                },
            },
            {
                -- Noteless, so the leg above keeps the pane. One of these
                -- doors into the banquet hall is open each run.
                when          = { mapID = 1015 },
                kind          = "poi",
                poiKind       = "door",
                markAllPoints = true,
                points        = {
                    { 0.672, 0.530 },
                    { 0.628, 0.468 },
                    { 0.627, 0.385 },
                },
            },
        },
    },
    -- 4. Lord and Lady Waycrest (boss 4), down through the cellar.
    {
        step      = 4,
        priority  = 1,
        bossIndex = 4,
        title     = "Lord and Lady Waycrest",
        requires  = { },
        segments  = {
            {
                when    = { mapID = 1015 },
                kind    = "path",
                note    = "After defeating ^Raal^, exit north and take the stairs down into ^The Cellar^.",
                minNote = "Exit north, downstairs to The Cellar",
                points  = {
                    { 0.673, 0.371 },
                    { 0.671, 0.249 },
                    { 0.605, 0.249 },
                    { 0.605, 0.277 },
                },
            },
            {
                -- Noteless, so the leg above keeps the pane.
                when            = { mapID = 1015 },
                kind            = "poi",
                noMarker        = true,
                highlightCircle = true,
                points          = {
                    { 0.607, 0.328 },
                },
            },
            {
                when    = { mapID = 1017 },
                kind    = "path",
                note    = "Inside ^The Cellar^, cross the room to the southwest and take some more stairs down into the ^Catacombs^.",
                minNote = "Southwest to The Catacombs",
                points  = {
                    { 0.756, 0.201 },
                    { 0.756, 0.271 },
                    { 0.689, 0.271 },
                    { 0.640, 0.484 },
                    { 0.502, 0.482 },
                    { 0.502, 0.654 },
                    { 0.442, 0.679 },
                    { 0.369, 0.746 },
                    { 0.344, 0.789 },
                },
            },
            catacombsLeg,
        },
    },
    gorakTulStep,
}

-- Both Raal-first doors share the walk from Raal to Goliath, and from the Triad on.
-- 2. Soulbound Goliath (boss 2).
local goliathAfterRaalStep = {
    step      = 2,
    priority  = 1,
    bossIndex = 2,
    title     = "Soulbound Goliath",
    requires  = { },
    segments  = {
        {
            when    = { mapID = 1015 },
            kind    = "path",
            note    = "After defeating ^Raal^, go west across the hall then north to ^Soulbound Goliath^.",
            minNote = "West across hall to Goliath",
            points  = {
                { 0.654, 0.386 },
                { 0.518, 0.386 },
                { 0.517, 0.237 },
            },
        },
    },
}

-- Each Raal-first door opens a different west door out of Goliath's
-- courtyard; both reach the same stairs up to the Triad.
local triadStairsRing = {
    -- Noteless, so the leg before it keeps the pane.
    when            = { mapID = 1015 },
    kind            = "poi",
    noMarker        = true,
    highlightCircle = true,
    points          = {
        { 0.400, 0.483 },
    },
}

local triadUpstairsLeg = {
    when    = { mapID = 1016 },
    kind    = "path",
    note    = "At the top of the stairs, go west and follow the path to the ^Heartsbane Triad^.",
    minNote = "Go west, follow path to Triad",
    points  = {
        { 0.361, 0.255 },
        { 0.300, 0.256 },
        { 0.300, 0.345 },
        { 0.240, 0.345 },
        { 0.241, 0.531 },
        { 0.184, 0.665 },
    },
}

-- The ballroom floor after the jump keeps the upstairs note.
local triadBallroomLeg = {
    when    = { mapID = 1015, subZone = "Ballroom" },
    kind    = "path",
    note    = triadUpstairsLeg.note,
    minNote = triadUpstairsLeg.minNote,
    points  = { },
}

-- 3. Heartsbane Triad (boss 1), upper right door.
local upperRightTriadStep = {
    step      = 3,
    priority  = 1,
    bossIndex = 1,
    title     = "Heartsbane Triad",
    requires  = { },
    segments  = {
        {
            when    = { mapID = 1015 },
            kind    = "path",
            note    = "After killing ^Soulbound Goliath^, exit west and stay left around a couple corners, then climb the stairs into the ^Upstairs^ area.",
            minNote = "Exit west, loop around to upstairs",
            points  = {
                { 0.515, 0.269 },
                { 0.472, 0.397 },
                { 0.378, 0.397 },
                { 0.376, 0.523 },
                { 0.400, 0.523 },
            },
        },
        triadStairsRing,
        triadUpstairsLeg,
        triadBallroomLeg,
    },
}

-- 3. Heartsbane Triad (boss 1), lower right door.
local lowerRightTriadStep = {
    step      = 3,
    priority  = 1,
    bossIndex = 1,
    title     = "Heartsbane Triad",
    requires  = { },
    segments  = {
        {
            when    = { mapID = 1015 },
            kind    = "path",
            note    = "After killing ^Soulbound Goliath^, exit southwest and take a right to climb some stairs into the ^Upstairs^ area.",
            minNote = "Exit west, loop around to upstairs",
            points  = {
                { 0.517, 0.270 },
                { 0.478, 0.528 },
                { 0.398, 0.528 },
            },
        },
        triadStairsRing,
        triadUpstairsLeg,
        triadBallroomLeg,
    },
}

-- 4. Lord and Lady Waycrest (boss 4), down through the gallery door.
local waycrestsAfterTriadStep = {
    step      = 4,
    priority  = 1,
    bossIndex = 4,
    title     = "Lord and Lady Waycrest",
    requires  = { },
    segments  = {
        {
            when    = { mapID = 1015 },
            kind    = "path",
            note    = "After defeating the ^Heartsbane Triad^, exit east, then go north down the hallway. Round the corner and open the door marked on the map as ^The Cellar^.",
            minNote = "Exit east, then north to The Cellar",
            points  = {
                { 0.331, 0.698 },
                { 0.379, 0.697 },
                { 0.375, 0.386 },
            },
        },
        {
            -- Noteless, so the leg above keeps the pane.
            when            = { mapID = 1015 },
            kind            = "poi",
            noMarker        = true,
            highlightCircle = true,
            points          = {
                { 0.401, 0.413 },
            },
        },
        {
            when    = { mapID = 1017 },
            kind    = "path",
            note    = "In ^The Cellar^, go east and take the stairs down into the ^Catacombs^.",
            minNote = "Go east to stairs down into Catacombs",
            points  = {
                { 0.171, 0.651 },
                { 0.247, 0.649 },
                { 0.304, 0.529 },
                { 0.489, 0.531 },
                { 0.506, 0.653 },
                { 0.427, 0.686 },
                { 0.370, 0.748 },
                { 0.333, 0.828 },
            },
        },
        catacombsLeg,
    },
}

-- The upper right door's route: Raal the Gluttonous first.
local upperRightRoute = {
    -- 1. Raal the Gluttonous (boss 3), down the hunting lodge stairs.
    {
        step      = 1,
        priority  = 1,
        bossIndex = 3,
        title     = "Raal the Gluttonous",
        requires  = { },
        segments  = {
            {
                when    = { mapID = 1016 },
                kind    = "path",
                note    = "Following the ^upper right^ route, go east and go down the stairs at the end of the hallway.",
                minNote = "Go east, downstairs at end of hallway",
                points  = {
                    { 0.523, 0.530 },
                    { 0.558, 0.543 },
                    { 0.577, 0.596 },
                    { 0.732, 0.597 },
                    { 0.757, 0.580 },
                    { 0.898, 0.579 },
                    { 0.909, 0.549 },
                    { 0.908, 0.494 },
                    { 0.882, 0.494 },
                    { 0.882, 0.538 },
                },
            },
            {
                -- The lodge alone: the foyer shares this map.
                when    = { mapID = 1015, subZone = "The Hunting Lodge" },
                kind    = "path",
                note    = "From the bottom of the stairs, take a right and go down the hallway. In the next hallway, find the open door that leads to ^Raal the Gluttonous^.",
                minNote = "Stay right until you reach Raal",
                points  = {
                    { 0.766, 0.634 },
                    { 0.741, 0.635 },
                    { 0.742, 0.568 },
                    { 0.605, 0.569 },
                    { 0.605, 0.465 },
                    { 0.652, 0.466 },
                },
            },
        },
    },
    goliathAfterRaalStep,
    upperRightTriadStep,
    waycrestsAfterTriadStep,
    gorakTulStep,
}

RetroRuns_DungeonData[1021] = {
    kind              = "dungeon",
    instanceID        = 1862,
    journalInstanceID = 1021,
    name              = "Waycrest Manor",
    expansion         = "Battle for Azeroth",
    difficultyModel   = "dungeonTiered",
    availableDifficulties = { 14, 15, 16 },
    patch             = "8.0.1",
    routedIn          = "3.6.0",
    timewalking       = true,

    entrance = {
        mapID = 896,
        x     = 0.3368,
        y     = 0.1223,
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
            name               = "Heartsbane Triad",
            journalEncounterID = 2125,
            dungeonEncounterID = 2113,
            soloTip            = "Killing ^Sister Solena^ first can bug the encounter. If this happens, you must zone out and reset.",
            achievements       = {
            },
            loot = {
                { id = 159404, slot = "Feet", name = "Bramble Looped Boots", sources = { [14]=95192, [15]=95193, [16]=95887 } },
                { id = 159272, slot = "Hands", name = "Twisted Sisters Handwraps", sources = { [14]=95021, [15]=95781, [16]=95782 } },
                { id = 159345, slot = "Legs", name = "Blight Toadskin Leggings", sources = { [14]=95116, [15]=98488, [16]=98489 } },
                { id = 159400, slot = "Legs", name = "Nettle-Scarred Greaves", sources = { [14]=95188, [15]=95881, [16]=95882 } },
                { id = 159669, slot = "Off-hand", name = "Solena's Watchful Collection", sources = { [14]=96084, [15]=96310, [16]=96311 } },
                { id = 159450, slot = "Waist", name = "Girdle of Burgeoning Apathy", sources = { [14]=95261, [15]=95262, [16]=95695 } },
                { id = 159133, slot = "Weapon", name = "Jagged Iris Sica", sources = { [14]=94879, [15]=95476, [16]=95477 } },
                { id = 159340, slot = "Wrist", name = "Bracers of Dreadful Maladies", sources = { [14]=95109, [15]=95110, [16]=98480 } },
                { id = 159449, slot = "Wrist", name = "Soulwarped Vambraces", sources = { [14]=95259, [15]=95260, [16]=95694 } },
            },
        },
        {
            index              = 2,
            name               = "Soulbound Goliath",
            journalEncounterID = 2126,
            dungeonEncounterID = 2114,
            achievements       = {
                { id = 12495, name = "Run Wild Like a Man On Fire", meta = true, soloable = "yes" },
            },
            loot = {
                { id = 159399, slot = "Hands", name = "Thornshaper Mitts", sources = { [14]=95187, [15]=95879, [16]=95880 } },
                { id = 159456, slot = "Legs", name = "Petrified Wickerplate Greaves", sources = { [14]=95269, [15]=95270, [16]=95705 } },
                { id = 159341, slot = "Waist", name = "Hound-Jowl Waistband", sources = { [14]=95111, [15]=95112, [16]=98481 } },
                { id = 159659, slot = "Weapon", name = "Sinister Wicker Talons", sources = { [14]=96086, [15]=96492, [16]=96493 } },
                { id = 159282, slot = "Wrist", name = "Drust-Thatched Wristwraps", sources = { [14]=95034, [15]=95794, [16]=95795 } },
            },
        },
        {
            index              = 3,
            name               = "Raal the Gluttonous",
            journalEncounterID = 2127,
            dungeonEncounterID = 2115,
            achievements       = {
            },
            loot = {
                { id = 159294, slot = "Back", name = "Raal's Bib", sources = { [14]=95047, [15]=97053, [16]=97054 } },
                { id = 159452, slot = "Feet", name = "Fatty Hooves of Gory Comfort", sources = { [14]=95265, [15]=95697, [16]=95698 } },
                { id = 159346, slot = "Hands", name = "Grubby Servant-Grabbers", sources = { [14]=95117, [15]=98490, [16]=98491 } },
                { id = 159285, slot = "Legs", name = "Bloodstained Sous Chef Pants", sources = { [14]=95037, [15]=95038, [16]=95796 } },
                { id = 159660, slot = "Weapon", name = "Servant Splitter", sources = { [14]=95447, [15]=95447, [16]=95447 } },
                { id = 159397, slot = "Wrist", name = "Slaughterhouse-Chain Bracers", sources = { [14]=95184, [15]=95185, [16]=95876 } },
            },
        },
        {
            index              = 4,
            name               = "Lord and Lady Waycrest",
            journalEncounterID = 2128,
            dungeonEncounterID = 2116,
            soloTip            = "If the boss fight bugs out, run up the stairs to reset it.",
            achievements       = {
            },
            loot = {
                { id = 159347, slot = "Feet", name = "Moss-Covered Wingtip Shoes", sources = { [14]=95118, [15]=98492, [16]=98493 } },
                { id = 159457, slot = "Hands", name = "Risen Lord's Oversized Gauntlets", sources = { [14]=95271, [15]=95706, [16]=95707 } },
                { id = 159262, slot = "Waist", name = "Belt of Undying Devotion", sources = { [14]=95008, [15]=95712, [16]=95713 } },
                { id = 159403, slot = "Waist", name = "Waistguard of Deteriorating Grace", sources = { [14]=95191, [15]=95885, [16]=95886 } },
                { id = 159661, slot = "Weapon", name = "Soulcharmer's Bludgeon", sources = { [14]=95448, [15]=95488, [16]=95489 } },
            },
        },
        {
            index              = 5,
            name               = "Gorak Tul",
            journalEncounterID = 2129,
            dungeonEncounterID = 2117,
            achievements       = {
                { id = 12490, name = "Alchemical Romance", meta = true, soloable = "yes" },
                { id = 12489, name = "Losing My Profession", meta = true, soloable = "kinda" },
            },
            loot = {
                { id = 159448, slot = "Chest", name = "Breastplate of the Vengeful", sources = { [14]=95257, [15]=95258, [16]=95693 }, twSource = 287903 },
                { id = 159395, slot = "Chest", name = "Deathslaver's Hauberk", sources = { [14]=95180, [15]=95181, [16]=95875 }, twSource = 287897 },
                { id = 159335, slot = "Chest", name = "Raiment of the Blighted Tribe", sources = { [14]=95103, [15]=98477, [16]=98478 }, twSource = 287891 },
                { id = 159279, slot = "Head", name = "Soulfuel Headdress", sources = { [14]=95031, [15]=95790, [16]=95791 }, twSource = 287888 },
                { id = 159398, slot = "Head", name = "Soulscarred Headgear", sources = { [14]=95186, [15]=95877, [16]=95878 }, twSource = 287900 },
                { id = 159273, slot = "Shoulder", name = "Amice of the Returned", sources = { [14]=95022, [15]=95783, [16]=95784 }, twSource = 287885 },
                { id = 159339, slot = "Shoulder", name = "Gorak Tul's Mantle", sources = { [14]=95107, [15]=95108, [16]=98479 }, twSource = 287894 },
                { id = 159455, slot = "Shoulder", name = "Pauldrons of the Horned Horror", sources = { [14]=95268, [15]=95703, [16]=95704 }, twSource = 287906 },
                { id = 159662, slot = "Two-Hand", name = "Blightreaper", sources = { [14]=95449, [15]=96494, [16]=96495 } },
            },
        },
    },

    exitNote    = "Talk to ^Lucille Waycrest^ to be teleported back to the entrance.",
    minExitNote = "Lucille Waycrest offers teleport to entrance",

    -- One door out of the foyer opens per run; the room past it picks the
    -- route. A layout without its own routing runs this file's.
    layoutStart = {
        when    = { mapID = 1015 },
        kind    = "path",
        note    = "The route in this dungeon is randomized with each lockout. Walk through the open door for RetroRuns to detect and load the available route.\n\nPossible Routes:\n  {bullet} ^Upper Left^\n  {bullet} ^Upper Right^\n  {bullet} ^Lower Right^",
        minNote = "Find open door",
        points  = { },
    },
    layouts = {
        { key = "lowerRight", when = { mapID = 1015, subZone = "The Hunting Lodge" } },
        { key = "upperLeft", when = { mapID = 1016, subZone = "Ballroom" }, routing = upperLeftRoute },
        { key = "upperRight", when = { mapID = 1016, subZone = "The Hunting Lodge" }, routing = upperRightRoute },
    },

    routing = {
        -- 1. Raal the Gluttonous (boss 3), through the lower right door.
        {
            step      = 1,
            priority  = 1,
            bossIndex = 3,
            title     = "Raal the Gluttonous",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1015 },
                    kind    = "path",
                    note    = "Following the ^lower right^ path, stay on the first floor as you pass through a couple rooms on your way to ^Raal the Gluttonous^.",
                    minNote = "Lower right path leads to Raal",
                    points  = {
                        { 0.664, 0.716 },
                        { 0.685, 0.716 },
                        { 0.741, 0.623 },
                        { 0.740, 0.563 },
                        { 0.673, 0.563 },
                        { 0.672, 0.487 },
                        { 0.688, 0.460 },
                    },
                },
            },
        },
        goliathAfterRaalStep,
        lowerRightTriadStep,
        waycrestsAfterTriadStep,
        gorakTulStep,
    },
}
