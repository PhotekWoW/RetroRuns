-------------------------------------------------------------------------------
-- RetroRuns -- WhatsNew.lua
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Player-facing release notes for the "What's New?" window.
-------------------------------------------------------------------------------
-- Last-N release entries shown to players when they click the version link
-- in the main panel footer. Hand-maintained at ship time: when CHANGELOG.md
-- gains a new release, prepend a matching entry here and drop the oldest
-- if the list exceeds the display target (currently 5 versions; the
-- window is scrollable so longer note sets fit).
--
-- Voice matches CHANGELOG.md (player-facing, no internal jargon, no
-- developer-facing implementation detail). Most entries are direct lifts
-- from the corresponding CHANGELOG block; the structured form here is
-- what the WhatsNew window's renderer consumes.
--
-- Schema per entry:
--   version  - the version string, no leading "v"
--   date     - ISO date string (YYYY-MM-DD), matches the CHANGELOG date
--   sections - ordered array of sections. Each section is:
--                { heading = "Added"|"Fixed"|..., bullets = { "text", ... } }
--              "heading" matches the H3 used in CHANGELOG ("### Added" etc.).
--              Bullet text may contain WoW color codes; **markdown bold** is
--              rendered as bright white inline via the renderer.

local RR = RetroRuns
RR.WhatsNew = {
{
    version  = "3.7.3",
    date     = "2026-12-25",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**Freehold (BfA) is routed.** The Ring of Booty is optional, and the route leaves it out once you have everything from it.",
            },
        },
        {
            heading = "Changed",
            bullets = {
                "**RetroRuns takes up half the disk space.** The Picker's art looks the same, but restart the game after updating or it may not show.",
                "**The Picker hides during pet battles.**",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**The Radar no longer stops working after you zone in.** An error on the way into an instance could leave it dead until the next loading screen.",
                "**The Radar works on very large maps.** It could never find you on the way to Fyrakk in Amirdrassil, or on the Zandalar map in Battle of Dazar'alor.",
                "**Reloading no longer brings back a step you already finished.** This affected nine bosses, including both later bosses of The Steamvault.",
                "**Icecrown Citadel points Horde players to the right spot for Saurfang.** The marker was 88 yards off.",
                "**The Picker highlights your current difficulty** even if you haven't chosen one yet.",
            },
        },
    },
},
{
    version  = "3.7.2",
    date     = "2026-12-22",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**Shrine of the Storm (BfA) is routed, for both factions.** Its Transmog page also lists the Vestments of the Tidesages, a Mythic outfit for Priests, Mages and Warlocks.",
                "**More Custom Picker Art.** Legion and Battle for Azeroth instances now have their own art at their entrances.",
                "**RetroRuns now falls under the WoW Addon Category \"Dungeons & Raids\".**",
            },
        },
        {
            heading = "Changed",
            bullets = {
                "**The class filter in the Transmog window only lists classes with something to collect from that boss.** Your own class always stays in the list.",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**Reloading no longer sends you back to a boss you already killed.** This could happen when the game's own lockout lost track of a kill. The route now remembers it until that lockout resets.",
            },
        },
    },
},
{
    version  = "3.7.1",
    date     = "2026-12-19",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**Siege of Boralus (BfA) is routed, for both factions.**",
                "**The Radar shows a skull as you close in on a boss.** It takes the middle arrow's place, with a pulsing red outline.",
                "**Boss Progress marks bosses you've already looted.** In most Mythic dungeons, a new run brings every boss back. Any that won't drop loot for you again until the reset are tagged \"(looted)\".",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**Zygor no longer gets stuck loading at login.** This could happen after you clicked one of our plane icons with the Zygor window closed.",
                "**Mythic dungeon routes start at the first boss in a new run.** The route used to skip any boss you'd already killed that week, even when it was alive again.",
                "**Horde directions name the right characters.** On the minimized bar, The Nexus and Siege of Orgrimmar pointed Horde players to Commander Kolurg and Jaina instead of Commander Stoutbeard and Lor'themar.",
                "**More route notes are translated.** Some faction-specific notes in Siege of Orgrimmar, Trial of the Crusader and The Nexus showed in English in other languages.",
            },
        },
    },
},
{
    version  = "3.7.0",
    date     = "2026-12-18",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**Introducing the Radar.** Route lines on the minimap and a compass to point the way. An entirely new and original method for tracking your location inside instances. Turn it on or off on the new Radar page in Settings. Experimental! Please report issues.\n    - **Minimap Route:** the route draws on your minimap again, in your route colors.\n    - **Radar Dial:** a small compass. The middle arrow is you. Line it up with the outside pointer to point the way. Drag it where you like, or resize it from the corners.\n    - It only works inside instances when solo, and it goes on hold during boss fights.\n    - We drew inspiration from some of the innovation happening in the WoW Forever addon community, then built it our own way.",
                "**Temple of Sethraliss (BfA) is routed.** The route keeps count of the Eyes of Sethraliss, and each Eye's red ring disappears once it's done.",
                "**More Custom Picker Art.** Cataclysm and Mists of Pandaria instances now have their own art at their entrances.",
            },
        },
        {
            heading = "Changed",
            bullets = {
                "**Dozens of route markers now sit where you actually need to stand**, most of them in Ulduar, Dragon Soul and the Caverns of Time dungeons. The compass arrow requires things to be a lot more precise!",
                "**Ulduar's route runs straight to Flame Leviathan.** You no longer need to talk to Brann or wait for the shield to drop.",
                "**Dragon Soul's route keeps up with you at Wyrmrest Summit.** The portal shows once you're riding Nethestrasz, and Thrall shows once he's ready to talk.",
                "**Walking back the way you came colors the route again.** The gray trail only shows behind you.",
                "**The main panel's resize corners light up when your mouse is hovering the panel.** For a better indicator that you can resize the panel in this way.",
                "**Raids without a SKIP route load right away.** The FULL/SKIP choice only shows when there's a SKIP to pick.",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**Each Raid Finder wing is treated as its own run.** It lists only that wing's bosses, no longer says it's resuming a route, and the End of Run Summary counts only that wing.",
                "**A route path no longer turns gray after a reload when you haven't walked it yet.**",
                "**The End of Run Summary keeps your kills and loot if you log out for more than half an hour mid-run.**",
                "**Clicking a route color swatch again closes the color picker.** It keeps the color you picked.",
            },
        },
    },
},
{
    version  = "3.6.3",
    date     = "2026-12-13",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**The MOTHERLODE!! (BfA) is routed.**",
                "**Custom Picker Art.** The Picker pops up as you approach a legacy instance to let you choose difficulty based on remaining unlocks and lockout state. We're rolling out custom, expansion-themed art for each one. Classic, TBC and WotLK available today.",
            },
        },
        {
            heading = "Changed",
            bullets = {
                "**Picker refinements.** The title plate fits its name, the crest is the RetroRuns letters alone and smaller, the difficulty tabs have more room around their text, and the gem holds still when an instance has only one difficulty.",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**The Live Preview in the Picker settings keeps its size when you press Reset Here.**",
            },
        },
    },
},
}
