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
    version  = "3.6.1b",
    date     = "2026-12-08",
    sections = {
        {
            heading = "Fixed",
            bullets = {
                "**The Timewalking hourglass keeps its end date on changeover day.** When one Timewalking week runs straight into the next, the hourglass no longer turns white and loses its date on the day they hand over.",
                "**The Timewalking hourglass ignores which month the calendar is showing.** Paging the game's calendar to another month no longer throws off the days remaining.",
                "**The Timewalking tooltip keeps its end date on one line.**",
                "**The raid list only shows the Timewalking hourglass where a raid offers it.** An expansion heading on the RAID list wears the hourglass only when one of its raids has a Timewalking version.",
            },
        },
    },
},
{
    version  = "3.6.1a",
    date     = "2026-12-05",
    sections = {
        {
            heading = "Changed",
            bullets = {
                "**The minimap route is gone.** Blizzard's latest update stops addons from measuring distances inside instances, so the route can no longer find you there. Routes on the world map are unchanged.",
            },
        },
    },
},
{
    version  = "3.6.1",
    date     = "2026-12-05",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**The route now draws on your minimap inside instances.** You can now follow the route just by looking at the minimap. Experimental feature! Please report issues.",
                "**Tol Dagor (BfA) is routed.** On Mythic, the map also marks spawn points for Discarded Cell Key along with the cell that hides Gol'than the Malodorous for the pet.",
            },
        },
        {
            heading = "Changed",
            bullets = {
                "**The Timewalking tag in the instance list is now a small hourglass**, tinted by the days left in the week, and a dungeon in both the Timewalking week and the current Mythic+ season shows both tags.",
                "**In Settings, the Map tab comes before What's New.**",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**Freehold's entrance location is fixed**, so travel takes you to the door and the difficulty Picker appears there.",
            },
        },
    },
},
{
    version  = "3.6.0",
    date     = "2026-11-29",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**Started Battle for Azeroth (BfA) Dungeons!** Waycrest Manor first. The game randomizes the route in this dungeon for each lockout. We have route detection built in.",
            },
        },
        {
            heading = "Changed",
            bullets = {
                "**Loot toasts give every item name the same size and line it up beside the icon**, so a stack of toasts reads as a list.",
                "**The End of Run Summary leaves more room under the appearance icons.**",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**Expanding the panel from the minimized bar while a dungeon is still finding its route no longer squashes the frame.**",
                "**The Instance Limit count keeps each instance until an hour after you leave it**, the way the game counts, so it no longer reads 9 while the game turns you away at 10.",
                "**Leaving an instance in the middle of a boss fight no longer leaves the Traveling note stuck on that fight.**",
            },
        },
    },
},
{
    version  = "3.5.5",
    date     = "2026-11-26",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**Court of Stars is routed**, finishing the Legion dungeons. During the spy hunt, the panel builds the spy's profile from each Chatty Rumormonger's clue, so you know exactly which Suspicious Noble to accuse.",
                "**Karazhan's Opera Hall loot is tagged to each boss in the tmog browser.**",
                "**Return to Karazhan's Soul Fragments are tracked under Nightbane in Boss Progress.** The fragment you're heading for pulses, and if you pass one, the route note tells you to go back for it before Medivh's Echo runs out.",
                "**A mount, pet or toy you haven't learned, or can still sell, gets its own toast when it drops**, instead of only counting toward \"Special\" in the loot summary.",
                "**Updated TOC for patch 12.1.7.**",
            },
        },
        {
            heading = "Changed",
            bullets = {
                "**Patch 12.1.7 gives the \"added to your appearance collection\" chat line its own chat type.** RetroRuns hides it there too, so with Loot Summary on, new appearances still show only in the summary.",
                "**The Nightbane question asks whether you want to kill him and shows how many collectibles he has left for you.**",
                "**Skipping Nightbane keeps his summon clock on his row**, in case you change your mind.",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**Learning a new mount shows its Special Loot toast.**",
            },
        },
    },
},
}
