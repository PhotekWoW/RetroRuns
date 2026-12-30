-------------------------------------------------------------------------------
-- RetroRuns -- Navigation.lua
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Boss resolution, step computation, segment selection, progress tracking,
-- teleport-arrival detection. Pure logic -- no UI or frame references.
-------------------------------------------------------------------------------

local RR = RetroRuns

-------------------------------------------------------------------------------
-- Boss lookup
-------------------------------------------------------------------------------

function RR:GetBossByIndex(index)
    if not self.currentRaid then return nil end
    for _, boss in ipairs(self.currentRaid.bosses) do
        if boss.index == index then return boss end
    end
end

function RR:GetBossByName(name)
    if not self.currentRaid or not name then return nil end
    for _, boss in ipairs(self.currentRaid.bosses) do
        if boss.name == name then return boss end
    end
end

function RR:GetBossByNormalizedName(name)
    if not self.currentRaid or not name then return nil end
    local needle = self:NormalizeName(name)
    for _, boss in ipairs(self.currentRaid.bosses) do
        if self:NormalizeName(boss.name) == needle then return boss end
        if boss.aliases then
            for _, alias in ipairs(boss.aliases) do
                if self:NormalizeName(alias) == needle then return boss end
            end
        end
    end
end

function RR:ResolveBoss(name)
    local boss = self:GetBossByName(name) or self:GetBossByNormalizedName(name)
    if boss then return boss end
    -- Non-English clients: resolve through the EJ walk.
    if not (self.currentRaid and self.currentRaid.journalInstanceID) then return nil end
    local nameMap = self:GetEJNameMapForJournalInstance(self.currentRaid.journalInstanceID)
    local journalEncID = nameMap and nameMap[name]
    if journalEncID then
        for _, candidate in ipairs(self.currentRaid.bosses) do
            if candidate.journalEncounterID == journalEncID then
                return candidate
            end
        end
    end
    -- Last resort: compare against our own translations. A locale whose
    -- saved-instance lockout spells a boss differently from its journal
    -- carries that spelling under "<name> (lockout)".
    local needle = self:NormalizeName(name)
    if needle then
        for _, candidate in ipairs(self.currentRaid.bosses) do
            local translated = RR.L[candidate.name]
            if translated ~= candidate.name
                and self:NormalizeName(translated) == needle then
                return candidate
            end
            local lockoutKey = candidate.name .. " (lockout)"
            local lockoutForm = RR.L[lockoutKey]
            if lockoutForm ~= lockoutKey
                and self:NormalizeName(lockoutForm) == needle then
                return candidate
            end
            if candidate.aliases then
                for _, alias in ipairs(candidate.aliases) do
                    local translatedAlias = RR.L[alias]
                    if translatedAlias ~= alias
                        and self:NormalizeName(translatedAlias) == needle then
                        return candidate
                    end
                end
            end
        end
    end
    return nil
end

-- Locale-independent boss lookup. ENCOUNTER_END's encounterID is a
-- dungeonEncounterID; our data uses journalEncounterID. Bridge via
-- Core.lua's cached map. Returns nil if the ID doesn't resolve --
-- callers should fall back to name-based lookup.
function RR:GetBossByEncounterID(encounterID)
    if not self.currentRaid or not encounterID then return nil end
    local journalInstanceID = self.currentRaid.journalInstanceID
    if not journalInstanceID then return nil end

    -- EJ-derived journal->dungeon map. May be missing entries for hidden
    -- bonus bosses the journal doesn't index (e.g. Ra-den), so it's not a
    -- hard requirement -- the explicit dungeonEncounterID below covers those.
    local jeToDe = self:GetEJMapForJournalInstance(journalInstanceID) or {}

    -- The data's id wins over the journal's: the journal gives Trial of
    -- the Champion's Eadric and Paletress the Grand Champions encounter.
    for _, boss in ipairs(self.currentRaid.bosses) do
        if boss.dungeonEncounterID and boss.dungeonEncounterID == encounterID then
            return boss
        end
    end

    for _, boss in ipairs(self.currentRaid.bosses) do
        if boss.journalEncounterID and jeToDe[boss.journalEncounterID] == encounterID then
            return boss
        end
        -- Plural form: one journal boss folding SEVERAL real encounters
        -- (Sunken Temple's Wardens of the Dream are four dragons, each with
        -- its own ENCOUNTER_END). Membership resolves the boss; the caller
        -- tracks which members are down.
        for _, memberID in ipairs(boss.dungeonEncounterIDs or {}) do
            if memberID == encounterID then
                return boss
            end
        end
    end
    return nil
end

