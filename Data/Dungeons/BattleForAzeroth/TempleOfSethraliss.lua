-------------------------------------------------------------------------------
-- RetroRuns Data -- Temple of Sethraliss
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Battle for Azeroth dungeon, Patch 8.0.1  |  instanceID: 1877  |  journalInstanceID: 1030
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

RetroRuns_DungeonData[1030] = {
    kind              = "dungeon",
    instanceID        = 1877,
    journalInstanceID = 1030,
    name              = "Temple of Sethraliss",
    expansion         = "Battle for Azeroth",
    difficultyModel   = "dungeonTiered",
    availableDifficulties = { 14, 15, 16 },
    unsavedDifficulties = { 15 },
    patch             = "8.0.1",
    routedIn          = "3.7.0",
    timewalking       = true,

    entrance = {
        mapID = 864,
        x     = 0.5190,
        y     = 0.2490,
    },

    bosses = {
        {
            index              = 1,
            name               = "Adderis and Aspix",
            journalEncounterID = 2142,
            dungeonEncounterID = 2124,
            achievements       = {
            },
            loot = {
                { id = 159388, slot = "Feet", name = "Sabatons of Coruscating Energy", sources = { [14]=95171, [15]=95172, [16]=98423 } },
                { id = 159259, slot = "Feet", name = "Sandswept Sandals", sources = { [14]=95004, [15]=95005, [16]=95570 } },
                { id = 159329, slot = "Legs", name = "Leggings of the Galeforce Viper", sources = { [14]=95094, [15]=95610, [16]=95611 } },
                { id = 159435, slot = "Legs", name = "Legplates of Charged Duality", sources = { [14]=95239, [15]=95240, [16]=95647 } },
                { id = 159636, slot = "Two-Hand", name = "Staff of the Lightning Serpent", sources = { [14]=95418, [15]=95509, [16]=95510 } },
                { id = 158370, slot = "Two-Hand", name = "Twin-Strike Polearm", sources = { [14]=94381, [15]=94382, [16]=94383 } },
                { id = 159317, slot = "Waist", name = "Whirling Dervish Sash", sources = { [14]=95078, [15]=95079, [16]=95603 } },
                { id = 159380, slot = "Wrist", name = "Arc-Glass Bindings", sources = { [14]=95161, [15]=95162, [16]=98414 } },
                { id = 159263, slot = "Wrist", name = "Bindings of the Slithering Current", sources = { [14]=95009, [15]=95571, [16]=95572 } },
                { id = 159425, slot = "Wrist", name = "Shard-Tipped Vambraces", sources = { [14]=95223, [15]=95224, [16]=95646 } },
            },
        },
        {
            index              = 2,
            name               = "Merektha",
            journalEncounterID = 2143,
            dungeonEncounterID = 2125,
            achievements       = {
            },
            loot = {
                { id = 159327, slot = "Feet", name = "Sand-Shined Snakeskin Sandals", sources = { [14]=95092, [15]=95608, [16]=95609 } },
                { id = 159437, slot = "Hands", name = "Fangproof Gauntlets", sources = { [14]=95242, [15]=95648, [16]=95649 } },
                { id = 159375, slot = "Legs", name = "Legguards of the Awakening Brood", sources = { [14]=95154, [15]=98411, [16]=98412 } },
                { id = 159637, slot = "Ranged", name = "Snakebite Recurve", sources = { [14]=95419, [15]=95420, [16]=95421 } },
                { id = 159255, slot = "Waist", name = "Ouroborial Sash", sources = { [14]=94998, [15]=95566, [16]=95567 } },
                { id = 158714, slot = "Weapon", name = "Swarm's Edge", sources = { [14]=94671, [15]=94673, [16]=96027 } },
            },
        },
        {
            index              = 3,
            name               = "Galvazzt",
            journalEncounterID = 2144,
            dungeonEncounterID = 2126,
            achievements       = {
            },
            loot = {
                { id = 159247, slot = "Hands", name = "Handwraps of Oscillating Polarity", sources = { [14]=94987, [15]=95562, [16]=95563 } },
                { id = 159664, slot = "Off-hand", name = "Bulwark of Brimming Potential", sources = { [14]=95451, [15]=95521, [16]=95522 } },
                { id = 159442, slot = "Waist", name = "Sand-Scoured Greatbelt", sources = { [14]=95249, [15]=95250, [16]=95652 } },
                { id = 158369, slot = "Weapon", name = "Galvanized Stormcrusher", sources = { [14]=94379, [15]=94380, [16]=94388 } },
            },
        },
        {
            index              = 4,
            name               = "Avatar of Sethraliss",
            journalEncounterID = 2145,
            dungeonEncounterID = 2127,
            soloTip            = "Heal the boss to win. |cffF259C7Healers:|r one heal on the boss should do it. |cffF259C7Others:|r kill adds to spawn orbs that heal the boss when you walk through them.",
            achievements       = {
            },
            loot = {
                { id = 159370, slot = "Chest", name = "Corrupted Hexxer's Vestments", sources = { [14]=95146, [15]=95147, [16]=98408 } },
                { id = 239034, slot = "Chest", name = "Corrupted Hexxer's Vestments", sources = { [14]=287918, [15]=287919, [16]=287920 } },
                { id = 159424, slot = "Chest", name = "Desert Guardian's Breastplate", sources = { [14]=95221, [15]=95222, [16]=95645 } },
                { id = 239036, slot = "Chest", name = "Desert Guardian's Breastplate", sources = { [14]=287924, [15]=287925, [16]=287926 } },
                { id = 159257, slot = "Chest", name = "Robes of the Reborn Serpent", sources = { [14]=95000, [15]=95001, [16]=95568 } },
                { id = 239032, slot = "Chest", name = "Robes of the Reborn Serpent", sources = { [14]=287912, [15]=287913, [16]=287914 } },
                { id = 159337, slot = "Hands", name = "Grips of Electrified Defense", sources = { [14]=95105, [15]=95612, [16]=95613 } },
                { id = 159318, slot = "Head", name = "Hood of the Slithering Loa", sources = { [14]=95080, [15]=95604, [16]=95605 } },
                { id = 239033, slot = "Head", name = "Hood of the Slithering Loa", sources = { [14]=287915, [15]=287916, [16]=287917 } },
                { id = 159374, slot = "Head", name = "Sethraliss' Fanged Helm", sources = { [14]=95153, [15]=98409, [16]=98410 } },
                { id = 239035, slot = "Head", name = "Sethraliss' Fanged Helm", sources = { [14]=287921, [15]=287922, [16]=287923 } },
                { id = 159254, slot = "Shoulder", name = "Brood Cleanser's Amice", sources = { [14]=94997, [15]=95564, [16]=95565 } },
                { id = 239031, slot = "Shoulder", name = "Brood Cleanser's Amice", sources = { [14]=287909, [15]=287910, [16]=287911 } },
                { id = 159439, slot = "Shoulder", name = "C'thraxxi Binders Pauldrons", sources = { [14]=95244, [15]=95650, [16]=95651 } },
                { id = 239037, slot = "Shoulder", name = "C'thraxxi Binders Pauldrons", sources = { [14]=287927, [15]=287928, [16]=287929 } },
                { id = 158373, slot = "Weapon", name = "Resonating Crystal Scimitar", sources = { [14]=94389, [15]=94390, [16]=94391 } },
            },
            specialLoot = {
                { id = 278982, kind = "decor", name = "Hatchery of Hissing Eggs", decorID = 26198 },
            },
        },
    },

    exitNote    = "Talk to ^Avatar of Sethraliss^ to be teleported to the entrance.",
    minExitNote = "Talk to Avatar for teleport",

    routing = {
        -- 1. Adderis and Aspix (boss 1).
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "Adderis and Aspix",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1038 },
                    kind    = "path",
                    note    = "After zoning in, proceed ahead and down the stairs to reach ^Adderis and Aspix^.",
                    minNote = "Ahead to Adderis and Aspix",
                    points  = {
                        { 0.681, 0.944 },
                        { 0.703, 0.933 },
                        { 0.712, 0.902 },
                        { 0.708, 0.843 },
                        { 0.720, 0.815 },
                        { 0.724, 0.781 },
                        { 0.713, 0.749 },
                        { 0.688, 0.762 },
                    },
                },
            },
        },
        -- 2. Merektha (boss 2).
        {
            step      = 2,
            priority  = 1,
            bossIndex = 2,
            title     = "Merektha",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1038 },
                    kind    = "path",
                    note    = "After killing ^Adderis and Aspix^, exit west and the path will lead you straight to ^Merektha^. Clear trash in the boss room to trigger the encounter.",
                    minNote = "West to Merektha, clear trash",
                    points  = {
                        { 0.665, 0.763 },
                        { 0.637, 0.730 },
                        { 0.599, 0.725 },
                        { 0.561, 0.730 },
                        { 0.525, 0.730 },
                        { 0.505, 0.758 },
                        { 0.486, 0.786 },
                        { 0.459, 0.776 },
                        { 0.441, 0.717 },
                        { 0.433, 0.546 },
                    },
                },
            },
        },
        -- 3. Galvazzt (boss 3).
        {
            step      = 3,
            priority  = 1,
            bossIndex = 3,
            title     = "Galvazzt",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 1038 },
                    kind    = "path",
                    note    = "After defeating ^Merektha^, exit east and follow the path to ^Galvazzt^. Kill the nearby trash on the way in to spawn the boss.",
                    minNote = "East to Galvazzt, clear trash",
                    points  = {
                        { 0.454, 0.503 },
                        { 0.498, 0.485 },
                        { 0.512, 0.469 },
                        { 0.513, 0.431 },
                        { 0.504, 0.342 },
                        { 0.471, 0.334 },
                    },
                },
            },
        },
        -- 4. Avatar of Sethraliss (boss 4). Both Eyes open the door out of
        --    the Bazaar of Watchful Eyes.
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "Avatar of Sethraliss",
            requires  = { },
            drawCurrentSegOnly = true,
            segments  = {
                {
                    when    = { mapID = 1038 },
                    kind    = "path",
                    note    = "After killing ^Galvazzt^, continue north to the next area.",
                    minNote = "North to next area",
                    points  = {
                        { 0.457, 0.261 },
                        { 0.448, 0.217 },
                        { 0.417, 0.175 },
                    },
                },
                {
                    when    = { mapID = 1043 },
                    kind    = "path",
                    note    = "Dodge orbs as you make your way across the bridge.",
                    minNote = "Cross bridge, dodge orbs",
                    points  = { },
                },
                {
                    when            = { mapID = 1043, subZone = "The Bazaar of Watchful Eyes" },
                    kind            = "poi",
                    note            = "Channel both of the ^Eye of Sethraliss^ to 100% to unlock the door to the final boss. At 60% on each one, kill trash to continue channeling.",
                    minNote         = "Channel both Eyes to unlock the door",
                    progressCount   = { done = 0, total = 2 },
                    noMarker        = true,
                    markAllPoints   = true,
                    highlightCircle = true,
                    points          = {
                        { 0.514, 0.755 },
                        { 0.645, 0.705 },
                    },
                },
                {
                    when            = { mapID = 1043 },
                    kind            = "poi",
                    triggeredBy     = {
                        vignette  = 7862,
                        remaining = 1,
                        dialog    = { match = "The way forward opens" },
                    },
                    note            = "Channel both of the ^Eye of Sethraliss^ to 100% to unlock the door to the final boss. At 60% on each one, kill trash to continue channeling.",
                    minNote         = "Channel both Eyes to unlock the door",
                    progressCount   = { done = 1, total = 2 },
                    noMarker        = true,
                    markAllPoints   = true,
                    highlightCircle = true,
                    ringVignette    = 7862,
                    points          = {
                        { 0.514, 0.755 },
                        { 0.645, 0.705 },
                    },
                },
                {
                    when        = { mapID = 1043 },
                    kind        = "path",
                    triggeredBy = { dialog = { match = "The way forward opens" } },
                    note        = "With the door open, continue northwest to reach the final boss. Clear trash, and talk to ^Avatar of Sethraliss^ to begin the encounter.",
                    minNote     = "Northwest to Avatar of Sethraliss",
                    points      = {
                        { 0.528, 0.593 },
                        { 0.398, 0.275 },
                    },
                },
            },
        },
    },
}
