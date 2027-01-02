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
    version  = "3.7.6",
    date     = "2027-01-02",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**Theater of Pain (Shadowlands) is routed.**",
                "**More Custom Picker Art.** Warlords of Draenor, Shadowlands and Dragonflight instances now have their own art at their entrances. That completes the set, Classic through Dragonflight.",
                "**The Timewalking hourglass tells you about the week's bonus event.** Hover it to see the event's name and what it gives, such as 50% more Burning Crusade reputation.",
                "**The main panel has a picture even when every expansion is closed.** During a Timewalking week it's that week's expansion. The rest of the time it's a random one, picked each time you log in.",
                "**Hover a dungeon in the current Mythic+ season to see if you can solo it.** The tooltip says when only Normal can be run solo, or when none of its difficulties can.",
                "**Utgarde Pinnacle lists Hail To The King, Baby under King Ymiron.** This holiday achievement was missing from the list.",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**Sunwell Plateau's plain drops line up with the tier row in the Transmog window.**",
            },
        },
    },
},
{
    version  = "3.7.5",
    date     = "2026-12-30",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**Operation: Mechagon (BfA) is routed, hard mode included.** On Mythic, a popup asks if you want to do hard mode and shows what you still need from it. If you do, the route follows HK-8 from boss to boss, and Boss Progress counts the five steps as you finish them.",
                "**Mechagon's hard mode rewards are marked.** The Transmog window lists its four helms under Hard Mode, and the Aerial Unit R-21/X mount is tagged \"Hard mode only\".",
                "**Best Time shows \"(New!)\" when you beat it.**",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**Last week's run no longer carries over after a reset.** A new run could start with the old one's kills, gold and time in the End of Run Summary.",
                "**Zygor's arrow clears when you zone in, even after a reload.** If you reloaded between clicking a plane icon and walking in, the arrow used to stay.",
            },
        },
    },
},
{
    version  = "3.7.4",
    date     = "2026-12-27",
    sections = {
        {
            heading = "Added",
            bullets = {
                "**Atal'Dazar (BfA) is routed.**",
                "**Tomb of Sargeras warns you not to kill Goroth too fast.** If he dies before Atrigan runs off and the door closes behind him, the way to Demonic Inquisition can stay locked.",
            },
        },
        {
            heading = "Fixed",
            bullets = {
                "**The Underrot's mount is marked \"Mythic only\".** The Picker no longer counts it as missing on Normal or Heroic.",
                "**Links can't be typed over by accident.** In the pop-ups for Wowhead, bug reports, CurseForge and Discord, the link comes back if you hit a stray key, ready to copy.",
            },
        },
    },
},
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
}