-- Returns true if the encounterID resolved to a boss and the kill
-- was marked; false otherwise (caller falls back to name-based lookup).
function RR:MarkBossKilledByEncounterID(encounterID)
    if not self.currentRaid or not encounterID then return false end
    local holidayBoss = self:GetHolidayBoss()
    if holidayBoss and holidayBoss.dungeonEncounterID == encounterID then
        if self.ZoneLog then
            self:ZoneLog(("MarkBossKilledByEncounterID: encounterID %d is the holiday boss (%s)")
                :format(encounterID, holidayBoss.name))
        end
        self:MarkBossKilled(holidayBoss)
        return true
    end
    local boss = self:GetBossByEncounterID(encounterID)
    if boss then
        -- A multi-encounter boss is killed when its LAST member falls; a
        -- member kill short of that records partial progress (persisted,
        -- so two dead dragons survive a reload) and leaves the step alive.
        if boss.dungeonEncounterIDs then
            local partial = self.state.bossPartialKills[boss.index] or {}
            partial[encounterID] = true
            self.state.bossPartialKills[boss.index] = partial
            local down = 0
            for _, memberID in ipairs(boss.dungeonEncounterIDs) do
                if partial[memberID] then down = down + 1 end
            end
            if self.ZoneLog then
                self:ZoneLog((
                    "MarkBossKilledByEncounterID: encounterID %d is member %d/%d of bossIndex %d (%s)"
                ):format(encounterID, down, #boss.dungeonEncounterIDs,
                         boss.index, boss.name))
            end
            if down < #boss.dungeonEncounterIDs then
                self:PersistRunProgress()
                return true
            end
        end
        if self.ZoneLog then
            self:ZoneLog((
                "MarkBossKilledByEncounterID: resolved encounterID %d -> bossIndex %d (%s)"
            ):format(encounterID, boss.index, boss.name))
        end
        self:MarkBossKilled(boss)
        -- A pool member its encounter names takes its slot now, not at loot.
        self:AssignPoolSlot(boss.index)
        -- Two boss rows can share ONE explicit dungeonEncounterID when a
        -- single fight ends both -- Scarlet Monastery of Old's Mograine
        -- and Whitemane. GetBossByEncounterID returns the first match, so
        -- the sibling would stay alive forever. Only the EXPLICIT field is
        -- swept: the EJ-derived path is where the variant bosses live
        -- (Return to Karazhan's Opera, Zul'Gurub's Cache of Madness), and
        -- there only ONE of the set actually occurs, so marking them all
        -- would credit kills that never happened.
        if boss.dungeonEncounterID == encounterID then
            for _, sibling in ipairs(self.currentRaid.bosses or {}) do
                if sibling ~= boss
                    and sibling.dungeonEncounterID == encounterID
                    and not self:IsBossKilled(sibling.index) then
                    if self.ZoneLog then
                        self:ZoneLog((
                            "MarkBossKilledByEncounterID: encounterID %d also ends bossIndex %d (%s)"
                        ):format(encounterID, sibling.index, sibling.name))
                    end
                    self:MarkBossKilled(sibling)
                end
            end
        end
        self:ComputeNextStep()
        return true
    else
        if self.ZoneLog then
            self:ZoneLog((
                "MarkBossKilledByEncounterID: NO MATCH for encounterID=%d (will try name fallback)"
            ):format(encounterID))
        end
        return false
    end
end

-- A boss the client never announces (no encounter events, no boss frames,
-- a criterion that does not name it) is still proven dead by its corpse:
-- the loot source GUID carries the creature id, matched to `npcID` on the
-- boss row. Rows without an npcID are never looked up.
function RR:GetBossByNpcID(npcID)
    if not self.currentRaid or not npcID then return nil end
    for _, boss in ipairs(self.currentRaid.bosses or {}) do
        if boss.npcID == npcID then return boss end
    end
    return nil
end

-- Creature-0-<server>-<instance>-<zone>-<npcID>-<spawn>; anything else
-- (players, items, vehicles) answers nil.
function RR:NpcIDFromGUID(guid)
    if type(guid) ~= "string" then return nil end
    local npcID = guid:match("^Creature%-%d+%-%d+%-%d+%-%d+%-(%d+)%-")
    return npcID and tonumber(npcID) or nil
end

-- Reads the open loot window and marks every boss row whose corpse is in
-- it. Returns how many rows were newly marked.
function RR:MarkBossesKilledByLoot()
    if not self.currentRaid then return 0 end
    local marked = 0
    local seenNpcIDs = {}
    for slot = 1, (GetNumLootItems and GetNumLootItems() or 0) do
        -- GetLootSourceInfo returns GUID, quantity pairs; one slot can
        -- pool several corpses.
        local sources = { GetLootSourceInfo(slot) }
        for position = 1, #sources, 2 do
            local guid = sources[position]
            if not (issecretvalue and issecretvalue(guid)) then
                local npcID = self:NpcIDFromGUID(guid)
                if npcID and not seenNpcIDs[npcID] then
                    seenNpcIDs[npcID] = true
                    local boss = self:GetBossByNpcID(npcID)
                    if boss then
                        -- The transmog button follows the corpse being
                        -- looted, since no encounter ever named it.
                        self.state.lastEncounterBossIndex = boss.index
                        if not self:IsBossKilled(boss.index) then
                            if self.ZoneLog then
                                self:ZoneLog((
                                    "MarkBossesKilledByLoot: corpse npcID %d -> bossIndex %d (%s)"
                                ):format(npcID, boss.index, boss.name))
                            end
                            self:MarkBossKilled(boss)
                            marked = marked + 1
                        end
                        -- Seats even a member already marked by a shared
                        -- encounter, which cannot say who spawned.
                        self:AssignPoolSlot(boss.index)
                        self:SetSpawnedMember(boss.index)
                    end
                end
            end
        end
    end
    if marked > 0 then
        self:ComputeNextStep()
    end
    return marked
end

-------------------------------------------------------------------------------
-- Mounting here and now
-------------------------------------------------------------------------------

-- Summon Random Favorite Mount; its usability is the fallback read.
local MOUNT_SUMMON_SPELL = 150544
-- The mount journal's random-favorite button, as an action-bar mount id.
local RANDOM_FAVORITE_MOUNT_ID = 268435455
local ACTION_SLOT_COUNT = 180

-- The action-bar slot holding a mount button, random-favorite preferred;
-- false when the bars hold none. Cleared when the bars change.
local mountActionSlot

local function FindMountActionSlot()
    if not GetActionInfo then return false end
    local anyMount = false
    for slot = 1, ACTION_SLOT_COUNT do
        local actionType, id = GetActionInfo(slot)
        if actionType == "summonmount" then
            if id == RANDOM_FAVORITE_MOUNT_ID then return slot end
            anyMount = anyMount or slot
        end
    end
    return anyMount
end

function RR:ForgetMountActionSlot()
    mountActionSlot = nil
end

-- True when the player can mount at their current position, false when
-- not, nil when the client cannot say. Read fresh on every call, from a
-- mount button on the bars when there is one, else the summon spell.
function RR:CanMountHere()
    if mountActionSlot == nil then mountActionSlot = FindMountActionSlot() end
    if mountActionSlot and IsUsableAction then
        if GetActionInfo(mountActionSlot) == "summonmount" then
            return IsUsableAction(mountActionSlot) and true or false
        end
        mountActionSlot = nil
    end
    if not (C_Spell and C_Spell.IsSpellUsable) then return nil end
    local usable = C_Spell.IsSpellUsable(MOUNT_SUMMON_SPELL)
    if usable == nil then return nil end
    return usable and true or false
end

-------------------------------------------------------------------------------
-- Nothing left: a boss the character has everything from
-------------------------------------------------------------------------------

-- A mount row resolves through the item's client data, which is empty for
-- a moment after a login or reload: the journal answers nil for a mount
-- the character owns. Until the item loads the verdict is unknown, and
-- the load is requested so the route re-judges the instant it lands.
local function MountRowUnresolved(item)
    if item.kind ~= "mount" or item.mountID or not C_MountJournal then
        return false
    end
    if C_MountJournal.GetMountFromItem
        and C_MountJournal.GetMountFromItem(item.id) then
        return false
    end
    if C_Item and C_Item.IsItemDataCachedByID
        and C_Item.IsItemDataCachedByID(item.id) then
        return false
    end
    if Item and Item.CreateFromItemID then
        local pending = Item:CreateFromItemID(item.id)
        if pending and pending.ContinueOnItemLoad then
            pending:ContinueOnItemLoad(function()
                if RR.currentRaid and RR.ClearCollectedSkips then
                    RR:ClearCollectedSkips()
                    RR:ComputeNextStep()
                    if RR.RefreshAll then RR:RefreshAll() end
                end
            end)
        end
    end
    return true
end

-- True while any of the boss's loot rows has no item data yet. Requests the
-- load and re-judges the collected skips once it lands.
local function LootRowsUnloaded(boss)
    if not (C_Item and C_Item.IsItemDataCachedByID) then return false end
    local unloaded = false
    for _, item in ipairs(boss.loot or {}) do
        if item.id and not C_Item.IsItemDataCachedByID(item.id) then
            unloaded = true
            if Item and Item.CreateFromItemID then
                local pending = Item:CreateFromItemID(item.id)
                if pending and pending.ContinueOnItemLoad then
                    pending:ContinueOnItemLoad(function()
                        -- Several items land together; re-judge once.
                        if RR.state.collectedSkipLoadPending or not C_Timer then return end
                        RR.state.collectedSkipLoadPending = true
                        C_Timer.After(0.2, function()
                            RR.state.collectedSkipLoadPending = nil
                            if RR.currentRaid and RR.ClearCollectedSkips then
                                RR:ClearCollectedSkips()
                                RR:ComputeNextStep()
                                if RR.RefreshAll then RR:RefreshAll() end
                            end
                        end)
                    end)
                end
            end
        end
    end
    return unloaded
end

-- False for a special-loot row that belongs to the other faction.
function RR:SpecialLootForPlayer(item)
    return not item.faction or item.faction == UnitFactionGroup("player")
end

-- True when the boss offers this character nothing: every special-loot
-- row collected, every achievement on the row earned, and every loot row's
-- own source collected. A boss with loot the counter cannot judge is never
-- "nothing".
-- The second return is false while a row cannot be judged yet (item data
-- not loaded); a caller must not cache that.
function RR:BossHasNothingLeft(boss)
    if not boss then return false, true end
    local stateOf = self.SpecialCollectionStateForItem
    for _, item in ipairs(boss.specialLoot or {}) do
        if self:SpecialLootForPlayer(item) then
            if MountRowUnresolved(item) then return false, false end
            if not stateOf or stateOf(item) ~= "collected" then return false, true end
        end
    end
    for _, achievement in ipairs(boss.achievements or {}) do
        if not GetAchievementInfo then return false, true end
        local _, _, _, completed = GetAchievementInfo(achievement.id)
        if not completed then return false, true end
    end
    if boss.loot and #boss.loot > 0 then
        if LootRowsUnloaded(boss) then return false, false end
        -- Shared rows count as uncollected: the item itself is still owed.
        local needed = self.BossSourcesNotCollected
            and self:BossSourcesNotCollected(boss)
        if needed == nil or needed > 0 then return false, true end
    end
    return true, true
end

-- This lockout's Prompt Me answer for a boss: "skip", "keep" or nil.
function RR:CollectedSkipAnswer(bossIndex)
    local answers = self.state.collectedSkipAnswers
    return answers and answers[bossIndex]
end

function RR:SetCollectedSkipAnswer(bossIndex, answer)
    self.state.collectedSkipAnswers = self.state.collectedSkipAnswers or {}
    self.state.collectedSkipAnswers[bossIndex] = answer
    self:PersistSkipAnswer(bossIndex, answer)
    if self.ZoneLog then
        self:ZoneLog(("collected-skip: boss %d answered %s"):format(bossIndex, tostring(answer)))
    end
end

-- The boss the route has reached that Prompt Me still has to ask about, or
-- nil.
function RR:CollectedSkipQuestion()
    if self:GetSetting("collectedSkipMode", "on") ~= "prompt" then return nil end
    if not self.currentRaid
        or self.state.loadedRaidKey ~= self:GetRaidContextKey() then
        return nil
    end
    local step = self.state.activeStep
    if not (step and step.skipWhenCollected and step.bossIndex) then return nil end
    if self:CollectedSkipAnswer(step.bossIndex) then return nil end
    if not self:StepHasNothingLeft(step) then return nil end
    return step.bossIndex
end

-- A step flagged skipWhenCollected is left out of the route -- not offered,
-- not holding the run open -- while its boss has nothing left, by the
-- collectedSkipMode setting: "on" always, "off" never, "prompt" on a Yes.
function RR:IsStepCollectedSkipped(step)
    if not step or not step.skipWhenCollected or not step.bossIndex then
        return false
    end
    -- KILL on a summon question keeps the boss, whatever the setting.
    if self:CollectedSkipAnswer(step.bossIndex) == "kill" then return false end
    local mode = self:GetSetting("collectedSkipMode", "on")
    if mode == "off" then return false end
    if mode == "prompt" and self:CollectedSkipAnswer(step.bossIndex) ~= "skip" then
        return false
    end
    return self:StepHasNothingLeft(step)
end

-- True while a flagged step's boss has nothing left for the character.
-- Cached per boss; the cache clears with the kill state and on every
-- collection event.
function RR:StepHasNothingLeft(step)
    -- A boss absent from this run is left out as absent, not as collected.
    if not self:BossReachableHere(step.bossIndex) then return false end
    self.state.collectedSkip = self.state.collectedSkip or {}
    local verdict = self.state.collectedSkip[step.bossIndex]
    if verdict == nil then
        local known
        verdict, known = self:BossHasNothingLeft(self:GetBossByIndex(step.bossIndex))
        -- Before the difficulty is known the count covers every difficulty,
        -- Timewalking included, so the verdict is asked again later.
        if not self.state.currentDifficultyID then known = false end
        -- An unknown verdict is asked again next time, not remembered.
        if known then self.state.collectedSkip[step.bossIndex] = verdict end
        if self.ZoneLog then
            -- What the count saw, so a wrong verdict names its cause: rows
            -- still owed, and loot whose item data had not loaded yet.
            local boss = self:GetBossByIndex(step.bossIndex)
            local owed = self.BossSourcesNotCollected
                and self:BossSourcesNotCollected(boss)
            local uncached = 0
            for _, item in ipairs(boss and boss.loot or {}) do
                if item.id and C_Item and C_Item.IsItemDataCachedByID
                    and not C_Item.IsItemDataCachedByID(item.id) then
                    uncached = uncached + 1
                end
            end
            self:ZoneLog(("collected-skip: boss %d nothingLeft=%s known=%s difficulty=%s owed=%s uncachedItems=%d mode=%s")
                :format(step.bossIndex, tostring(verdict), tostring(known),
                    tostring(self.state.currentDifficultyID), tostring(owed),
                    uncached, tostring(self:GetSetting("collectedSkipMode", "on"))))
        end
    end
    return verdict
end

function RR:ClearCollectedSkips()
    if self.state.collectedSkip then wipe(self.state.collectedSkip) end
end

-- Archaeology learned, at any skill; true when the profession API is missing.
function RR:HasArchaeology()
    if not GetProfessions then return true end
    local _, _, archaeology = GetProfessions()
    return archaeology ~= nil
end

-- A step flagged requiresArchaeology is left out of the route for a
-- character who has not learned it.
function RR:IsStepArchaeologySkipped(step)
    return (step and step.requiresArchaeology and not self:HasArchaeology())
        and true or false
end

-- The row's reason, for the checklist: the boss of a step the route left
-- out for want of Archaeology.
function RR:IsBossArchaeologySkipped(bossIndex)
    for _, step in ipairs(self:GetActiveRouting() or {}) do
        if step.bossIndex == bossIndex then
            return self:IsStepArchaeologySkipped(step)
        end
    end
    return false
end

-- A boss skipped by hand, left out as fully collected or unsummonable,
-- whose summon failed, or absent from this run (Nightbane off Mythic). A
-- kill overrides the automatic reasons.
function RR:IsBossBypassed(bossIndex)
    if not bossIndex then return false end
    if self:IsBossSkipped(bossIndex) then return true end
    if self:IsBossKilled(bossIndex) then return false end
    return self:IsBossCollectedSkipped(bossIndex)
        or self:IsBossArchaeologySkipped(bossIndex)
        or self:IsSummonWindowFailed(bossIndex)
        or not self:BossReachableHere(bossIndex)
end

-- Localized names of every boss the active route left out as collected,
-- in route order, for the run-complete banner.
function RR:CollectedSkippedBossNames()
    local names = {}
    for _, step in ipairs(self:GetActiveRouting() or {}) do
        if self:IsStepCollectedSkipped(step) then
            local boss = self:GetBossByIndex(step.bossIndex)
            if boss then names[#names + 1] = self:GetLocalizedBossName(boss) end
        end
    end
    return names
end

-- The row's reason, for the checklist: the boss of a step the route left
-- out as collected.
function RR:IsBossCollectedSkipped(bossIndex)
    for _, step in ipairs(self:GetActiveRouting() or {}) do
        if step.bossIndex == bossIndex then
            return self:IsStepCollectedSkipped(step)
        end
    end
    return false
end

-------------------------------------------------------------------------------
-- Boss pool: a run that fills a few slots from a larger roster
-------------------------------------------------------------------------------

function RR:GetBossPool()
    return self.currentRaid and self.currentRaid.bossPool or nil
end

-------------------------------------------------------------------------------
-- spawnChoice: one boss of a set spawns per run
-------------------------------------------------------------------------------

-- The undecided spawnChoice as one boss: its label and every possible
-- member's loot and achievements, cached per set of members already out.
function RR:GetSpawnChoiceBoss()
    local choice = self.currentRaid and self.currentRaid.spawnChoice
    if not choice then return nil end
    local picks = self:GetSpawnPicks()
    local cacheKey = tostring(self.currentRaid.journalInstanceID or self.currentRaid.instanceID)
        .. ":" .. table.concat(picks, ",")
    local cached = self.state.spawnChoiceBossCache
    if cached and cached.key == cacheKey then return cached.boss end

    local candidates = {}
    for _, memberIndex in ipairs(choice) do
        if #picks == 0 or not self:IsSpawnPicked(memberIndex) then
            candidates[#candidates + 1] = memberIndex
        end
    end
    local function union(field)
        local rows, seen = {}, {}
        for _, memberIndex in ipairs(candidates) do
            local member = self:GetBossByIndex(memberIndex)
            for _, row in ipairs(member and member[field] or {}) do
                local key = row.id or row.name
                if key and not seen[key] then
                    seen[key] = true
                    rows[#rows + 1] = row
                end
            end
        end
        return rows
    end

    -- The first member's tip, shown before the spawn is known.
    local soloTip
    for _, memberIndex in ipairs(choice) do
        local member = self:GetBossByIndex(memberIndex)
        if member and member.soloTip then
            soloTip = member.soloTip
            break
        end
    end

    local choiceBoss = {
        name         = RR.L[choice.label or "Boss"],
        loot         = union("loot"),
        achievements = union("achievements"),
        specialLoot  = union("specialLoot"),
        soloTip      = soloTip,
    }
    self.state.spawnChoiceBossCache = { key = cacheKey, boss = choiceBoss }
    return choiceBoss
end

-- A routing step may stand for a whole spawnChoice set as
-- `bossIndex = { i, j, ... }`. At load it becomes one step per member, in
-- member order, so every reader downstream sees ordinary steps.
function RR:ExpandSetSteps(dataTable)
    local function deepCopy(value)
        if type(value) ~= "table" then return value end
        local copy = {}
        for key, inner in pairs(value) do copy[key] = deepCopy(inner) end
        return copy
    end
    local function expand(routing, raid)
        if type(routing) ~= "table" then return end
        local position = 1
        while position <= #routing do
            local step = routing[position]
            if type(step.bossIndex) == "table" then
                local members = step.bossIndex
                table.remove(routing, position)
                for memberOrder, memberIndex in ipairs(members) do
                    local copy = deepCopy(step)
                    copy.bossIndex = memberIndex
                    copy.setMember = memberOrder
                    for _, boss in ipairs(raid.bosses or {}) do
                        if boss.index == memberIndex then copy.title = boss.name end
                    end
                    table.insert(routing, position + memberOrder - 1, copy)
                end
                position = position + #members
            else
                position = position + 1
            end
        end
    end
    for _, raid in pairs(dataTable or {}) do
        expand(raid.routing, raid)
        expand(raid.skipRoute, raid)
        expand(raid.altRoute, raid)
        for _, layout in ipairs(raid.layouts or {}) do expand(layout.routing, raid) end
        for _, wing in pairs(raid.lfrWings or {}) do expand(wing.routing, raid) end
    end
end

-- True while the active step is a spawnChoice member and the next spawn is
-- not yet named: every open member row takes a pulsing arrow.
function RR:IsSpawnChoicePending()
    local step = self.state.activeStep
    return step ~= nil and self:IsSpawnChoiceMember(step.bossIndex)
        and self:IsSpawnChoiceOpen()
end

function RR:IsSpawnChoiceMember(bossIndex)
    local choice = self.currentRaid and self.currentRaid.spawnChoice
    if not choice or not bossIndex then return false end
    for _, memberIndex in ipairs(choice) do
        if memberIndex == bossIndex then return true end
    end
    return false
end

-- How many members of the set one run brings out, one after another.
function RR:GetSpawnPickLimit()
    local choice = self.currentRaid and self.currentRaid.spawnChoice
    return choice and choice.picks or 1
end

-- The members this run brought out: those named, then any killed under
-- an encounter of its own.
function RR:GetSpawnPicks()
    local choice = self.currentRaid and self.currentRaid.spawnChoice
    local picks, listed = {}, {}
    local function add(memberIndex)
        if memberIndex and not listed[memberIndex] then
            listed[memberIndex] = true
            picks[#picks + 1] = memberIndex
        end
    end
    for _, memberIndex in ipairs(self.state.spawnEarlierPicks or {}) do add(memberIndex) end
    add(self.state.spawnedMember)
    if not choice then return picks end
    local encounterUses = {}
    for _, memberIndex in ipairs(choice) do
        local boss = self:GetBossByIndex(memberIndex)
        local encounterID = boss and boss.dungeonEncounterID
        if encounterID then encounterUses[encounterID] = (encounterUses[encounterID] or 0) + 1 end
    end
    for _, memberIndex in ipairs(choice) do
        local boss = self:GetBossByIndex(memberIndex)
        local encounterID = boss and boss.dungeonEncounterID
        if encounterID and encounterUses[encounterID] == 1 and self:IsBossKilled(memberIndex) then
            add(memberIndex)
        end
    end
    return picks
end

-- True for a member a gossip or a line named this run, as opposed to one
-- inferred from a kill.
function RR:IsSpawnNamed(bossIndex)
    if not bossIndex then return false end
    if self.state.spawnedMember == bossIndex then return true end
    for _, memberIndex in ipairs(self.state.spawnEarlierPicks or {}) do
        if memberIndex == bossIndex then return true end
    end
    return false
end

function RR:IsSpawnPicked(bossIndex)
    for _, memberIndex in ipairs(self:GetSpawnPicks()) do
        if memberIndex == bossIndex then return true end
    end
    return false
end

function RR:CountKilledSpawnMembers()
    local choice = self.currentRaid and self.currentRaid.spawnChoice
    local count = 0
    for _, memberIndex in ipairs(choice or {}) do
        if self:IsBossKilled(memberIndex) then count = count + 1 end
    end
    return count
end

-- True while the next spawn is still to be named: picks remain and every
-- member brought out so far is dead.
function RR:IsSpawnChoiceOpen()
    if not (self.currentRaid and self.currentRaid.spawnChoice) then return false end
    local picks = self:GetSpawnPicks()
    if #picks >= self:GetSpawnPickLimit() then return false end
    for _, memberIndex in ipairs(picks) do
        if not self:IsBossKilled(memberIndex) then return false end
    end
    return true
end

-- True for a member this run will not bring out: every pick is known and
-- this one is not among them.
function RR:IsBossUnavailableThisRun(bossIndex)
    return self:IsSpawnChoiceMember(bossIndex)
        and #self:GetSpawnPicks() >= self:GetSpawnPickLimit()
        and not self:IsSpawnPicked(bossIndex)
end

-- True for a member held back while another one is out. It may still come
-- out later, so it is not ruled out.
function RR:IsBossDeferredThisRun(bossIndex)
    return self:IsSpawnChoiceMember(bossIndex)
        and not self:IsSpawnPicked(bossIndex)
        and not self:IsSpawnChoiceOpen()
end

function RR:ClearSpawnPicks()
    self.state.spawnedMember = nil
    self.state.spawnEarlierPicks = nil
    self.state.spawnOption = nil
    self.state.spawnByElimination = nil
    self.state.spawnEliminationCountdown = nil
end

function RR:SetSpawnedMember(bossIndex)
    if not self:IsSpawnChoiceMember(bossIndex) then return false end
    if self:IsSpawnPicked(bossIndex) then return false end
    -- The next pick of a set that brings out several: the member named
    -- before it is dead and stays on record.
    local previous = self.state.spawnedMember
    if previous and self:IsSpawnChoiceOpen() then
        self.state.spawnEarlierPicks = self.state.spawnEarlierPicks or {}
        table.insert(self.state.spawnEarlierPicks, previous)
    end
    self.state.spawnedMember = bossIndex
    self.state.spawnByElimination = nil
    if self.ZoneLog then
        self:ZoneLog(("spawnChoice: bossIndex %d spawned"):format(bossIndex))
    end
    if self.PersistSpawnedMember then self:PersistSpawnedMember() end
    self:ComputeNextStep()
    if self.RefreshAll then self:RefreshAll() end
    return true
end

-- How the game's languages join a set's label to a member's name: a hyphen,
-- a colon with or without a space, an en dash, or a doubled em dash.
local SPAWN_LABEL_JOINS = { " - ", ": ", ":", " \226\128\147 ", "\226\128\148\226\128\148" }

-- A member's name without its set's label ("Cache of Madness - Wushoolay"
-- -> "Wushoolay"), or nil when the name does not carry it. Italian puts the
-- label last, in brackets.
function RR:SpawnChoiceShortName(name)
    local choice = self.currentRaid and self.currentRaid.spawnChoice
    if not (choice and choice.label and name) then return nil end
    for _, label in ipairs({ RR.L[choice.label], choice.label }) do
        for _, join in ipairs(SPAWN_LABEL_JOINS) do
            local prefix = label .. join
            if #name > #prefix and name:sub(1, #prefix) == prefix then
                return name:sub(#prefix + 1)
            end
        end
        local suffix = " (" .. label .. ")"
        if #name > #suffix and name:sub(-#suffix) == suffix then
            return name:sub(1, #name - #suffix)
        end
    end
    return nil
end

-- A member named by speaker or text of an NPC line is the one that spawned
-- (the herald's announcement, the crowd's cheer, the champion's own lines),
-- or by a line its set's `announce` list gives it. A member listed under its
-- set speaks under its short name, which counts only as the speaker.
function RR:DetectSpawnFromDialog(sender, text)
    local choice = self.currentRaid and self.currentRaid.spawnChoice
    -- A member named by elimination gives way to one that names itself.
    local eliminated = self.state.spawnByElimination and self.state.spawnedMember
    if not choice or not (self:IsSpawnChoiceOpen()
        or (eliminated and not self:IsBossKilled(eliminated))) then return false end
    if choice.announce and self.DialogHeard then
        local heard = { npc = sender, text = text }
        for _, entry in ipairs(choice.announce) do
            if entry.dialog and self.DialogHeard(entry.dialog, heard) then
                return self:SetSpawnedMember(entry.member)
            end
        end
    end
    for _, memberIndex in ipairs(choice) do
        local boss = self:GetBossByIndex(memberIndex)
        if boss then
            local names = { self:GetLocalizedBossName(boss), boss.name }
            for _, name in ipairs(names) do
                if name and name ~= "" and (sender == name
                    or (text and text:find(name, 1, true))) then
                    return self:SetSpawnedMember(memberIndex)
                end
                local short = self:SpawnChoiceShortName(name)
                if short and sender == short then
                    return self:SetSpawnedMember(memberIndex)
                end
            end
        end
    end
    return false
end

-- A set where one member never names itself (`spawnChoice.byElimination`):
-- once the cue is heard, a set still unnamed after the wait is that
-- member's. One that names itself afterwards still takes over.
function RR:StartSpawnElimination(sender, text)
    local raid = self.currentRaid
    local rule = raid and raid.spawnChoice and raid.spawnChoice.byElimination
    if not (rule and rule.dialog and rule.member and self.DialogHeard) then return false end
    if not self:IsSpawnChoiceOpen() then return false end
    if not self.DialogHeard(rule.dialog, { npc = sender, text = text }) then return false end
    local wait = rule.seconds or 15
    local countdown = {}
    self.state.spawnEliminationCountdown = countdown
    if self.ZoneLog then
        self:ZoneLog(("spawnChoice: cue heard, bossIndex %d by elimination in %ds"):format(rule.member, wait))
    end
    C_Timer.After(wait, function()
        if self.state.spawnEliminationCountdown ~= countdown then return end
        self.state.spawnEliminationCountdown = nil
        if self.currentRaid ~= raid or not self:IsSpawnChoiceOpen() then return end
        if self.ZoneLog then
            self:ZoneLog(("spawnChoice: nothing named in %ds -> bossIndex %d by elimination")
                :format(wait, rule.member))
        end
        if self:SetSpawnedMember(rule.member) then
            self.state.spawnByElimination = true
        end
    end)
    return true
end

-- The member whose shrine has this name (`spawnChoice.shrines`), matched
-- in the client's language like a subZone gate.
function RR:SpawnMemberForShrine(name)
    local choice = self.currentRaid and self.currentRaid.spawnChoice
    if not (choice and choice.shrines and name and name ~= "") then return nil end
    for shrine, memberIndex in pairs(choice.shrines) do
        if shrine == name or (self.SubZoneNameMatches and self.SubZoneNameMatches(shrine, name)) then
            return memberIndex
        end
    end
    return nil
end

-- Arriving in a member's shrine names it: the way there opens only for the
-- member that is out, so landing is as good as the gossip that sent you.
function RR:DetectSpawnFromSubZone(subZone)
    if not self:IsSpawnChoiceOpen() then return false end
    local memberIndex = self:SpawnMemberForShrine(subZone)
    if not memberIndex or self:IsBossKilled(memberIndex) then return false end
    if self.ZoneLog then
        self:ZoneLog(("spawnChoice: arrived in %q -> bossIndex %d"):format(subZone, memberIndex))
    end
    return self:SetSpawnedMember(memberIndex)
end

-- A gossip offering only the out member's shrine names it, by option id
-- (`spawnChoice.gossip`) or shrine name; its text is kept for `{option}`.
function RR:DetectSpawnFromGossip()
    local choice = self.currentRaid and self.currentRaid.spawnChoice
    if not (choice and (choice.gossip or choice.shrines)
            and C_GossipInfo and C_GossipInfo.GetOptions) then
        return false
    end
    for _, option in ipairs(C_GossipInfo.GetOptions() or {}) do
        local optionID, optionName = option.gossipOptionID, option.name
        if not (issecretvalue and (issecretvalue(optionID) or issecretvalue(optionName))) then
            local memberIndex = (optionID and choice.gossip and choice.gossip[optionID])
                or self:SpawnMemberForShrine(optionName)
            if memberIndex and not self:IsBossKilled(memberIndex) then
                self.state.spawnOption = { member = memberIndex, name = optionName }
                if self.ZoneLog then
                    self:ZoneLog(("spawnChoice: gossip option %s -> bossIndex %d"):format(
                        tostring(optionID), memberIndex))
                end
                if not self:SetSpawnedMember(memberIndex) then
                    if self.PersistSpawnedMember then self:PersistSpawnedMember() end
                    if self.RefreshAll then self:RefreshAll() end
                end
                return true
            elseif memberIndex and self.ZoneLog then
                -- The device lists a cleared shrine again once its echo is dead.
                self:ZoneLog(("spawnChoice: gossip option %s %q -> bossIndex %d, already killed"):format(
                    tostring(optionID), tostring(optionName), memberIndex))
            elseif optionID and self.ZoneLog then
                self:ZoneLog(("spawnChoice: gossip option %d %q not mapped"):format(
                    optionID, tostring(optionName)))
            end
        end
    end
    return false
end

-------------------------------------------------------------------------------
-- Gossip clues
-------------------------------------------------------------------------------
-- A seg's `clues = { options = { [gossipOptionID] = { trait, value } }, traits,
-- total }` keeps one clue per listed option a gossip window offers;
-- `triggeredBy = { clues = N }` opens on the Nth. The NPC's GUID and name
-- read secret inside the instance; the option ID does not.

function RR:ActiveClueSpec()
    local step = self.state and self.state.activeStep
    for _, seg in ipairs(step and step.segments or {}) do
        if seg.clues then return seg.clues end
    end
    return nil
end

-- The run's clue list; a session list where no run record exists (test mode).
local function ClueList(create)
    local run = RR.RunHistory and RR.RunHistory.CurrentRun(create)
    if run then
        if create and not run.clues then run.clues = {} end
        return run.clues
    end
    if create and not RR.state.sessionClues then RR.state.sessionClues = {} end
    return RR.state.sessionClues
end

function RR:GetClues()
    return ClueList(false) or {}
end

function RR:GetClueCount()
    return #self:GetClues()
end

local function IsSecret(value)
    return issecretvalue and issecretvalue(value) or false
end

-- Every gossip window on the clue leg is logged with its option IDs, so a
-- capture run names the options a clue table needs.
function RR:DetectGossipClue()
    local spec = self:ActiveClueSpec()
    if not (spec and C_GossipInfo and C_GossipInfo.GetOptions) then return false end
    local text = C_GossipInfo.GetText and C_GossipInfo.GetText()
    local shownIDs, matched = {}, nil
    for _, option in ipairs(C_GossipInfo.GetOptions() or {}) do
        local optionID = option.gossipOptionID
        if optionID == nil or IsSecret(optionID) then
            shownIDs[#shownIDs + 1] = "secret"
        else
            shownIDs[#shownIDs + 1] = tostring(optionID)
            if not matched and spec.options and spec.options[optionID] then
                matched = optionID
            end
        end
    end
    self:ZoneLog(("gossip on clue leg: options=%s text=%s"):format(
        #shownIDs > 0 and table.concat(shownIDs, ",") or "none",
        IsSecret(text) and "secret" or ("%q"):format(tostring(text))))
    if not matched then return false end
    local clues = ClueList(true)
    for _, clue in ipairs(clues) do
        if clue.option == matched then return false end
    end
    clues[#clues + 1] = { option = matched }
    local option = spec.options[matched]
    self:ZoneLog(("clue %d/%d: option %d (%s: %s)"):format(#clues, spec.total or 0,
        matched, tostring(option.trait), tostring(option.value)))
    self:AdvanceProgress("clue")
    if self.RefreshAll then self:RefreshAll() end
    return true
end

function RR:IsPoolMember(bossIndex)
    local pool = self:GetBossPool()
    if not pool then return false end
    for _, memberIndex in ipairs(pool.members or {}) do
        if memberIndex == bossIndex then return true end
    end
    return false
end

-- Empties the slots and their announcements; they share the kills' lifetime.
function RR:ClearPoolSlots()
    if self.state.poolSlotMembers then wipe(self.state.poolSlotMembers) end
    if self.state.poolSlotAnnounced then wipe(self.state.poolSlotAnnounced) end
end

function RR:GetPoolSlotCount()
    local pool = self:GetBossPool()
    return pool and pool.slots and #pool.slots or 0
end

function RR:GetPoolSlotLabel(slotIndex)
    local pool = self:GetBossPool()
    if not pool then return nil end
    -- A single slot needs no number.
    if #(pool.slots or {}) == 1 then return RR.L[pool.slotLabel or "Boss"] end
    return RR.L[pool.slotLabel or "Boss"] .. " " .. tostring(slotIndex)
end

-- A slot is complete once its criterion reports done or a member has been
-- credited to it; `member` is the boss its kill or corpse put there, and
-- `announced` the one a herald named before the pull.
function RR:GetPoolSlotState(slotIndex)
    local pool = self:GetBossPool()
    local criteriaID = pool and pool.slots and pool.slots[slotIndex]
    if not criteriaID then return nil end
    local member = self.state.poolSlotMembers
        and self.state.poolSlotMembers[slotIndex] or nil
    local announced = self.state.poolSlotAnnounced
        and self.state.poolSlotAnnounced[slotIndex] or nil
    local complete = member ~= nil
        or (self.IsScenarioCriterionComplete
            and self:IsScenarioCriterionComplete(criteriaID)) or false
    return { complete = complete, member = member, announced = announced }
end

function RR:CountCompletePoolSlots()
    local count = 0
    for slotIndex = 1, self:GetPoolSlotCount() do
        local slot = self:GetPoolSlotState(slotIndex)
        if slot and slot.complete then count = count + 1 end
    end
    return count
end

-- Credits a pool member to the lowest slot nobody holds yet: kills land in
-- run order, so the first corpse looted is the first slot. Returns the slot.
function RR:AssignPoolSlot(bossIndex)
    if not self:IsPoolMember(bossIndex) then return nil end
    self.state.poolSlotMembers = self.state.poolSlotMembers or {}
    local slots = self.state.poolSlotMembers
    for slotIndex = 1, self:GetPoolSlotCount() do
        if slots[slotIndex] == bossIndex then return slotIndex end
    end
    for slotIndex = 1, self:GetPoolSlotCount() do
        if not slots[slotIndex] then
            slots[slotIndex] = bossIndex
            if self.PersistPoolSlots then self:PersistPoolSlots() end
            return slotIndex
        end
    end
    return nil
end

-- The first slot still open, or nil once every slot is filled.
function RR:GetOpenPoolSlot()
    for slotIndex = 1, self:GetPoolSlotCount() do
        local slot = self:GetPoolSlotState(slotIndex)
        if slot and not slot.complete then return slotIndex end
    end
    return nil
end

-- The member a herald named for the open slot, while it is still alive.
function RR:GetAnnouncedPoolMember()
    local openSlot = self:GetOpenPoolSlot()
    local announced = openSlot and self.state.poolSlotAnnounced
        and self.state.poolSlotAnnounced[openSlot]
    if announced and not self:IsBossKilled(announced) then return announced end
    return nil
end

-- The pool member a herald's line names (`bossPool.announce`), or nil.
function RR:PoolMemberForAnnouncement(sender, text)
    local pool = self:GetBossPool()
    if not (pool and pool.announce and self.DialogHeard) then return nil end
    local heard = { npc = sender, text = text }
    for _, entry in ipairs(pool.announce) do
        if entry.dialog and self.DialogHeard(entry.dialog, heard) then
            return entry.member
        end
    end
    return nil
end

-- A herald naming the prisoner as its cell opens puts it on the open slot
-- before the pull; its kill then seats it there.
function RR:DetectPoolAnnouncement(sender, text)
    local memberIndex = self:PoolMemberForAnnouncement(sender, text)
    if not memberIndex or self:IsBossKilled(memberIndex) then return false end
    local openSlot = self:GetOpenPoolSlot()
    if not openSlot then return false end
    self.state.poolSlotAnnounced = self.state.poolSlotAnnounced or {}
    if self.state.poolSlotAnnounced[openSlot] == memberIndex then return false end
    self.state.poolSlotAnnounced[openSlot] = memberIndex
    if self.ZoneLog then
        self:ZoneLog(("bossPool: slot %d announced -> bossIndex %d"):format(openSlot, memberIndex))
    end
    if self.RefreshAll then self:RefreshAll() end
    return true
end

-- A slot as a boss: one row carrying every member's loot, achievements
-- and special loot, since any member may be the one that spawns. Built
-- once per instance and slot; the union dedupes by id.
function RR:GetPoolSlotBoss(slotIndex)
    local pool = self:GetBossPool()
    if not pool or not self.currentRaid then return nil end
    local cache = self.state.poolSlotBossCache
    local cacheKey = self.currentRaid.journalInstanceID or self.currentRaid.instanceID
    if not cache or cache.key ~= cacheKey then
        cache = { key = cacheKey }
        self.state.poolSlotBossCache = cache
    end
    if cache[slotIndex] then return cache[slotIndex] end

    local function union(field)
        local rows, seen = {}, {}
        for _, memberIndex in ipairs(pool.members or {}) do
            local member = self:GetBossByIndex(memberIndex)
            for _, row in ipairs(member and member[field] or {}) do
                local key = row.id or row.name
                if key and not seen[key] then
                    seen[key] = true
                    rows[#rows + 1] = row
                end
            end
        end
        return rows
    end

    local slotBoss = {
        name         = self:GetPoolSlotLabel(slotIndex),
        poolSlot     = slotIndex,
        loot         = union("loot"),
        achievements = union("achievements"),
        specialLoot  = union("specialLoot"),
    }
    cache[slotIndex] = slotBoss
    return slotBoss
end

-- A holiday boss queue runs the holiday boss alone, built from the host's
-- event block at an index no journal boss uses.
RR.HOLIDAY_BOSS_INDEX = 0

-- An instance's holiday boss, whether or not the player is in his queue:
-- the browser and the achievements window list him with the host's bosses.
local eventBossCache = setmetatable({}, { __mode = "k" })

function RR:GetEventBoss(raid)
    if not (raid and raid.eventHoliday and raid.eventBossName) then return nil end
    if eventBossCache[raid] then return eventBossCache[raid] end
    local loot, specialLoot = {}, {}
    for _, item in ipairs(raid.eventLoot or {}) do
        if item.kind then
            specialLoot[#specialLoot + 1] = item
        else
            loot[#loot + 1] = item
        end
    end
    local boss = {
        index              = RR.HOLIDAY_BOSS_INDEX,
        name               = RR.L[raid.eventBossName],
        dungeonEncounterID = raid.eventEncounterID,
        -- No encounter row means the game may not report the kill.
        killUntracked      = raid.eventEncounterID == nil or nil,
        holiday            = true,
        loot               = loot,
        specialLoot        = specialLoot,
        achievements       = raid.eventAchievements or {},
    }
    eventBossCache[raid] = boss
    return boss
end

-- The holiday boss of the queue the player is in.
function RR:GetHolidayBoss()
    if not (self.IsHolidayQueueRun and self:IsHolidayQueueRun()) then return nil end
    return self:GetEventBoss(self.currentRaid)
end

-- The panel's step in a holiday boss queue: the route has none, but the
-- panel still describes the holiday boss. Never the active step.
function RR:GetHolidayPanelStep()
    local boss = self:GetHolidayBoss()
    if not boss then return nil end
    local cached = self.state.holidayStepCache
    if cached and cached.boss == boss then return cached.step end
    local step = { holidayBoss = true, bossIndex = boss.index, segments = {} }
    self.state.holidayStepCache = { boss = boss, step = step }
    return step
end

-- The boss the panel describes for a step. While a pool slot is open that
-- is the slot itself; once every slot is filled, the step's own boss.
function RR:GetPanelBoss(step)
    if not step then return nil end
    if step.holidayBoss then return self:GetHolidayBoss() end
    local openSlot = self:GetOpenPoolSlot()
    if openSlot then
        local announced = self:GetAnnouncedPoolMember()
        return announced and self:GetBossByIndex(announced) or self:GetPoolSlotBoss(openSlot)
    end
    if self:IsSpawnChoicePending() then return self:GetSpawnChoiceBoss() end
    return self:GetBossByIndex(step.bossIndex)
end

-- The member the transmog browser opens on while a slot is open: the
-- prisoner announced for it, else the one last seated, else the first.
function RR:GetPoolBrowseBossIndex()
    local pool = self:GetBossPool()
    if not pool then return nil end
    local announced = self:GetAnnouncedPoolMember()
    if announced then return announced end
    for slotIndex = self:GetPoolSlotCount(), 1, -1 do
        local member = self.state.poolSlotMembers
            and self.state.poolSlotMembers[slotIndex]
        if member then return member end
    end
    return pool.members and pool.members[1] or nil
end

-------------------------------------------------------------------------------
-- Kill state
-------------------------------------------------------------------------------

function RR:IsBossKilled(index)
    return self.state.bossesKilled[index] == true
end

-- A kill this session saw happen, kept with the lockout at the next sync.
function RR:NoteKillSeen(bossIndex)
    if self.state.testMode then return end
    self.state.killsSeen = self.state.killsSeen or {}
    self.state.killsSeen[bossIndex] = true
    self:NoteFollowKill(bossIndex)
end

function RR:MarkBossKilled(boss)
    if not boss then return end
    self.state.bossesKilled[boss.index] = true
    self.state.bossesKilledViaPairOnly[boss.index] = nil
    self:NoteKillSeen(boss.index)
    self:NoteHardModeKill(boss.index)
    -- An instance the server does not save carries no other record of this
    -- kill, so it is written down here rather than at a later checkpoint --
    -- the client can stop at any moment.
    self:PersistRunProgress()
end

function RR:MarkBossKilledByEncounterName(encounterName)
    if not self.currentRaid or not encounterName then
        if self.ZoneLog then
            self:ZoneLog(("MarkBossKilledByEncounterName: bailing -- currentRaid=%s name=%s")
                :format(tostring(self.currentRaid), tostring(encounterName)))
        end
        return
    end
    local boss = self:ResolveBoss(encounterName)
    if boss then
        if self.ZoneLog then
            self:ZoneLog(("MarkBossKilledByEncounterName: resolved %q -> bossIndex %d (%s)")
                :format(encounterName, boss.index, boss.name))
        end
        self:MarkBossKilled(boss)
        self:ComputeNextStep()
    else
        if self.ZoneLog then
            self:ZoneLog(("MarkBossKilledByEncounterName: NO MATCH for %q"):format(encounterName))
        end
        self:Debug("No boss matched encounter: " .. encounterName)
    end
end

function RR:ClearBossState()
    wipe(self.state.bossesKilled)
    wipe(self.state.bossesKilledViaPairOnly)
    self.state.killsSeen = nil
    self.state.follow = nil
    wipe(self.state.bossPartialKills)
    wipe(self.state.bossesSkipped)
    self.state.collectedSkipAnswers = {}
    if self.ResetRunStats then self:ResetRunStats() end
    self:ClearPoolSlots()
    self:ClearSpawnPicks()
    self:ClearCollectedSkips()
end

-- True when the active routing reaches this boss through a step flagged
-- `optional`. The flag lives on the step, not the boss, so every surface
-- that marks a boss optional resolves it through here.
function RR:IsBossOptional(bossIndex)
    if not bossIndex then return false end
    local routing = self:GetActiveRouting()
    if not routing then return false end
    for _, step in ipairs(routing) do
        if step.bossIndex == bossIndex and step.optional then return true end
    end
    return false
end

function RR:IsBossSkipped(bossIndex)
    return bossIndex ~= nil and self.state.bossesSkipped[bossIndex] == true
end

-- True when dropping this step would leave the player somewhere no later
-- step can guide them from.
--
-- An optional step can own the TRAVERSAL to the next area, not just its
-- boss: ICC routes the "jump in the hole" POI through Valithria's step,
-- and Sindragosa's opens a floor below. Skip from above the hole and no
-- segment matches the player's position at all -- no guidance, and no
-- instruction to jump. The passive cede never exposed this because it
-- could only fire from a position a later step already matched; the Skip
-- button can be pressed from anywhere.
--
-- Position it cannot evaluate (browsing outside the raid, a transit map)
-- does NOT block: the player is not leaning on step guidance right then,
-- and refusing there would be the more surprising answer.
function RR:CanSkipBoss(bossIndex)
    if not bossIndex or not self:IsBossOptional(bossIndex) then return false end
    local routing = self:GetActiveRouting()
    if not routing then return false end
    local mapID = C_Map and C_Map.GetBestMapForUnit
        and C_Map.GetBestMapForUnit("player") or nil
    if not mapID then return true end
    local subZone = (GetSubZoneText and GetSubZoneText()) or ""
    local seen = false
    for _, step in ipairs(routing) do
        if seen
            and not self:IsBossKilled(step.bossIndex)
            and not self:IsBossSkipped(step.bossIndex)
            and self:StepLocationMatches(step, mapID, subZone) then
            return true
        end
        if step.bossIndex == bossIndex then seen = true end
    end
    return false
end

-- Bypass an optional boss. Only optional bosses qualify: skipping a
-- mandatory one would strand the run with no reachable next step.
-- Restoring one is always allowed -- it can only add guidance back.
-- `ahead` skips a boss the route has not reached, from wherever the player
-- stands: no step is guiding them through his part of the route yet.
function RR:SetBossSkipped(bossIndex, skipped, ahead)
    if not bossIndex or not self:IsBossOptional(bossIndex) then return false end
    if skipped and not ahead and not self:CanSkipBoss(bossIndex) then return false end
    self.state.bossesSkipped[bossIndex] = skipped and true or nil
    -- Survives /reload: unlike a kill, nothing external can rebuild this.
    self:PersistBossSkipped(bossIndex, skipped)
    if self.ZoneLog then
        self:ZoneLog(("boss skip: boss %d skipped=%s"):format(bossIndex, tostring(skipped and true or false)))
    end
    self:ComputeNextStep()
    return true
end

-------------------------------------------------------------------------------
-- Step availability
-------------------------------------------------------------------------------

function RR:RequirementsMet(requirements)
    if not requirements or #requirements == 0 then return true end
    for _, idx in ipairs(requirements) do
        if not self:IsBossKilled(idx) then return false end
    end
    return true
end

-- The routing array in force: LFR wing, then skip route, then standard.
function RR:GetActiveRouting()
    local raid = self.currentRaid
    if not raid then return nil end
    -- Timewalking and holiday boss queues are group queues: no route,
    -- whatever the instance carries.
    if self.IsRouteStoodDownRun and self:IsRouteStoodDownRun() then return nil end
    -- A wing covers only its own boss subset.
    local wing = self:GetActiveWing()
    if wing and wing.routing then
        return wing.routing
    end
    if self.state.activeRouteVariant == "skip" and raid.skipRoute then
        return raid.skipRoute
    end
    if self.state.activeRouteVariant == "alt" and raid.altRoute then
        return raid.altRoute
    end
    -- A layout without routing of its own runs the instance's.
    local layout = self:LayoutForVariant(raid, self.state.activeRouteVariant)
    if layout and layout.routing then
        return layout.routing
    end
    return raid.routing
end

-- The layout a stored variant ("layout:<key>") names, or nil.
function RR:LayoutForVariant(raid, variant)
    if not (raid and raid.layouts and type(variant) == "string") then return nil end
    local key = variant:match("^layout:(.+)$")
    if not key then return nil end
    for _, layout in ipairs(raid.layouts) do
        if layout.key == key then return layout end
    end
    return nil
end

-- The way in shown while the layout is unread, as a step with no boss so
-- the panel and map draw it like any other. Nil without a layoutStart.
function RR:LayoutStartStep()
    local start = self.currentRaid and self.currentRaid.layoutStart
    if not start then return nil end
    local cached = self.layoutStartStep
    if not (cached and cached.segments[1] == start) then
        cached = { step = 0, priority = 0, segments = { start } }
        self.layoutStartStep = cached
    end
    return cached
end

-- The words for an instance's second route: SKIP by default, or the kind
-- its data names (Dire Maul's Tribute run).
function RR:SkipRouteText(raid)
    raid = raid or self.currentRaid
    if raid and raid.skipRouteKind == "tribute" then
        return { label = RR.L["Tribute"], word = RR.L["TRIBUTE"],
                 banner = RR.L["|cff00ff00Tribute Run Complete!|r"] }
    end
    return { label = RR.L["Skip"], word = RR.L["SKIP"],
             banner = RR.L["|cff00ff00Skip Run Complete!|r"] }
end

-- True when a boss the second route leaves alive is behind the player and
-- still standing: the route reached its `skipRoutePassed` segment, or the
-- route is complete.
function RR:IsBossPassedByRoute(bossIndex)
    if not self:IsBossLeftAliveByRoute(bossIndex) or self:IsBossKilled(bossIndex) then
        return false
    end
    if self:IsActiveRouteComplete() then return true end
    local raid = self.currentRaid
    local firstStep = raid.skipRoute and raid.skipRoute[1]
    local stepIndex = firstStep and (firstStep.step or firstStep.priority) or 1
    for _, milestone in ipairs(raid.skipRoutePassed or {}) do
        for _, listed in ipairs(milestone.bosses or {}) do
            if listed == bossIndex and milestone.atSegment
                and self:GetProgress(stepIndex) >= milestone.atSegment then
                return true
            end
        end
    end
    return false
end

-- True when the second route is active and leaves this boss alive on
-- purpose (`skipRouteLeaveAlive`).
function RR:IsBossLeftAliveByRoute(bossIndex)
    local raid = self.currentRaid
    if not raid or not raid.skipRouteLeaveAlive then return false end
    if self.state.activeRouteVariant ~= "skip" or not raid.skipRoute then return false end
    for _, listed in ipairs(raid.skipRouteLeaveAlive) do
        if listed == bossIndex then return true end
    end
    return false
end

-- True when the active route's bosses are all dead. Bosses unavailable at the
-- current difficulty don't hold it open. False when no steps are authored.
function RR:IsActiveRouteComplete()
    local routing = self:GetActiveRouting()
    if not routing or #routing == 0 then return false end
    local activeBucket = self:FoldDifficulty(self.currentRaid, self.state.currentDifficultyID)
    for _, step in ipairs(routing) do
        local boss = self:GetBossByIndex(step.bossIndex)
        local availableHere = (not boss)
            or (self:BossAvailableToFaction(boss)
                and ((not activeBucket)
                     or self:BossAvailableInBucket(boss, activeBucket)))
        -- Optional bosses don't hold the route open, nor does a boss the
        -- character has everything from or cannot summon.
        if availableHere
            and step.bossIndex
            and not self:IsBossUnavailableThisRun(step.bossIndex)
            and not step.optional
            and not self:IsStepCollectedSkipped(step)
            and not self:IsStepArchaeologySkipped(step)
            and not self:IsBossKilled(step.bossIndex) then
            return false
        end
    end
    return true
end

-- True when this character can engage the boss in the current run: the
-- right faction, and a difficulty the boss appears at.
function RR:BossReachableHere(bossIndex)
    local boss = self:GetBossByIndex(bossIndex)
    if not boss then return true end
    if not self:BossAvailableToFaction(boss) then return false end
    local activeBucket = self:FoldDifficulty(self.currentRaid, self.state.currentDifficultyID)
    return (not activeBucket) or self:BossAvailableInBucket(boss, activeBucket)
end

-- True when the route is complete but an optional boss was left alive.
-- Selects the "Skip Run Complete!" banner over the plain one, so the
-- end-of-run state stays honest about what was left behind. A boss this
-- difficulty never offered was not left behind.
function RR:ActiveRouteSkippedOptionalBoss()
    local routing = self:GetActiveRouting()
    if not routing then return false end
    for _, step in ipairs(routing) do
        if step.optional and step.bossIndex
            and self:BossReachableHere(step.bossIndex)
            and not self:IsBossKilled(step.bossIndex) then
            return true
        end
    end
    return false
end

-- True when every boss the active route left alive sits behind a skip the
-- player cannot take back (step.skipIrreversible) -- Cho'Rush turns friendly
-- once the king is dead. The completion screen reads this to drop its
-- "return and kill" invitation, which would otherwise promise a kill the
-- instance no longer offers; the reset reminder beneath it stays, and a
-- reset genuinely is the way back.
function RR:SkippedBossesUnreturnable()
    local routing = self:GetActiveRouting()
    if not routing then return false end
    -- A route that leaves bosses alive on purpose ends with them friendly.
    local raid = self.currentRaid
    if raid and raid.skipRouteLeaveAlive and self.state.activeRouteVariant == "skip" then
        return true
    end
    local skipped, irreversible = 0, 0
    for _, step in ipairs(routing) do
        if step.optional and step.bossIndex
            and self:BossReachableHere(step.bossIndex)
            and not self:IsBossKilled(step.bossIndex) then
            skipped = skipped + 1
            if step.skipIrreversible then
                irreversible = irreversible + 1
            end
        end
    end
    return skipped > 0 and skipped == irreversible
end

-- Route order: priority first. Ties keep step order, and the copies of one
-- set step keep member order.
function RR.StepComesBefore(a, b)
    local aKey, bKey = a.priority or a.step or 999, b.priority or b.step or 999
    if aKey ~= bKey then return aKey < bKey end
    if (a.step or 999) ~= (b.step or 999) then
        return (a.step or 999) < (b.step or 999)
    end
    return (a.setMember or 0) < (b.setMember or 0)
end

function RR:GetAvailableSteps()
    local results = {}
    local routing = self:GetActiveRouting()
    if not routing then return results end
    -- A nil bucket (not yet detected) filters nothing.
    local activeBucket = self:FoldDifficulty(self.currentRaid, self.state.currentDifficultyID)
    for _, step in ipairs(routing) do
        local boss = self:GetBossByIndex(step.bossIndex)
        local availableHere = (not boss)
            or (self:BossAvailableToFaction(boss)
                and ((not activeBucket)
                     or self:BossAvailableInBucket(boss, activeBucket)))
        if availableHere
            and not self:IsBossUnavailableThisRun(step.bossIndex)
            and not self:IsBossDeferredThisRun(step.bossIndex)
            and not self:IsBossKilled(step.bossIndex)
            and not self:IsBossSkipped(step.bossIndex)
            and not self:IsStepCollectedSkipped(step)
            and not self:IsStepArchaeologySkipped(step)
            and not self:IsSummonWindowFailed(step.bossIndex)
            and self:RequirementsMet(step.requires) then
            table.insert(results, step)
        end
    end
    table.sort(results, RR.StepComesBefore)
    return results
end

function RR:ComputeNextStep()
    -- Every variant numbers its steps from 1, so stale progress reads against
    -- the wrong steps.
    if self.state.progressVariantKey ~= self:ActiveVariantKey() then
        self:RestorePersistedProgress()
    end

    local prevStep = self.state.activeStep
    self.state.activeStep = nil
    if not self.currentRaid then return nil end
    local available = self:GetAvailableSteps()
    if #available > 0 then
        -- Every surface reads "no active step" as run-complete.
        if self.IsActiveRouteComplete and self:IsActiveRouteComplete() then
            self.state.activeStep = nil
            self:OnActiveStepChanged(prevStep, nil)
            return nil
        end
        local followed, waiting = self:FollowedStep(available)
        self:ApplyFollowLegs(waiting)
        local chosen = followed or available[1]
        -- An optional step yields to a later one the player's position
        -- matches. When nothing matches, it keeps the pointer.
        if chosen.optional then
            local mapID = C_Map and C_Map.GetBestMapForUnit
                and C_Map.GetBestMapForUnit("player") or nil
            local subZone = (GetSubZoneText and GetSubZoneText()) or ""
            -- Position decides the cede only while the optional boss is
            -- still ahead.
            local movedOn = self:AnyLaterStepCompleted(chosen)
            local cede = movedOn
                or (mapID and not self:StepLocationMatches(chosen, mapID, subZone))
            if cede then
                for i = 2, #available do
                    if self:StepLocationMatches(available[i], mapID, subZone) then
                        chosen = available[i]
                        break
                    end
                end
            end
        end
        self.state.activeStep = chosen
        self:OnActiveStepChanged(prevStep, chosen)
        return chosen
    end
    self:OnActiveStepChanged(prevStep, nil)
    return nil
end

-- Called when ComputeNextStep transitions to a different active step.
-- Resets step-scoped runtime state and seeds the RetroEngine for the
-- new step.
function RR:OnActiveStepChanged(prevStep, newStep)
    -- Ahead of the same-step return: a verdict can land after the step does.
    if RR.UI and RR.UI.AskCollectedSkip then RR.UI.AskCollectedSkip() end
    if RR.UI and RR.UI.AskSummonChoice then RR.UI.AskSummonChoice() end
    if RR.UI and RR.UI.AskHardMode then RR.UI.AskHardMode() end
    if prevStep == newStep then return end
    if self.state.backtraceLastCurrent then
        wipe(self.state.backtraceLastCurrent)
    end
    if self.ZoneLog then
        local prevLabel = prevStep and (prevStep.title or ("step " .. tostring(prevStep.step or prevStep.priority))) or "(none)"
        local newLabel = newStep and (newStep.title or ("step " .. tostring(newStep.step or newStep.priority))) or "(none)"
        self:ZoneLog(("OnActiveStepChanged: %s -> %s"):format(prevLabel, newLabel))
    end

    -- Leaving a boss now recorded dead ends its fight, ENCOUNTER_END or not.
    if self.state.inEncounter and prevStep and prevStep.bossIndex
        and self:IsBossKilled(prevStep.bossIndex) then
        self.state.inEncounter = false
        if self.ZoneLog then
            self:ZoneLog(("encounter freeze released: bossIndex %d recorded dead")
                :format(prevStep.bossIndex))
        end
    end

    if newStep then
        self:SeedProgress(newStep)
    end
end

-- The client's own encounter flag going false also ends the fight.
function RR:OnEncounterStateChanged(inProgress)
    if inProgress ~= false or not self.state.inEncounter then return end
    self.state.inEncounter = false
    if self.ZoneLog then
        self:ZoneLog("encounter freeze released: client reports no encounter")
    end
end

-- True when any step ordered after `step` in the active routing has its
-- boss already dead. Proof the player has moved past `step`, used by the
-- optional-step rule: an optional boss must not reclaim the pointer once
-- a later boss is down, even where their maps overlap.
function RR:AnyLaterStepCompleted(step)
    if not step then return false end
    local routing = self:GetActiveRouting()
    if not routing then return false end
    local seen = false
    for _, candidate in ipairs(routing) do
        if seen and candidate.bossIndex
            and self:IsBossKilled(candidate.bossIndex) then
            return true
        end
        if candidate == step then seen = true end
    end
    return false
end

-- True when the active routing contains any step flagged `optional`.
-- Location changes re-drive step selection only for these routes, so
-- every other raid keeps the kill-driven behavior untouched. Memoized
-- per raid and variant, which together identify a routing table.
function RR:ActiveRoutingHasOptionalStep()
    local key = tostring(self.currentRaid and self.currentRaid.instanceID)
        .. "|" .. tostring(self:ActiveVariantKey())
    if self.state.optionalStepRouteKey == key then
        return self.state.optionalStepRoutePresent == true
    end
    local present = false
    local routing = self:GetActiveRouting()
    if routing then
        for _, step in ipairs(routing) do
            if step.optional then present = true break end
        end
    end
    self.state.optionalStepRouteKey     = key
    self.state.optionalStepRoutePresent = present
    return present
end

-------------------------------------------------------------------------------
-- Progress
-------------------------------------------------------------------------------

-- Bosses killed over total, counted across our own boss list rather than
-- GetSavedInstanceInfo's numEncounters.
function RR:GetRaidProgressCounts()
    if not self.currentRaid then return 0, 0 end
    local activeBucket =
        self:FoldDifficulty(self.currentRaid, self.state.currentDifficultyID)
    local total, killed = 0, 0
    for _, boss in ipairs(self.currentRaid.bosses) do
        -- A boss the character cannot reach here -- wrong faction, or a
        -- difficulty this one does not appear at -- is left out of both
        -- halves, so a full clear reads complete. A pool member is counted
        -- through its slot instead.
        if self:BossAvailableToFaction(boss)
            and ((not activeBucket)
                 or self:BossAvailableInBucket(boss, activeBucket))
            and not self:IsPoolMember(boss.index)
            and not self:IsSpawnChoiceMember(boss.index) then
            total = total + 1
            if self:IsBossKilled(boss.index) then killed = killed + 1 end
        end
    end
    -- A spawnChoice set counts as the bosses it brings out in one run.
    local choice = self.currentRaid.spawnChoice
    if choice and #choice > 0 then
        local limit = self:GetSpawnPickLimit()
        total = total + limit
        killed = killed + math.min(limit, self:CountKilledSpawnMembers())
    end
    total = total + self:GetPoolSlotCount()
    killed = killed + self:CountCompletePoolSlots()
    return killed, total
end

-- Progress scoped to the active route, deduped by bossIndex.
function RR:GetActiveRouteProgress()
    local routing = self:GetActiveRouting()
    if not routing then return 0, 0 end
    local seen = {}
    local total, killed = 0, 0
    for _, step in ipairs(routing) do
        local bossIndex = step.bossIndex
        if bossIndex and not seen[bossIndex] then
            seen[bossIndex] = true
            total = total + 1
            if self:IsBossKilled(bossIndex) then killed = killed + 1 end
        end
    end
    return killed, total
end

-- Name of the boss the player is currently routed toward -- the active step's
-- boss. Mirrors the source GetActiveMinNote reads (state.activeStep), so the
-- bar's next-target name and its minNote always describe the same boss.
-- Returns nil when no step is active (run complete, or nothing loaded).
function RR:GetActiveTargetName()
    local step = self.state and self.state.activeStep
    if not step then return nil end
    local boss = self:GetPanelBoss(step)
    return boss and self:GetLocalizedBossName(boss) or nil
end

-- Shortest label for a boss: barLabel if set, else the shortest of its name
-- and aliases. Punctuation-stripped aliases are skipped as display candidates.
function RR:GetBossDisplayLabel(boss)
    if not boss then return nil end
    if boss.barLabel and boss.barLabel ~= "" then return RR.L[boss.barLabel] end
    -- On a non-English client the journal name differs from the authored
    -- English name; the English aliases below can't shorten a localized
    -- name, so it renders as-is.
    local localizedName = self:GetLocalizedBossName(boss)
    if localizedName ~= boss.name then return localizedName end
    local best = boss.name
    if not boss.aliases then return best end

    -- Letters and digits only, lowercased: two candidates that reduce to the
    -- same key differ solely in punctuation and casing.
    local function letters(text)
        return (text:gsub("[^%w]", ""):lower())
    end
    local function punctuated(text)
        return text:find("[^%w ]") ~= nil
    end

    for _, alias in ipairs(boss.aliases) do
        if alias and #alias < #best then
            -- Skip a punctuation-stripped twin of the name or another alias.
            local strippedTwin = false
            if not punctuated(alias) then
                local key = letters(alias)
                if letters(boss.name) == key and punctuated(boss.name) then
                    strippedTwin = true
                else
                    for _, other in ipairs(boss.aliases) do
                        if other ~= alias and letters(other) == key
                            and punctuated(other) then
                            strippedTwin = true
                            break
                        end
                    end
                end
            end
            if not strippedTwin then best = alias end
        end
    end
    return best
end

-- Display label of the boss the player is currently routed toward. Same boss
-- as GetActiveTargetName (reads state.activeStep), but returns the shortest
-- label rather than the full name, for the space-constrained minimized bar.
function RR:GetActiveTargetLabel()
    local step = self.state and self.state.activeStep
    if not step then return nil end
    local boss = self:GetPanelBoss(step)
    return self:GetBossDisplayLabel(boss)
end

-- (pos, total) for the active step within the route's kill order.
function RR:GetActiveTargetPosition()
    local step = self.state and self.state.activeStep
    if not step then return nil end
    local order = self:GetRouteBossOrder()
    local total = #order
    if total == 0 then return nil end
    for pos, boss in ipairs(order) do
        if boss.index == step.bossIndex then
            return pos, total
        end
    end
    return nil
end

-- The raid's bosses in the order navigation will direct the player to kill
-- them. Re-simulates ComputeNextStep's rule; mutates no state.
function RR:GetRouteBossOrder()
    local order = {}
    local steps = self:GetActiveRouting()
    if not steps then return order end
    local placed = {}   -- bossIndex -> true once emitted (simulated kill)

    local function reqMet(step)
        if not step.requires then return true end
        for _, req in ipairs(step.requires) do
            if not placed[req] then return false end
        end
        return true
    end

    for _ = 1, #steps do
        local best, bestKey, bestStep, bestIdx
        for i, step in ipairs(steps) do
            if not placed[step.bossIndex] and reqMet(step) then
                local key = step.priority or step.step or 999
                local st  = step.step or 999
                if not best
                    or key < bestKey
                    or (key == bestKey and st < bestStep)
                    or (key == bestKey and st == bestStep and i < bestIdx) then
                    best, bestKey, bestStep, bestIdx = step, key, st, i
                end
            end
        end
        if not best then break end   -- unsatisfiable requires; stop cleanly
        local boss = self:GetBossByIndex(best.bossIndex)
        if boss then table.insert(order, boss) end
        placed[best.bossIndex] = true
    end
    return order
end

-- Checklist rows: `cell` is the bracket state ("killed", "active",
-- "pulsing", "pending", "locked", "caution"), `text` the colored name and
-- tags, `note` an advisory for the hover.
function RR:GetProgressRows()
    local rows = {}
    if not self.currentRaid then return rows end

    -- A holiday boss queue lists the holiday boss alone.
    local holidayBoss = self:GetHolidayBoss()
    if holidayBoss then
        local name = self:GetLocalizedBossName(holidayBoss)
        if self.state.bossesKilled[holidayBoss.index] then
            rows[1] = { cell = "killed", text = ("|cff00ff00%s|r"):format(name) }
        elseif self:IsBossKillUntracked(holidayBoss) then
            rows[1] = { cell = "caution", text = ("|cff9d9d9d%s|r"):format(name) }
        else
            rows[1] = { cell = "active", text = ("|cffffff00%s|r"):format(name) }
        end
        return rows
    end

    -- Two orderings. "rr" lists bosses in the order navigation directs
    -- the player to kill them (GetRouteBossOrder, which simulates the
    -- picker) so the list fills top-down as bosses fall. "ej" keeps the
    -- in-game Encounter Journal order. Default is "rr".
    local order
    if self:GetSetting("bossOrderMode", "rr") == "ej" or not self:GetActiveRouting() then
        order = self.currentRaid.bosses
    else
        order = self:GetRouteBossOrder()
        -- A boss the active route never directs the player to still exists,
        -- still drops loot and can still be killed, so it belongs on the
        -- checklist: routed bosses lead, the rest follow in journal order.
        -- Without this a partially routed instance shows only its routed
        -- bosses -- one authored step renders a one-boss list.
        local routed = {}
        for _, boss in ipairs(order) do
            routed[boss.index] = true
        end
        for _, boss in ipairs(self.currentRaid.bosses) do
            if not routed[boss.index] then
                table.insert(order, boss)
            end
        end
    end

    -- An LFR wing lists its own bosses only.
    local wing = self:GetActiveWing()
    if wing and wing.bosses then
        local inWing, wingOrder = {}, {}
        for _, bossIndex in ipairs(wing.bosses) do inWing[bossIndex] = true end
        for _, boss in ipairs(order) do
            if inWing[boss.index] then wingOrder[#wingOrder + 1] = boss end
        end
        order = wingOrder
    end

    -- A boss unavailable here renders grayed and uncounted, not hidden.
    local activeBucket = self:FoldDifficulty(self.currentRaid, self.state.currentDifficultyID)
    local BUCKET_NAME  = { [14] = RR.L["Normal"], [15] = RR.L["Heroic"], [16] = RR.L["Mythic"], [17] = RR.L["LFR"] }

    -- A pool instance lists its slots, not its roster: the run fills two
    -- slots from six prisoners, and six rows would leave four pending after
    -- a full clear. Slots lead the list because they fall first; the arrow
    -- sits on the first open slot until every slot is filled.
    local poolActiveSlot
    for slotIndex = 1, self:GetPoolSlotCount() do
        local slot = self:GetPoolSlotState(slotIndex)
        local label = self:GetPoolSlotLabel(slotIndex)
        local named = slot.member or slot.announced
        local memberBoss = named and self:GetBossByIndex(named)
        if memberBoss then
            label = label .. ": " .. self:GetLocalizedBossName(memberBoss)
        end
        if slot.complete then
            table.insert(rows, { cell = "killed",
                text = ("|cff00ff00%s|r"):format(label) })
        elseif not poolActiveSlot and self.state.activeStep then
            poolActiveSlot = slotIndex
            table.insert(rows, { cell = "active",
                text = ("|cffffff00%s|r"):format(label) })
        else
            table.insert(rows, { cell = "pending",
                text = ("|cff9d9d9d%s|r"):format(label) })
        end
    end

    local listed = {}
    for _, boss in ipairs(order) do
        if not self:IsPoolMember(boss.index) then
            listed[#listed + 1] = boss
        end
    end

    -- A summon piece holding the arrow takes it off the route's boss row.
    local pieceHoldsArrow = false
    for _, boss in ipairs(self.currentRaid.bosses or {}) do
        local progress = self:SummonPieceProgress(boss)
        if progress and progress.arrow then pieceHoldsArrow = true end
    end

    local function bossRow(boss)
        local displayName = self:GetLocalizedBossName(boss)
        -- Optional bosses carry a tag in every state, so the list reads the
        -- same before, during and after the choice is made. Once bypassed it
        -- turns magenta and reads "(skipped)", tying the row back to the
        -- magenta control that did it. Appended AFTER the name's closing |r
        -- -- color codes do not nest.
        local optionalTag = ""
        -- A boss whose death the server never reports takes the caution
        -- glyph in the STATE BRACKET, where the check or the arrow would
        -- go: the bracket is what says how the row stands, and for this
        -- boss the honest answer is that the panel cannot know. It is not
        -- "restricted" -- the player can walk in and kill it -- so it
        -- takes no lock and no difficulty tag.
        local killUntracked = self:IsBossKillUntracked(boss)
        if self:IsBossSkipped(boss.index) then
            optionalTag = " |cffF259C7" .. RR.L["(skipped)"] .. "|r"
        elseif self:IsBossOptional(boss.index) then
            optionalTag = " |cff808080" .. RR.L["(optional)"] .. "|r"
        elseif self:IsBossLeftAliveByRoute(boss.index)
            and not self.state.bossesKilled[boss.index] then
            optionalTag = " |cffff8000" .. RR.L["(leave alive)"] .. "|r"
        end
        -- Already looted on this lockout: alive again, and drops nothing.
        if self:IsBossAlreadyLooted(boss) then
            optionalTag = optionalTag .. " |cff808080" .. RR.L["(looted)"] .. "|r"
        end
        local wrongFaction   = not self:BossAvailableToFaction(boss)
        local restrictedHere = wrongFaction or (activeBucket
            and not self:BossAvailableInBucket(boss, activeBucket))

        local row
        if restrictedHere then
            -- Both reasons mean the same thing on the row: this boss cannot
            -- be engaged here. Only the tag says which.
            local tag
            if wrongFaction then
                -- The client's own faction name, so the tag carries no
                -- locale entry of its own.
                local factionName = (boss.faction == "Horde")
                    and FACTION_HORDE or FACTION_ALLIANCE
                tag = (" |cff808080(%s %s)|r")
                    :format(factionName or boss.faction, RR.L["only"])
            else
                -- Tagged with the difficulty it needs. Timewalking is left
                -- out: it is a queue, not a difficulty the player can pick.
                local allowed = boss.availableDifficulties or {}
                local names = {}
                for _, b in ipairs(allowed) do
                    if b ~= 24 and b ~= 33 then
                        names[#names + 1] = BUCKET_NAME[b] or tostring(b)
                    end
                end
                tag = (#names > 0)
                    and (" |cff808080(" .. table.concat(names, "/")
                         .. " " .. RR.L["only"] .. ")|r")
                    or ""
            end
            -- Name in the same gray as a pending row; only the cell and the
            -- tag say why it cannot be engaged here.
            row = { cell = "locked", text = ("|cff9d9d9d%s|r%s%s"):format(
                displayName, tag, optionalTag) }
        elseif killUntracked then
            -- Untracked: the caution glyph in the cell, the name gray like a
            -- pending row.
            row = { cell = "caution", text = ("|cff9d9d9d%s|r%s"):format(
                displayName, optionalTag) }
            if boss.killUntrackedNote then
                row.note = RR.L[boss.killUntrackedNote]
            end
        elseif self.state.bossesKilled[boss.index]
            and self:IsBossLeftAliveByRoute(boss.index) then
            -- Killed against the route: a red X, not a check.
            row = { cell = "notDone", text = ("|cffff3333%s|r%s"):format(
                displayName, optionalTag) }
        elseif self.state.bossesKilled[boss.index] then
            row = { cell = "killed", text = ("|cff00ff00%s|r%s"):format(
                displayName, optionalTag) }
        elseif self:IsBossPassedByRoute(boss.index) then
            -- Left alive and behind the player: a check, the name unkilled.
            row = { cell = "killed", text = ("|cff9d9d9d%s|r |cff00ff00%s|r"):format(
                displayName, RR.L["(left alive)"]) }
        elseif self:IsBossCollectedSkipped(boss.index) then
            -- Left out because the character has everything from it: a
            -- pending-looking row that says why the route passed it.
            row = { cell = "pending", text = ("|cff9d9d9d%s|r |cff4f8f4f%s|r"):format(
                displayName, RR.L["(ignored: fully collected)"]) }
        elseif self:IsBossArchaeologySkipped(boss.index) then
            -- Left out because the character cannot summon it.
            row = { cell = "pending", text = ("|cff9d9d9d%s|r |cff808080%s|r"):format(
                displayName, RR.L["(ignored: missing Archaeology)"]) }
        elseif self.state.activeStep
            and self.state.activeStep.bossIndex == boss.index
            and not poolActiveSlot and not pieceHoldsArrow then
            row = { cell = "active", text = ("|cffffff00%s|r%s"):format(
                displayName, optionalTag) }
        else
            row = { cell = "pending", text = ("|cff9d9d9d%s|r%s"):format(
                displayName, optionalTag) }
        end
        -- A summon against a clock: the time left to start it, then the
        -- buff's time once it is under way, or Failed. Both count to a
        -- kept end time, so combat hiding the buff leaves the clock running.
        -- A boss the route leaves out keeps it, in case the player changes their mind.
        local windowState, windowValue = self:SummonWindowState(boss)
        if windowState == "failed" then
            row.text = row.text .. " |cffff3333" .. RR.L["Failed"] .. "|r"
            -- Nothing dead yet, so nothing saved: a reset brings a fresh try.
            if next(self.state.bossesKilled or {}) == nil then
                row.text = row.text .. " |cff808080" .. RR.L["(reset dungeon to retry)"] .. "|r"
            end
        elseif windowState then
            row.countdown = { deadline = windowValue, seconds = math.ceil(windowValue - time()) }
        end
        if row.cell == "active" then
            -- Drawn small after the name.
            local countText, stepText = self:RowCountText(boss), self:HardModeStepText(boss)
            row.tail = countText and stepText and countText .. "  " .. stepText
                or countText or stepText
        end
        if (row.cell == "active" or row.cell == "killed") and self:HardModeStepDone(boss) then
            row.hardModeDone = true
        end
        return row
    end

    -- A spawnChoice set reads as one heading carrying the set's state and
    -- any reason the route passed it, with its bosses indented beneath.
    local choice = self.currentRaid.spawnChoice
    local function appendSet()
        local label = RR.L[choice.label or "Boss"]
        local first = choice[1]
        local setDone = self:CountKilledSpawnMembers() >= self:GetSpawnPickLimit()
        local anyReachable, activeMember = false, false
        for _, memberIndex in ipairs(choice) do
            if self:BossReachableHere(memberIndex) then anyReachable = true end
            if self.state.activeStep
                and self.state.activeStep.bossIndex == memberIndex then
                activeMember = true
            end
        end
        local optionalTag = ""
        if self:IsBossSkipped(first) then
            optionalTag = " |cffF259C7" .. RR.L["(skipped)"] .. "|r"
        elseif self:IsBossOptional(first) then
            optionalTag = " |cff808080" .. RR.L["(optional)"] .. "|r"
        end

        local heading, ignored
        if setDone then
            heading = { cell = "killed", text = ("|cff00ff00%s|r%s"):format(
                label, optionalTag) }
        elseif not anyReachable then
            heading = { cell = "locked", text = ("|cff9d9d9d%s|r%s"):format(
                label, optionalTag) }
        elseif self:IsBossArchaeologySkipped(first) then
            ignored = true
            heading = { cell = "pending", text = ("|cff9d9d9d%s|r |cff808080%s|r"):format(
                label, RR.L["(ignored: missing Archaeology)"]) }
        elseif self:IsBossCollectedSkipped(first) then
            ignored = true
            heading = { cell = "pending", text = ("|cff9d9d9d%s|r |cff4f8f4f%s|r"):format(
                label, RR.L["(ignored: fully collected)"]) }
        elseif self:IsSpawnChoicePending() and not poolActiveSlot then
            -- Any member could be next: the heading pulses until the spawn
            -- is named, once no pool slot holds the arrow.
            heading = { cell = "pulsing", text = ("|cffffff00%s|r%s"):format(
                label, optionalTag) }
        elseif activeMember and not poolActiveSlot then
            heading = { cell = "active", text = ("|cffffff00%s|r%s"):format(
                label, optionalTag) }
        else
            heading = { cell = "pending", text = ("|cff9d9d9d%s|r%s"):format(
                label, optionalTag) }
        end
        table.insert(rows, heading)
        -- A set the route passes by stands as its heading alone.
        if ignored then return end

        -- Each member shows only its own state: a check once killed, a lock
        -- once every spawn is known; a name repeating the heading drops it.
        for _, memberIndex in ipairs(choice) do
            local member = self:GetBossByIndex(memberIndex)
            if member then
                local name = self:GetLocalizedBossName(member) or member.name or ""
                name = self:SpawnChoiceShortName(name) or name
                local cell, color = "pending", "9d9d9d"
                if self:IsBossUnavailableThisRun(memberIndex) then
                    cell = "locked"
                elseif self:IsSpawnPicked(memberIndex) and self:IsBossKilled(memberIndex) then
                    cell, color = "killed", "00ff00"
                end
                table.insert(rows, { cell = cell, indentSpaces = 4,
                    text = ("|cff%s%s|r"):format(color, name) })
            end
        end
    end

    local setShown = false
    for _, boss in ipairs(listed) do
        if choice and self:IsSpawnChoiceMember(boss.index) then
            if not setShown then
                setShown = true
                appendSet()
            end
        else
            table.insert(rows, bossRow(boss))
            for _, pieceRow in ipairs(self:SummonPieceRows(boss) or {}) do
                table.insert(rows, pieceRow)
            end
        end
    end
    return rows
end

-------------------------------------------------------------------------------
-- Segment / map helpers
-------------------------------------------------------------------------------

function RR:GetPlayerMapPosition()
    if C_Map and C_Map.GetBestMapForUnit then
        local mapID = C_Map.GetBestMapForUnit("player")
        if mapID then
            local pos = C_Map.GetPlayerMapPosition(mapID, "player")
            if pos then return mapID, pos.x, pos.y end
        end
    end
    return nil, nil, nil
end

function RR:GetStepMaps(step)
    step = step or self.state.activeStep
    local maps = {}
    if not step then return maps end
    if step.segments then
        for _, seg in ipairs(step.segments) do
            local segMapID = seg.when and seg.when.mapID
            if segMapID then maps[segMapID] = true end
        end
    elseif step.mapID then
        maps[step.mapID] = true
    end
    return maps
end

function RR:GetFirstIncompleteSegment(step)
    if not step or not step.segments then return nil end
    local stepIndex = step.step or step.priority or 0
    local progress = self:GetProgress(stepIndex)
    return step.segments[progress] or step.segments[1]
end

function RR:ShowCurrentMapForStep()
    if not WorldMapFrame then return end
    local step = self.state.activeStep
    -- No active routing step (idle, run-complete, or out in the world):
    -- just open the world map to wherever the player currently is.
    if not step then
        if not WorldMapFrame:IsShown() then ToggleWorldMap() end
        return
    end
    local currentMapID = WorldMapFrame.GetMapID and WorldMapFrame:GetMapID()
    local stepMaps     = self:GetStepMaps(step)
    local activeSeg    = self:GetFirstIncompleteSegment(step)
    local activeSegMapID = activeSeg and activeSeg.when and activeSeg.when.mapID
    local targetMapID  =
        (currentMapID and stepMaps[currentMapID] and currentMapID)
        or activeSegMapID
        or step.mapID
    if not targetMapID then return end
    if not WorldMapFrame:IsShown() then ToggleWorldMap() end
    C_Timer.After(0, function()
        WorldMapFrame:SetMapID(targetMapID)
        if RetroRunsMapOverlay then RetroRunsMapOverlay:Refresh() end
    end)
end

-------------------------------------------------------------------------------
-- Summon windows
-------------------------------------------------------------------------------
-- A boss summoned against a clock (Return to Karazhan's Nightbane) carries a
-- `summonWindow`: a line opens it, a line fails it, a line starts the summon.
-- The run record keeps all three so a reload keeps the count.
function RR:DetectSummonWindow(sender, text)
    local raid = self.currentRaid
    if not (raid and raid.bosses and self.DialogHeard) then return end
    local heard = { npc = sender, text = text }
    for _, boss in ipairs(raid.bosses) do
        local window = boss.summonWindow
        if window then
            local opened = window.opens and self.DialogHeard(window.opens.dialog, heard)
            local failed = window.fails and self.DialogHeard(window.fails.dialog, heard)
            local summoned = window.summoned and self.DialogHeard(window.summoned.dialog, heard)
            local run = (opened or failed or summoned) and self.RunHistory
                and self.RunHistory.CurrentRun(true)
            if run then
                run.summonWindows = run.summonWindows or {}
                local entry = run.summonWindows[boss.index] or {}
                if opened and not entry.openedAt then entry.openedAt = time() end
                if failed then entry.failed = true end
                if summoned then entry.summoned = true end
                run.summonWindows[boss.index] = entry
                self:ZoneLog(("summonWindow: boss %d %s"):format(boss.index,
                    failed and "failed" or summoned and "summoned" or "opened"))
                -- A failed window takes the boss's step off the route.
                if failed and self.ComputeNextStep then self:ComputeNextStep() end
                if self.UI and self.UI.Update then self.UI.Update() end
            end
        end
    end
end

-- "failed" once the attempt is lost; "buff" with the time() the buff on the
-- player runs out; "open" with the window's end while it runs before the
-- first click; nil otherwise: never opened, summoned, or the boss dead.
function RR:SummonWindowState(boss)
    local window = boss and boss.summonWindow
    if not window or self:IsBossKilled(boss.index) then return nil end
    local run = self.RunHistory and self.RunHistory.CurrentRun(false)
    local entry = run and run.summonWindows and run.summonWindows[boss.index]
    if not entry or entry.summoned then return nil end
    if entry.failed then return "failed" end
    local now = time()
    if entry.buffEnds then
        if now < entry.buffEnds then return "buff", entry.buffEnds end
        return nil
    end
    local deadline = entry.openedAt and not entry.stacks and entry.openedAt + window.seconds
    if deadline and now < deadline then return "open", deadline end
    return nil
end

-- True once a boss's summon window failed this run: its step leaves the
-- route and the markers that serve it hide.
function RR:IsSummonWindowFailed(bossIndex)
    return self:SummonWindowState(self:GetBossByIndex(bossIndex)) == "failed"
end

-- The summoned boss to ask about as the run starts, or nil: an optional
-- one offered at this difficulty, not yet answered, put off this visit,
-- skipped, dead or lost.
function RR:SummonChoiceQuestion()
    local raid = self.currentRaid
    if not (raid and raid.bosses and self.state.currentDifficultyID) then return nil end
    if self.state.loadedRaidKey ~= self:GetRaidContextKey() then return nil end
    for _, boss in ipairs(raid.bosses) do
        local index = boss.index
        if boss.summonWindow and self:IsBossOptional(index)
            and self:BossReachableHere(index)
            and not self:IsBossKilled(index) and not self:IsBossSkipped(index)
            and not self:CollectedSkipAnswer(index)
            and not (self.state.summonChoiceLater and self.state.summonChoiceLater[index])
            and not self:IsSummonWindowFailed(index) then
            return index
        end
    end
    return nil
end

-- KILL keeps the boss on the route even with nothing left to collect; SKIP
-- leaves him out for the lockout before the route reaches him; "later" (the
-- [X] or Esc) answers nothing and stops asking until the next arrival, with
-- him on the route meanwhile.
function RR:AnswerSummonChoice(bossIndex, answer)
    self:ZoneLog(("summon choice: boss %d %s"):format(bossIndex, tostring(answer)))
    if answer == "skip" then
        self:SetBossSkipped(bossIndex, true, true)
    elseif answer == "later" then
        self.state.summonChoiceLater = self.state.summonChoiceLater or {}
        self.state.summonChoiceLater[bossIndex] = true
    else
        self:SetCollectedSkipAnswer(bossIndex, "kill")
        self:ComputeNextStep()
    end
end

-- Stacks of one of the player's buffs, or nil when it is not up or the
-- client hides the count. A buff up with no count reads as one stack.
function RR:PlayerAuraStacks(spellID)
    if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return nil end
    local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
    if not ok or type(aura) ~= "table" then return nil end
    local stacks = aura.applications
    if issecretvalue and issecretvalue(stacks) then return nil end
    if type(stacks) ~= "number" then return nil end
    return math.max(stacks, 1)
end

-- How long both summon buffs must stay off, out of combat, before the
-- attempt counts as lost; a reload or loading screen can hide them briefly.
local SUMMON_BUFF_GONE_SECONDS = 10

-- On a player aura change and once a second: keeps the most Echo stacks
-- reached and when the buff on now runs out on the run record, and ends the
-- attempt once both buffs stay off. True when the row or markers must follow.
function RR:SummonAuraChanged()
    local raid = self.currentRaid
    if not (raid and raid.bosses and self.PlayerHasAura) then return false end
    self.state.summonAuraUp = self.state.summonAuraUp or {}
    self.state.summonBuffGoneSince = self.state.summonBuffGoneSince or {}
    local changed = false
    for _, boss in ipairs(raid.bosses) do
        local window = boss.summonWindow
        local spellID = window and window.aura
        if spellID then
            local echoUp = self:PlayerHasAura(spellID) == true
            local readyUp = window.readyAura ~= nil and self:PlayerHasAura(window.readyAura) == true
            local up = echoUp or readyUp
            if up ~= (self.state.summonAuraUp[spellID] == true) then
                self.state.summonAuraUp[spellID] = up
                changed = true
            end
            local stacks = echoUp and self:PlayerAuraStacks(spellID) or nil
            local secondsLeft = up and self.UI and self.UI.PlayerAuraSecondsLeft
                and self.UI.PlayerAuraSecondsLeft(readyUp and window.readyAura or spellID)
            local ends = secondsLeft and time() + secondsLeft or nil
            local worthKeeping = (stacks or ends or readyUp) and true or false
            local run = self.RunHistory and self.RunHistory.CurrentRun(worthKeeping)
            local entry = run and run.summonWindows and run.summonWindows[boss.index]
            if run and worthKeeping then
                run.summonWindows = run.summonWindows or {}
                entry = entry or {}
                run.summonWindows[boss.index] = entry
                if stacks and stacks > (entry.stacks or 0) then
                    entry.stacks = stacks
                    changed = true
                end
                -- The ready buff means the last piece is in.
                if readyUp and not entry.ready then
                    entry.ready = true
                    changed = true
                end
                -- A second either way is the read's rounding, not new time.
                if ends and math.abs(ends - (entry.buffEnds or 0)) > 1 then
                    entry.buffEnds = ends
                    changed = true
                end
            end
            if up then
                self.state.summonBuffGoneSince[boss.index] = nil
            elseif self:SummonBuffLost(boss, entry) then
                changed = true
            end
        end
    end
    return changed
end

-- With neither summon buff on: once a buff was on (or the window ran out
-- with none), and they stay off for SUMMON_BUFF_GONE_SECONDS while the
-- client can see them, the attempt is marked failed. True when it was.
function RR:SummonBuffLost(boss, entry)
    local goneSince = self.state.summonBuffGoneSince
    local now = time()
    local windowOver = entry and entry.openedAt
        and now >= entry.openedAt + boss.summonWindow.seconds
    local hadBuff = entry and (entry.stacks or entry.buffEnds)
    -- Judged only where buffs read true: out of combat and encounters, alive.
    local visible = not (InCombatLockdown and InCombatLockdown())
        and not (IsEncounterInProgress and IsEncounterInProgress())
        and not (UnitIsDeadOrGhost and UnitIsDeadOrGhost("player"))
    if not (entry and visible and (hadBuff or windowOver))
        or entry.failed or entry.summoned or self:IsBossKilled(boss.index) then
        goneSince[boss.index] = nil
        return false
    end
    goneSince[boss.index] = goneSince[boss.index] or now
    if now - goneSince[boss.index] < SUMMON_BUFF_GONE_SECONDS then return false end
    goneSince[boss.index] = nil
    entry.failed = true
    self:ZoneLog(("summonWindow: boss %d failed (%s)"):format(boss.index,
        hadBuff and "buff gone" or "window ran out"))
    if self.ComputeNextStep then self:ComputeNextStep() end
    return true
end

-- True once a summon marker's turn has come: it is the first, or the buff
-- has reached the stacks of the one before it.
function RR:IsSummonMarkerReached(poi)
    if not (poi and poi.summonFor and poi.summonOrder) or poi.summonOrder <= 1 then
        return true
    end
    return self:IsSummonMarkerDone({ summonFor = poi.summonFor, summonOrder = poi.summonOrder - 1 })
end

-- True once a summon marker's turn has passed: the summon's buff has
-- reached the marker's `summonOrder` stacks this run.
function RR:IsSummonMarkerDone(poi)
    if not (poi and poi.summonFor and poi.summonOrder) then return false end
    local run = self.RunHistory and self.RunHistory.CurrentRun(false)
    local entry = run and run.summonWindows and run.summonWindows[poi.summonFor]
    return entry ~= nil and (entry.stacks or 0) >= poi.summonOrder
end

-- Where a summon's pieces stand (Nightbane's Soul Fragments): how many are
-- clicked, the one to click now while the window or buff runs, and whether
-- the route has gone past it. Nil while the boss is off the route.
function RR:SummonPieceProgress(boss)
    local pieces = boss and boss.summonWindow and boss.summonWindow.pieces
    if not pieces or self:IsBossKilled(boss.index) or self:IsBossBypassed(boss.index) then
        return nil
    end
    local run = self.RunHistory and self.RunHistory.CurrentRun(false)
    local entry = run and run.summonWindows and run.summonWindows[boss.index]
    if entry and entry.summoned then return nil end
    local collected = entry and (entry.ready and pieces.count or entry.stacks) or 0
    collected = math.min(collected, pieces.count)
    local current = nil
    if collected < pieces.count and self:SummonWindowState(boss) then
        current = collected + 1
    end
    local passedBy = current and pieces.passedAfter and pieces.passedAfter[current]
    local passed = passedBy ~= nil and self:IsBossKilled(passedBy)
    -- The arrow is the piece's while the route is on its leg (the step of the
    -- boss that passes it, the summoned boss's own for the last), or once passed.
    local legBoss = passedBy or boss.index
    local step = self.state.activeStep
    local onLeg = current ~= nil and step ~= nil and step.bossIndex == legBoss
    return { pieces = pieces, collected = collected, current = current,
             passed = passed, arrow = current ~= nil and (passed or onLeg) }
end

-- A summoned boss's rows under him in Boss Progress, one per piece: a check
-- once clicked, the arrow on the one the route is on, "Go back" once passed.
function RR:SummonPieceRows(boss)
    local progress = self:SummonPieceProgress(boss)
    if not progress then return nil end
    local rows = {}
    for index = 1, progress.pieces.count do
        local label = RR.L[progress.pieces.label]:format(index)
        local row
        if index <= progress.collected then
            row = { cell = "killed", text = ("|cff00ff00%s|r"):format(label) }
        elseif index == progress.current and progress.arrow then
            row = { cell = "active", text = ("|cffffff00%s|r"):format(label) }
            if progress.passed then
                row.text = row.text .. " |cffff8000" .. RR.L["Go back"] .. "|r"
            end
        else
            row = { cell = "pending", text = ("|cff9d9d9d%s|r"):format(label) }
        end
        row.indentSpaces = 4
        rows[#rows + 1] = row
    end
    return rows
end

-- The reminder under the route note while the route has gone past the piece
-- to click now, or nil.
function RR:SummonPieceReminder()
    for _, boss in ipairs(self.currentRaid and self.currentRaid.bosses or {}) do
        local progress = self:SummonPieceProgress(boss)
        if progress and progress.passed and progress.pieces.reminder then
            return RR.L[progress.pieces.reminder]:format(progress.current)
        end
    end
    return nil
end

-------------------------------------------------------------------------------
-- Row counters
-------------------------------------------------------------------------------
-- A boss's `rowCount = { label, total, dialog }` counts how often its lines
-- are heard and shows the count after his name in Boss Progress while he is
-- the active boss. Kept on the run record.

function RR:DetectRowCount(sender, text)
    local raid = self.currentRaid
    if not (raid and raid.bosses and self.DialogHeard) then return end
    local heard = { npc = sender, text = text }
    for _, boss in ipairs(raid.bosses) do
        local counter = boss.rowCount
        if counter and not self:IsBossKilled(boss.index)
            and self.DialogHeard(counter.dialog, heard) then
            local run = self.RunHistory and self.RunHistory.CurrentRun(true)
            if run then
                run.rowCounts = run.rowCounts or {}
                local count = math.min((run.rowCounts[boss.index] or 0) + 1, counter.total)
                run.rowCounts[boss.index] = count
                self:ZoneLog(("rowCount: boss %d at %d/%d"):format(boss.index, count, counter.total))
                if self.RefreshAll then self:RefreshAll() end
            end
        end
    end
end

-- "Label 1/3" in brand blue, or nil without a counter.
function RR:RowCountText(boss)
    local counter = boss.rowCount
    if not counter then return nil end
    local run = self.RunHistory and self.RunHistory.CurrentRun(false)
    local count = run and run.rowCounts and run.rowCounts[boss.index] or 0
    return ("|cff4dccff%s %d/%d|r"):format(RR.L[counter.label], count, counter.total)
end

-------------------------------------------------------------------------------
-- Following a flying boss
-------------------------------------------------------------------------------
-- A raid's `followVehicle` names bosses whose order a flying one decides at
-- one difficulty: the route goes to the boss its moving map icon is over, or
-- the one `announces` says it is headed for. A step's
-- `segmentsAfter[bossIndex]` is the way there from the boss killed last (0 at
-- the start); `segments` is the usual way. `hardModeSegments` replaces it
-- while no hard mode step was missed.

local FOLLOW_REACH_YARDS    = 60    -- it circles a boss's spot 45 yards out
local FOLLOW_SETTLE_SECONDS = 15    -- and stays this long, unlike one flying past
local FOLLOW_WAIT_SECONDS   = 120   -- then the usual order takes over
local FOLLOW_LOOK_SECONDS   = 10    -- how long the icon gets to appear on arrival

local function IsFollowBoss(spec, bossIndex)
    return spec.spots[bossIndex] ~= nil
end

function RR:HardModeSpec()
    local spec = self.currentRaid and self.currentRaid.followVehicle
    if not spec or self:FoldDifficulty(self.currentRaid, self.state.currentDifficultyID)
        ~= spec.difficulty then
        return nil
    end
    return spec
end

-- The run's answer to the hard mode question: "normal", "hard" or nil.
function RR:HardModeAnswer()
    local run = self.RunHistory and self.RunHistory.CurrentRun(false)
    return run and run.hardModeAnswer
end

-- The same, unless the player chose the normal route for this run.
function RR:FollowSpec()
    local spec = self:HardModeSpec()
    if spec and self:HardModeAnswer() == "normal" then return nil end
    return spec
end

-- True while the run waits to hear whether to do its hard mode: not answered or
-- put off yet, and none of the followed bosses dead.
function RR:HardModeQuestion()
    local spec = self:HardModeSpec()
    if not spec or self.state.testMode or self.state.inEncounter or self.state.hardModeLater
        or self:HardModeAnswer()
        or self.state.loadedRaidKey ~= self:GetRaidContextKey() then
        return false
    end
    for bossIndex in pairs(spec.spots) do
        if self:IsBossKilled(bossIndex) then return false end
    end
    return true
end

-- "normal" or "hard" holds for the run; "later" (the [X] or Esc) keeps hard mode
-- on and asks again on the next arrival.
function RR:AnswerHardMode(answer)
    self:ZoneLog("hard mode: answered " .. tostring(answer))
    local run = answer ~= "later" and self.RunHistory and self.RunHistory.CurrentRun(true)
    if run then
        run.hardModeAnswer = answer
    else
        self.state.hardModeLater = true
    end
    self:ComputeNextStep()
end

-- The boss the icon is over, 0 while it is over none, nil without an icon.
local function BossUnderIcon(spec)
    local vehicles = C_PvP and C_PvP.GetBattlefieldVehicles
        and C_PvP.GetBattlefieldVehicles(spec.mapID)
    for _, vehicle in ipairs(vehicles or {}) do
        local x, y = vehicle.x, vehicle.y
        if x and y and not IsSecret(x) and not IsSecret(y) then
            for bossIndex, spot in pairs(spec.spots) do
                local across = (x - spot[1]) * spec.mapYards[1]
                local down = (y - spot[2]) * spec.mapYards[2]
                if math.sqrt(across * across + down * down) <= FOLLOW_REACH_YARDS then
                    return bossIndex
                end
            end
            return 0
        end
    end
    return nil
end

-- True on arrival while the icon that picks between the bosses left has yet to show.
function RR:IsDetectingFollow()
    local spec, follow = self:FollowSpec(), self.state.follow
    if not spec or self.state.inEncounter or (follow and follow.looked)
        or self.state.loadedRaidKey ~= self:GetRaidContextKey()
        or not self:IsHardModeOn() then
        return false
    end
    local openCount = 0
    for bossIndex in pairs(spec.spots) do
        if not self:IsBossKilled(bossIndex) then openCount = openCount + 1 end
    end
    return openCount > 1
end

-- Reads the icon once a second and re-picks the step when its boss changes.
function RR:FollowTick()
    local spec = self:FollowSpec()
    if not spec or self.state.inEncounter then return end
    local now = GetTime()
    local follow = self.state.follow or {}
    self.state.follow = follow

    local under = BossUnderIcon(spec)
    follow.lookSince = follow.lookSince or now
    if under or now - follow.lookSince >= FOLLOW_LOOK_SECONDS then follow.looked = true end
    if under then
        follow.seenAt = now
    elseif follow.seenAt and now - follow.seenAt < FOLLOW_SETTLE_SECONDS then
        return
    end
    if under ~= follow.under then follow.under, follow.since = under, now end

    -- Where it said it is headed outranks where it is. On arrival the first
    -- look counts at once.
    local run = self.RunHistory and self.RunHistory.CurrentRun(false)
    local arriving = not follow.boss and not (run and run.killOrder)
    if run and run.followBoss then
        follow.boss = run.followBoss
    elseif under and under > 0 and not self:IsBossKilled(under)
        and (arriving or now - follow.since >= FOLLOW_SETTLE_SECONDS) then
        follow.boss = under
    end
    if follow.waitSince and now - follow.waitSince >= FOLLOW_WAIT_SECONDS then
        follow.gaveUp = true
    end

    local key = ("%s:%s:%s:%s"):format(tostring(follow.boss), tostring(under ~= nil),
        tostring(follow.gaveUp), tostring(follow.looked))
    if key ~= follow.key then
        follow.key = key
        self:ZoneLog(("follow: over boss %s, icon %s%s"):format(tostring(follow.boss),
            under and "seen" or "not seen", follow.gaveUp and ", done waiting" or ""))
        self:ComputeNextStep()
        if self.RefreshAll then self:RefreshAll() end
    end
end

-- A line naming where the flying boss is headed, heard outside a fight.
function RR:DetectFollowLine(sender, text)
    local spec = self:FollowSpec()
    if not spec or not spec.announces or not self.DialogHeard then return end
    for bossIndex, line in pairs(spec.announces) do
        if not self:IsBossKilled(bossIndex)
            and self.DialogHeard(line.dialog, { npc = sender, text = text }) then
            local run = self.RunHistory and self.RunHistory.CurrentRun(true)
            if not run then return end
            run.followBoss = bossIndex
            self:FollowTick()
            return
        end
    end
end

-- True at the followed difficulty until a boss dies with his hard mode step undone.
function RR:IsHardModeOn()
    if not self:FollowSpec() then return false end
    for _, boss in ipairs(self.currentRaid.bosses) do
        if self:HardModeStepDone(boss) == false then return false end
    end
    return true
end

-- The words to add under the note while the boss the route is on does not have
-- the icon over him yet, or nil.
function RR:FollowReminder()
    local spec, follow = self:FollowSpec(), self.state.follow
    local step = self.state.activeStep
    if not spec or not spec.reminder or not follow or not follow.under or not step
        or not IsFollowBoss(spec, step.bossIndex) or follow.under == step.bossIndex
        or not self:IsHardModeOn() then
        return nil
    end
    return RR.L[spec.reminder]
end

-- Keeps the order the followed bosses fall in, and whether the icon was over
-- each one, on the run record.
function RR:NoteFollowKill(bossIndex)
    local spec = self.currentRaid and self.currentRaid.followVehicle
    if not spec or not IsFollowBoss(spec, bossIndex) then return end
    local run = self.RunHistory and self.RunHistory.CurrentRun(true)
    if not run then return end
    run.killOrder = run.killOrder or {}
    for _, killed in ipairs(run.killOrder) do
        if killed == bossIndex then return end
    end
    run.killOrder[#run.killOrder + 1] = bossIndex
    run.followBoss = nil

    local follow = self.state.follow
    -- Read again now: it may have come or gone since the pull.
    local under = self:FollowSpec() and (BossUnderIcon(spec) or follow and follow.under)
    if under then
        run.hoverKills = run.hoverKills or {}
        run.hoverKills[bossIndex] = under == bossIndex
    end
    if follow then
        follow.boss, follow.waitSince, follow.gaveUp, follow.since = nil, nil, nil, GetTime()
    end
end

-- True, false, or nil when it was not seen.
function RR:WasHoverKill(bossIndex)
    local run = self.RunHistory and self.RunHistory.CurrentRun(false)
    return run and run.hoverKills and run.hoverKills[bossIndex]
end

-- The step the icon points to, then whether it is the wait for the icon. Nil
-- leaves the usual order: no icon, one boss missed, or the wait ran out.
function RR:FollowedStep(available)
    local spec, follow = self:FollowSpec(), self.state.follow
    if not spec or not follow or not follow.under or not self:IsHardModeOn() then
        return nil
    end
    local open, openCount, flyer = nil, 0, nil
    for _, step in ipairs(available) do
        if step.bossIndex == spec.flyer then flyer = step end
        if IsFollowBoss(spec, step.bossIndex) then
            open, openCount = step, openCount + 1
            if step.bossIndex == follow.boss then
                follow.waitSince = nil
                return step
            end
        end
    end
    -- One left is the only place it can go.
    if openCount == 1 then return open end
    if not open or not flyer or follow.gaveUp then return nil end
    follow.waitSince = follow.waitSince or GetTime()
    return flyer, true
end

-- Points each step at the way in from the boss that fell just before it.
function RR:ApplyFollowLegs(waiting)
    local spec = self.currentRaid and self.currentRaid.followVehicle
    if not spec then return end
    local run = self.RunHistory and self.RunHistory.CurrentRun(false)
    local order = run and run.killOrder or {}
    local anyKilled = false
    for bossIndex in pairs(spec.spots) do
        anyKilled = anyKilled or self:IsBossKilled(bossIndex)
    end
    local hardMode = self:IsHardModeOn()
    for _, step in ipairs(self:GetActiveRouting() or {}) do
        if step.hardModeSegments then
            step.usualSegments = step.usualSegments or step.segments
            step.segments = hardMode and step.hardModeSegments or step.usualSegments
        end
        if step.segmentsAfter then
            step.usualSegments = step.usualSegments or step.segments
            local after = 0
            for _, killed in ipairs(order) do
                if killed == step.bossIndex then break end
                after = killed
            end
            local usual = anyKilled and #order == 0
            step.segments = waiting and step.bossIndex == spec.flyer and spec.waitSegments
                or not usual and step.segmentsAfter[after] or step.usualSegments
        end
    end
end

-------------------------------------------------------------------------------
-- Hard mode steps
-------------------------------------------------------------------------------
-- A boss's `hardMode = { label, spells, reminder }` shows on his row in Boss
-- Progress while he is active. `spells` are what the player casts by clicking
-- the step's object; without them the step is having the flying boss overhead
-- at the kill.

-- True once done, false once the boss died without it, nil until then or when
-- the kill was not seen.
function RR:HardModeStepDone(boss)
    if not boss.hardMode then return nil end
    if not boss.hardMode.spells then return self:WasHoverKill(boss.index) end
    local run = self.RunHistory and self.RunHistory.CurrentRun(false)
    return run and run.hardModeClicks and run.hardModeClicks[boss.index]
end

function RR:IsHardModeStepDone(bossIndex)
    local boss = self:GetBossByIndex(bossIndex)
    return boss ~= nil and self:HardModeStepDone(boss) == true
end

-- The player's own cast, checked against the active boss's step; other objects
-- share some of these spells.
function RR:DetectHardModeClick(spellID)
    local step = self:FollowSpec() and self.state.activeStep
    local boss = step and self:GetBossByIndex(step.bossIndex)
    if not boss or not boss.hardMode or IsSecret(spellID) or self:HardModeStepDone(boss) then
        return
    end
    for _, clickSpell in ipairs(boss.hardMode.spells or {}) do
        local run = clickSpell == spellID and self.RunHistory
            and self.RunHistory.CurrentRun(true)
        if run then
            run.hardModeClicks = run.hardModeClicks or {}
            run.hardModeClicks[boss.index] = true
            self:ZoneLog(("hard mode: boss %d clicked (%d)"):format(boss.index, spellID))
            self:AdvanceProgress("hard-mode-step")
            if self.RefreshAll then self:RefreshAll() end
            return
        end
    end
end

-- On a kill seen as it happened: a boss whose object was not clicked first has
-- missed the step.
function RR:NoteHardModeKill(bossIndex)
    local boss = not self.state.testMode and self:FollowSpec() and self:GetBossByIndex(bossIndex)
    if not boss or not boss.hardMode or not boss.hardMode.spells
        or self:HardModeStepDone(boss) ~= nil then
        return
    end
    local run = self.RunHistory and self.RunHistory.CurrentRun(true)
    if not run then return end
    run.hardModeClicks = run.hardModeClicks or {}
    run.hardModeClicks[bossIndex] = false
end

-- A boss's hard mode tip, while the run is doing hard mode.
function RR:HardModeTip(boss)
    return boss and boss.hardModeTip and self:IsHardModeOn() and boss.hardModeTip or nil
end

-- The active boss's step for his row: pink, green once done. Nil without one,
-- or after a miss.
function RR:HardModeStepText(boss)
    if not boss.hardMode or not self:IsHardModeOn() then return nil end
    local color = self:HardModeStepDone(boss) and "00ff00" or "F259C7"
    return ("|cff%s%s|r"):format(color, RR.L[boss.hardMode.label])
end

-- "Hard Mode 1/5" for the Boss Progress heading, or that it was missed. Nil
-- elsewhere, and when a boss died unseen, since the count would be wrong.
function RR:HardModeHeading()
    if not self:FollowSpec() then return nil end
    local done, total, unseen = 0, 0, false
    for _, boss in ipairs(self.currentRaid.bosses) do
        if boss.hardMode then
            total = total + 1
            local state = self:HardModeStepDone(boss)
            if state == false then
                return "|cffff3333" .. RR.L["Hard Mode missed"] .. "|r"
            end
            if state then done = done + 1 end
            unseen = unseen or state == nil and self:IsBossKilled(boss.index)
        end
    end
    if total == 0 or unseen then return nil end
    return ("|cffF259C7%s|r"):format(RR.L["Hard Mode %d/%d"]:format(done, total))
end

-- The words to add under the note until the active boss's object is clicked.
function RR:HardModeReminder()
    local step = self.state.activeStep
    local boss = step and self:GetBossByIndex(step.bossIndex)
    local hardMode = boss and boss.hardMode
    if not hardMode or not hardMode.spells or not hardMode.reminder
        or self:HardModeStepDone(boss) ~= nil or not self:IsHardModeOn() then
        return nil
    end
    return RR.L[hardMode.reminder]
end

-------------------------------------------------------------------------------
-- Dialog-trigger advancement
-------------------------------------------------------------------------------
-- Watches monster yell/say/emote against per-seg
-- `triggeredBy = { dialog = { npc, match } }`. Outside-encounter only.

local dialogTriggerFrame = nil

local function DialogTriggerHandler(_, event, ...)
    if event == "GOSSIP_SHOW" then
        RR:DetectSpawnFromGossip()
        RR:DetectGossipClue()
        return
    end
    local text   = ...            -- arg1 = dialog text
    local sender = select(2, ...) -- arg2 = speaker name

    -- Log before any guard; every exit below names the guard that fired.
    local payloadIsSecret = issecretvalue
        and (issecretvalue(text) or issecretvalue(sender)) or false
    if RR.ZoneLog then
        if payloadIsSecret then
            RR:ZoneLog("[DialogTrigger] heard: (secret payload)")
        else
            local shown = tostring(text)
            if #shown > 120 then shown = RR.Utf8SafeTruncate(shown, 120) .. "..." end
            RR:ZoneLog(("[DialogTrigger] heard: npc=%q text=%q")
                :format(tostring(sender or ""), shown))
        end
    end

    -- Secret-tainted payloads can't be compared.
    if payloadIsSecret then
        RR:ZoneLog("[DialogTrigger] dropped: secret payload")
        return
    end
    -- Text is required, sender is not -- boss emotes have no speaker.
    if not text then
        RR:ZoneLog("[DialogTrigger] dropped: no text")
        return
    end

    RR:DetectSpawnFromDialog(sender, text)
    RR:StartSpawnElimination(sender, text)
    RR:DetectPoolAnnouncement(sender, text)
    RR:DetectSummonWindow(sender, text)
    RR:DetectRowCount(sender, text)
    RR:DetectFollowLine(sender, text)

    local step = RR.state and RR.state.activeStep
    if not step or not step.segments then
        RR:ZoneLog("[DialogTrigger] dropped: no active step with segments")
        return
    end
    local stepIndex = step.step or step.priority or 0
    RR:ZoneLog(("[DialogTrigger] matching against step %d (%d segs)")
        :format(stepIndex, #step.segments))

    RR:AdvanceProgress("npc-dialog", { npc = sender, text = text })
    RR.UI.Update()
    if RetroRunsMapOverlay then RetroRunsMapOverlay:Refresh() end
end

-- Drive the dialog path exactly as a real chat event would, including
-- the sender guard, so a simulated trigger exercises the same code a live
-- emote hits. sender defaults to nil to mirror the speakerless
-- CHAT_MSG_RAID_BOSS_EMOTE case.
function RR:SimulateDialogEvent(text, sender, event)
    DialogTriggerHandler(dialogTriggerFrame, event or "CHAT_MSG_RAID_BOSS_EMOTE", text, sender)
end

-- Initialize the dialog-trigger listener (idempotent).
function RR:InitDialogTriggers()
    if dialogTriggerFrame then return end
    dialogTriggerFrame = CreateFrame("Frame")
    dialogTriggerFrame:SetScript("OnEvent", DialogTriggerHandler)
    dialogTriggerFrame:RegisterEvent("CHAT_MSG_MONSTER_YELL")
    dialogTriggerFrame:RegisterEvent("CHAT_MSG_MONSTER_SAY")
    dialogTriggerFrame:RegisterEvent("CHAT_MSG_RAID_BOSS_EMOTE")
    -- Door and mechanism emotes ("You hear a faint echo...") arrive as
    -- monster emotes from an unseen controller NPC, not as boss emotes.
    dialogTriggerFrame:RegisterEvent("CHAT_MSG_MONSTER_EMOTE")
    -- A whisper from an NPC (Chromie after the Culling's crates) is a cue
    -- as much as a yell is.
    dialogTriggerFrame:RegisterEvent("CHAT_MSG_MONSTER_WHISPER")
    -- A gossip's options can name the spawn (End Time's Time Transit Device).
    dialogTriggerFrame:RegisterEvent("GOSSIP_SHOW")
end

function RR:IsPanelAllowed()
    if not self:GetSetting("showPanel") then return false end
    -- The summon or hard mode question asked as the run starts holds the route
    -- back until it is answered, from the moment it is waiting.
    if self:SummonChoiceQuestion() or self:HardModeQuestion() then return false end
    -- Inside an instance nothing loaded for -- unsupported, or a seasonal
    -- dungeon stood down from -- the panel stays out of the way rather
    -- than opening the idle list over a run.
    if not self.currentRaid and not self.state.panelOpenedByHand
        and GetInstanceInfo then
        local _, instanceType = GetInstanceInfo()
        if instanceType == "party" or instanceType == "raid" then
            return false
        end
    end
    return true
end
