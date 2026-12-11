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
    version  = "3.6.2",
    date     = "2026-12-11",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**The Underrot (BfA) is routed.**",
                "**Customize your own route colors.** The Map settings page now lets you customize the colors of the route line and arrow on the map. Choose from a list of presets or customize your own.",
                "**See where you've been.** When you finish a map segment, the lines fade to gray instead of disappearing. Helpful for seeing where you've already been or re-tracing your steps!",
                "**Pulsing route arrows on the map.** A pulse runs along the route in the direction of travel. Turn it off with Animated Map Lines on the Map settings page.",
            },
        },
        {
            heading = "Changed",
            bullets = {
                "**The Toaster stays off in Timewalking and holiday boss queues.** Blizzard's own loot popups and boss banner show there instead.",
                "**Zygor Integration Quality of Life Improvements.**\n    - Due to recent Zygor changes, manual Zygor routes initiated from our plane icons would disappear at loading screens. We handle it now.\n    - Zygor hides their 'hidearrowwithguide' setting so their arrow would never show with the Zygor UI closed. We now detect this scenario and automatically adjust the hidden setting as needed to work around it.\n    - Zygor would continue showing the arrow after zoning into an instance when setting a manual waypoint. We handle that now, too.",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**The loot summary shows every item in its quality color again.** New appearances and special loot in the expanded list no longer show in white.",
            },
        },
    },
},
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
}
