# Changelog

All notable changes to RetroRuns are documented here.

## [3.7.6] - 2027-01-02

### Added
- **Theater of Pain (Shadowlands) is routed.**
- **More Custom Picker Art.** Warlords of Draenor, Shadowlands and Dragonflight instances now have their own art at their entrances. That completes the set, Classic through Dragonflight.
- **The Timewalking hourglass tells you about the week's bonus event.** Hover it to see the event's name and what it gives, such as 50% more Burning Crusade reputation.
- **The main panel has a picture even when every expansion is closed.** During a Timewalking week it's that week's expansion. The rest of the time it's a random one, picked each time you log in.
- **Hover a dungeon in the current Mythic+ season to see if you can solo it.** The tooltip says when only Normal can be run solo, or when none of its difficulties can.
- **Utgarde Pinnacle lists Hail To The King, Baby under King Ymiron.** This holiday achievement was missing from the list.

### Fixed
- **Sunwell Plateau's plain drops line up with the tier row in the Transmog window.**

## [3.7.5] - 2026-12-30

### Added
- **Operation: Mechagon (BfA) is routed, hard mode included.** On Mythic, a popup asks if you want to do hard mode and shows what you still need from it. If you do, the route follows HK-8 from boss to boss, and Boss Progress counts the five steps as you finish them.
- **Mechagon's hard mode rewards are marked.** The Transmog window lists its four helms under Hard Mode, and the Aerial Unit R-21/X mount is tagged "Hard mode only".
- **Best Time shows "(New!)" when you beat it.**

### Fixed
- **Last week's run no longer carries over after a reset.** A new run could start with the old one's kills, gold and time in the End of Run Summary.
- **Zygor's arrow clears when you zone in, even after a reload.** If you reloaded between clicking a plane icon and walking in, the arrow used to stay.

## [3.7.4] - 2026-12-27

### Added
- **Atal'Dazar (BfA) is routed.**
- **Tomb of Sargeras warns you not to kill Goroth too fast.** If he dies before Atrigan runs off and the door closes behind him, the way to Demonic Inquisition can stay locked.

### Fixed
- **The Underrot's mount is marked "Mythic only".** The Picker no longer counts it as missing on Normal or Heroic.
- **Links can't be typed over by accident.** In the pop-ups for Wowhead, bug reports, CurseForge and Discord, the link comes back if you hit a stray key, ready to copy.

## [3.7.3] - 2026-12-25

### Added
- **Freehold (BfA) is routed.** The Ring of Booty is optional, and the route leaves it out once you have everything from it.

### Changed
- **RetroRuns takes up half the disk space.** The Picker's art looks the same, but restart the game after updating or it may not show.
- **The Picker hides during pet battles.**

### Fixed
- **The Radar no longer stops working after you zone in.** An error on the way into an instance could leave it dead until the next loading screen.
- **The Radar works on very large maps.** It could never find you on the way to Fyrakk in Amirdrassil, or on the Zandalar map in Battle of Dazar'alor.
- **Reloading no longer brings back a step you already finished.** This affected nine bosses, including both later bosses of The Steamvault.
- **Icecrown Citadel points Horde players to the right spot for Saurfang.** The marker was 88 yards off.
- **The Picker highlights your current difficulty** even if you haven't chosen one yet.

## [3.7.2] - 2026-12-22

### Added
- **Shrine of the Storm (BfA) is routed, for both factions.** Its Transmog page also lists the Vestments of the Tidesages, a Mythic outfit for Priests, Mages and Warlocks.
- **More Custom Picker Art.** Legion and Battle for Azeroth instances now have their own art at their entrances.
- **RetroRuns now falls under the WoW Addon Category "Dungeons & Raids".**

### Changed
- **The class filter in the Transmog window only lists classes with something to collect from that boss.** Your own class always stays in the list.

### Fixed
- **Reloading no longer sends you back to a boss you already killed.** This could happen when the game's own lockout lost track of a kill. The route now remembers it until that lockout resets.

## [3.7.1] - 2026-12-19

### Added
- **Siege of Boralus (BfA) is routed, for both factions.**
- **The Radar shows a skull as you close in on a boss.** It takes the middle arrow's place, with a pulsing red outline.
- **Boss Progress marks bosses you've already looted.** In most Mythic dungeons, a new run brings every boss back. Any that won't drop loot for you again until the reset are tagged "(looted)".

### Fixed
- **Zygor no longer gets stuck loading at login.** This could happen after you clicked one of our plane icons with the Zygor window closed.
- **Mythic dungeon routes start at the first boss in a new run.** The route used to skip any boss you'd already killed that week, even when it was alive again.
- **Horde directions name the right characters.** On the minimized bar, The Nexus and Siege of Orgrimmar pointed Horde players to Commander Kolurg and Jaina instead of Commander Stoutbeard and Lor'themar.
- **More route notes are translated.** Some faction-specific notes in Siege of Orgrimmar, Trial of the Crusader and The Nexus showed in English in other languages.

## [3.7.0] - 2026-12-18

### Added
- **Introducing the Radar.** Route lines on the minimap and a compass to point the way. An entirely new and original method for tracking your location inside instances. Turn it on or off on the new Radar page in Settings. Experimental! Please report issues.
  - **Minimap Route:** the route draws on your minimap again, in your route colors.
  - **Radar Dial:** a small compass. The middle arrow is you. Line it up with the outside pointer to point the way. Drag it where you like, or resize it from the corners.
  - It only works inside instances when solo, and it goes on hold during boss fights.
  - We drew inspiration from some of the innovation happening in the WoW Forever addon community, then built it our own way.
- **Temple of Sethraliss (BfA) is routed.** The route keeps count of the Eyes of Sethraliss, and each Eye's red ring disappears once it's done.
- **More Custom Picker Art.** Cataclysm and Mists of Pandaria instances now have their own art at their entrances.

### Changed
- **Dozens of route markers now sit where you actually need to stand**, most of them in Ulduar, Dragon Soul and the Caverns of Time dungeons. The compass arrow requires things to be a lot more precise!
- **Ulduar's route runs straight to Flame Leviathan.** You no longer need to talk to Brann or wait for the shield to drop.
- **Dragon Soul's route keeps up with you at Wyrmrest Summit.** The portal shows once you're riding Nethestrasz, and Thrall shows once he's ready to talk.
- **Walking back the way you came colors the route again.** The gray trail only shows behind you.
- **The main panel's resize corners light up when your mouse is hovering the panel.** For a better indicator that you can resize the panel in this way.
- **Raids without a SKIP route load right away.** The FULL/SKIP choice only shows when there's a SKIP to pick.

### Fixed
- **Each Raid Finder wing is treated as its own run.** It lists only that wing's bosses, no longer says it's resuming a route, and the End of Run Summary counts only that wing.
- **A route path no longer turns gray after a reload when you haven't walked it yet.**
- **The End of Run Summary keeps your kills and loot if you log out for more than half an hour mid-run.**
- **Clicking a route color swatch again closes the color picker.** It keeps the color you picked.

## [3.6.3] - 2026-12-13

### Added
- **The MOTHERLODE!! (BfA) is routed.**
- **Custom Picker Art.** The Picker pops up as you approach a legacy instance to let you choose difficulty based on remaining unlocks and lockout state. We're rolling out custom, expansion-themed art for each one. Classic, TBC and WotLK available today.

### Changed
- **Picker refinements.** The title plate fits its name, the crest is the RetroRuns letters alone and smaller, the difficulty tabs have more room around their text, and the gem holds still when an instance has only one difficulty.

### Fixed
- **The Live Preview in the Picker settings keeps its size when you press Reset Here.**

## [3.6.2] - 2026-12-11

### Added
- **The Underrot (BfA) is routed.**
- **Customize your own route colors.** The Map settings page now lets you customize the colors of the route line and arrow on the map. Choose from a list of presets or customize your own.
- **See where you've been.** When you finish a map segment, the lines fade to gray instead of disappearing. Helpful for seeing where you've already been or re-tracing your steps!
- **Pulsing route arrows on the map.** A pulse runs along the route in the direction of travel. Turn it off with Animated Map Lines on the Map settings page.

### Changed
- **The Toaster stays off in Timewalking and holiday boss queues.** Blizzard's own loot popups and boss banner show there instead.
- **Zygor Integration Quality of Life Improvements.**
  - Due to recent Zygor changes, manual Zygor routes initiated from our plane icons would disappear at loading screens. We handle it now.
  - Zygor hides their 'hidearrowwithguide' setting so their arrow would never show with the Zygor UI closed. We now detect this scenario and automatically adjust the hidden setting as needed to work around it.
  - Zygor would continue showing the arrow after zoning into an instance when setting a manual waypoint. We handle that now, too.

### Fixed
- **The loot summary shows every item in its quality color again.** New appearances and special loot in the expanded list no longer show in white.

## [3.6.1b] - 2026-12-08

### Fixed
- **The Timewalking hourglass keeps its end date on changeover day.** When one Timewalking week runs straight into the next, the hourglass no longer turns white and loses its date on the day they hand over.
- **The Timewalking hourglass ignores which month the calendar is showing.** Paging the game's calendar to another month no longer throws off the days remaining.
- **The Timewalking tooltip keeps its end date on one line.**
- **The raid list only shows the Timewalking hourglass where a raid offers it.** An expansion heading on the RAID list wears the hourglass only when one of its raids has a Timewalking version.

## [3.6.1a] - 2026-12-05

### Changed
- **The minimap route is gone.** Blizzard's latest update stops addons from measuring distances inside instances, so the route can no longer find you there. Routes on the world map are unchanged.

## [3.6.1] - 2026-12-05

### Added
- **The route now draws on your minimap inside instances.** You can now follow the route just by looking at the minimap. Experimental feature! Please report issues.
- **Tol Dagor (BfA) is routed.** On Mythic, the map also marks spawn points for Discarded Cell Key along with the cell that hides Gol'than the Malodorous for the pet.

### Changed
- **The Timewalking tag in the instance list is now a small hourglass**, tinted by the days left in the week, and a dungeon in both the Timewalking week and the current Mythic+ season shows both tags.
- **In Settings, the Map tab comes before What's New.**

### Fixed
- **Freehold's entrance location is fixed**, so travel takes you to the door and the difficulty Picker appears there.

## [3.6.0] - 2026-11-29

### Added
- **Started Battle for Azeroth (BfA) Dungeons!** Waycrest Manor first. The game randomizes the route in this dungeon for each lockout. We have route detection built in.

### Changed
- **Loot toasts give every item name the same size and line it up beside the icon**, so a stack of toasts reads as a list.
- **The End of Run Summary leaves more room under the appearance icons.**

### Fixed
- **Expanding the panel from the minimized bar while a dungeon is still finding its route no longer squashes the frame.**
- **The Instance Limit count keeps each instance until an hour after you leave it**, the way the game counts, so it no longer reads 9 while the game turns you away at 10.
- **Leaving an instance in the middle of a boss fight no longer leaves the Traveling note stuck on that fight.**

## [3.5.5] - 2026-11-26

### Added
- **Court of Stars is routed**, finishing the Legion dungeons. During the spy hunt, the panel builds the spy's profile from each Chatty Rumormonger's clue, so you know exactly which Suspicious Noble to accuse.
- **Karazhan's Opera Hall loot is tagged to each boss in the tmog browser.**
- **Return to Karazhan's Soul Fragments are tracked under Nightbane in Boss Progress.** The fragment you're heading for pulses, and if you pass one, the route note tells you to go back for it before Medivh's Echo runs out.
- **A mount, pet or toy you haven't learned, or can still sell, gets its own toast when it drops**, instead of only counting toward "Special" in the loot summary.
- **Updated TOC for patch 12.1.7.**

### Changed
- **Patch 12.1.7 gives the "added to your appearance collection" chat line its own chat type.** RetroRuns hides it there too, so with Loot Summary on, new appearances still show only in the summary.
- **The Nightbane question asks whether you want to kill him and shows how many collectibles he has left for you.**
- **Skipping Nightbane keeps his summon clock on his row**, in case you change your mind.

### Fixed
- **Learning a new mount shows its Special Loot toast.**

## [3.5.4] - 2026-11-22

### Added
- **Return to Karazhan is routed**, including the Opera Hall play of the week.
- **Nightbane on Mythic Return to Karazhan:** Want to farm the mount but don't want to hassle with learning how to spawn Nightbane? We've got step by step routing to get you there without thinking.
- **Shift-click an item on the End of Run Summary to link it in chat, or ctrl-click to preview it.**

### Changed
- **Entering a dungeon or raid no longer flashes the panel you had open outside.** It opens with the route.
- **The Skip prompt's question uses the font you picked in Settings.**
- **Special Loot on the End of Run Summary shows each item in its own quality color and icon**, and trash and event drops will say where they drop.

### Fixed
- **A mount you already own no longer shows as "Unlocked This Run"** after a login or reload.
- **Brazilian Portuguese route notes read properly.** 532 notes and labels, mostly in the older raids, had English words left in them or broken grammar.
- **German text uses the formal "Ihr" throughout**, as the rest of RetroRuns does; 60 lines, mostly route notes in the Classic raids, used "du".

## [3.5.3] - 2026-11-13

