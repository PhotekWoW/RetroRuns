-------------------------------------------------------------------------------
-- RetroRuns -- RaidState.lua
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Syncs kill state from WoW's saved-instance API.
-------------------------------------------------------------------------------

local RR = RetroRuns

-- A kill set as "count:[sorted boss indices]" for the zone log.
local function KillSetSummary(killSet)
    local list = {}
    for bossIndex in pairs(killSet) do
        list[#list + 1] = tostring(bossIndex)
    end
    table.sort(list)
    return ("%d:[%s]"):format(#list, table.concat(list, ","))
end

-- Adds the kills kept with this lockout to the ones its saved row lists, and
-- keeps any new ones: the row can lose a boss that is still dead. A boss the
-- row has listed is kept until the lockout ends, one it never listed only
-- for this copy of the instance. Each kill carries the difficulty it was
-- seen at, 0 for one known only from the shared-lockout sibling's row.
function RR:MergeLockoutKills(newKilled, newFromExactRow)
    local history = RetroRunsDB and RetroRunsDB.instanceHistory
    local slot = history and history[self.state.instanceSlotKey or ""]
    local store = slot and self:GetLockoutStore(self.state.loadedRaidKey ~= nil)
    if not store then return end
    local difficultyID = self.state.currentDifficultyID
    local kept = store.kills
    if not kept or kept.copyEntered ~= slot.create then
        local listed = kept and kept.listed or {}
        local carried = {}
        for bossIndex in pairs(listed) do carried[bossIndex] = kept.bosses[bossIndex] end
        kept = { copyEntered = slot.create, bosses = carried, listed = listed }
    end
    kept.listed = kept.listed or {}
    local bosses = kept.bosses
    for bossIndex in pairs(newKilled) do
        bosses[bossIndex] = newFromExactRow[bossIndex] and difficultyID
            or bosses[bossIndex] or 0
        kept.listed[bossIndex] = true
    end
    for bossIndex in pairs(self.state.killsSeen or {}) do
        bosses[bossIndex] = difficultyID
    end
    if next(bosses) == nil then return end
    store.kills = kept
    for bossIndex, seenAt in pairs(bosses) do
        newKilled[bossIndex] = true
        if seenAt == difficultyID then newFromExactRow[bossIndex] = true end
    end
end

-- requestRaidInfo = true  : also calls RequestRaidInfo() to ask the server
--                            for fresh data. Use on zone change / load only.
-- requestRaidInfo = false : reads current cached saved-instance data only.
--                            Use after ENCOUNTER_END where we already know
--                            the kill from the event and don't want a
--                            server round-trip that would cause a second
--                            UI refresh via UPDATE_INSTANCE_INFO.
--
-- Returns true if the kill state changed (caller can use this to skip
-- redundant UI refreshes), false if the new state matched what was
-- already in memory. ComputeNextStep is only called when state changed.
--
-- Implementation note: the sync builds the new kill set in a local table
-- first, then compares against state.bossesKilled. This avoids a brief
-- window where state.bossesKilled is empty during the iteration, which
-- caused panel-flicker on every zone-change event because ComputeNextStep
-- would briefly pick a different active step before the re-population
-- completed.
function RR:SyncFromSavedRaidInfo(requestRaidInfo)
    if self.state.testMode then
        self:ComputeNextStep()
        return false
    end

    if not self.currentRaid then
        wipe(self.state.bossesKilled)
        wipe(self.state.bossesKilledViaPairOnly)
        self.state.killsSeen = nil
        wipe(self.state.bossPartialKills)
        wipe(self.state.bossesSkipped)
        self.state.collectedSkipAnswers = {}
        self:ClearPoolSlots()
        self:ClearSpawnPicks()
        if self.ResetRunStats then self:ResetRunStats() end
        self:ComputeNextStep()
        return false
    end

    if requestRaidInfo then
        RequestRaidInfo()
    end

    -- Build the new kill set in a temp table. newFromExactRow tracks which
    -- kills came from a row stored under the active difficulty itself, so
    -- kills known only through the shared-lockout pair sibling can be
    -- marked as such (they complete the route but don't floor the active
    -- difficulty's pill).
    local newKilled       = {}
    local newFromExactRow = {}
    local activeLockoutId
    -- A loot-only lockout says nothing about which bosses stand in this copy.
    local numSaved  = self:IsLootOnlyLockout() and 0 or GetNumSavedInstances()
    for i = 1, numSaved do
        local _, lockoutId, reset, difficultyId, locked, _, _, isRaid,
              _, _, numEncounters, _, _, instanceID = GetSavedInstanceInfo(i)

        -- Only read kills from an ACTIVE lockout. GetSavedInstanceInfo keeps
        -- expired entries after a weekly reset with their per-boss isKilled
        -- flags still set, so syncing from one credits last week's kills. An
        -- active lockout has locked=true and a positive reset; this mirrors
        -- the same guard the LFR pill applies in GetLFRLockoutCounts.
        -- The difficulty match is lockout-pair-aware: on a shared-lockout
        -- raid the one weekly lockout is stored under whichever member of
        -- the pair was entered first, and its kills are real on both sides
        -- (the game leaves those bosses absent in the sibling size).
        -- Match the row TYPE to the instance we are standing in:
        -- GetSavedInstanceInfo reports isRaid=false for a saved dungeon, so
        -- a raid-only test discarded every Heroic and Mythic dungeon
        -- lockout and their kills never came back after a reload. (Normal
        -- dungeons save nothing at all, so they have no row here either
        -- way -- their progress is run-scoped by the game's design.)
        local wantRaidRow = (self.currentRaid.kind ~= "dungeon")
        if ((isRaid and true or false) == wantRaidRow)
            and locked and (reset or 0) > 0
            and instanceID == self.currentRaid.instanceID
            and self:SavedRowMatchesActiveLockout(difficultyId) then
            local rowIsExact = (difficultyId == self.state.currentDifficultyID)
            if rowIsExact or not activeLockoutId then activeLockoutId = lockoutId end
            for e = 1, numEncounters do
                local bossName, _, isKilled = GetSavedInstanceEncounterInfo(i, e)
                if bossName and isKilled then
                    local boss = self:ResolveBoss(bossName)
                    -- A spawn named this run is the one that died: its own
                    -- flag holds even where a partner's flag does not.
                    if boss and (not self:IsBossLockoutUnreliable(boss)
                                 or self:IsSpawnNamed(boss.index)) then
                        newKilled[boss.index] = true
                        if rowIsExact then
                            newFromExactRow[boss.index] = true
                        end
                        -- Rows sharing the saved encounter's id (a spawnChoice
                        -- set, an Opera's variants) end with it.
                        for _, sibling in ipairs(self.currentRaid.bosses or {}) do
                            if sibling ~= boss and boss.dungeonEncounterID
                                and sibling.dungeonEncounterID == boss.dungeonEncounterID
                                and not self:IsBossLockoutUnreliable(sibling) then
                                newKilled[sibling.index] = true
                                if rowIsExact then
                                    newFromExactRow[sibling.index] = true
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if activeLockoutId and activeLockoutId == self:GetRunLockoutId() then
        self:MergeLockoutKills(newKilled, newFromExactRow)
    end

    -- Compare to current state. Two passes:
    --   First pass: detect ADDITIONS (new has kills that old doesn't).
    --     Additions are always legitimate -- ENCOUNTER_END, server push
    --     of new lockout data, etc. Accept these.
    --   Second pass: detect REMOVALS (old has kills that new doesn't).
    --     Removals MID-SESSION are almost always saved-instance cache
    --     hiccups (Blizzard's cache is not consistent across consecutive
    --     reads -- transient drops have been observed where boss N
    --     disappears from the cache for one read, then reappears on the
    --     next). Reject these. Real lockout resets happen on raid load
    --     when state is wiped first, so we never need to honor a
    --     mid-session removal.
    local hasAddition = false
    for k in pairs(newKilled) do
        if not self.state.bossesKilled[k] then
            hasAddition = true
            break
        end
    end

    local hasRemoval = false
    for k in pairs(self.state.bossesKilled) do
        if not newKilled[k] then
            hasRemoval = true
            break
        end
    end

    -- If only removals were detected (no additions), reject the entire
    -- update. The cache is mid-hiccup; the next sync will restore
    -- correct state.
    if hasRemoval and not hasAddition then
        if self.ZoneLog then
            self:ZoneLog(("SyncFromSavedRaidInfo REJECTED removal-only update: old=%s new=%s")
                :format(KillSetSummary(self.state.bossesKilled), KillSetSummary(newKilled)))
        end
        return false
    end

    if not hasAddition and not hasRemoval then return false end

    -- Diagnostic: log the before/after kill sets when a change is
    -- accepted. Useful for understanding state transitions during
    -- normal play (kills, lockout loads).
    if self.ZoneLog then
        self:ZoneLog(("SyncFromSavedRaidInfo CHANGE: old=%s new=%s")
            :format(KillSetSummary(self.state.bossesKilled), KillSetSummary(newKilled)))
    end

    -- For additions: merge new entries into existing state instead of
    -- replacing it. This preserves any kill flags that were set via
    -- ENCOUNTER_END but haven't yet shown up in the cache. (Without
    -- this, an addition-only update would still wipe and re-populate,
    -- which could drop ENCOUNTER_END marks that beat the cache by a
    -- few hundred ms.)
    for k in pairs(newKilled) do
        -- Provenance first, keyed off whether the kill was already known:
        -- a kill seen from the active difficulty's own row (or already
        -- marked live via ENCOUNTER_END) is never pair-only; a NEW kill
        -- seen only through the pair sibling's row is.
        if newFromExactRow[k] then
            self.state.bossesKilledViaPairOnly[k] = nil
        elseif not self.state.bossesKilled[k] then
            self.state.bossesKilledViaPairOnly[k] = true
        end
        self.state.bossesKilled[k] = true
    end

    self:ComputeNextStep()
    return true
end
