-------------------------------------------------------------------------------
-- RetroRuns -- Locator.lua
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Finds where the player stands on the current map inside an instance, and
-- the geometry for drawing that spot and a route on the minimap.
-------------------------------------------------------------------------------

local _, private = ...
local RR = RetroRuns

local IsSecret = issecretvalue or function() return false end

-------------------------------------------------------------------------------
-- Map and minimap geometry
-------------------------------------------------------------------------------

-- A floor's world corners, from its map positions (0,0) and (1,1).
function RR.LocatorFloorBox(uiMapID)
    local _, topLeft = C_Map.GetWorldPosFromMapPos(uiMapID, CreateVector2D(0, 0))
    local _, bottomRight = C_Map.GetWorldPosFromMapPos(uiMapID, CreateVector2D(1, 1))
    if not topLeft or not bottomRight then return nil end
    return {
        topX = topLeft.x, leftY = topLeft.y, bottomX = bottomRight.x, rightY = bottomRight.y,
        centerX = (topLeft.x + bottomRight.x) / 2, centerY = (topLeft.y + bottomRight.y) / 2,
    }
end

-- A floor's 0-1 map position to world x, y. World x runs north and world y
-- runs west, so both axes flip.
function RR.LocatorMapToWorld(topX, leftY, bottomX, rightY, mapX, mapY)
    return topX - mapY * (topX - bottomX), leftY - mapX * (leftY - rightY)
end

-- Pixel offset from the minimap's center for a world point, north up.
-- Returns right, up.
function RR.LocatorMinimapOffset(pointX, pointY, playerX, playerY, pixelsPerYard)
    return (playerY - pointY) * pixelsPerYard, (pointX - playerX) * pixelsPerYard
end

-- Clips a segment to a circle around the origin; nil when none of it is inside.
function RR.LocatorClipToCircle(fromX, fromY, toX, toY, radius)
    local deltaX, deltaY = toX - fromX, toY - fromY
    local lengthSquared = deltaX * deltaX + deltaY * deltaY
    local startInside = fromX * fromX + fromY * fromY - radius * radius
    if lengthSquared < 1e-9 then
        if startInside <= 0 then return fromX, fromY, toX, toY end
        return nil
    end
    local halfCross = fromX * deltaX + fromY * deltaY
    local discriminant = halfCross * halfCross - lengthSquared * startInside
    if discriminant <= 0 then return nil end
    local root = math.sqrt(discriminant)
    local enter = math.max(0, (-halfCross - root) / lengthSquared)
    local leave = math.min(1, (-halfCross + root) / lengthSquared)
    if enter >= leave then return nil end
    return fromX + deltaX * enter, fromY + deltaY * enter,
           fromX + deltaX * leave, fromY + deltaY * leave
end

-- Clips a segment to a square of the given half width around the origin.
function RR.LocatorClipToSquare(fromX, fromY, toX, toY, halfWidth)
    local deltaX, deltaY = toX - fromX, toY - fromY
    local enter, leave = 0, 1
    local edges = {
        { -deltaX, fromX + halfWidth }, { deltaX, halfWidth - fromX },
        { -deltaY, fromY + halfWidth }, { deltaY, halfWidth - fromY },
    }
    for _, edge in ipairs(edges) do
        local direction, room = edge[1], edge[2]
        if direction == 0 then
            if room < 0 then return nil end
        else
            local ratio = room / direction
            if direction < 0 then
                if ratio > leave then return nil end
                if ratio > enter then enter = ratio end
            else
                if ratio < enter then return nil end
                if ratio < leave then leave = ratio end
            end
        end
    end
    return fromX + deltaX * enter, fromY + deltaY * enter,
           fromX + deltaX * leave, fromY + deltaY * leave
end