### Added
- **Black Rook Hold is routed.**
- **Vixx the Collector has a rare marker on Seat of the Triumvirate's map.** He drops two toys on Heroic.

### Changed
- **No more chat line at login when nothing changed.** The line only appears when a login records new reputation data for that character.

### Fixed
- **The Blizzard Journal Order setting names the Adventure Guide the way the game does** in Spanish, French, Portuguese and Russian.

## [3.5.2] - 2026-11-05

### Added
- **Darkheart Thicket is routed.**
- **Castle Nathria's weapon-token lines show how many appearances are left to collect**, with normal and Mythic counted separately.
- **New setting, "Auto-skip optional bosses with nothing left to collect":** Previously, we auto-skipped optional bosses with nothing left to collect. Now, we give you the choice.
- **The Skip prompt matches the rest of RetroRuns:** a new popup with SKIP and KILL buttons, plus a cog that opens Settings.
- **Every setting on the General page has a hint**, with each choice named in white on its own line.

### Changed
- **The exit note comes first after a run finishes**, above any skipped bosses and the boss list.
- **The load dialog's buttons are live text**, so FULL, SKIP and TRIBUTE read in your own language with no hover needed.
- **The Navigate popup has new neon buttons.**

### Fixed
- **The Emerald Nightmare's entrance marker sits on the real entrance**, about 33 yards from where it was.
- **Text in translated clients stays inside its window:** the load dialog, the Settings pages, the transmog browser and the Achievements window no longer overlap or run out of their frames, and the transmog dropdowns size to their menus.

## [3.5.1] - 2026-11-04

### Added
- **Four more Legion dungeons are routed:** Seat of the Triumvirate, Cathedral of Eternal Night, Assault on Violet Hold and Eye of Azshara.
- **The End of Run Summary remembers your characters' reputations.** Each login records reputations tied to dungeons/raids. This information is used to show you which of your characters has the highest reputation for a given instance, in case grinding reputation is your goal.
- **The End of Run Summary shows your best time and the gold you looted.**

### Changed
- **The End of Run Summary no longer shows how many times you've cleared an instance.** The data offered through Statistics was flimsy at best, and completely wrong in many cases. May revisit in the future if Blizzard ever cleans up Statistics!

### Fixed
- **Chat lines show their own colors after the RR: prefix** instead of picking up its cyan, so the Toaster's "Loot:" reads green again.
- **Short map marker tooltips fit their text** instead of stretching it across a wide blank gap.

## [3.5.0] - 2026-11-02

### Added
- **Five Legion dungeons are routed:** Vault of the Wardens, Neltharion's Lair, the Arcway, Maw of Souls and Halls of Valor. We auto-detect the randomized route in each Arcway lockout.
- **Sunwell Plateau's Sunmote upgrades are tracked.** Similar to Firelands, we show a second dot for the upgraded look, and each boss's loot names the Isle of Quel'Danas vendors: Theremis for tier tokens, Yrma for a Sunwell drop plus a Sunmote.
- **Resize any RetroRuns window by dragging one of its corners.** The main panel and the transmog browser, Achievements and Skips windows scale from 50% to 200%, and Window Scale in settings covers the same range. Each window can be sized on its own, and a window you move stays where you put it, across logins and characters.
- **Switching difficulty on the Picker plays a short retro select sound.** It follows your Sound Effects volume. Disable in settings.
- **An End of Run Summary replaces "Where to next" when you finish a run.** It shows how long the run took, how many times you've run the instance across all your characters, the reputation you gained (Warband or character), the appearances and special loot you unlocked, and what's left to collect.

### Changed
- **The Picker has a new look with custom art.**
- **The Picker's count covers everything left to collect:** special loot, rare and trash drops and event loot join the appearances, and an instance with nothing left reads "Nothing Left to Collect".
- **The Instance Limit list numbers its lockouts, oldest first, and shows each character's name in their class color.**
- **Locked difficulties on the Picker can be selected,** marked with a small lock beside the lockout count.
- **The Picker shrinks slightly where two entrances stack,** like Utgarde Keep and Utgarde Pinnacle.
- **The Toaster prints a single reputation gain or a single vendor drop as one short line** instead of a summary.

### Fixed
- **Clicking a search glass clears its "Search" hint**, so it no longer sits over the search bar.
- **The travel note no longer briefly shows an earlier note as you walk into the next area.**
- **Missing pets, mounts and decor are in Special Loot:** the Raiding with Leashes pets in Molten Core, Blackwing Lair and Temple of Ahn'Qiraj, Drafty from the Conclave of Wind, Felsteel Annihilator from Mythic Archimonde, G.M.O.D. from Raid Finder Jaina, and the Everbloom Forest Floor from Yalnu.
- **Twelve Legion dungeon weapons and shields are back in the transmog browser,** in Halls of Valor, Court of Stars, Neltharion's Lair, Black Rook Hold and Darkheart Thicket.

## [3.4.0] - 2026-10-28

### Added
- **Every Warlords of Draenor dungeon is routed:** Auchindoun, Bloodmaul Slag Mines, Grimrail Depot, Iron Docks, Shadowmoon Burial Grounds, Skyreach, The Everbloom and Upper Blackrock Spire.
- **The Picker: Difficulties, lockouts and missing appearances at every entrance.** Walk up to a dungeon or raid entrance and a bar shows each difficulty with the appearances you still need there and whether you're saved. Hover for reset times. Move it, scale it and lock it in place from its settings page.
- **Instance Limit list.** Click Instance Limit in the panel footer for a shortcut to the new Picker settings, which also displays a list of your existing lockouts contributing to the hourly limit.
- **Reset Here and Reset All** in settings, reset one page or reset every setting back to its default.
- **Hover a dungeon's difficulty pill** to see which difficulties you're saved to, how far along you are, and when each resets.
- **Three more illusions are tracked:** Mark of Shadowmoon from Ner'zhul in Shadowmoon Burial Grounds, and Mongoose and Sunfire from Moroes and the Shade of Medivh in Return to Karazhan.

### Changed
- **Clicking an achievement opens the Achievements window at that achievement** instead of the small link popup, on the main panel, in the RetroRuns Achievements window and in the skip details. Shift-click still links it in chat.
- **The transmog browser, Achievements and Skips windows open on the left of the main panel when there is no room on the right**, so a panel parked at the right edge of the screen no longer gets covered. A window you drag stays where you put it.
- **Class-locked special loot is tagged with its class**, such as "(Shaman)" on Illusion: Flametongue.

### Fixed
- **Dungeons that never save a lockout on Heroic, like Skyreach and Pit of Saron, no longer show a Heroic pill in the dungeon list.**
- **Illusion: Colossus in Mogu'shan Vaults now tracks the right illusion.**
- **Clicking a mount or item in Special Loot no longer throws an error.** Hover it for its tooltip; shift-click links it in chat.
- **Garrisons no longer count toward the Instance Limit.**

## [3.3.7] - 2026-10-21

### Added
- **Cataclysm dungeons are completed.** Well of Eternity, Hour of Twilight and End Time round out the roster.
- **Holiday bosses are in the transmog browser.** The Headless Horseman, Coren Direbrew, the Crown Chemical Co. and Ahune each exist on their dungeon's Boss list, tagged with their holiday.

### Changed
- **"Talk to" markers on the map are a chat bubble with a pink glow** instead of a star, in every routed raid and dungeon, and a marker dims once you're past it.
- **Queuing for a holiday boss no longer loads the dungeon's route.** The panel shows the holiday boss instead: his Transmog Needed and Special Loot, and one Boss Progress row for his kill.
- **The TW pill in the transmog browser now marks only looks you can get nowhere else in the raid.** Black Temple's Normal loot no longer carries one.

### Fixed
- **Missing achievements and appearances are in.** 32 dungeon achievements across 18 dungeons, Black Temple's Horde versions of the Demon Hunter Timewalking pieces, and the Timewalking-only looks in Ulduar (the Demon Hunter and Monk sets) and Firelands (tier pieces whose look only Timewalking drops).
- **A new appearance no longer occasionally prints twice in the loot summary.** The summary waits for an appearance still on its way, so the item is listed once, tagged `[New!]`.
- **Route steps that wait for an NPC's line now advance in every language.** On non-English clients, eleven dungeons held the previous step until the boss died, among them Zul'Aman, Stratholme, Dire Maul and Halls of Origination.

## [3.3.6] - 2026-10-18

### Added
- **Zul'Aman is routed**, with its hostage rescue chests in the transmog browser and the prisoners and Forest Frogs marked on the map.
- **Dire Maul's Tribute run is routed.** Zoning into Gordok Commons asks whether you want the FULL run or the TRIBUTE run. The Tribute run guides you step-by-step to maximize rewards. When choosing the route, we show how many appearances remain with each option.
- **Enhanced Boss Icons.** Hover a boss's icon on the map inside an instance to see what it still drops for you: missing, shared and collected appearances, and special loot.

### Changed
- **A new, cleaner look for the loot toasts**: a neon frame, a larger item name, and mounts, pets, toys and decor named by kind in their own color, with a sparkle.
- **The settings pages share one look.**
- **"Hide fully collected rares from map" is now "Hide fully collected POIs"** and now hides POI map markers in addition to rares when their rewards are fully collected.
- **Achievements that name several bosses show under each of them** (Earth, Wind & Fire on Archavon, Emalon and Koralon; Bear-ly Made It on Zul'Aman's four prisoner bosses), and instance-wide achievements such as The Dedicated Few show on every boss.

### Fixed
- **A loot toast shows the drop's real quality color** when its new appearance registers before the loot itself; a blue legacy drop no longer toasts purple.
- **Picking a Dire Maul wing from the search no longer flashes Capital Gardens first.**

## [3.3.5] - 2026-10-14

### Added
- **Two more Cataclysm dungeons.** Deadmines and Zul'Gurub. Zul'Gurub's Cache of Madness is on the route only if you have Archaeology, and its recipe vendor is marked on the map.

### Changed
- **Optional bosses now skip themselves once you've collected everything they drop**: Valithria Dreamwalker, Viscidus, Phalanx, Urok Doomhowl, Yor, Grubbis and Cho'Rush the Observer.
- **Boss Progress groups bosses where only one of the set appears under one heading.** Trial of the Champion's Eadric and Paletress sit under "Argent Champion", and Zul'Gurub's four Cache of Madness bosses under theirs. Once the fight shows which one you got, the others are marked unavailable.
- **Grim Batol no longer lists the "Umbrage for Umbriss" achievement**, which Blizzard moved to Legacy.

### Fixed
- **The travel note no longer stays on a boss you've already killed** when the game never reports the fight ending.
- **Jumping to a dungeon from search now clears its expansion's NEW tag.**
- **The Deadmines entrance marker now points at the portal inside the Moonbrook mine.**

## [3.3.4] - 2026-10-12

### Added
- **Two more Cataclysm dungeons.** Grim Batol and Blackrock Caverns. Blackrock Caverns auto-skips Beauty once every appearance she drops is collected.

