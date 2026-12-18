-------------------------------------------------------------------------------
-- RetroRuns Data -- Seat of the Triumvirate
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Legion dungeon, Patch 7.3.0  |  instanceID: 1753  |  journalInstanceID: 945
-------------------------------------------------------------------------------

RetroRuns_DungeonData = RetroRuns_DungeonData or {}

RetroRuns_DungeonData[945] = {
    kind              = "dungeon",
    instanceID        = 1753,
    journalInstanceID = 945,
    name              = "Seat of the Triumvirate",
    expansion         = "Legion",
    difficultyModel   = "dungeonTiered",
    availableDifficulties = { 15, 16 },
    unsavedDifficulties = { 15 },
    patch             = "7.3.0",
    routedIn          = "3.5.1",

    entrance = {
        mapID = 882,
        x     = 0.2230,
        y     = 0.5561,
    },

    pois = {
        { mapID = 903, poiKind = "rare", rareNpc = "Vixx the Collector",
          mapLabelPos = "legend-bottomleft", points = { { 0.379, 0.429 } } },
    },

    trashLoot = {
        { id = 153004, kind = "toy", name = "Unstable Portal Emitter", heroicOnly = true, rareNpc = "Vixx the Collector" },
        { id = 152982, kind = "toy", name = "Vixx's Chest of Tricks", heroicOnly = true, rareNpc = "Vixx the Collector" },
    },

    bosses = {
        {
            index              = 1,
            name               = "Zuraal the Ascended",
            journalEncounterID = 1979,
            dungeonEncounterID = 2065,
            achievements       = {
            },
            loot = {
                { id = 151329, slot = "Chest", name = "Breastplate of the Dark Touch", sources = { [14]=89373, [15]=89374, [16]=89373 } },
                { id = 151320, slot = "Feet", name = "Void-Coated Stompers", sources = { [14]=89355, [15]=89356, [16]=89355 } },
                { id = 151300, slot = "Hands", name = "Handwraps of the Ascended", sources = { [14]=89328, [15]=89329, [16]=89328 } },
                { id = 151336, slot = "Head", name = "Voidlashed Hood", sources = { [14]=89385, [15]=89386, [16]=89385 } },
                { id = 151304, slot = "Legs", name = "Subjugator's Leggings", sources = { [14]=89336, [15]=89337, [16]=89336 } },
                { id = 151331, slot = "Shoulder", name = "Pauldrons of the Broken", sources = { [14]=89377, [15]=89378, [16]=89377 } },
                { id = 151326, slot = "Waist", name = "Waistguard of Bound Energy", sources = { [14]=89367, [15]=89368, [16]=89367 } },
                { id = 151315, slot = "Wrist", name = "Bracers of Dark Binding", sources = { [14]=89345, [15]=89346, [16]=89345 } },
            },
        },
        {
            index              = 2,
            name               = "Saprish",
            journalEncounterID = 1980,
            dungeonEncounterID = 2066,
            achievements       = {
            },
            loot = {
                { id = 151303, slot = "Chest", name = "Voidbender Robe", sources = { [14]=89334, [15]=89335, [16]=89334 } },
                { id = 151330, slot = "Feet", name = "Trap Jammers", sources = { [14]=89375, [15]=89376, [16]=89375 } },
                { id = 151318, slot = "Hands", name = "Gloves of the Dark Shroud", sources = { [14]=89351, [15]=89352, [16]=89351 } },
                { id = 151337, slot = "Head", name = "Shadow-Weaver's Crown", sources = { [14]=89387, [15]=89388, [16]=89387 } },
                { id = 151314, slot = "Legs", name = "Shifting Stalker Hide Pants", sources = { [14]=89343, [15]=89344, [16]=89343 } },
                { id = 151323, slot = "Shoulder", name = "Pauldrons of the Void Hunter", sources = { [14]=89361, [15]=89362, [16]=89361 } },
                { id = 151327, slot = "Waist", name = "Girdle of the Shadowguard", sources = { [14]=89369, [15]=89370, [16]=89369 } },
                { id = 151321, slot = "Wrist", name = "Darkfang Scale Wristguards", sources = { [14]=89357, [15]=89358, [16]=89357 } },
            },
        },
        {
            index              = 3,
            name               = "Viceroy Nezhar",
            journalEncounterID = 1981,
            dungeonEncounterID = 2067,
            achievements       = {
            },
            loot = {
                { id = 151325, slot = "Chest", name = "Void-Linked Robe", sources = { [14]=89365, [15]=89366, [16]=89365 } },
                { id = 151317, slot = "Feet", name = "Footpads of Seeping Dread", sources = { [14]=89349, [15]=89350, [16]=89349 } },
                { id = 151332, slot = "Hands", name = "Voidclaw Gauntlets", sources = { [14]=89379, [15]=89380, [16]=89379 } },
                { id = 151333, slot = "Head", name = "Crown of the Dark Envoy", sources = { [14]=89381, [15]=89382, [16]=89381 } },
                { id = 151338, slot = "Legs", name = "Leggings of Shifting Darkness", sources = { [14]=89389, [15]=89390, [16]=89389 } },
                { id = 151299, slot = "Shoulder", name = "Viceroy's Umbral Mantle", sources = { [14]=89326, [15]=89327, [16]=89326 } },
                { id = 151316, slot = "Waist", name = "Cinch of the Umbral Lasher", sources = { [14]=89347, [15]=89348, [16]=89347 } },
                { id = 151305, slot = "Wrist", name = "Entropic Wristwraps", sources = { [14]=89338, [15]=89339, [16]=89338 } },
            },
        },
        {
            index              = 4,
            name               = "L'ura",
            journalEncounterID = 1982,
            dungeonEncounterID = 2068,
            achievements       = {
            },
            loot = {
                { id = 151313, slot = "Chest", name = "Vest of the Void's Embrace", sources = { [14]=89341, [15]=89342, [16]=89341 } },
                { id = 151301, slot = "Feet", name = "Slippers of Growing Despair", sources = { [14]=89330, [15]=89331, [16]=89330 } },
                { id = 151322, slot = "Hands", name = "Void-Touched Grips", sources = { [14]=89359, [15]=89360, [16]=89359 } },
                { id = 151324, slot = "Head", name = "Helm of Shadowy Descent", sources = { [14]=89363, [15]=89364, [16]=89363 } },
                { id = 151339, slot = "Legs", name = "Legplates of Ultimate Sacrifice", sources = { [14]=89391, [15]=89392, [16]=89391 } },
                { id = 151319, slot = "Shoulder", name = "Twilight's Edge Spaulders", sources = { [14]=89353, [15]=89354, [16]=89353 } },
                { id = 151302, slot = "Waist", name = "Cord of Unraveling Reality", sources = { [14]=89332, [15]=89333, [16]=89332 } },
                { id = 151328, slot = "Wrist", name = "Vambraces of Lost Hope", sources = { [14]=89371, [15]=89372, [16]=89371 } },
            },
            specialLoot = {
                { id = 241044, kind = "decor", name = "Argussian Crate", decorID = 926 },
            },
        },
    },

    exitNote    = "Click the nearby Void Portal to land by the entrance",
    minExitNote = "Nearby Void Portal to entrance",

    routing = {
        -- 1. Zuraal the Ascended (boss 1), released by clearing the trash.
        {
            step      = 1,
            priority  = 1,
            bossIndex = 1,
            title     = "Zuraal the Ascended",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 903 },
                    kind    = "path",
                    note    = "After zoning in, clear trash in front of you to release ^Zuraal the Ascended^.",
                    minNote = "Clear trash for Zuraal",
                    points  = {
                        { 0.221, 0.856 },
                        { 0.222, 0.820 },
                        { 0.237, 0.761 },
                    },
                },
            },
        },
        -- 2. Saprish (boss 2), after the four void rifts.
        {
            step      = 2,
            priority  = 1,
            bossIndex = 2,
            title     = "Saprish",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 903 },
                    kind    = "path",
                    note    = "After killing ^Zuraal^, follow ^Alleria Windrunner^ north and jump into the next area. Find and clear (4) void rifts. They are marked with yellow dots on the minimap.",
                    minNote = "Clear 4 void rifts",
                    points  = {
                        { 0.243, 0.688 },
                        { 0.267, 0.549 },
                    },
                },
                -- One marker per rift; the hover reads the rift counter.
                {
                    when           = { mapID = 903 },
                    kind           = "poi",
                    markAllPoints  = true,
                    poiIcon        = "Interface\\AddOns\\RetroRuns\\Media\\Icons\\QuestMarker",
                    poiSize        = 18,
                    markHint       = "Void Rifts Closed %d/%d",
                    markHintWidget = 7577,
                    markDoneWidget = 7577,
                    markHintTotal  = 4,
                    points         = {
                        { 0.323, 0.387 },
                        { 0.226, 0.540 },
                        { 0.296, 0.540 },
                        { 0.324, 0.684 },
                    },
                },
                -- Opens once the rift counter reads 4/4.
                {
                    when        = { mapID = 903 },
                    kind        = "path",
                    note        = "With the void rifts taken care of, you will be able to defeat ^Saprish^.",
                    minNote     = "Defeat Saprish",
                    triggeredBy = { widget = 7577, value = 4 },
                    points      = { },
                },
            },
        },
        -- 3. Viceroy Nezhar (boss 3), released by clearing the trash.
        {
            step      = 3,
            priority  = 1,
            bossIndex = 3,
            title     = "Viceroy Nezhar",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 903 },
                    kind    = "path",
                    note    = "After defeating ^Saprish^, go northeast and jump into the next area. Kill the two ^Grand Shadow-Weaver^s to activate ^Viceroy Nezhar^.",
                    minNote = "Northeast to Viceroy",
                    points  = {
                        { 0.330, 0.352 },
                        { 0.479, 0.180 },
                    },
                },
            },
        },
        -- 4. L'ura (boss 4), in the building to the southeast.
        {
            step      = 4,
            priority  = 1,
            bossIndex = 4,
            title     = "L'ura",
            requires  = { },
            segments  = {
                {
                    when    = { mapID = 903 },
                    kind    = "path",
                    note    = "After killing ^Viceroy Nezhar^, enter the building to the southeast to reach the final boss, ^L'ura^.",
                    minNote = "Find L'ura in building to southeast",
                    points  = {
                        { 0.532, 0.210 },
                        { 0.584, 0.285 },
                    },
                },
            },
        },
    },
}