-- The spot on a route nearest to a point. The earliest leg within slack of
-- the nearest wins. Returns the polyline index, piece index, fraction along
-- the piece and distance.
function RR.LocatorNearestOnRoute(polylines, pointX, pointY, slack)
    local candidates, nearest = {}, math.huge
    for lineIndex, points in ipairs(polylines) do
        for piece = 2, #points do
            local fromX, fromY = points[piece - 1][1], points[piece - 1][2]
            local deltaX, deltaY = points[piece][1] - fromX, points[piece][2] - fromY
            local lengthSquared = deltaX * deltaX + deltaY * deltaY
            local fraction = 0
            if lengthSquared > 0 then
                fraction = ((pointX - fromX) * deltaX + (pointY - fromY) * deltaY) / lengthSquared
                fraction = math.max(0, math.min(1, fraction))
            end
            local gapX = fromX + deltaX * fraction - pointX
            local gapY = fromY + deltaY * fraction - pointY
            local distance = math.sqrt(gapX * gapX + gapY * gapY)
            candidates[#candidates + 1] = { lineIndex, piece, fraction, distance }
            if distance < nearest then nearest = distance end
        end
    end
    for _, candidate in ipairs(candidates) do
        if candidate[4] <= nearest + (slack or 0) then
            return candidate[1], candidate[2], candidate[3], candidate[4]
        end
    end
    return nil
end

-------------------------------------------------------------------------------
-- The player's spot
-------------------------------------------------------------------------------
-- Invisible copies of the game's map widget sit round the mouse pointer, and
-- the ones whose player arrow lies under it bracket where the player stands.
-- Only the player's own arrow, only while not in a group.

local Locator = {}
private.Locator = Locator

-- Alone: in no group, or in one with nobody else in it.
function Locator.Alone()
    if not IsInGroup() then return true end
    local members = GetNumGroupMembers()
    return not IsSecret(members) and members <= 1
end

local PIN_ATLAS         = "UI-WorldMapArrow"
local WAKE_MARGIN       = 1.15
local WAKE_MINIMUM      = 0.3
local ROW_FRAME         = 4096
local ROW_STEP          = 16
local ROW_SCAN          = 8
local ROW_SLACK         = 3
-- A row with neither edge in reach still places the pin, give or take; past
-- this many yards of doubt the rows are laid again round the pointer.
local ROW_DOUBT_YARDS   = 8
local ROW_FIRST_CHECK   = 0.5
local ROW_TIMEOUT       = 4
local GRID_REACH        = 8
local GRID_SHIFTS       = 4
local GRID_JUMP         = 6
local GRID_PASSES       = {
    { frame = 4096, step = 256, pin = 1024 },
    { frame = 4096, step = 64, pin = 512 },
}
-- A line's frame is sized to the floor, so its pin covers PIN_YARDS of the
-- floor's shorter side; never over LINE_FRAME or under LINE_FRAME_LEAST.
local LINE_FRAME        = 262144
local LINE_FRAME_LEAST  = 49152
local LINE_PIN          = 32768
local PIN_YARDS         = 110
local FINE_YARDS        = 0.6
local FINE_FALLBACK     = 128
-- A line's close run covers a walk from standing until a fresh line wakes,
-- and reaches further the way the player is already heading.
local WALK_YARDS        = 7
local START_SECONDS     = 0.6
local LEAD_WAKES        = 1.5
local LEAD_LIMIT        = 60
-- Past the close run, the gap to each further copy, in fine steps.
local TAIL_GAPS         = { 3, 4, 8, 8, 8, 8, 16, 24 }
local TAIL_REACH        = 0
for _, gap in ipairs(TAIL_GAPS) do TAIL_REACH = TAIL_REACH + gap end
-- At rest a line is replaced once its edge is this near an end of the close
-- run; the run is long enough to take this much pointer travel first.
local REST_STEPS        = 10
local SLOW_STEPS        = 2
local POINTER_ROOM      = 600
local RELAY_HEADROOM    = 1.3
local LOST_WAKES        = 1.6
local RETRY_SECONDS     = 1
-- After this many looks in a row find nothing, the locator counts as down
-- and looks again only this often.
local FAIL_LOOKS        = 3
local SLOW_RETRY_SECONDS = 60
-- The player is told once this many of those slower looks have failed too.
local TELL_AFTER        = 2
local MAP_CHECK_SECONDS = 0.25
-- Why a look is waiting while a boss fight is on.
local BOSS_FIGHT        = "a boss fight"
-- Why a look is waiting while the interface is hidden.
local HIDDEN_UI         = "the interface hidden"
local SPEED_SECONDS     = 0.2
local STALL_SECONDS     = 0.4

local watcher = CreateFrame("Frame")
local idle = {}
local watch
-- How long a placed copy takes to answer; measured on each first look.
local wakeSeconds = 1.25
-- Looks in a row that found nothing, and whether the widget itself has failed.
local failedLooks, broken = 0, false
-- Whether the player has been told it is down; once a session.
local told = false

-- One chat line once it is clear the game is not answering.
local function Tell()
    if told then return end
    told = true
    RR:Print(RR.L["Radar is unable to detect your position. If this persists, please report it."])
end

-- Timings for /rr diag. Never the spot itself.
local function Note(text)
    if RR.ZoneLog then RR:ZoneLog("[Locator] " .. text) end
end

local function Pointer()
    local scale = UIParent:GetEffectiveScale()
    local x, y = GetCursorPosition()
    return x / scale, y / scale
end

local function CurrentMap()
    local mapID = C_Map.GetBestMapForUnit("player")
    if IsSecret(mapID) then return nil end
    return mapID
end

-- The game hides the player's spot for the length of a boss fight.
local function InBossFight()
    local ask = (C_InstanceEncounter and C_InstanceEncounter.IsEncounterInProgress) or IsEncounterInProgress
    local fighting = ask and ask()
    return IsSecret(fighting) or (fighting and true or false)
end

-- Counts what comes back without reading it.
local function IsOn(copy)
    return select("#", copy:GetMouseOverUnits()) > 0
end

local function Take()
    return table.remove(idle) or CreateFrame("UnitPositionFrame", nil, UIParent)
end

local function Rest(copy)
    copy:Hide()
    idle[#idle + 1] = copy
end

-- Places a copy so the pointer sits `across` from its left edge and `down`
-- from its top edge.
local function Dress(copy, pointerX, pointerY, across, down, frameSize, pinSize)
    copy:SetUiMapID(watch.mapID)
    copy:SetSize(frameSize, frameSize)
    copy:ClearAllPoints()
    copy:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pointerX - across, pointerY + down)
    copy:ClearUnits()
    copy:AddUnit("player", PIN_ATLAS, pinSize, pinSize, 1, 1, 1, 0, 7)
    copy:FinalizeUnits()
    copy:Show()
end

-- The first look: a row of copies along each axis, each with a pin as large
-- as its map. The copies that answer form one run along the row, and where
-- the run stops is an edge of the pin.

local function DropRows()
    local rows = watch.rows
    if not rows then return end
    for index = 1, rows.count - 1 do
        Rest(rows.x[index])
        Rest(rows.y[index])
    end
    watch.rows = nil
end

local function LayRows(now)
    local pointerX, pointerY = Pointer()
    local rows = { x = {}, y = {}, count = ROW_FRAME / ROW_STEP, pointerX = pointerX, pointerY = pointerY,
                   laidAt = now }
    local middle = ROW_FRAME / 2
    -- One step in from each edge of the frame.
    for index = 1, rows.count - 1 do
        local offset = index * ROW_STEP
        rows.x[index], rows.y[index] = Take(), Take()
        Dress(rows.x[index], pointerX, pointerY, offset, middle, ROW_FRAME, ROW_FRAME)
        Dress(rows.y[index], pointerX, pointerY, middle, offset, ROW_FRAME, ROW_FRAME)
    end
    watch.rows = rows
end

-- The first and last answering copy along a row, or nil when none answers.
-- Every few copies are asked until one answers, then each end of its run is
-- found by halving.
local function RowRun(row, count)
    local first, last = 1, count - 1
    local found
    for index = first, last, ROW_SCAN do
        if IsOn(row[index]) then
            found = index
            break
        end
    end
    if not found then return nil end
    local low, high = found, found
    if IsOn(row[first]) then
        low = first
    else
        local off = first
        while low - off > 1 do
            local middle = math.floor((low + off) / 2)
            if IsOn(row[middle]) then low = middle else off = middle end
        end
    end
    if IsOn(row[last]) then
        high = last
    else
        local off = last
        while off - high > 1 do
            local middle = math.floor((high + off) / 2)
            if IsOn(row[middle]) then high = middle else off = middle end
        end
    end
    return low, high
end

-- The pin's centre along one row as a 0-1 map position, then the doubt in
-- that centre. A run that stops where the pointer has left the copies' frames
-- has not found the pin's edge.
local function ReadRow(row, count, shift)
    local low, high = RowRun(row, count)
    if not low then return nil end
    local half = ROW_FRAME / 2
    local firstInside = math.max(1, math.ceil(-shift / ROW_STEP))
    local lastInside = math.min(count - 1, math.floor((ROW_FRAME - shift) / ROW_STEP))
    local fromLow = low > firstInside + ROW_SLACK and (low - 0.5) * ROW_STEP + shift + half
    local fromHigh = high < lastInside - ROW_SLACK and (high + 0.5) * ROW_STEP + shift - half
    local centre = (fromLow and fromHigh and (fromLow + fromHigh) / 2) or fromLow or fromHigh
    local doubt = ROW_STEP / 2
    if not centre then
        -- With neither edge in reach the pin covers every copy asked: its
        -- centre is the middle of them, give or take half of what the
        -- pointer's travel has taken out of reach.
        centre = (firstInside + lastInside) / 2 * ROW_STEP + shift
        doubt = doubt + (count - 2 - (lastInside - firstInside)) * ROW_STEP / 2
    end
    return math.max(0, math.min(1, centre / ROW_FRAME)), doubt / ROW_FRAME
end

-- Both rows' centres, then true when the pointer has taken so much of a row
-- out of reach that the spot is no longer worth laying a line on.
local function ReadRows(pointerX, pointerY)
    local rows = watch.rows
    local x, doubtX = ReadRow(rows.x, rows.count, pointerX - rows.pointerX)
    local y, doubtY = ReadRow(rows.y, rows.count, rows.pointerY - pointerY)
    rows.doubtX, rows.doubtY = doubtX, doubtY
    -- Half a step is the least doubt a row can have, however wide the floor.
    local least = ROW_STEP / 2 / ROW_FRAME
    local lost = x ~= nil and y ~= nil
        and ((doubtX > least and doubtX * watch.yardsAcross > ROW_DOUBT_YARDS)
            or (doubtY > least and doubtY * watch.yardsDown > ROW_DOUBT_YARDS))
    return x, y, lost
end

-- The slower look, used when the rows never answer: a grid of copies over
-- the map, then a finer one where the first answered.

local function ClearGrid()
    for _, copy in ipairs(watch.grid) do Rest(copy) end
    watch.grid = {}
end

local function LayGrid(now)
    local pass = GRID_PASSES[watch.pass]
    ClearGrid()
    watch.pointerX, watch.pointerY = Pointer()
    for row = -GRID_REACH, GRID_REACH do
        for column = -GRID_REACH, GRID_REACH do
            local across = watch.x * pass.frame + column * pass.step
            local down = watch.y * pass.frame + row * pass.step
            if across >= 0 and across <= pass.frame and down >= 0 and down <= pass.frame then
                local copy = Take()
                Dress(copy, watch.pointerX, watch.pointerY, across, down, pass.frame, pass.pin)
                copy.row, copy.column = row, column
                watch.grid[#watch.grid + 1] = copy
            end
        end
    end
    watch.readAt = now + wakeSeconds
end

-- The edge of the answering block past cell `index`, or nil with true when
-- the block runs off the grid and false when it runs off the map.
local function GridSide(index, direction, middle, pass)
    local beyond = middle + (index + direction) * pass.step
    if beyond < 0 or beyond > pass.frame then return nil, false end
    if math.abs(index + direction) > GRID_REACH then return nil, true end
    return middle + index * pass.step + direction * pass.step / 2, false
end

-- "none" when no copy answered, "again" when the grid has to be laid further
-- over, "found" once the block's middle is the player.
local function ReadGrid()
    local pass = GRID_PASSES[watch.pass]
    local firstColumn, lastColumn, firstRow, lastRow
    for _, copy in ipairs(watch.grid) do
        if IsOn(copy) then
            firstColumn = math.min(firstColumn or copy.column, copy.column)
            lastColumn = math.max(lastColumn or copy.column, copy.column)
            firstRow = math.min(firstRow or copy.row, copy.row)
            lastRow = math.max(lastRow or copy.row, copy.row)
        end
    end
    if not firstColumn then return "none" end

    local middleAcross, middleDown = watch.x * pass.frame, watch.y * pass.frame
    local left, shiftLeft = GridSide(firstColumn, -1, middleAcross, pass)
    local right, shiftRight = GridSide(lastColumn, 1, middleAcross, pass)
    local top, shiftUp = GridSide(firstRow, -1, middleDown, pass)
    local bottom, shiftDown = GridSide(lastRow, 1, middleDown, pass)
    if (shiftLeft or shiftRight or shiftUp or shiftDown) and watch.shifts < GRID_SHIFTS then
        watch.shifts = watch.shifts + 1
        local jump = GRID_JUMP * pass.step / pass.frame
        watch.x = math.max(0, math.min(1, watch.x + (shiftRight and jump or 0) - (shiftLeft and jump or 0)))
        watch.y = math.max(0, math.min(1, watch.y + (shiftDown and jump or 0) - (shiftUp and jump or 0)))
        return "again"
    end

    -- A block cut by the map's edge is placed from the edge that shows.
    local halfAcross = left and right and (right - left) / 2
    local halfDown = top and bottom and (bottom - top) / 2
    local spare = halfAcross or halfDown or pass.pin / 2
    halfAcross, halfDown = halfAcross or spare, halfDown or spare
    local across = (left and right and (left + right) / 2)
        or (left and left + halfAcross) or (right and right - halfAcross) or middleAcross
    local down = (top and bottom and (top + bottom) / 2)
        or (top and top + halfDown) or (bottom and bottom - halfDown) or middleDown
    local pointerX, pointerY = Pointer()
    across = across + (pointerX - watch.pointerX)
    down = down - (pointerY - watch.pointerY)
    watch.x = math.max(0, math.min(1, across / pass.frame))
    watch.y = math.max(0, math.min(1, down / pass.frame))
    return "found"
end

-- Following: a line of copies across one edge of the pin on each axis. The
-- copy where "on" turns to "off" is the edge. Copies sit one fine step apart
-- near it and further apart beyond.

-- Where a line's copies sit, in fine steps from the expected edge.
local function LineSteps(low, high)
    local steps, reach = {}, low
    for _, gap in ipairs(TAIL_GAPS) do
        reach = reach + gap
        table.insert(steps, 1, -reach)
    end
    for step = -low, high do steps[#steps + 1] = step end
    reach = high
    for _, gap in ipairs(TAIL_GAPS) do
        reach = reach + gap
        steps[#steps + 1] = reach
    end
    return steps
end

local function DropLine(line)
    if not line then return end
    for _, copy in pairs(line.copies) do Rest(copy) end
end

local function DropLines()
    for _, slot in ipairs(watch.slots) do
        DropLine(slot.active)
        DropLine(slot.pending)
        slot.active, slot.pending = nil, nil
    end
end

-- A line laid where the edge will be once its copies have woken.
local function LayLine(alongX, now, pointerX, pointerY)
    local centre, other, pace, core
    if alongX then
        centre, other = watch.x + watch.speedX * wakeSeconds, watch.y + watch.speedY * wakeSeconds
        pace, core = watch.speedX, watch.coreX
    else
        centre, other = watch.y + watch.speedY * wakeSeconds, watch.x + watch.speedX * wakeSeconds
        pace, core = watch.speedY, watch.coreY
    end
    local frame = watch.frame
    centre = math.max(0, math.min(1, centre)) * frame
    other = math.max(0, math.min(1, other)) * frame
    local half, step = LINE_PIN / 2, alongX and watch.stepX or watch.stepY
    core = math.max(core, math.ceil((wakeSeconds + START_SECONDS) * WALK_YARDS / FINE_YARDS))
    local low, high = core, core
    local lead = math.min(LEAD_LIMIT, math.ceil(math.abs(pace) * frame * wakeSeconds * LEAD_WAKES / step))
    if lead > core then
        if pace > 0 then high = lead else low = lead end
    end
    -- The pin's low edge, unless more of the line would hang off the map there.
    local lowSpill = math.max(0, (low + TAIL_REACH) * step - (centre - half))
    local highSpill = math.max(0, centre + half + (high + TAIL_REACH) * step - frame)
    local sign = lowSpill <= highSpill and -1 or 1
    local line = {
        alongX = alongX, step = step, sign = sign, copies = {}, steps = {},
        pointerX = pointerX, pointerY = pointerY, other = other,
        edge = centre + sign * half, wakeAt = now + wakeSeconds,
    }
    local nearest
    for _, fineSteps in ipairs(LineSteps(low, high)) do
        local offset = line.edge + fineSteps * step
        -- On the map, and short of the pin's other edge.
        if offset >= 0 and offset <= frame and -sign * fineSteps * step <= LINE_PIN * 0.9 then
            local copy = Take()
            if alongX then
                Dress(copy, pointerX, pointerY, offset, other, frame, LINE_PIN)
            else
                Dress(copy, pointerX, pointerY, other, offset, frame, LINE_PIN)
            end
            local index = #line.copies + 1
            line.copies[index], line.steps[index] = copy, fineSteps
            if not nearest or math.abs(fineSteps) < nearest then
                nearest, line.at = math.abs(fineSteps), index
            end
            -- The close run as laid, which the map's edge may have cut short.
            if fineSteps >= -low and fineSteps <= high then
                line.low, line.high = line.low or fineSteps, fineSteps
            end
        end
    end
    line.low, line.high = line.low or 0, line.high or 0
    return line
end

-- The pin's centre along the line's axis, in frame units, and how far either
-- side of it the edge may be; nil when the edge is not on this line.
local function ReadLine(line, pointerX, pointerY)
    local outward = line.sign
    local index = line.at
    local copy = index and line.copies[index]
    if not copy then return nil end
    if IsOn(copy) then
        while true do
            local nextCopy = line.copies[index + outward]
            if not nextCopy then return nil end
            if not IsOn(nextCopy) then break end
            index = index + outward
        end
    else
        repeat
            index = index - outward
            copy = line.copies[index]
            if not copy then return nil end
        until IsOn(copy)
    end
    line.at = index
    local shift
    if line.alongX then
        shift = pointerX - line.pointerX
    else
        shift = line.pointerY - pointerY
    end
    local lastOn, firstOff = line.steps[index], line.steps[index + outward]
    line.spot = (lastOn + firstOff) / 2
    return line.edge + line.spot * line.step + shift - outward * LINE_PIN / 2,
        math.abs(firstOff - lastOn) * line.step / 2
end

-- What is left of a line just read: fine steps of close run the way the
-- player is heading, pixels of sideways room, then the pace along and across.
local function LineRoom(line, pointerX, pointerY)
    local sideways, pace, crossPace
    if line.alongX then
        sideways = line.other + (line.pointerY - pointerY) - watch.y * watch.frame
        pace, crossPace = watch.speedX, watch.speedY
    else
        sideways = line.other + (pointerX - line.pointerX) - watch.x * watch.frame
        pace, crossPace = watch.speedY, watch.speedX
    end
    pace = pace * watch.frame / line.step
    local room
    if pace > SLOW_STEPS then
        room = line.high - line.spot
    elseif pace < -SLOW_STEPS then
        room = line.spot - line.low
    else
        room = math.min(line.high - line.spot, line.spot - line.low)
    end
    return room, LINE_PIN / 2 - math.abs(sideways), math.abs(pace), math.abs(crossPace) * watch.frame
end

-- Seconds until a line runs out at the present pace.
local function LineLasts(line, pointerX, pointerY)
    local room, side, pace, crossPace = LineRoom(line, pointerX, pointerY)
    return math.min(room / math.max(pace, 0.001), side / math.max(crossPace, 0.001))
end

-- Reads a slot's line, swaps in a replacement that reads closer or will last
-- longer, and lays one when the line in use is running out.
local function FollowSlot(slot, now, pointerX, pointerY)
    local active, pending = slot.active, slot.pending
    local value, slack
    if active and now >= active.wakeAt then
        value, slack = ReadLine(active, pointerX, pointerY)
    end
    if pending and now >= pending.wakeAt then
        local newValue, newSlack = ReadLine(pending, pointerX, pointerY)
        local better = newValue and (not value or newSlack < slack or (newSlack == slack
            and LineLasts(pending, pointerX, pointerY) >= LineLasts(active, pointerX, pointerY)))
        if better then
            DropLine(active)
            slot.active, slot.pending, active = pending, nil, pending
            value, slack = newValue, newSlack
        elseif newValue or now >= pending.wakeAt + wakeSeconds * 0.5 then
            DropLine(pending)
            slot.pending = nil
        end
    end
    if not slot.pending then
        local worn = not value
        if value then
            local room, side, pace, crossPace = LineRoom(active, pointerX, pointerY)
            worn = room < math.max(REST_STEPS, pace * wakeSeconds * RELAY_HEADROOM)
                or side < math.max(LINE_PIN / 4, crossPace * wakeSeconds * RELAY_HEADROOM)
        end
        if worn then
            slot.pending = LayLine(slot.alongX, now, pointerX, pointerY)
        end
    end
    return value, slack
end

-- One axis: a reading inside one fine step is exact; a wider one holds the
-- last spot, carried on, inside what it allows; with none the last spot stays.
local function Settle(value, slack, step, held, carried)
    if not value then return held, 0 end
    local frame = watch.frame
    if slack <= step * 0.51 then return value / frame, 2 end
    local guess = math.max(value - slack, math.min(value + slack, (held + carried) * frame))
    return guess / frame, 1
end

-- One axis's pace in map widths a second, taken between two moments the edge
-- passed a copy; with none lately it is at most one step in that time.
local function Pace(track, pace, value, exact, step, now, moving)
    if not exact then
        track.live = nil
    elseif not track.live then
        track.live, track.value, track.movedAt, track.fromAt = true, value, now, nil
    elseif value ~= track.value then
        local stalled = now - track.movedAt > STALL_SECONDS
        track.value, track.movedAt = value, now
        if stalled or not track.fromAt then
            track.fromAt, track.from = now, value
        elseif now - track.fromAt >= SPEED_SECONDS then
            if moving then pace = (value - track.from) / (now - track.fromAt) end
            track.fromAt, track.from = now, value
        end
    else
        local limit = step / watch.frame / math.max(now - track.movedAt, 0.001)
        if math.abs(pace) > limit then pace = pace > 0 and limit or -limit end
    end
    return pace
end

local function Look(now)
    DropLines()
    ClearGrid()
    DropRows()
    watch.grade = 0
    watch.mapID = CurrentMap()
    local reason = (not watch.mapID and "no map yet") or (not Locator.Alone() and "in a group")
        or (not UIParent:IsVisible() and HIDDEN_UI) or (InBossFight() and BOSS_FIGHT)
    if reason then
        if watch.waiting ~= reason then Note("waiting: " .. reason) end
        watch.waiting = reason
        watch.stage, watch.retryAt = "wait", now + RETRY_SECONDS
        return
    end
    watch.waiting, watch.lookAt, watch.exactNoted = nil, now, nil
    watch.roughX, watch.roughY = nil, nil
    -- Fine copies sit FINE_YARDS apart on both axes.
    local ok, box = pcall(RR.LocatorFloorBox, watch.mapID)
    local yardsAcross = ok and box and math.abs(box.leftY - box.rightY) or 0
    local yardsDown = ok and box and math.abs(box.topX - box.bottomX) or 0
    local shortSide = math.min(yardsAcross, yardsDown)
    watch.frame = LINE_FRAME
    if shortSide > 0 then
        watch.frame = math.floor(math.max(LINE_FRAME_LEAST,
            math.min(LINE_FRAME, LINE_PIN * shortSide / PIN_YARDS)))
    end
    watch.yardsAcross, watch.yardsDown = yardsAcross, yardsDown
    watch.stepX = yardsAcross > 0 and math.max(4, FINE_YARDS / yardsAcross * watch.frame) or FINE_FALLBACK
    watch.stepY = yardsDown > 0 and math.max(4, FINE_YARDS / yardsDown * watch.frame) or FINE_FALLBACK
    watch.coreX = REST_STEPS + math.ceil(POINTER_ROOM / watch.stepX)
    watch.coreY = REST_STEPS + math.ceil(POINTER_ROOM / watch.stepY)
    watch.x, watch.y, watch.seenX, watch.seenY = 0.5, 0.5, nil, nil
    watch.stage = "rows"
    LayRows(now)
end

local function BeginFollow(now)
    failedLooks = 0
    watch.stage, watch.liveAt = "follow", now
    watch.speedX, watch.speedY = 0, 0
    watch.paceX, watch.paceY = {}, {}
end

local function Follow(now, elapsed)
    local pointerX, pointerY = Pointer()
    local slots = watch.slots
    local lineX, slackX = FollowSlot(slots[1], now, pointerX, pointerY)
    local lineY, slackY = FollowSlot(slots[2], now, pointerX, pointerY)
    -- The first look's rows stand in for a line until it answers.
    if watch.rows then
        if lineX and lineY then
            DropRows()
        else
            local rowX, rowY, lost = ReadRows(pointerX, pointerY)
            if lost then
                Note("the pointer took the rows out of reach, looking again")
                Look(now)
                return
            end
            local rows = watch.rows
            if not lineX and rowX then lineX, slackX = rowX * watch.frame, rows.doubtX * watch.frame end
            if not lineY and rowY then lineY, slackY = rowY * watch.frame, rows.doubtY * watch.frame end
        end
    end
    -- Speed is hidden in a fight; the last heading is kept then.
    local speed = GetUnitSpeed("player")
    local moving = IsSecret(speed) or (speed or 0) > 0
    if not moving then watch.speedX, watch.speedY = 0, 0 end
    local gradeX, gradeY
    watch.x, gradeX = Settle(lineX, slackX, watch.stepX, watch.x, watch.speedX * elapsed)
    watch.y, gradeY = Settle(lineY, slackY, watch.stepY, watch.y, watch.speedY * elapsed)
    watch.speedX = Pace(watch.paceX, watch.speedX, watch.x, gradeX == 2, watch.stepX, now, moving)
    watch.speedY = Pace(watch.paceY, watch.speedY, watch.y, gradeY == 2, watch.stepY, now, moving)
    local grade = math.min(gradeX, gradeY)
    watch.grade = grade
    if grade == 2 and not watch.exactNoted then
        watch.exactNoted = true
        Note(("exact after %.2f s, a copy wakes in %.2f s"):format(now - watch.lookAt, wakeSeconds))
        if watch.roughX then
            Note(("the rows' rough spot was %.0f and %.0f of %d out"):format(
                math.abs(watch.x - watch.roughX) * ROW_FRAME, math.abs(watch.y - watch.roughY) * ROW_FRAME, ROW_FRAME))
            watch.roughX, watch.roughY = nil, nil
        end
    end
    if grade > 0 then
        watch.liveAt = now
    elseif now - watch.liveAt > wakeSeconds * LOST_WAKES then
        Note("lost the player, looking again")
        Look(now)
    end
end

-- The rows have answered once two looks in a row agree; then the time they
-- took is how long every later copy is given.
local function TryRows(now)
    local rows = watch.rows
    if now - rows.laidAt < ROW_FIRST_CHECK then return end
    local x, y, lost = ReadRows(Pointer())
    if lost then
        -- Laid again where the pointer now is, every copy back in reach.
        DropRows()
        watch.seenX, watch.seenY = nil, nil
        LayRows(now)
    elseif x and y then
        local step = ROW_STEP / ROW_FRAME
        if watch.seenX and math.abs(x - watch.seenX) <= step and math.abs(y - watch.seenY) <= step then
            wakeSeconds = math.max(WAKE_MINIMUM, (now - rows.laidAt) * WAKE_MARGIN)
            watch.x, watch.y = x, y
            watch.roughX, watch.roughY = x, y
            Note(("first look: the rows answered after %.2f s"):format(now - rows.laidAt))
            BeginFollow(now)
            return
        end
        watch.seenX, watch.seenY = x, y
    elseif now - rows.laidAt > ROW_TIMEOUT then
        local across, down = false, false
        for index = 1, rows.count - 1 do
            across = across or IsOn(rows.x[index])
            down = down or IsOn(rows.y[index])
        end
        Note(("first look: no reading from the rows in %d s (%s answering across, %s down), using the grid")
            :format(ROW_TIMEOUT, across and "some" or "none", down and "some" or "none"))
        DropRows()
        watch.pass, watch.shifts = 1, 0
        watch.stage = "grid"
        LayGrid(now)
    end
end

local function Step(elapsed)
    local now = GetTime()
    -- Nothing answers while the interface is hidden; that time is not counted,
    -- and a fresh look starts the moment it shows again.
    if not UIParent:IsVisible() then
        if not watch.uiHidden then
            watch.uiHidden = true
            Look(now)
        end
        return
    elseif watch.uiHidden then
        watch.uiHidden = nil
        Look(now)
        return
    end
    if now >= watch.mapCheckAt then
        watch.mapCheckAt = now + MAP_CHECK_SECONDS
        if not Locator.Alone() then
            if watch.stage ~= "wait" then Look(now) end
            return
        end
        if CurrentMap() ~= watch.mapID then
            Look(now)
            return
        end
        -- A look under way when a boss fight starts waits for its end.
        if (watch.stage == "rows" or watch.stage == "grid") and InBossFight() then
            Look(now)
            return
        end
    end
    if watch.stage == "wait" then
        if now >= watch.retryAt then Look(now) end
    elseif watch.stage == "rows" then
        TryRows(now)
    elseif watch.stage == "grid" then
        if now < watch.readAt then return end
        local result = ReadGrid()
        if result == "none" then
            ClearGrid()
            failedLooks = failedLooks + 1
            Note(("first look: nothing answered on grid pass %d"):format(watch.pass))
            if failedLooks == FAIL_LOOKS then
                Note(("nothing has answered in %d looks; looking again every %d s"):format(
                    FAIL_LOOKS, SLOW_RETRY_SECONDS))
            elseif failedLooks == FAIL_LOOKS + TELL_AFTER then
                Tell()
            end
            watch.stage = "wait"
            watch.retryAt = now + (failedLooks >= FAIL_LOOKS and SLOW_RETRY_SECONDS or RETRY_SECONDS)
        elseif result == "again" then
            LayGrid(now)
        elseif watch.pass < #GRID_PASSES then
            watch.pass, watch.shifts = watch.pass + 1, 0
            LayGrid(now)
        else
            ClearGrid()
            Note(("first look: the grid answered after %.2f s"):format(now - watch.lookAt))
            BeginFollow(now)
        end
    else
        Follow(now, elapsed)
    end
end

-- An error from the map widget ends the watch for the session, with every
-- copy given back that can be.
local function Break(problem)
    broken = true
    watcher:SetScript("OnUpdate", nil)
    if watch then
        pcall(DropLines)
        pcall(ClearGrid)
        pcall(DropRows)
        watch = nil
    end
    Note("stopped for this session: " .. tostring(problem))
    Tell()
end

local function OnUpdate(_, elapsed)
    local ok, problem = pcall(Step, elapsed)
    if not ok then Break(problem) end
end

local owners = {}

-- Starts or stops watching where the player stands, for one owner. The
-- watch runs while any owner wants it.
function Locator.Watch(wanted, owner)
    owners[owner or "route"] = wanted and true or nil
    if next(owners) then
        if watch or broken then return end
        local now = GetTime()
        watch = {
            grid = {}, grade = 0, x = 0.5, y = 0.5, speedX = 0, speedY = 0,
            mapCheckAt = now + MAP_CHECK_SECONDS, liveAt = now,
            slots = { { alongX = true }, { alongX = false } },
        }
        watcher:SetScript("OnUpdate", OnUpdate)
        local ok, problem = pcall(Look, now)
        if not ok then Break(problem) end
    elseif watch then
        watcher:SetScript("OnUpdate", nil)
        DropLines()
        ClearGrid()
        DropRows()
        watch = nil
    end
end

-- The map and the player's 0-1 spot on it, then 2 for an exact reading, 1
-- for a rough one and 0 for none. Nothing while the first look is running.
function Locator.Spot()
    if not watch or watch.stage ~= "follow" then return nil end
    return watch.mapID, watch.x, watch.y, watch.grade
end

-- True while a boss fight has the player's spot hidden.
function Locator.Paused()
    return watch ~= nil and watch.waiting == BOSS_FIGHT
end

-- True while the game is not answering: the widget failed, look after look
-- has found nothing, or a boss fight has the player's spot hidden.
function Locator.Down()
    return broken or failedLooks >= FAIL_LOOKS or Locator.Paused()
end