### Changed
- **Transmog Needed now counts every class's pieces in Baradin Hold and Vault of Archavon**, Vault of Archavon's tier pieces included. Looting gear your class can't wear still unlocks its appearance, so those looks count too. The transmog browser's class filter works as before.
- **Items that no longer drop are gone from fourteen dungeons.** Season-only reprints and Mythic Keystone-only drops no longer show in Siege of Boralus, Grim Batol, Atal'Dazar, The Underrot, Skyreach, Seat of the Triumvirate, Algeth'ar Academy, Tazavesh (So'leah), Black Rook Hold, Court of Stars, Darkheart Thicket, Halls of Valor, Neltharion's Lair and The Everbloom, and Skyreach no longer lists the same item twice.
- **Standardized the way the brackets are drawn on each panel.**
- **The transmog browser's gold check is the same size as the green one.** It is now the same check mark, tinted gold.
- **Every pulse and fade animates smoothly instead of rapidly stepping.**
- **The Timewalking hourglass is easier to read at small sizes.**

### Fixed
- **Siege of Boralus: Sergeant Bainbridge's Horde-only drops now sit under "Horde Appearances" for Alliance characters**, instead of in the main list under Chopper Redhook, and no longer count toward their Normal totals.
- **Clicking a New Appearance toast for a class-locked piece that shares its look with another item now opens the wardrobe on the right class's page**, instead of an empty page for the wrong class.
- **New Appearance toasts no longer show the same look twice** when two items that share it drop in one loot.
- **Transmog Needed no longer says "Complete" while another difficulty still has a look you're missing.**
- **Layout fixes for the 04B_03 and VT323 fonts and for large font sizes.**
- **Minimizing the panel no longer leaves a NEW tag floating below the bar.**
- **Map markers from an instance you've left no longer show their popup in the next one.**
- **Toast headers in French, Portuguese and other accented languages no longer come out in mixed case.**
- **Long search results stay inside the search box's popup**, ending in "..." instead of running past its edge.

## [3.3.3] - 2026-10-01

### Added
- **Four more Cataclysm dungeons.** Lost City of the Tol'vir, Halls of Origination, The Stonecore and Shadowfang Keep.

### Changed
- **Optional bosses the route skips as fully collected now read "(ignored: fully collected)" in Boss Progress, and the run-complete screen lists them under their own heading.**
- **The current boss's arrow in Boss Progress pulses.**
- **Transmog browser: single-checkbox rows and difficulty-strip rows now align on their own**, so a lone checkbox row no longer sits far from its name.

## [3.3.2] - 2026-09-28

### Added
- **The Vortex Pinnacle is guided.** The route follows each Slipstream flight to the next platform.

## [3.3.1] - 2026-09-28

### Added
- **Throne of the Tides is guided.** The first Cataclysm dungeon with a route.
- **Trash drops for every Cataclysm dungeon.**
- **Pets, mounts and toys that drop from trash show in Trash Drops**, such as the Deviate Hatchling in Wailing Caverns, the Filthy Bucket in Tol Dagor and the Qiraji Resonating Crystals in Ahn'Qiraj, tagged with the difficulty they need.

### Fixed
- **The trash loot summary works alongside faster auto-loot addons**, which could empty the loot window before the summary started listening.
- **The Mount Indicator matches your mount button.** Where the game refuses a mount but still calls the mount spell usable, as in parts of Throne of the Tides, the horse no longer shows.

## [3.3.0] - 2026-09-25

### Added
- **Wrath of the Lich King dungeons are complete.** All sixteen are guided, from Utgarde Keep to Halls of Reflection.
- **Reputation Summary.** Inside a dungeon or raid, the "Reputation with X increased" lines from each pull collapse into one "Reputation Gains" line with a `[view]` expander, largest gain first. The line waits for combat to end, so a long pull prints once. Toggle it under Toaster settings.
- **Collapsed loot sections pulse when they hide something in your bags.** In the transmog browser, a collapsed section such as Trash Drops breathes its arrow while it holds a BoE piece you are carrying but have not learned.
- **Trash drops for every WotLK dungeon.** 65 confirmed rows across eleven dungeons.
- **Music rolls and drake manuscripts show under Special Loot.** Bosses that drop a Music Roll or a Dragonflight drake manuscript list it on the main panel, marked once you've learned it.

### Changed
- **Timewalking runs show no route.** Timewalking is queued group content, so inside a Timewalking dungeon or raid the panel reads "Routing disabled for Timewalking". Panel stays open for transmog and boss progress.
- **Transmog Needed keeps Timewalking on its own line.** The standard tmog counts no longer include Timewalking drops; a separate "Timewalking" line counts TW-only drops, dimmed while the event is off. Inside a Timewalking run those looks count as current.
- **An optional boss is only skipped as collected when you own every item he drops.** A shared look no longer counts, so Amanitar, Eck and the Infinite Corruptor stay on the route until each piece is fully collected.
- **Heroic-only bosses show one Transmog Needed line** instead of a second "Other difficulties: Complete" line.
- **Newly-added dungeons have a new color-cycling animation.**
- **The Mount Indicator stays quiet in combat and while you ride a vehicle.**
- **Toaster settings are tidier.** The four sub-rows' On/Off choices are indented under the Toaster row, the selected-choice underlines match on every row, and the subline reads "Quiet the Spam from Blizzard's Native Notifications".

### Fixed
- **The Timewalking hourglass tints right after login** instead of staying white until the list is redrawn, and keeps its color inside an instance.
- **A Heroic-only boss on a Normal run is no longer reported as skipped for being collected.**

## [3.2.0] - 2026-09-20

### Added
- **Burning Crusade dungeons are complete.** Also, The Violet Hold and The Culling of Stratholme in WotLK.
- **Burning Crusade dungeon sets are called out.** A boss that drops a piece of one of the eleven Dungeon Set 3 sets shows it in a "Dungeon Set 3" block above its other loot, each piece tagged with its set.
- **Mount Indicator.** If you're in a spot where you can mount up, a small pink horse icon pulses in the title bar to remind you.

### Changed
- **Identical difficulties share one line in Transmog Needed.** When a boss drops identical appearances across difficulties, the section collapses to a single "Any difficulty" line instead of two redundant ones.
- **Heroic-only drops are called out.** Similar to Mythic-only items in raids. Kael's mount/toy/pet in Magisters' Terrace, for example.

### Fixed
- **Logging in no longer temporarily drops your frame rate.** The addon was loading Encounter Journal data for every instance it knows in the background after each login.
- **The Instance Limit counter counts correctly.** It was previously adding a new instance every time you walked into another room of the same dungeon, and timing each one from your last step inside instead of from when you entered.
- **A new appearance from a legacy dungeon's Normal drop no longer toasts as the Heroic epic.** The toast names and colors the item you looted rather than the base item behind it.
- **Buying from a vendor no longer goes silent with the Toaster on.** Purchases, quest rewards and mail reach chat as they always did; only loot-window lines are summarized.
- **Finishing a dungeon on Normal no longer reads "Skip Run Complete" when its only optional boss is Heroic-only.** A boss that difficulty never offered was not skipped.
- **Transmog Needed collapses to "Any difficulty" in Timewalking dungeons too.** A Timewalking reprint of the same look no longer keeps the two-line form.

## [3.1.2] - 2026-09-14

### Added
- **The three Tempest Keep dungeons are added in TBC.** The Arcatraz, The Mechanar and The Botanica.
- **New dungeons announce themselves.** Useful while releasing dungeons in a phased manner. The first time you open an expansion on the dungeon list after an update adds guided dungeons to it, the header carries a NEW tag and the new dungeons brighten from gray to white.

### Fixed
- **Expanding an expansion on the instance list no longer stalls the first time.** The boss data every expansion needs is loaded quietly in the background after login instead of on the click.
- **Green rows no longer start out gold on a fresh login.** Drops you own through Blizzard's re-issued copy of the same item could paint gold for a moment after logging in, then correct to green. They now paint green from the start.
- **Map marker loot no longer shows as plain text on the first hover.** Items the game had not loaded yet appeared as white names instead of colored item links until the next hover.

## [3.1.1] - 2026-09-12

### Added
- **The three Coilfang dungeons are added in TBC.** The Slave Pens, The Underbog and The Steamvault, with the Steamvault's two access panels tracked on the map.

### Changed
- **Timewalking pills mean Timewalking-only looks.** A drop whose Timewalking version is the same look as the walk-in version no longer shows a TW pill; inside a Timewalking run the boss counts still include it.

### Fixed
- **The transmog browser opens faster.** Every open was recounting collection state for every item in the tree before drawing anything.
- **Opening the browser in combat could throw errors.** Now we hold the request until combat ends.
- **A re-issued drop reads as collected.** Blizzard has re-issued hundreds of legacy items under new item numbers (Gauntlets of the Bold in The Steamvault, most of Vault of Archavon and Naxxramas). Looting one used to show gold, as if the look came from some other item; it now shows green.
- **Translations match the game.** Around 290 boss names in Spanish, French and Russian now read exactly as the Encounter Journal spells them, which also keeps their kills across a reload; Italian and Portuguese gain the names of every Classic dungeon rare; every highlighted name in the guides is translated in all nine languages.
- **New drops from the current journal**: Grim Batol, Skyreach, Siege of Boralus, Atal'Dazar, The Underrot and Tazavesh gained rows the browser did not list.
- **The addon uses about 20 MB less memory.** The nine translation tables for other languages are released once yours is loaded.

## [3.1.0] - 2026-09-11

### Added
- **All MoP Dungeons are in.** Temple of the Jade Serpent, Mogu'shan Palace, Gate of the Setting Sun, Stormstout Brewery, Siege of Niuzao Temple, Shado-Pan Monastery and Scholomance join the two Scarlet halls, which makes 27 guided dungeons so far.
- **Every expansion has its own custom art behind the main panel.** Open an expansion on the list, or load one of its instances, and a faded picture sits behind the content.
- **Legacy of Scholomance is in the transmog browser.** The original Scholomance's appearances are listed under every Scholomance boss, with a note on how the attunement starts. The rare who drops the toy that starts it, Doctor Theolen Krastinov, is marked on the map.
- **RetroRuns stays deactivated on M+ Dungeons.** When zoning into Heroic or Mythic difficulty on a seasonal M+ dungeon, the addon stays down. The minimap button or /rr still opens it by hand.
- **The instance-limit counter counts difficulty changes.** Switching a dungeon between Normal, Heroic and Mythic spawns a new instance each time, and the counter now reflects that.
- **Polyformic Acid Science.** This achievement now shows on each of its six bosses across the Mists dungeons, with a solo grade.

### Changed
- **The addon download is a third smaller.** Media art moved to the game's native compressed format.
- **The Timewalking and Mythic+ tags on the instance list are text now**, sitting after the instance name on both tabs. They used to draw inconsistently from one row to the next.
- **Dungeon rows on the list line up with raid rows**: the plane icons share one column across both tabs.
- **One gray on the main panel.** Several different tints of gray were being used in various places on the main panel. Now they match.

### Fixed
- **Deadmines lists its six bosses.** Seven bosses from the pre-Cataclysm Deadmines that only appear in the Classic Timewalking event were showing in the list and the browser.
- **Scholomance, Deadmines and Shadowfang Keep show one row per item with a Normal and a Heroic pill.** The Heroic version of each drop was listed as a second row with no pills.
- **Mogu'shan Palace's entrance waypoint** pointed at the old Vale of Eternal Blossoms map; it now lands on the current one.

## [3.0.0] - 2026-09-04

### Added

- **Dungeons!** Initially shipping with 20 dungeons which includes every Classic dungeon plus a couple from MoP. More dungeons will continue to be added! While the routes/guides are being developed for more dungeons, feel free to utilize the transmog browser for ALL dungeons, as well as pink plane navigation to every entrance.
- **Search, everywhere.** The transmog browser, the main panel and the achievements window all have a new magnifying glass. Search by expansion, instance, boss, loot, POI, etc. Whatever you find, one click takes you right to it.
- **Progress persists in dungeons with no lockout.** Normal dungeons keep no lockout, so the game gives an addon nothing to know whether the previous run is still there or if it reset. RetroRuns works it out anyway: log in, reload or walk back in and an active run comes back with every kill in place, while a reset instance starts you at step one on the spot.
- **Map markers show more.** Rare spawns and certain treasures now show their locations on the map along with a mouseover hint to give a quick status on tracked appearances.
- **Raid maps mark the NPCs worth knowing about.** Blackrock Foundry's skip-quest NPC and vendor, Icecrown Citadel's tier vendors, Blackwing Lair's alchemy workbenches and the like, each with a hover saying what it is for.
- **RetroRuns has a button on the world map.** It sits in the icon column at the top-right corner alongside other addons' map buttons. Its menu has several map options to toggle, such as hiding POIs you've fully collected or disabling RetroRuns POIs altogether.
- **Rare, trash and object drops are in the transmog browser.** Rares get a gold "Rare:" tag, trash drops get their own section, and Dungeon Set pieces show up on the bosses that drop them. Items that have been removed from the game or have become unobtainable are excluded.
- **Timewalking drops get their own "TW" pill.** Looks that only drop during Timewalking used to be hidden. Now they show with a TW pill.
- **The list knows when Timewalking is running.** An hourglass marks the live Timewalking expansion and every instance that offers a run. The hourglass color indicates how much time remains on the event.
- **Dungeons in the current Mythic+ season are marked.** A "M+" tag beside the name, and it follows the rotation on its own with no update needed. This serves as a heads up to avoid Mythic runs that are on seasonal rotation.
- **The idle footer counts your instances.** "Instance Limit: 3/10 (42m)" shows how many you've entered against the hourly cap and when the oldest slot frees. Only shows when outside of an instance.
- **The achievements window covers dungeons.** A Raids / Dungeons switch sits above the instance list, an instance with nothing to track says so, and a Report button in the footer allows users to flag a solo grade that has gone stale.
- **The transmog browser can open on All classes.** A "Default Transmog Filter" setting under General picks whether the browser opens on your class or on every class. The dropdown inside the browser still narrows it per visit.
- **Faction-only bosses are marked.** Uldaman's Lost Dwarves are Horde only, so on Alliance the row shows a lock and the boss count skips them.

### Changed

- **Tier upgrade chains read one way everywhere.** Firelands uses the same two-dot chain as every other raid, and the Icecrown Citadel legend explains the dots. Dragon Soul no longer lists every Raid Finder token under every boss.
- **The nav plane sits beside the raid's name**, instead of beside the difficulty pills.
- **Loot lists are tidier.** Normal and Heroic drops collapse to one row, trash groups by source, shared notes appear once, and token lines lead the list.
- **The panel header is tidier.** Centered wordmark, a magenta underline that survives small UI scales, and "Run complete!" on the minimized bar. Text that previously said "raid" now says "instance".
- **The menu dropdowns are rebuilt.** The Transmog, Achievements and Settings dropdowns use the game's current menu system, with a slimmer bar, a magenta arrow and no hover popups.
- **Every window closes the same way.** The Achievements, Transmog and Skips windows use the same styled close box as the main panel.
- **A boss with nothing to collect says so**, in one line.

### Fixed

- **Looks that can no longer be collected are gone from the browser.** Dungeon Set 1 pieces with no boss drops, the Tier 0.5 summons, and season-only rows in modern dungeons. Anything still collectable elsewhere is still listed there.
- **Looks that were missing are back.** Several pieces the Encounter Journal never listed are back, including End Time's Bindings of the End Times and Roogug's Swinesteel Girdle.
- **The panel stays where you put it.** No more creeping up the screen after quitting minimized, and no more collapsing on reload.
- **Boss kills register in every dungeon.** When the game doesn't report a kill, the addon reads the instance's own objectives and picks it up within seconds.
- **Siege of Orgrimmar and newer raids have their lockout tooltip back.**
- **Browsing another instance no longer highlights "current difficulty".** The white "needed-now" color only appears for the instance you are standing in.
- **Bosses you cannot reach no longer hold the count open.** Sinestra outside Heroic and Ra-den in Throne of Thunder now carry a lock.
- **The transmog totals count each appearance once**, even when it drops from more than one place.
- **Smaller fixes.** The Skips window updates on quest turn-in, a finished skip run in a dungeon reads right, the map button closes the map on a second click, loot toasts say "Browse locked in combat" instead of erroring, The MOTHERLODE!! travel plane knows both faction entrances, and zoning into a dungeon paints the panel right away.

## [2.5.0] - 2026-08-18

### Added

- **The Classic raids are in, and that completes the roster.** Molten Core, Blackwing Lair, Ruins of Ahn'Qiraj and Temple of Ahn'Qiraj each come with full routing, loot, tier sets and trash drops. With them, every legacy raid in the game is now covered -- Classic through Dragonflight, all 51, every one of them walked and routed.
- **The transmog browser now covers dungeons.** A new Type selector switches between Raids and Dungeons, and every legacy dungeon from Classic through Dragonflight is there to browse boss by boss -- 123 dungeons in all, with appearances tracked per difficulty where the game varies them. Dungeons are browsing only for now; full guided routing, like the raids have, is coming soon. Probably.
- **Tokens now tell you where to take them.** Tier tokens that cannot simply be right-clicked, and the omnitokens some bosses drop in place of a fixed piece, show a hint under the boss that drops them: the NPC to visit, what the turn-in costs, and a travel button where one can be reached. Icecrown Citadel's map marker points at the quartermaster who serves your own class.
- **Optional bosses can be skipped.** A boss the route can bypass is marked as optional on the panel and in the Boss Progress list, and its encounter row offers a Skip Boss button. Skipping asks for confirmation first, because routing stays down for the rest of that lockout, and then sends you on to the next boss. The run finishes with a reminder that you can still go back and kill anything you skipped.
- **Tier rows tell you more.** They show which specializations a piece can be handed to, the full upgrade chain where one exists, and any appearance a piece can be traded up to. The explanation beneath a tier list now folds away when you do not want it.

### Changed

- **The transmog browser reads more clearly.** Item names follow the same color key as their difficulty markers, tier is set apart from ordinary loot and always leads the list, legendaries sit in their own block, and gear only one class can wear says so.
- **Each faction's tier piece and its twin share one row** in the raids where every piece has a counterpart, with your own faction first and a marker for each version, so you can tell which of the two you still need.

### Fixed

- **Several raids were missing appearances entirely.** Trash and shared boss drops across Siege of Orgrimmar, Naxxramas and Throne of Thunder never appeared in the browser, so they read as uncollectable however many times you cleared the raid. All of them now show.
- **Loot rows could show the wrong name color**, most often in the Wrath raids, where a row whose markers said collected still rendered its name gray.
- **Assorted browser display fixes.** Loot lines up in proper columns, tier lists no longer sit double-spaced, a boss's ordinary loot no longer sorts above its tier list, rows that looked identical are told apart, and gear several classes can wear names the one you are looking at.
- **Redemption hints point at the right place.** Trial of the Crusader names the pieces your Trophies actually buy, and Siege of Orgrimmar no longer sends Alliance players to the Horde vendor's spot.
- **Route notes advance promptly after fights the game reports oddly**, instead of waiting until you walk somewhere.
- **Smaller fixes.** Travel buttons say "Zone out first" rather than placing a waypoint that cannot be routed to, loot toasts respond to clicks during combat and open the right class's page, the Encounter Journal no longer redraws over itself, and row dividers no longer vanish at some window scales.
## [2.4.0] - 2026-08-11

### Added

- **The Burning Crusade raids join RetroRuns.** All eight raids now have full routing and transmog tracking: Karazhan, Gruul's Lair, Magtheridon's Lair, Serpentshrine Cavern, The Eye, The Battle for Mount Hyjal, Black Temple, and Sunwell Plateau. Every raid carries step-by-step routing, boss progress, tier tokens resolved to each class's pieces, battle pets, and exit directions. Everything is translated in all nine supported languages.
- **Trash drops in the transmog browser.** Appearances that come off a raid's trash rather than a boss now have their own section, shown below whichever raid is selected. The section collapses to a single "Trash Drops (collected/total)" heading you can expand when you want it. Each row is tagged with how the item binds (BoP vs. BoE), and a BoE piece sitting in your bags is flagged as such so you don't miss it. Summary collection counter displays yellow until every appearance is collected, and green at 100%.
- **Global POIs.** Useful fixtures such as repair vendors, quartermasters, etc. can now show on the raid map at all times, not only while a particular boss is your next objective. Vendors in Black Temple and Karazhan added to start, but more to come with the tooling now built.
- **Direct routes to a raid's final boss.** Some legacy raids allow the player to bypass the raid, and walk directly to the final boss. Examples include Kael'thas Sunstrider in The Eye and Lady Vashj in Serpentshrine Cavern. Unlike modern raid skips, these aren't tied to quest completion. Where one exists, the load window offers it alongside the full clear, and your choice is remembered for the week.

### Changed

- **Collected items are dimmed in the transmog browser.** An item you have finished with now shows its name in gray rather than white, so the rows still worth your time stand out. An item counts as finished when every difficulty it drops at is collected.
- **Section labels are now cyan.** The green and yellow section headings (Traveling, Achievements, Boss Encounter, Special Loot, Transmog Needed, Boss Progress, Trash Drops) now use the branded cyan instead.
- **Hard-mode and opposite-faction drops fold into their own sections.** In the transmog browser, hard-mode-only drops (Ulduar) and the other faction's appearances (Trial of the Crusader) no longer run inline with the boss's loot list. Each now sits in its own collapsible section -- "Hard Mode", and "Horde Appearances" or "Alliance Appearances" depending on your character -- below the main list, collapsed until you expand it.
- **The Transmog Needed summary takes up less space.** The `[click to browse]` hint now sits next to the heading instead of at the end of the counts, and the current difficulty shows as shorthand -- "25H" rather than "25 Player (Heroic)".

### Fixed

- **Loot-toast clicks could leave the Appearances window drawing the wrong models.** Clicking a toast for an item your class cannot wear switches the wardrobe to a class that can; the window then kept the previous class's models under the new list until it was closed and reopened. It now redraws correctly.
- **Icecrown Citadel's route could stall at The Spire on translated clients.** The step's location check only matched the English area name, so German, Spanish, French, Russian, and Simplified Chinese clients never saw it advance. It now matches each client's own name.
- **The transmog window could grow upward after being moved.** Once dragged, expanding a section or switching bosses resized it from the center instead of downward from a fixed top edge.

## [2.3.1] - 2026-08-05

### Added

- **Brazilian Portuguese (ptBR), Traditional Chinese (zhTW), Korean (koKR), and Italian (itIT) localization.** The full interface, route notes, tips, achievements, and What's New now display in each of these languages on the matching client. With Spanish, German, French, Russian, and Simplified Chinese already supported, RetroRuns now speaks every language the game client offers.

### Fixed

- **Boss kills could vanish from Boss Progress after a reload.** Kills of certain bosses -- Blood Prince Council, Oregorger, Kromog, the Northrend Beasts, and a few dozen more -- unchecked themselves on the next login, sending the route back to a boss already dead for the week. Those kills now stay counted.
- **Sample toasts on the settings pages could show boxes instead of text, or no title at all.** They now always use the game's standard typeface.
- **Teleporter destinations in the Skips details read in English on translated clients.** They now show the game's own names for those places.
- **Item names in the transmog browser could flash in English before switching to your language.** They now render in your client's language right away.

### Changed

- **"Toaster" stays in English in every language.** It is the feature's name, like RetroRuns itself.

## [2.3.0] - 2026-08-04

### Added

- **The Wrath of the Lich King raids join RetroRuns.** All nine raids now have full routing and transmog tracking: Naxxramas, The Eye of Eternity, The Obsidian Sanctum, Onyxia's Lair, Vault of Archavon, Ulduar, Trial of the Crusader, Icecrown Citadel, and The Ruby Sanctum. Every raid carries step-by-step routing, boss progress, tier sets, special drops, achievements, and exit directions at every difficulty the raid offers. Icecrown Citadel is guided end to end across all twelve bosses for both factions, with the gunship and Deathbringer Saurfang approaches routed separately for Alliance and Horde. Valithria Dreamwalker is optional, and the guide follows players who run past her, picking up at Sindragosa; turn back for her and the route follows you back, and the run reads as complete once the Lich King falls either way. Ulduar offers guidance through each hard-mode available, along with hard-mode loot tracking in the transmog browser. Trial of the Crusader and Icecrown Citadel field a different encounter depending on your faction, and the boss list, route, and notes follow the one you actually fight.
- **Simplified Chinese (zhCN) localization.** The full interface, route notes, tips, and What's New now display in Simplified Chinese on Chinese clients.
- **The transmog browser tracks the other faction's drops.** Faction-locked items were hidden entirely, but the game grants the opposite faction's appearance when its counterpart drops for you, so they are collectible. They appear in their own block at the bottom of each boss's list, tagged with the faction they belong to, and light up as you collect them. The needed counts still cover only what your character can loot.

### Changed

- **The Volcanius marker in Vault of the Incarnates is a plain point of interest.** It was a pulsing ring of the kind that turns gray and ticks itself off once you pass it, but that kill cannot be detected, so the ring never resolved.
- **Expansion names display in the client's language.** The expansion headers and dropdowns follow what the game's own journal shows, which localizes them on some clients.
- **The Achievements section now appears for every boss.** Bosses with no tracked achievements show the section with "None" rather than hiding it; the row opens the Achievements window.
- **The Achievements window no longer changes width when switching raids.** It keeps the widest size it has needed so far and only its bottom edge moves, matching the transmog popup's behavior.
- **The Toaster settings click legend now reads "Left-Click: Collections"** (was "Left-Click: Open in Collections"), in all languages.
- **The Sun King's Salvation tip in Castle Nathria was removed.**

### Fixed

- **Raids that share one lockout across two difficulties now recognize the week's progress from either side.** Entering the other difficulty of a lockout you had already progressed showed a fresh run and asked you to pick a route again; the addon now resumes your route, counts the kills you already have, and shows the run as complete when the lockout is finished.
- **On translated clients, the word above the SKIP button could overlap the "Select Route" prompt.** Hovering FULL or SKIP shows that button's word in your language above it, and on a longer word it ran into the prompt line. The dialog now leaves room for it.
- **The skip route's target boss showed in English on translated clients.** The route picker's SKIP button names the boss the shortcut skips ahead to, and that name was printed from the addon's own English text rather than the game's. It now shows the name your client uses, on every raid with a skip route.
- **On non-English clients, the route-selection popup could show rows of empty squares with no raid name.** The popup could appear before its text was filled in, rendering its prompt in a font that lacks the client language's characters; it now stays hidden until fully populated and always uses a font that covers the client's language. If a font fails to load, which can happen with replaced game fonts, the addon falls back to the game's own font instead of leaving text unreadable.
- **The transmog browser could open filtered to another class.** A class chosen in the browser's dropdown, or reached by clicking a drop toast for gear your character cannot wear, was remembered permanently, so later visits kept showing that class, on that character and on every other one that shared its class. The choice now lasts only as long as the browser is open; opening it again shows the class you are playing.
- **Left-clicking a loot toast for gear your class cannot wear now shows the appearance.** The appearances browser opened to an empty page because its view is filtered to classes that can equip the item; it now switches the class filter to one that can view the drop, and switches it back when you close the window.
- **Clicking a loot toast could open the appearances window on an unrelated page.** Every drop now opens to its own page, including shields, bows, guns, and wands your class cannot use -- the browser switches to a class that can see them and switches back when you close it. Appearances locked to the other faction say so and point at the preview instead of opening.
- **The Firelands Glory reward rendered as plain text until the item cache primed.** The reward now resolves through the mount's spell link like every other Glory, so it links immediately.
- **The selected On/Off choice under "Hide Blizzard Boss Banner:" showed no underline.** The row's wide label pushed its buttons to a fractional pixel position where the hairline could vanish; positions now round to whole pixels and the underline uses the same pixel-grid handling as the dividers.
- **The divider above the routing legend crowded the lines above and below it.** With several expansions listed, the supported-raids list grew into the space reserved for the legend, leaving the divider and its gem overlapping the last raid row and the legend text.
- **Two boss names were spelled differently than the game spells them.** Tomb of Sargeras travel notes read "Kil'Jaeden" (the game uses "Kil'jaeden") and a Sanctum of Domination note read "the Tarragrue" mid-sentence where the boss is "The Tarragrue".

## [2.2.1] - 2026-07-21

### Added

- **RetroRuns now speaks German, French, and Russian.** Full localization on deDE, frFR, and ruRU clients: the interface, every travel note and solo tip, boss and place names, achievement notes, sub-zone routing, dialog triggers, and the What's New window. Route tracking works the same as it does in English, including the steps that advance when you enter a specific part of a raid or when a boss speaks; quest, achievement, and place names carry Blizzard's official localized titles. English and Spanish clients are unchanged.
- **Loot toasts respond to clicks.** Right-click a toast to dismiss it. Ctrl-click to preview the item in the dressing room, whether it is an appearance, a mount, or a pet. Left-click opens the drop where it lives in your collection: appearances in the Appearances tab, mounts in the Mount Journal, pets in the Pet Journal, toys in the Toy Box. Opening a collection window is not possible during combat, so left-click waits until the fight is over; dismissing and previewing work at any time. The three gestures are listed in the toaster settings under Toaster Preview.
- **Loot toasts now hold while you hover them.** Hovering a toast brings it back to full opacity and keeps it on screen for as long as the cursor stays on it, so there is time to read what dropped. Moving away resumes the fade from where it left off.
- **The minimized bar shows the way out when a run is complete.** Finishing a raid in minimized mode used to leave the bar showing only the RetroRuns wordmark. It now reads "Raid Complete!" -- or the skip and Raid Finder equivalents -- with an abbreviated exit tip beneath it.

### Fixed

- **Toaster settings page layout holds up in every language.** The header wraps inside the frame instead of running past it, and the explainer text, click-gesture legend, and loot-summary preview no longer overlap the sample toasts.
- **The notification preview's Play button no longer runs into the notes beside it.** The button sizes to its own label and moves to its own line when the pair would reach the right-hand column.
- **Localization fixes for Spanish clients.** Two Emerald Nightmare travel notes and twenty-one highlighted place names now render fully in Spanish, the Merithra and Vol'jin dialog triggers fire again, and the loot summary's chat rows (the "From that kill" heading, the "New!" tag, and the Mount, Pet, and Toy labels) are translated.

## [2.2.0] - 2026-07-18

### Added

- **Localization support, starting with Spanish.** The groundwork is in place for RetroRuns to run in languages other than English: player-facing text now goes through a translation layer, and raid, wing, boss, and place names follow your game client's language. Spanish is the first language built on it, covering the interface and all route content on esES and esMX clients. More languages can now be added without further engine work. English clients are unchanged.
- **Minimized mode comes to life.** Collapse the main panel to enable minimized mode. The main panel is replaced with a much smaller bar that shows an abbreviated version of every step-by-step travel note, along with a quick snapshot of current boss progress. Supported on all raids, all routes; Full, Skip, and LFR.

### Fixed

- **The panel now keeps one position across all characters.** The window's position has always been saved account-wide, but the game's own per-character frame memory was re-applying each character's last position over it, so every character ended up with the panel somewhere different. The saved position now wins everywhere: move it once and it stays there for the whole account.
- **Boss progress now tracks correctly on non-English clients in Mists of Pandaria raids.** On a client running in a non-English language, killing a boss in Mogu'shan Vaults, Heart of Fear, Terrace of Endless Spring, Throne of Thunder, or Siege of Orgrimmar did not register the kill or advance the route: the boss progress list, travel note, and map line stayed on the first boss no matter how far you had cleared. The Encounter Journal lookup used to match kills was reading at a difficulty those raids do not offer. English clients were unaffected and remain unchanged.
- **The loot summary no longer misses drops when loot arrives a moment after the loot window closes.** On higher-latency pulls the summary could appear empty; it now waits briefly for the last items.
- **The transmog window no longer shows a scrollbar when a boss's loot list fits.** A scrollbar, and a clipped travel button, appeared on bosses with a weapon-token footnote even when the list fit.
- **The vendor travel button in the transmog window uses the correct plane icon and no longer sits under the scrollbar.**
- **The Dragon Soul routing hint before Ultraxion now appears.** The step telling you to talk to Thrall to begin the encounter could never display.

## [2.1.0] - 2026-07-06

### Added

- **The Cataclysm raids join RetroRuns.** All six now have full routing and transmog tracking: Baradin Hold, Blackwing Descent, The Bastion of Twilight, Throne of the Four Winds, Firelands, and Dragon Soul. Dragon Soul includes both Raid Finder wings, The Siege of Wyrmrest Temple and Fall of Deathwing, with per-wing routing and loot.
- **The transmog browser can filter by class.** A class dropdown replaces the old show-all-tier toggle: pick any class to see only the gear it can collect, or choose "All classes" to see everything. It defaults to your own class, and shows as unavailable on bosses that drop no class-restricted gear.
- **Hovering a raid in the supported-raids list shows how its lockout works.** A tooltip explains whether the raid uses a shared Normal/Heroic lockout, separate lockouts per difficulty, a standalone Raid Finder lockout, or a single difficulty.
- **A new minimap button icon**, the neon mirrored-RR mark on a dark disc.

### Changed

- **The load dialog was refreshed.** The prompt now reads "Select Route," the route name is larger, and the route buttons are styled neon FULL and SKIP graphics, centered as a pair. The old Cancel button is replaced by a close button in the top-right corner matching the rest of the UI.
- **The transmog browser dropdowns are relabeled and resized.** Each dropdown now carries a label (Exp, Raid, Boss, Class), the bars are sized to fit their contents instead of leaving empty space, and they cascade in a slight left-to-right stagger.
- **The route line in the footer reads "Route: Full"** for the full-clear route (previously "Standard").
- **Choosing a route is no longer locked in until you kill a boss.** If you reload or step out and back in before your first kill, the route picker reappears so you can still switch between Full and Skip, with a "Continue?" hint marking the route you'd picked. Once you've killed a boss, reloading quietly resumes that route and prints a one-line reminder of which route you're on and your progress.
- **The minimap button and the /rr command both always open the full panel**, regardless of your "On Login Show RetroRuns" preference. That setting now applies only to how the panel appears when you log in outside a raid.
- **Removed the "What's New?" label from the footer.** The version number stays, and the "!" still appears beside it when there's an update you haven't viewed.

### Fixed

- **The SKIP button on the load dialog now stays locked until the specific shortcut its route uses is unlocked.** On raids with more than one skip (like Hellfire Citadel), it could previously light up as soon as any shortcut was unlocked, even one leading to a different boss.
- **Picking FULL after previously choosing SKIP now correctly loads the full route.** If you'd selected SKIP earlier in a lockout, then reloaded and chose FULL, the addon could keep running the skip route. Your latest choice is now always honored.
- **Corrected the portal marker on the Hellfire Citadel Mannoroth skip** so the waypoint sits on the Destructor's Rise portal.
- **The transmog summary and browser now agree on collected items.** An appearance you owned through one difficulty could be tallied as still-needed in the main-panel summary while the browser correctly showed it collected; the two now count it the same way.

## [2.0.0] - 2026-06-21

### Added

- **Looking For Raid routing.** Queue into any LFR wing and RetroRuns lays out the path through that wing -- only the bosses you'll face, in the order you reach them, with the same walk-along directions, map lines, and waypoints as the full-raid routes. Wing progress and the per-difficulty pills track each wing on its own, so running a second wing of the same raid keeps its counts straight. This covers more than 80 wings across two dozen raids, spanning every expansion from Mists of Pandaria through Dragonflight. Expand any raid in the supported list to see its wings and per-wing progress at a glance.

### Changed

- **New travel icon, with a destination choice.** The travel icon beside each raid has a fresh look, and clicking it now lets you pick where to go: the raid entrance, or the Looking For Raid queue NPC.
- **Skip-availability stars no longer appear next to the raid name while you're on an active route.** They stay in the supported-raids list and the Skips window, where they help you choose a route; once you're running one, the choice is already made.
- **The Skips window difficulty columns read Normal, Heroic, Mythic from left to right** -- the traditional progression order, with Mythic on the right.

### Fixed

- **Continued refinement of routes and travel notes across raids** -- smoother paths and clearer directions in a number of places.

## [1.14.0a] - 2026-06-19

### Fixed

- **Clicking on the world map no longer causes an error.** A hotfix for a problem where opening the world map to your location could trigger a Lua error in some situations.

## [1.14.0] - 2026-06-13

### Added

- **Skip routes for every raid that has a skip shortcut.** All sixteen raids with an in-raid skip now have a full route, guiding you from the entry boss through the shortcut straight to the end bosses, with map markers and circles for the NPCs, portals, and runestones that open each one. Where a raid has more than one skip destination, the route covers the furthest, and the Skips window notes which one is built. When you open a raid with a skip available, the load dialog's SKIP option names the destination boss; raids with no skip read "N/A," and skips that exist only on Mythic read "Mythic only."
- **An exit note now appears after the final boss** for raids that have one, with an exit icon, telling you how to get back out: a teleport NPC, a portal, or a jump that sends you to the exit.

### Changed

- **The action buttons are now neon icons** (Map, Tmog, Achieves, Skips, Settings) instead of text, brightening on hover with the button's name shown above it.
- **The window's title bar and control buttons were restyled** with the neon theme, and the close and minimize buttons are now matched in size. The minimized bar's spacing was tightened.
- **The Map button now works anywhere**, opening the world map to your current location when you're not on an active route step, instead of being grayed out.
- **Smaller completion stars on the idle panel.**
- **Mounts, pets, toys, and housing decor now show as Special** in the loot summary line when you loot them, alongside appearances and vendor-grade, instead of being miscounted as vendor-grade.

### Fixed

- **Loot toasts cascade consistently** from top to bottom when several appear at once, instead of occasionally stacking out of order.
- **A duplicate pet or mount you already own no longer pops a "new collection" toast** when you learn it.
- **The "Run complete!" screen now opens with all expansions collapsed**, instead of leaving an expansion open from earlier.

## [1.13.0] - 2026-06-09

### Added

- **All five Mists of Pandaria raids are now fully supported: Mogu'shan Vaults, Heart of Fear, Terrace of Endless Spring, Throne of Thunder, and Siege of Orgrimmar.** Each has complete routing through every encounter with travel notes and map lines for every leg, including the portals, teleports, and tower and door transitions between sub-zones. Per-boss loot is tracked alongside tier set tokens and other unique drops, and each raid's Glory meta-achievement sub-achievements are rated for solo difficulty. Where a raid has skip paths, those are tracked too.
- **Mists of Pandaria raids show a lockout indicator on their difficulty pills.** Mogu'shan Vaults, Heart of Fear, Terrace of Endless Spring, and Throne of Thunder share a single lockout between their Normal and Heroic difficulties for the week -- clearing a boss on one locks the other until reset. When one difficulty is committed, its sibling now shows a small lock glyph; hovering it explains that the other difficulty is unavailable until the weekly reset.
- **New feature: Toaster.** A loot notification system built for solo legacy-raid running. When you loot a boss, Toaster pops a clean on-screen toast for the things that matter -- new transmog appearances and special loot like mounts, pets, and toys -- while everything else (gear you'll vendor, crafting mats, tier tokens) is rolled into a single tidy summary line in chat with a clickable option to expand the full list. It replaces Blizzard's scattered loot spam with one consolidated line per kill. Its own settings page lets you toggle the toasts and the loot summary independently, adjust the toast scale, and drag the toasts wherever you want them.

### Changed

- **The main window has a new look.** The panel and its minimized title bar now use a custom themed frame with ornate corners and a glowing trim, replacing the plain default border, and section dividers match the new style.
- **Settings have moved into the standard interface options.** RetroRuns' settings now live in the game's own Settings window under the AddOns section, alongside every other addon, instead of a separate standalone panel.
- **Tier set pieces now sort to the top of the transmog browser** and are grouped by class rather than listed alphabetically, so your set pieces are together and easy to find.

### Fixed

- **Archimonde's loot in Hellfire Citadel** is no longer shown as Normal-only in the transmog browser; its difficulty availability now displays correctly.
- **Hellfire Citadel no longer shows special loot in the transmog browser** where it doesn't belong.
- **The transmog browser sizes itself correctly to its contents** when opened.
- **Removed an empty gap at the bottom of the main window.**

## [1.12.0] - 2026-05-29

### Added

- **Three Warlords of Draenor raids are now fully supported: Highmaul, Blackrock Foundry, and Hellfire Citadel.** Each has complete routing through every encounter with travel notes and map lines for every leg, including the portal and teleport transitions between sub-zones. Per-boss loot is tracked alongside the special weapon-enchant illusions and other unique drops, and each raid's Glory meta-achievement sub-achievements are rated for solo difficulty. Where a raid has skip paths, those are tracked too.
- **The Skips window is now collapsible by expansion.** Each expansion is a header you can expand or collapse with the +/- button beside its name, matching how the supported-raids list on the main panel works. When you're inside a raid, that raid's expansion opens automatically so its skip status is visible right away; everything else stays collapsed until you open it.

### Changed

- **Boss Progress list order.** The in-raid Boss Progress checklist now lists bosses in the order RetroRuns routes you to them, rather than the Encounter Journal's default order. For most raids these match, but where the recommended kill order differs from the Journal, the list now lines up with the travel directions. This is adjustable in Settings if you prefer the Encounter Journal order.
- **Double-skip raids show two skip indicators.** Raids with two independent skip paths (Antorus the Burning Throne and Hellfire Citadel) now show one diamond per path next to the raid name, each lit or dimmed based on whether that specific skip is unlocked, instead of a single combined indicator.
- **Skips window close button and layout.** The window now closes with an X button in the top-right corner instead of an OK button, and the skip-detail popout no longer wraps its text awkwardly.

### Fixed

- **Transmog browser scaling on open.** The window now respects your saved window-scale setting from the moment it opens, instead of briefly rendering at 100% and then snapping to the correct size.
- **Transmog browser "missing" indicator.** Items you've collected the appearance for but don't own are now marked with a red X that matches the size of the green check, so the status indicators line up cleanly down the column.
- **Transmog browser bottom spacing.** The window's auto-sizing was leaving a sliver of empty space at the bottom; that gap is now reclaimed so the window fits its content.
- **Settings panel height on first open.** The settings window could open far too tall on the first login of a session, correcting itself only after being moved. It now sizes correctly the first time it opens.
- **Boss Progress checklist alignment.** The brackets next to each boss name (current, killed, upcoming) now line up consistently regardless of font size.

## [1.11.0b] - 2026-05-26

### Changed

- **LFR support has been removed from the in-raid panel and from per-difficulty kill pills.** Until now, RetroRuns treated LFR as just another difficulty alongside Normal, Heroic, and Mythic -- same routing, same boss progress, same pill row. That assumption was incorrect. LFR splits each raid into multiple wings, each with its own boss subset and its own path through the instance; the routing data RetroRuns ships is authored for the full N/H/M layout and doesn't match any single wing. Players in LFR were seeing routing directions toward bosses that don't exist in their current wing, and pill counts that summed kills across all wings of the lockout (so first-wing entry could show "LFR 8/8" before any boss was killed). For now: when you zone into LFR, the in-raid panel shows a single message in place of the routing content, and LFR has been dropped from the pill row everywhere it appeared. Achievements and Transmog browsers continue to track LFR sources unchanged. Restoring full LFR support is a substantial project -- per-wing routing data for nearly every raid, queueing-NPC entrance handoffs for each expansion's LFR access point, and per-wing lockout tracking -- and it will land in a future release as a dedicated effort.

### Fixed

- **The "What's New?" window no longer overflows past its bottom edge.** Long release-note entries are now contained inside a scrollable viewport; the window itself stays a fixed height and a scrollbar appears on the right when there's more content to read.
- **Castle Nathria weapon-token section: redesigned for clarity.** The "Main-Hand Weapons" / "Off-Hand Weapons" lines used to carry a bracketed `[some collected]` / `[all collected]` / `[none collected]` label, but "some" gave the player no actionable signal about what they still needed. Each line now reads as a section heading naming the slot, the word "Weapon Token", and the classes that family covers -- e.g. "Main-Hand Weapon Token: Hunter / Mage / Druid". Bosses that drop tokens for every class in a slot (Sire Denathrius) show "All classes" instead of listing all 13. The redemption-vendor hint and its travel button now sit directly below the heading rather than below the color legend, so the boss → redemption → legend flow reads top-to-bottom in priority order.

## [1.11.0a] - 2026-05-26

### Fixed

- **Vault of the Incarnates -- Eranog route on the map.** After landing from the dragon flight, the pink route lines could partially disappear or the end arrow could detach from the rest of the path. Eranog's approach has been redesigned with red destination circles at the dragon platform and at Volcanius, plus a clean arrow line up to Eranog.

## [1.11.0] - 2026-05-26

### Added

- **Map markers and labels.** Points of interest on the world map can now carry a text label next to the icon -- useful for one-time interactive objects like teleport orbs, consoles, runes, and entrance arches that aren't obvious from a dot alone. Labels position around the icon to avoid colliding with map art, and can pulse gently while a click is pending, then switch to gray with a green check the moment the interaction completes. Red rings now highlight specific named map exits along a route. Star markers call out specific clickable objects. Visual cues like these have been added across several raids where the routing benefits from a more concrete pointer than a path line.
- **Zygor waypoint-arrow detection.** If Zygor is loaded but the waypoint arrow is disabled in your Zygor settings, the entrance legend below the raid list now shows a red "Waypoint Arrow Disabled -- Click to Enable" warning. Clicking the warning flips the Zygor setting on for you.
- **Suicide-jump shortcuts.** Several raids include ledge-jump shortcuts that skip a chunk of walking; travel notes now call these out where applicable.

### Changed

- **The travel-route navigation system has been rebuilt from the ground up.** Rolled out across all 17 supported raids. Player-visible improvements:
  - Map lines and travel directions follow you correctly when you backtrack to an earlier step's area instead of getting stuck on the latest step.
  - Same-subZone cross-zone transitions advance cleanly without a transient flicker.
  - Fewer "Open the map and select a section…" default-text flashes during zone transitions.
  - Yell-triggered step advances now survive a mid-raid logout or reload -- both the advance memory and your step progress persist alongside the rest of your lockout, so reloading mid-step no longer rewinds your travel directions.
- **Special Loot, Achievements, and Skips brackets are now visually aligned.** The "not collected / not done / not unlocked" red X is now a proper texture matching the size of the green check, so the brackets line up cleanly instead of the X reading narrower than the check.
- **Per-difficulty kill-count pills now use the Boss Progress color palette.** Fully cleared difficulties (e.g. `M 8/8`) render in green, your active difficulty renders in yellow, and the rest render in gray -- matching the green-check / yellow-arrow / gray-pending grammar already used by the in-raid boss checklist below. A player sitting in a fully cleared difficulty sees green (complete trumps active).
- **Uldir achievement soloability ratings refreshed.** Edgelords (Zul) and Existential Crisis (Mythrax) both moved from "kinda" to "yes" based on recent solo-run reports -- Edgelords needs only that you avoid the central square, and Existential Crisis's "no other player touches an Existence Fragment" condition is satisfied for free when you're solo.
- **Solo strategy tips refreshed across several encounters.** Shorter, more direct, dropping mythic-only and class-specific caveats that weren't useful for solo runs.

### Fixed

- **Action buttons no longer occasionally appear with blank labels at game launch.** The Map / Tmog / Achieves / Skips / Settings buttons along the bottom of the panel previously used the addon's pixel font, applied with a direct font call that could fail on a cold startup if the font file wasn't fully cached yet -- leaving one of the buttons blank until a `/reload`. They now use the standard interface button font and render reliably on every launch.
- **Zygor flight buttons no longer silently do nothing.** When Zygor's waypoint arrow setting was disabled, the addon's entrance click-to-navigate buttons were calling Zygor's waypoint API but Zygor was silently dropping the call. The new detection (above) surfaces this state and offers a one-click fix.

## [1.10.2] - 2026-05-17

### Added

- **WaypointUI is now a recognized navigation handoff target.** WaypointUI joins the existing list of supported providers (AzerothWaypoint, Zygor, Mapzeroth, TomTom, and Blizzard's native waypoint) for the raid-entrance click handoff. The entrance-legend below the raid list shows which components are active on your install.
- **The Skips window has been expanded with per-raid skip details.** Each row now has an `[ i ]` icon next to the raid name; click it to see exactly what unlocks the skip on that raid -- the quest name, the prerequisite kills, the teleporter or shortcut it opens up, and what difficulty levels the skip applies to.
- **"What's New?" footer link.** The version number in the bottom-right corner of the panel is now a clickable button that opens a window with recent release notes. A pulsing yellow `[!]` indicator next to the link draws attention until you've opened the window for the current version.
- **Launch mode setting.** Choose what RetroRuns does on login: open fully expanded, open in compact minimized mode, or stay hidden until you click the minimap icon. Setting lives in the Settings window. Default is minimized so the panel is reachable but not intrusive. Clicking "Load" on the in-raid prompt always opens the panel fully regardless of this setting -- you asked for the addon, you get the addon.
- **Body font options.** Three choices for the panel's body text: Friz Quadrata (the default; matches WoW's native UI text), 04B_03 (pixel font; matches the addon's title bar for full retro feel), and VT323 (a clean terminal-style font, retro feel with comfortable readability). Header chrome (title, action buttons, footer) stays consistent across all three. Setting lives in the Settings window.

## [1.10.1] - 2026-05-16

### Fixed

- Fixed an issue with Blackwater Behemoth navigation steps in The Eternal Palace.

## [1.10.0] - 2026-05-15

### Added

- **Antorus, the Burning Throne** is now fully supported -- walk-along routes for all 11 bosses across the Legion finale raid. Per-difficulty transmog tracking with full Tier 21 coverage, with achievement callouts and soloability ratings. Notable routing: the post-Antoran-High-Command elevator suicide-jump shortcut, the Eonar orb-teleport back to Antorus, and the Lightforged Beacon transition to The Burning Throne. Special loot: the Antoran Charhound mount from Felhounds of Sargeras.
- **Glory meta-achievement tracking for Legion raids.** The Achievements pane now shows Glory progress and the mount/pet/title reward for Emerald Nightmare, The Nighthold, Tomb of Sargeras, and Antorus -- joining the existing tracking for BfA, Shadowlands, and Dragonflight raids.
- **Cosmetic weapon and armor appearances now tracked on several Legion bosses.** Aggramar drops Taeshalach (2H sword), Argus drops Scythe of the Unmaker (2H polearm, blue and red color variants), and Xavius drops The First Satyr's Spaulders (leather shoulders). These appearances aren't surfaced by the in-game Adventure Guide; they now appear in their boss's transmog list with collection state.

### Fixed

- **Achievement names in the encounter pane now reliably open the achievement window when clicked on bosses with solo tips.** Previously, clicks could fall through to the soloTip expand/collapse toggle instead of opening the achievement detail. The encounter pane has been restructured so the toggle and the achievement links no longer compete for the same click region.
- **Travel notes no longer get stuck after certain map transitions.** Some routes (the Antoran High Command-to-Hasabel elevator drop being the canonical example) involved a map change where the in-game sub-zone label took a moment to catch up. The addon now recognizes these as real transitions and advances the travel note correctly.

## [1.9.0] - 2026-05-13

### Added

- **Tomb of Sargeras** is now fully supported -- walk-along routes for all 9 bosses across the Broken Shore raid. Per-difficulty transmog tracking with full Tier 20 coverage (6-piece sets, the second six-piece tier in WoW history after Black Temple's T6), with achievement callouts and soloability ratings. Notable routing: the Maiden-of-Vigilance step's canonical suicide-jump-respawn shortcut that drops you back to Chamber of the Moon. Special loot: Mistress Sassz'ine's Abyss Worm mount.

### Fixed

- **Boss kill detection now works on non-English clients.** Kills register in the Boss Progress column in real time on all locales, not just English.

## [1.8.0] - 2026-05-11

### Added

- **The Nighthold** is now fully supported -- walk-along routes for all 10 bosses through Suramar's most opulent palace. Per-difficulty transmog tracking with full Legion-tier coverage, with achievement callouts and soloability ratings. Notable routing: Suramar Portal teleport segments to The Nightspire (Elisande) and The Font of Night (Gul'dan).
- **Illusion: Chronos tracking on Chronomatic Anomaly.** The weapon-enchant illusion that drops from the time-warping arcane fight now appears in his encounter card with a collected/missing indicator pulled from your transmog collection -- same treatment Xavius's Illusion: Nightmare got in v1.7.0.
- **Toy and decor tracking on Gul'dan and Spellblade Aluriel.** Two toys drop from Gul'dan and aren't surfaced in the in-game Adventure Guide -- Golden Hearthstone Card: Lord Jaraxxus (all difficulties, all classes) and Skull of Corruption (Demon Hunter only). Both now appear in Gul'dan's Special Loot section with collection state. The Nighthold also drops Magistrix's Garden Fountain from Spellblade Aluriel -- a housing decor item added in the 11.2.7 patch -- and that's now surfaced too.

### Fixed

- **Wowhead `?` buttons on the Achievements window now respond consistently to clicks.** Same dispatch race that affected the `+` expansion toggles in v1.7.1, on a different surface. The Achievements window was rebuilding every row on the once-per-second UI tick -- clicks that straddled a rebuild got eaten as the button vanished mid-click. The window now skips the rebuild when nothing has changed.
- **Special Loot items you've already collected stay clickable.** Previously, collecting a mount, pet, toy, illusion, or decor would gray out its name in the Special Loot section and remove the click-to-tooltip behavior. The item link is now preserved -- collected items render in their quality color (same as uncollected) and stay clickable, so you can still preview the appearance, link it to chat, or check stats. The `[check]` glyph on the left is now the sole visual signal that the item is collected.
- **Weapon-enchant illusions in the Special Loot section now show with a proper "Illusion" label and a distinct color.** Previously rendered as lowercase `(illusion)` in a neutral fallback gray; now reads as `(Illusion)` in a pale violet, matching the color-coded conventions for mounts, pets, toys, decor, and manuscripts.

## [1.7.1] - 2026-05-10

### Added

- **Trial of Valor** is now fully supported -- walk-along routes for Legion's 3-boss mini-raid bridging Emerald Nightmare and Nighthold. Per-difficulty transmog tracking, with achievement callouts and soloability ratings. Notable routing: the canonical post-Odyn dialog teleport into Helheim.

### Fixed

- The "+" expansion toggles on the supported-raids list now respond consistently to clicks. Previously, spam-clicking a toggle would only expand the list intermittently due to a UI refresh race; the refresh now skips redundant rebuilds.

## [1.7.0] - 2026-05-10

### Added

- **The Emerald Nightmare** is now fully supported -- walk-along routes for all 7 bosses, with achievement callouts and soloability ratings. Per-difficulty transmog tracking.
- **Illusion: Nightmare tracking on Xavius.** The weapon-enchant illusion that drops from Xavius now appears in his encounter card with a collected/missing indicator pulled from your transmog collection -- same treatment mounts, pets, and toys get on other bosses. Reflects whether you've personally collected the illusion (account-wide).
- **Minimize button on the main panel.** A small `-` button just left of the close X collapses the panel down to its title bar -- logo, RETRO RUNS text, and the close + minimize buttons. The body content (raid info, route note, supported-raids list) and the action-button row (Map, Tmog, Achieves, Skips, Settings) hide when minimized; click the `+` button to expand back. The panel's top edge stays put across the resize, so it grows downward from the title bar rather than shifting up. Minimized state persists across `/reload` -- if you logged out minimized, the panel comes back up minimized next session.
- **Flight to the Castle Nathria covenant weapon vendor.** When viewing the transmog details for a Castle Nathria boss that drops weapon tokens, a small flight-master button appears next to the "Redeem at..." vendor hint. Click it to drop a waypoint directly on the Mythic Nathrian Weaponsmith for your active covenant (Battlemaster Endios in Elysian Hold for Kyrian, Vorpalia in Sinfall for Venthyr, Sulanoom in Heart of the Forest for Night Fae, or Odious Gwor in Seat of the Primus for Necrolord). Uses the same waypoint cascade as the raid-entrance buttons -- AzerothWaypoint, Zygor, Mapzeroth, TomTom, or the Blizzard map pin -- picking the routing-capable one you have installed. Hover for a tooltip showing which vendor you're being sent to. The button doesn't appear if you haven't picked a covenant yet.

### Fixed

- **Stale route notes after `/reload` mid-raid.** A timing issue in how the route picker stored lockout state could cause it to surface a later seg's note after a `/reload` mid-raid, instead of the seg matching your actual current location. Affected Battle of Dazar'alor on the live build; the fix lands in time to also cover The Emerald Nightmare. The picker now reads the lockout ID directly from Blizzard's API at every check, and self-heals corrupted persisted state from prior sessions on the next `/reload`.

## [1.6.0] - 2026-05-09

### Added

- **Battle of Dazar'alor** is now fully supported -- walk-along routes for all 9 bosses with full faction-asymmetric handling. Alliance and Horde have different entrances, different boss orders, and different paths through the same nine rooms; the addon detects your faction and serves the right route, with a small `[A]` or `[H]` faction marker in the panel. Per-difficulty transmog tracking, with achievement callouts and soloability ratings. Special loot: Jaina's Glacial Tidestorm mount and the Conclave-of-the-Chosen pets.
- **AzerothWaypoint integration on the entrance buttons.** If you have AWP installed, clicking a raid entrance routes through AWP's planner, which gives you full step-by-step routing if you also have Zygor, Mapzeroth, or Farstrider installed alongside it. Without a backend, AWP behaves like a single TomTom waypoint. The footer pill bar now reads `[ AWP | Zygor | Mapzeroth ]` with each pill lit in its brand color when that addon is loaded and dimmed to gray otherwise.

### Changed

- **The yellow `[!]` next to "view special note" now pulses subtly.** A gentle brightness-breathing effect -- full-bright down to about 70% and back over a 1.6-second cycle -- to draw the eye to bosses that have custom solo-play notes. The link text itself stays static and fully readable; only the leading `[!]` glyph pulses. Stops automatically once you expand the note.

## [1.5.0] - 2026-05-07

### Added

- **One-click navigation to raid entrances.** Each raid in the supported-raids list now has a flight-master icon next to its name. Clicking it routes you to that raid's entrance. With Zygor or Mapzeroth installed, you get full step-by-step turn directions through portals, flight paths, hearthstones, mage teleports, class abilities, toys, and items -- whatever the routing addon's travel graph covers. Without either of those installed, a single waypoint is set at the entrance via TomTom (if loaded) or Blizzard's native pin. The icon is full color when a routing addon is loaded and muted when only single-waypoint providers are available, so you can tell at a glance whether you're getting the full experience. A footer pill bar shows `[ Zygor | Mapzeroth ]` with the active routing addon lit in its brand color and the inactive one dimmed to gray, or -- if neither is installed -- a prompt to install one for full routing. Cancel an active route at any time with `/rr cancelnav`.
- **"Waypoint set" toast.** When you click the entrance icon and the route falls through to TomTom or Blizzard's native pin (the silent paths), a brief gold "Waypoint set" notice fades in next to the icon for spatial confirmation that the click did something.
- **Redesigned route lines on the World Map.** The pink route polylines now carry direction-of-travel cyan chevrons placed at a fixed pixel stride along each segment, so you can tell at a glance which way the path runs. The destination marker at the end of each route is a cyan-fill / pink-border triangle pointing at the boss, replacing the prior generic icon. Same routing behavior -- just a clearer read on direction and destination.
- **Skip-status indicator on every raid row.** Each raid in the supported-raids list now leads with a yellow star whose state tells you whether the raid's skip is unlocked on this account: filled for unlocked, dim for "raid has a skip system but you haven't earned it yet," and invisible (column-aligned blank) for raids with no skip mechanic. Per-difficulty granularity (which difficulties the skip applies to) lives in the dedicated Skips window -- the supported-raids list shows the binary state only.
- **Single-expand accordion behavior on the supported-raids list.** Click an expansion to expand it; opening one collapses any other that's currently open. Click an already-open section to collapse it. Keeps the panel compact regardless of how many expansions are supported.
- **Submit-a-bug and feedback buttons in Settings.** A pair of icon buttons next to the Defaults button. The pink beetle opens a copyable popup with the GitHub Issues URL for filing tracked bug reports. The cyan chat-bubble opens a copyable popup with the CurseForge comments URL for general feedback, questions, and suggestions. Ctrl+C, paste into your browser, talk at me.

### Fixed

- **Difficulty pill kill counts now display correctly.** A regression in v1.4.0 caused every raid's `[ LFR | N | H | M ]` pill row to render as gray dashes instead of `0/8` style kill counts, even on raids and difficulties where bosses had been killed. The cause was a Blizzard API behavior change in how raid encounter data is queried; the lookup now correctly populates and pill rows reflect actual lockout state again. If you were seeing `[ LFR - | N - | H - | M - ]` on every raid, this is fixed.

## [1.4.0] - 2026-05-06

### Added

- **Achievements window.** A new "Achieves" button in the action row opens a standalone achievements window with Expansion and Raid dropdowns and a row-table layout showing every achievement for the selected raid: status indicator (earned or not), achievement name with click-through to the in-game tooltip, the boss it drops from, and a `?` button that opens a copyable Wowhead URL for the achievement. Each raid that has a Glory meta-achievement shows the Glory header at top with its current completion count and the mount reward link. A blue highlight marks the boss the route is currently on so you can see at a glance which row matters right now. The window updates live as you progress: earning an achievement flips its status indicator within a fraction of a second, the Glory count ticks up per criterion, and the highlight follows the route as you kill bosses. Achievements you've already earned render in gray to de-emphasize them.
- **Soloable indicators on each achievement.** A colored star next to each achievement name tells you whether it's soloable: green for "yes, any class can solo this", orange for "kinda -- you'll need specific class abilities", red for "no, confirmed not soloable".

### Changed

- **Eranog (Vault of the Incarnates) routing reworked.** Pre-flight, the panel now shows just the dragon-platform instruction and a single map line, instead of three numbered legs all drawn at once with a dense combined instruction. Once the dragon ride ends and you land, the dragon stub disappears and two color-coded numbered lines for Volcanius and Eranog appear with a matching "kill (1) Volcanius, then (2) Eranog" instruction. Same coordinates and same kill detection -- just a less crowded view at each phase of the encounter.
- **Hover behavior removed from the in-panel boss encounter line.** Earlier the encounter widget would gold-tint its label and show a "Notes assume Mythic difficulty" tooltip when you hovered. The widget is now click-only -- click to expand, click an achievement link to see its tooltip, no hover behavior.

### Fixed

- **Idle UI panel no longer "jumps" when you expand the Battle for Azeroth section.** The panel grows downward as content expands instead of growing upward and downward equally -- so the `+` toggle button stays under your cursor when you click it.
- **Panel position now stable when Window Scale is set to anything other than 1.00x.** Two related symptoms went away: dragging the panel no longer makes it snap to a wrong spot when you release the mouse, and clicking an expansion `+`/`-` toggle no longer drifts the panel toward the upper-left of the screen with each click. Affects the main panel and the Settings window's drag handler.

## [1.3.0] - 2026-05-04

### Added

- **Crucible of Storms** is now fully supported -- walk-along routes for both bosses (The Restless Cabal in the Shrine of Shadows, Uu'nat in the Tendril of Corruption), with achievement callouts. Special loot: Restless Cabal's Crucible Votive Rack, the first housing decor item to ship in Special Loot.
- **Uldir** is now fully supported -- walk-along routes for all 8 bosses across the three wings, with achievement callouts and soloability ratings. Notable routing: Brann Bronzebeard's and MOTHER's voicelines advance the travel pane through the Titan Console sequence so on-screen instructions track in-fight action.

### Changed

- **Special Loot rows now show the item name in gray when you've collected it**, matching the visual treatment that completed achievements have always used. Uncollected rows keep their item-quality color. Affects every collected mount / pet / toy / decor across every supported raid.

### Fixed

- **Boss Progress list no longer crowds against the Map / Tmog / Skips / Settings button row.** The list now has visible breathing room above the action buttons.

## [1.2.0] - 2026-05-03

### Added

- **The Eternal Palace** is now fully supported -- walk-along routes for all 8 bosses across the underwater Nazjatar palace, with achievement callouts and soloability ratings. Notable routing: the two Font of Power orb gates between Behemoth and Ashvane detect First Arcanist Thalyssra's voicelines so the route advances correctly after each orb click; Orgozoa's teleport-pad room uses numbered-waypoint rendering instead of polylines. Special loot: four Storm's Wake pets.
- **Panel opacity slider in Settings.** Drag the new "Panel Opacity" slider to dim the dark backdrop on every RetroRuns window -- main panel, transmog browser, raid skips, and settings itself -- anywhere from 100% (default, fully opaque) down to 20%. Text and icons stay fully readable; only the background tint changes. Useful if you want the panel less visually intrusive while you've got it parked over your raid frames or world map.

### Changed

- **Settings panel cleaned up.** The header now matches the styled "RETRORUNS" treatment used on the Tmog and Raid Skips windows. The Minimap button toggle moved from its old top-left spot to the bottom-right corner, alongside the (now shorter) "Defaults" reset button -- gives the new opacity slider room to breathe and tightens the bottom row.
- **Main panel no longer prefixes the next boss with a number.** The "Boss #2: Sun King's Salvation" line now just reads "Sun King's Salvation". The number was a leftover from earlier development and was misleading on raids where the recorded route doesn't follow the in-game encounter ordering.

### Fixed

- **Raid Skips window now lists expansions newest-first** (Dragonflight, Shadowlands, Battle for Azeroth, etc.) instead of alphabetically. Matches the ordering used in the supported-raids list on the main panel.
- **Boss Progress checklist no longer flickers when adjusting Settings sliders mid-run.** Dragging the font, scale, or new opacity slider while the panel was showing your in-raid Boss Progress checklist would briefly flash idle-state expansion headers on top of the list every frame the mouse moved. Both views now stay put while you're tuning settings.

## [1.1.0] - 2026-05-01

### Added

- **Ny'alotha, the Waking City** is now fully supported -- walk-along routes for all 12 bosses across the three mid-raid wings, with achievement callouts and soloability ratings (including multi-phase callouts on Carapace of N'Zoth and N'Zoth the Corruptor). Special loot: the Ny'alotha Allseer mount and all five raid pets.

### Changed

- **POI star icons now sized appropriately for older raids' smaller sub-zone maps.** The map markers used for things like Re-origination Anchor interaction points (Ny'alotha) and the fire portal on Fyrakk's platform (Amirdrassil) are now sized per-segment rather than a fixed value across the whole addon. Existing POIs in newer raids look the same as before; Ny'alotha's three Re-origination Anchor stars and the N'Zoth boss-location pin render at a smaller, more proportional size for the BfA-era map scale.

### Fixed

- **Travel pane no longer pops back to the wrong segment's directions during multi-segment route transitions.** When walking through a route step that spans multiple sub-zones (like Xanesh's three-segment approach in Ny'alotha), briefly crossing through an in-between map area no longer caused the pane to re-display the very first segment's stale text. The pane now tracks which segments you've completed and surfaces the next incomplete one. Affects any raid with multi-segment routing steps.

## [1.0.1] - 2026-04-30

### Added

- **Account-wide raid skip detection** -- RetroRuns now knows which raid skips your account has unlocked across all your characters. A new `Skips` button in the panel footer opens a dedicated window showing each supported raid in a Mythic / Heroic / Normal table with checkmarks for unlocked difficulties. The cascade is downward-only: completing the Mythic skip quest unlocks Mythic + Heroic + Normal; completing Heroic unlocks Heroic + Normal; completing Normal unlocks Normal alone.
- **Skip-status indicators in the supported-raids list.** When a raid's skip is unlocked at all difficulties (Mythic ceiling), a yellow star appears next to the raid name. When only some difficulties are unlocked (Heroic or Normal ceiling), the star appears next to each affected difficulty pill (e.g. `N★`, `H★`). LFR pills are never marked since the in-game raid skip system doesn't apply to LFR.
- **Skip-status indicator in the active-raid header.** When you zone into a supported raid, a yellow star appears next to the raid name if your current difficulty is at or below your account's cascade ceiling -- meaning the in-game skip NPC will actually let you use the skip on this run.
- **Action button row at the bottom of the panel** -- Map / Tmog / Skips / Settings, all four equally accessible. Replaces the previous slash-command reference text. Map and Tmog were previously in the panel header; they now live in the bottom row alongside the new Skips button and a Settings shortcut.

### Changed

- **Expansion-section toggles in the supported-raids list now use the standard Blizzard plus/minus button graphic** instead of the ASCII `[+]` / `[-]` markers. Same click behavior, same per-session collapsed state -- just a more polished look that matches collapsible lists in the default game UI.
- **Tmog button defaults to the current raid when zoned into a supported raid.** Previously the Tmog browser would open to whatever raid you last browsed. Now if you're in Aberrus and click Tmog, it opens to Aberrus directly. The dropdown is still right there for switching to a different raid.
- **The "Designed for max-level characters running legacy content" tagline** has been removed from the panel -- the same information appears in the addon's CurseForge description and the panel itself feels more action-oriented now with the new button row.

### Fixed

- **Tier transmog rows in Aberrus, Vault of the Incarnates, and Amirdrassil now show the correct collected-state for Mythic and LFR.** Tier pieces you'd Mythic-collected were showing as LFR-collected and Mythic-uncollected in the transmog browser. The data has been re-verified against the live game for all three affected raids. Sepulcher of the First Ones was unaffected.
- **Expansion-toggle buttons in the supported-raids list now stay aligned with their labels at any font size.** Previously the second/third expansion's button could drift off-position relative to its text, requiring multiple clicks to expand. Now click the `+` or `-` once and it works.
- **Footer at high font sizes no longer wraps the byline or truncates the version.** At larger font-size settings the "Created by Photek" line could wrap onto two lines and the version string in the bottom-right could clip mid-text (rendering as `v1....`). Both elements now resize to fit their content correctly at any font scale.
- **Color key now appears at the bottom of the transmog browser even when you're not in a supported raid.** The legend explaining the dot colors was previously suppressed outside supported raids, leaving people browsing past raids from the world without a way to decode the markers. The "Current difficulty" header above the loot still hides when no raid is active (there's no current difficulty to show), but the key itself is now always visible.

## [1.0.0] - 2026-04-29

### Added

- **Amirdrassil, the Dream's Hope** is now fully supported -- walk-along routes for all 9 bosses, with achievement callouts and soloability ratings. Notable routing: branching priority routes (Volcoross and Council of Dreams can be cleared in either order after Igira) and POI markers (a map pin marks the fire portal on Fyrakk's platform). Special loot: Drakewatcher Manuscript tracking for Fyrakk's Highland Drake: Embodiment of the Blazing.
- **Tmog browser button on the main panel.** A dedicated "Tmog" button sits in the panel header and opens the transmog browser for the current raid at any time, regardless of whether you're actively in a boss encounter.
- **Collapsible expansion sections in the supported-raids list.** Each expansion header on the idle panel now has a `[+]` / `[-]` toggle that expands or collapses the raids beneath it. All expansions start collapsed at login or reload, so the panel boots compact and you expand only what you want to see. Clicking the toggle resizes the panel automatically.
- **Encounter notes disclaimer.** Hovering over the Boss Encounter section now surfaces a tooltip noting that encounter notes assume Mythic difficulty. Mechanics that no longer apply (or apply differently) on lower difficulties won't be flagged separately.

### Changed

- **Yellow `[!]` marker on bosses with custom encounter notes.** When a boss has a hand-written solo tip, the "view special note" affordance under the Boss Encounter line is now prefixed with a yellow `[!]` so it's easier to spot at a glance. Bosses with the default Mythic note (most of them) continue to read "Standard" with no marker.
- **Supported raid list now sorted newest-first by patch.** When the panel is idle, raids appear in descending patch order (10.2 → 10.1 → 10.0 → 9.2 → 9.1 → 9.0) with the patch number shown next to each name.
- **Transmog browser dropdowns sorted newest-first to match the idle panel.** The expansion dropdown now leads with the most recent expansion, and within each expansion the raids appear newest-patch-first. Boss order within a raid is unchanged (still encounter order).
- **Per-row counts removed from the browser dropdowns.** The expansion, raid, and boss dropdowns no longer show `(collected/total)` suffixes after each entry -- those numbers had a tendency to misread as "missing/total" or otherwise confuse, and the per-difficulty dot rows already convey the same information more clearly when you actually look at a boss.
- **Boss encounter section starts collapsed each session.** The section resets to collapsed on each login or reload, keeping the panel tidy. Your toggle during a run still works as before -- it just won't carry over to the next session.
- **Travel pane stays stable during boss fights.** Route directions no longer update mid-encounter when the game transitions between sub-zones (relevant to multi-platform encounters like Tindral Sageswift). The pre-fight directions hold until the kill, then snap to the next step.

### Fixed

- **Tier resolver now correctly attributes class-restricted tier tokens.** Tier tokens previously used the first available source regardless of class restriction. They now match each token to the correct class by reading the in-game tooltip, preventing silent misattribution when a boss's tier pieces span multiple armor types.
- **Legendary item orange no longer requires two reloads to appear.** Item appearances for legendary drops (Rae'shalare, Nasz'uro, Fyr'alath) are now pre-fetched when you zone into a raid. The first render after zoning in shows the orange correctly without a second reload.
- **Browser items resolve correctly on first open.** The transmog browser previously needed a second open to render some items in their correct color and name (a side effect of the game's asynchronous item-info cache). The browser now warms the cache when you open it and refreshes itself as items resolve, so the first view is the correct one.

## [0.7.0] - 2026-04-27

### Added

- **Aberrus, the Shadowed Crucible** is now fully supported -- walk-along routes for all 9 bosses, with achievement callouts and soloability ratings. Special loot: Drakewatcher Manuscript tracking for Sarkareth's Highland Drake: Embodiment of the Hellforged.
- **Sarkareth Void-Touched Curio note in the transmog browser.** A small footnote on Sarkareth's transmog view calls out that the omnitoken exists but isn't tracked by the addon (it exchanges for any tier slot of the player's choice, which doesn't fit the per-slot tracking model).

### Changed

- **"Show all class tier" checkbox now disables on bosses that don't drop tier tokens.** Previously the checkbox was always clickable; now it grays out on non-tier bosses so the control's reachability matches its effect.
- **Boss Progress / Where to next pill consistency.** When you kill a boss, both the panel header pill and the per-raid pill in the "Where to next" panel now update at the same instant. Previously the per-raid pill could lag behind by a few seconds until the game's saved-instance data refreshed.

### Fixed

- **Sepulcher of the First Ones encounter notes cleaned up.** Five bosses (Skolex, Lords of Dread, Halondrus, Lihuvim, Xy'mox) now read `Boss Encounter: Standard` instead of carrying outdated solo-tip text.
- **Run-complete panel layout tightened.** Dropped the redundant "This lockout is complete." line, replaced the per-boss kill checklist with the more useful "Where to next:" raid pill list, and grayed out the now-unusable Map button.

## [0.6.1] - 2026-04-26

### Added

- **Drakewatcher Manuscript tracking.** Raszageth's Renewed Proto-Drake: Embodiment of the Storm-Eater now appears in Vault of the Incarnates' Special Loot section with a per-character collected/missing indicator. Pattern will extend to future Drakewatcher Manuscripts as new raids ship.
- **Per-raid lockout pills in the supported-raids list.** When the panel is idle (not in a raid), each supported raid now shows a `[ LFR | N | H | M ]` pill row colored by lockout state -- green for fully cleared, amber for partial, gray for fresh. Tells you at a glance which raids have farmable lockouts available right now.

### Changed

- **Achievement completion is now visually obvious.** Completed achievements show a green check mark in brackets with grayed-out text; uncompleted achievements keep yellow text with a bracketed X. Matches the Special Loot section's visual language.
- **Iskaara Trader's Ottuk display polished.** The "Trade at Tattukiaka" location hint only appears when both necks are in your bags (when it's actually actionable). Removed the redundant "only current bags are checked" caveat since the per-neck "in bags / not in bags" text already conveys what's being validated.
- **New minimap icon.** Replaces the cropped square logo with a properly circular icon that fits the minimap button cleanly alongside other addons.
- **Idle-state panel polish.** Removed redundant lines (the "RetroRuns v0.6.0" body header and the "No supported legacy raid detected." prompt). Tightened the spacing so the supported-raids list sits directly under "Travel to a supported raid to begin."

### Fixed

- **Walk progress no longer leaks across game sessions.** Previously, route segments marked as walked in one session could persist into a fresh login and cause lines to draw incorrectly. Walk progress now stays within a single WoW session: `/reload` mid-walk preserves where you are, but quitting WoW and coming back starts you cleanly at segment 1 of your current boss.
- **Exiting test mode now restores real raid state.** `/rr real` now properly resyncs kill counts and walk progress from your actual raid lockout, instead of leaving fake test-mode state on the panel until a `/reload`.

## [0.6.0] - 2026-04-25

### Added

- **Vault of the Incarnates** is now fully supported -- walk-along routes for all 8 bosses, with achievement callouts. Special loot: Iskaara Trader's Ottuk barter-mount tracking.
- **Per-difficulty kill counts in the panel header.** New pill row `[ LFR | N | H | M ]` shows X/Y kill counts per difficulty. Your active difficulty renders in white, others in gray. Updates instantly on boss kill.
- **Collapsible Boss Encounter section.** Encounter notes line now reads `Boss Encounter: Standard` for routine fights or `Boss Encounter: view special note` (clickable) for fights with custom guidance. One global toggle expands/collapses across all bosses, persisted across `/reload`.

### Changed

- Iskaara Trader's Ottuk barter mount now tracked in Vault of the Incarnates (Terros and Dathea). Shows live "0/N necks in bags" progress with per-ingredient rows and a trade-location hint. Bank contents aren't scanned -- only what's currently in your bags counts.
- Encounter notes across all 4 raids cleaned up. Bosses with no special notes now read simply as "Standard" instead of "Standard Nuke". Bosses with custom guidance keep it intact.
- "Encounter:" panel section renamed to "Boss Encounter:" for clarity.
- Removed redundant "Progress: X/Y" line from the panel header -- same count is now in the difficulty pills row.

### Fixed

- **Routes now handle bosses whose path revisits the same area.** Vault is the first raid where this happens (Terros and Sennarth both pass through Vault Approach twice). The map could previously draw the wrong line when you crossed back through; routes now follow your actual progress correctly.
- **Segment progress now survives `/reload`.** Walk progress is saved per-character per-raid and restored on raid load.
- **Switching raids no longer carries over kill counts from the previous raid.** Going from Castle Nathria to Vault in the same session now wipes the pills cleanly.
- **No more brief panel flicker after a kill.** The panel no longer momentarily re-renders with wrong kill counts when the game refreshes its raid lockout data.
- **Sennarth mid-fight travel guidance fixed.** Panel no longer shows stale travel text while you're up top during the fight.
- **Post-Sennarth Gust of Wind guidance now persists.** The "click Gust of Wind to return to the bottom" instruction shows as Kurog's first step, so it's still visible after Sennarth dies.

## [0.5.2] - 2026-04-23

### Added

- Support email added to README: retroruns.support@gmail.com.

### Changed

- Transmog browser dropdown labels (expansion / raid / boss) now reflect your current difficulty instead of rolling up all four. Switching difficulty updates the numbers live. Falls back to the cross-all rollup when browsing outside a raid.
- Idle-state list header renamed from "Supported Raids" to "Currently supported:" for clearer framing.
- Idle-state "No supported legacy raid detected." and "Travel to a supported raid to begin." lines now render at matching font sizes.

### Fixed

- Idle-state list header now reliably reappears after you leave a raid. Previously could silently disappear.

## [0.5.1] - 2026-04-23

### Changed

- **Transmog summary redesigned.** Splits by current difficulty vs. other difficulties, with explicit Missing and Shared counts per line. Numbers go green at zero, orange otherwise. Collapses to "All appearances collected!" when fully complete across all four difficulties.

### Fixed

- Main panel no longer resets to its default position on `/reload` inside a supported raid. Your saved position now sticks.

## [0.5.0] - 2026-04-22

### Added

- **Castle Nathria** is now fully supported -- Shadowlands' first raid with weapon-token tracking and covenant-aware vendor hints.
- MIT License. RetroRuns is now formally licensed and free to use, modify, and redistribute under the MIT terms.

### Changed

- First public release candidate on CurseForge.
