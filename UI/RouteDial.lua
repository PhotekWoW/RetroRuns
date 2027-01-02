-------------------------------------------------------------------------------
-- RetroRuns -- RouteDial.lua
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- A compass dial for the route inside instances: the player's own map arrow
-- in the middle, and a pointer on the rim toward the route ahead. Near the
-- boss a skull takes the arrow's place.
-------------------------------------------------------------------------------

local _, private = ...
local RR = RetroRuns
local UI = RR.UI
local Locator = private.Locator
local Grips = UI.ScaleGrips

local ACTIVE_SECONDS = 0.25
local IDLE_SECONDS   = 1
local HOLD_SECONDS   = 2

local ICON_PATH    = "Interface\\AddOns\\RetroRuns\\Media\\Icons\\"
local DISC_TEXTURE = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local CHECK_TEXTURE = "Interface\\RaidFrame\\ReadyCheck-Ready"
local SKULL_TEXTURE = "Interface\\TargetingFrame\\UI-TargetingFrame-Skull"
local ARROW_ATLAS  = "UI-WorldMapArrow"

local DIAL_SIZE, ARROW_SIZE, POINTER_SIZE = 84, 36, 20
local START_SCALE, START_OPACITY = 0.8, 0.5
local GRIP_SIZE                 = 16
-- The pause mark that stands in for the arrow while the dial is on hold,
-- and the game's own combat mark, which does when the hold is a boss fight.
local PAUSE_WIDTH, PAUSE_HEIGHT, PAUSE_GAP = 5, 16, 6
local COMBAT_ATLAS, COMBAT_SIZE = "UI-HUD-UnitFrame-Player-CombatIcon", 26
local RIM_PIECES, RIM_THICKNESS = 48, 2
-- Where it starts: off the main panel's top right corner.
local DOCK_GAP, DOCK_DROP       = 10, 24
-- The close button, which sits on the dial's top edge.
local HOVER_ICON                = 16
-- The arrow's copy of the map, in pixels to a yard of floor.
local PIXELS_PER_YARD   = 1.5
local COPY_LEAST        = ARROW_SIZE * 4
local AIM_YARDS         = 25
-- Within this far of the route the pointer follows the route's own direction.
local LANE_YARDS        = 8
local JOIN_YARDS        = 10
-- A line that runs on this far beyond a spot has passed it.
local PASSED_YARDS      = 10
-- Arrived inside ARRIVE_YARDS of the route's end, until LEAVE_YARDS from it.
local ARRIVE_YARDS      = 5
local LEAVE_YARDS       = 15
local CHECK_SIZE        = 30
-- The skull replaces the arrow inside SKULL_YARDS of the boss's map icon, until
-- SKULL_LEAVE_YARDS, with at most SKULL_PATH_YARDS left to walk to it.
local SKULL_YARDS       = 60
local SKULL_LEAVE_YARDS = 70
local SKULL_PATH_YARDS  = 100
-- At the boss the skull stands alone: inside BOSS_YARDS of the icon, or within
-- STRETCH_YARDS of the stretch from the drawn path's end to the icon, until
-- BOSS_LEAVE_YARDS, with at most BOSS_PATH_YARDS left to walk.
local BOSS_YARDS        = 25
local BOSS_LEAVE_YARDS  = 35
local BOSS_PATH_YARDS   = 60
local STRETCH_YARDS     = 10
local SKULL_SIZE, SKULL_OUTLINE_SIZE = 30, 37
local SKULL_PULSE_LOW, SKULL_PULSE_SECONDS = 0.2, 0.6
local NEAREST_SLACK     = 5
local GLIDE_PER_SECOND  = 12
local SNAP_YARDS        = 8
-- Carried: CARRIED_RUN readings in a row, CARRIED_SECONDS apart, each over
-- CARRIED_YARDS a second and CARRIED_TIMES the player's own speed. The hold
-- then lasts until SETTLE_SECONDS of exact readings without one, or
-- ROUGH_SECONDS of rough ones.
local CARRIED_YARDS     = 25
local CARRIED_TIMES     = 2
local CARRIED_SECONDS   = 0.5
local CARRIED_RUN       = 4
local CARRIED_STALE     = 2
local SETTLE_SECONDS    = 1
local ROUGH_SECONDS     = 6
-- The player's arrow is tinted by the direction of travel.
local TRAVEL_PER_SECOND = 5
local TRAVEL_LEAST      = 2
local TINT_PER_SECOND   = 6
local ON_COURSE_DEGREES = 35
local OFF_COURSE_DEGREES = 110
local TINT_STEPS        = 32
local TINT_ON, TINT_NEAR, TINT_OFF = { 0.25, 1, 0.35 }, { 1, 0.85, 0.2 }, { 1, 0.25, 0.2 }

local atan2    = math.atan2 or math.atan
local IsSecret = issecretvalue or function() return false end

local dial
local state = { token = 0 }

-------------------------------------------------------------------------------
-- Where the pointer aims
-------------------------------------------------------------------------------

local function Gap(fromX, fromY, toX, toY)
    return math.sqrt((toX - fromX) ^ 2 + (toY - fromY) ^ 2)
end

-- The spot to aim at, the yards left, where this stretch of the route ends,
-- and the spot on the route nearest the player, for a player at world x, y.
-- polylines are the route's lines in walking order and spots its lone
-- points. The aim runs ahead along the line and stops where the route
-- breaks off.
function RR.RouteDialAim(polylines, spots, playerX, playerY)
    local lineIndex, piece, fraction, offRoute =
        RR.LocatorNearestOnRoute(polylines, playerX, playerY, NEAREST_SLACK)
    if not lineIndex then
        local nearest, nearestGap
        for _, spot in ipairs(spots) do
            local gap = Gap(playerX, playerY, spot[1], spot[2])
            if not nearestGap or gap < nearestGap then nearest, nearestGap = spot, gap end
        end
        if not nearest then return nil end
        return nearest[1], nearest[2], nearestGap, nearest[1], nearest[2]
    end
    local line = polylines[lineIndex]
    local fromX = line[piece - 1][1] + (line[piece][1] - line[piece - 1][1]) * fraction
    local fromY = line[piece - 1][2] + (line[piece][2] - line[piece - 1][2]) * fraction
    local nearX, nearY = fromX, fromY
    local aimX, aimY
    local ahead, left = AIM_YARDS, 0
    while true do
        local toX, toY = line[piece][1], line[piece][2]
        local length = Gap(fromX, fromY, toX, toY)
        if not aimX and length > 0 and length >= ahead then
            aimX = fromX + (toX - fromX) * ahead / length
            aimY = fromY + (toY - fromY) * ahead / length
        end
        ahead, left = ahead - length, left + length
        fromX, fromY = toX, toY
        piece = piece + 1
        if piece > #line then
            local following = polylines[lineIndex + 1]
            if not following
                    or Gap(fromX, fromY, following[1][1], following[1][2]) > JOIN_YARDS then
                break
            end
            lineIndex, line, piece = lineIndex + 1, following, 1
        end
    end
    return aimX or fromX, aimY or fromY, left + offRoute, fromX, fromY, nearX, nearY
end

-- Where a boss is on this floor, as a world point: his own `mapSpot`, or where
-- the journal pins him; nil when he is not on it.
local function BossPoint(uiMapID, bossIndex)
    local boss = bossIndex and RR:GetBossByIndex(bossIndex)
    local spot = boss and boss.mapSpot
    if spot and spot.mapID == uiMapID then
        local floor = state.box
        return { RR.LocatorMapToWorld(floor.topX, floor.leftY, floor.bottomX, floor.rightY, spot.x, spot.y) }
    end
    local pins = boss and C_EncounterJournal and C_EncounterJournal.GetEncountersOnMap
        and C_EncounterJournal.GetEncountersOnMap(uiMapID)
    local box = state.box
    for _, pin in ipairs(type(pins) == "table" and pins or {}) do
        if pin.encounterID == boss.journalEncounterID and type(pin.mapX) == "number"
                and type(pin.mapY) == "number" then
            return { RR.LocatorMapToWorld(box.topX, box.leftY, box.bottomX, box.rightY, pin.mapX, pin.mapY) }
        end
    end
end

-- How far a line runs on after passing a spot; nil for no line.
local function YardsPast(polyline, spot)
    local _, piece, fraction = RR.LocatorNearestOnRoute({ polyline }, spot[1], spot[2], 0)
    if not piece then return nil end
    local fromX = polyline[piece - 1][1] + (polyline[piece][1] - polyline[piece - 1][1]) * fraction
    local fromY = polyline[piece - 1][2] + (polyline[piece][2] - polyline[piece - 1][2]) * fraction
    local left = Gap(fromX, fromY, polyline[piece][1], polyline[piece][2])
    for index = piece + 1, #polyline do
        left = left + Gap(polyline[index - 1][1], polyline[index - 1][2], polyline[index][1], polyline[index][2])
    end
    return left
end

-- Whether a spot lies on past a line's end, not somewhere the line has
-- already been.
local function LiesAhead(polyline, spot)
    local past = YardsPast(polyline, spot)
    return past ~= nil and past <= PASSED_YARDS
end

-- The step's lines and lone points on this floor, as the minimap route has
-- them. A line is carried on to what it leads to, since a drawn path often
-- stops short: the marked spots that follow it in the step, or, for the
-- step's last line, the boss. Only on to what lies ahead of it. Nothing the
-- player is past or done with is kept, and a later leg's spots wait while the
-- leg the panel shows, or one before it, has its own. Third, when one of them
-- leads to the boss: the boss's map icon, where that line ends, how far it runs
-- on past the icon, and the stretch added to reach a near one. Nothing at all
-- on a leg the Radar sits out.
local function ReadRoute(uiMapID)
    local polylines, spots, dueSpots = {}, {}, {}
    local collected = state.box and private.CollectRoute(uiMapID, state.box)
    if not collected or collected.hideRadar then return polylines, spots end
    local behind = collected.behind or {}
    local legEnd = collected.legEnd or math.huge
    for _, line in ipairs(collected.lines) do
        if behind[line.segIndex] then
            -- Walked.
        elseif #line.points > 1 then
            local polyline = { segIndex = line.segIndex, bossRoams = line.bossRoams }
            for index, point in ipairs(line.points) do polyline[index] = point end
            local last = polyline[#polyline]
            if Gap(last[1], last[2], line.dest[1], line.dest[2]) > 1 then
                polyline[#polyline + 1] = line.dest
            end
            polylines[#polylines + 1] = polyline
        else
            spots[#spots + 1] = line.dest
            if line.segIndex <= legEnd then dueSpots[#dueSpots + 1] = line.dest end
        end
    end
    for _, mark in ipairs(collected.marks) do
        if not behind[mark.segIndex] and not mark.finished then
            spots[#spots + 1] = mark.point
            if mark.segIndex <= legEnd then dueSpots[#dueSpots + 1] = mark.point end
            if not mark.ring then
                local leading
                for _, polyline in ipairs(polylines) do
                    if polyline.segIndex < mark.segIndex then leading = polyline end
                end
                if leading and LiesAhead(leading, mark.point) then
                    leading[#leading + 1] = mark.point
                    leading.carried = true
                end
            end
        end
    end
    local last, bossAhead = polylines[#polylines], nil
    if last and not last.carried and last.segIndex == collected.segCount then
        local bossPoint = BossPoint(uiMapID, collected.bossIndex)
        if bossPoint then
            local drawnEnd, stretch = last[#last], nil
            if LiesAhead(last, bossPoint) then
                last[#last + 1] = bossPoint
                if Gap(drawnEnd[1], drawnEnd[2], bossPoint[1], bossPoint[2]) <= BOSS_PATH_YARDS then
                    stretch = { drawnEnd, bossPoint }
                end
            end
            bossAhead = { icon = bossPoint, lineEnd = last[#last], past = YardsPast(last, bossPoint) or 0,
                stretch = stretch, roams = last.bossRoams }
        end
    end
    if #dueSpots > 0 then spots = dueSpots end
    return polylines, spots, bossAhead
end

-- The yards from a spot to the boss's icon, or what stands for them beside the
-- stretch that leads there.
local function YardsToBoss(boss, worldX, worldY)
    local yards = Gap(worldX, worldY, boss.icon[1], boss.icon[2])
    if boss.stretch then
        local _, _, _, aside = RR.LocatorNearestOnRoute({ boss.stretch }, worldX, worldY, 0)
        yards = math.min(yards, aside + BOSS_YARDS - STRETCH_YARDS)
    end
    return yards
end

-------------------------------------------------------------------------------
-- The dial
-------------------------------------------------------------------------------

-- A saved spot is the dial's middle, in screen units from the middle of the
-- screen. With none it sits off the main panel's top right corner.
local function ApplyPosition()
    local anchor = RR:GetSetting("routeDialAnchor", nil)
    local scale = Grips.ClampScale(RR:GetSetting("routeDialScale", START_SCALE))
    dial:SetScale(scale)
    dial:ClearAllPoints()
    if type(anchor) == "table" and anchor.x and anchor.y then
        dial:SetPoint("CENTER", UIParent, "CENTER", anchor.x / scale, anchor.y / scale)
    else
        dial:SetPoint("TOPLEFT", RetroRunsUI, "TOPRIGHT", DOCK_GAP / scale, -DOCK_DROP / scale)
    end
end

local function SavePosition()
    local scale = dial:GetScale()
    local centerX, centerY = dial:GetCenter()
    if centerX and centerY then
        RR:SetSetting("routeDialAnchor", {
            x = math.floor(centerX * scale - (UIParent:GetWidth() or 0) / 2 + 0.5),
            y = math.floor(centerY * scale - (UIParent:GetHeight() or 0) / 2 + 0.5),
        })
    end
end

-- The dial's own art on a frame: background, rim, pointer and the two labels.
local function DrawFace(frame)
    frame.disc = frame:CreateTexture(nil, "BACKGROUND")
    frame.disc:SetTexture(DISC_TEXTURE)
    frame.disc:SetAllPoints()

    frame.rim = {}
    local radius = DIAL_SIZE / 2 - 1
    for index = 1, RIM_PIECES do
        local from = (index - 1) / RIM_PIECES * 2 * math.pi
        local to = index / RIM_PIECES * 2 * math.pi
        local piece = frame:CreateLine(nil, "BORDER")
        piece:SetThickness(RIM_THICKNESS)
        piece:SetStartPoint("CENTER", frame, math.cos(from) * radius, math.sin(from) * radius)
        piece:SetEndPoint("CENTER", frame, math.cos(to) * radius, math.sin(to) * radius)
        frame.rim[index] = piece
    end

    frame.pointer = frame:CreateTexture(nil, "OVERLAY", nil, 3)
    frame.pointer:SetTexture(ICON_PATH .. "EndTriangleFill")
    frame.pointer:SetSize(POINTER_SIZE, POINTER_SIZE)
    frame.pointerRim = frame:CreateTexture(nil, "OVERLAY", nil, 4)
    frame.pointerRim:SetTexture(ICON_PATH .. "EndTriangleRim")
    frame.pointerRim:SetSize(POINTER_SIZE, POINTER_SIZE)

    frame.north = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    frame.north:SetPoint("BOTTOM", frame, "TOP", 0, 10)
    frame.north:SetText(RR.L["N"])
    frame.yards = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    frame.yards:SetPoint("TOP", frame, "BOTTOM", 0, -10)
end

-- The skull for a face's middle, over a red copy of its own shape that is a
-- little larger and shows as an outline.
local function MakeBossSkull(frame)
    local outline = frame:CreateTexture(nil, "ARTWORK", nil, 1)
    outline:SetColorTexture(1, 0, 0, 1)
    outline:SetSize(SKULL_OUTLINE_SIZE, SKULL_OUTLINE_SIZE)
    outline:SetPoint("CENTER")
    local shape = frame:CreateMaskTexture()
    shape:SetTexture(SKULL_TEXTURE, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    shape:SetAllPoints(outline)
    outline:AddMaskTexture(shape)
    outline:Hide()
    local skull = frame:CreateTexture(nil, "ARTWORK", nil, 2)
    skull:SetTexture(SKULL_TEXTURE)
    skull:SetSize(SKULL_SIZE, SKULL_SIZE)
    skull:SetPoint("CENTER")
    skull:Hide()
    frame.skull, frame.skullOutline = skull, outline
end

local function ShowBossSkull(frame, shown)
    frame.skull:SetShown(shown)
    frame.skullOutline:SetShown(shown)
    UI.SetBreathing(frame.skullOutline, shown, SKULL_PULSE_LOW, SKULL_PULSE_SECONDS)
end

-- Paints a face in the route's colors, with the background's opacity and the
-- distance line as set. Returns the line color.
local function PaintFace(frame)
    local lineColor = RR:GetRouteColor("routeLineColor")
    local arrowColor = RR:GetRouteColor("routeArrowColor")
    for _, piece in ipairs(frame.rim) do
        piece:SetColorTexture(lineColor[1], lineColor[2], lineColor[3], 0.9)
    end
    frame.pointer:SetVertexColor(arrowColor[1], arrowColor[2], arrowColor[3], 1)
    frame.pointerRim:SetVertexColor(lineColor[1], lineColor[2], lineColor[3], 1)
    frame.disc:SetVertexColor(0, 0, 0, RR:GetSetting("routeDialOpacity", START_OPACITY))
    frame.yards:SetShown(RR:GetSetting("routeDialDistance", true) == true)
    return lineColor
end

-- The dial's own face, and its pause mark in the rim's color.
local function PaintDial()
    local lineColor = PaintFace(dial)
    for _, bar in ipairs(dial.pause) do
        bar:SetColorTexture(lineColor[1], lineColor[2], lineColor[3], 0.9)
    end
end

-- Turns a face's pointer to a direction on the rim.
local function AimPointer(frame, right, up)
    local rimRadius = DIAL_SIZE / 2 - 1
    local rotation = atan2(right, -up)
    frame.pointer:SetPoint("CENTER", frame, "CENTER", right * rimRadius, up * rimRadius)
    frame.pointer:SetRotation(rotation)
    frame.pointerRim:SetPoint("CENTER", frame, "CENTER", right * rimRadius, up * rimRadius)
    frame.pointerRim:SetRotation(rotation)
end

local function ShowPointer(shown)
    dial.pointer:SetShown(shown)
    dial.pointerRim:SetShown(shown)
end

-- Readies an arrow's copy for a floor: its map, its pin, and a size that
-- puts PIXELS_PER_YARD of the copy to a yard of the floor.
local function DressCopy(copy, uiMapID, box, asset, size)
    copy.width = math.max(COPY_LEAST, math.abs(box.leftY - box.rightY) * PIXELS_PER_YARD)
    copy.height = math.max(COPY_LEAST, math.abs(box.topX - box.bottomX) * PIXELS_PER_YARD)
    copy:SetUiMapID(uiMapID)
    copy:ClearUnits()
    copy:AddUnit("player", asset, size, size, 1, 1, 1, 1, 7, true)
    copy:FinalizeUnits()
    copy:SetSize(copy.width, copy.height)
end

-- Slides a copy so the player's spot on it sits on a frame's middle.
local function SlideCopy(copy, frame, mapX, mapY)
    copy:SetPoint("TOPLEFT", frame, "CENTER", -mapX * copy.width, mapY * copy.height)
end

-- What the dial's middle shows: the player's arrow, or the "check" on
-- arrival or the "skull" near the boss that stands in for it.
local function ShowMiddle(mark)
    dial.check:SetShown(mark == "check")
    dial.copy:SetShown(mark == "arrow")
    ShowBossSkull(dial, mark == "skull")
end

-- On hold: the ring and a mark, with nothing pointing. The mark is the
-- crossed swords in a boss fight and the pause bars otherwise.
local function ShowHold(held, fighting)
    local mark = held and (fighting and "swords" or "bars") or nil
    if mark == state.holdMark then return end
    state.holdMark = mark
    for _, bar in ipairs(dial.pause) do bar:SetShown(mark == "bars") end
    dial.combat:SetShown(mark == "swords")
    if not held then return end
    ShowMiddle(nil)
    ShowPointer(false)
    dial.yards:SetText("")
    state.worldX, state.live, state.arrivedX, state.nearBoss = nil, false, nil, false
end

-- The player's own speed in yards a second, mount, vehicle or glide; nil
-- when the game hides it.
local function OwnSpeed()
    local speed = GetUnitSpeed("player")
    if IsSecret(speed) then return nil end
    speed = speed or 0
    if UnitInVehicle and UnitInVehicle("player") then
        local vehicle = GetUnitSpeed("vehicle")
        if not IsSecret(vehicle) and (vehicle or 0) > speed then speed = vehicle end
    end
    if C_PlayerInfo and C_PlayerInfo.GetGlidingInfo then
        local gliding, _, forward = C_PlayerInfo.GetGlidingInfo()
        if not IsSecret(gliding) and gliding and not IsSecret(forward) and (forward or 0) > speed then
            speed = forward
        end
    end
    return speed
end

-- Whether the player is in a vehicle, and whether they steer it.
local function VehicleRide()
    if not (UnitInVehicle and UnitInVehicle("player")) then return false, false end
    local steering = not UnitControllingVehicle or UnitControllingVehicle("player")
    return true, steering and true or false
end

local function NotePace(what, pace, own)
    if not RR.ZoneLog then return end
    RR:ZoneLog(("[Radar] %s: %.0f yd a second, own speed %s"):format(what, pace,
        own and ("%.0f"):format(own) or "not read"))
end

-- Notes a reading, in yards across the floor, and whether the player is
-- being carried: by a tram, a slipstream, anything the game moves them with.
local function WatchPace(now, yardsX, yardsY, exact)
    local from = state.paceFrom
    if not from or now - from.at > CARRIED_STALE then
        state.paceFrom = { at = now, x = yardsX, y = yardsY }
        state.calmAt, state.exactAt = nil, nil
        return
    end
    if now - from.at < CARRIED_SECONDS then return end
    local pace = Gap(from.x, from.y, yardsX, yardsY) / (now - from.at)
    from.at, from.x, from.y = now, yardsX, yardsY
    local fast = pace > CARRIED_YARDS
    local own = fast and OwnSpeed()
    local carried = fast and (not own or pace > own * CARRIED_TIMES)
    state.fastRun = carried and (state.fastRun or 0) + 1 or 0
    -- A fast stretch on foot that the player's own speed accounts for, for
    -- /rr diag, as are the hold's start and end below.
    local ownPace = fast and not carried and not state.inVehicle
    if ownPace and not state.ownPace then NotePace("fast, not carried", pace, own) end
    state.ownPace = ownPace
    if carried then
        state.calmAt, state.exactAt = nil, nil
        if state.fastRun >= CARRIED_RUN and not state.carried then
            state.carried = true
            NotePace("carried, on hold", pace, own)
        end
    elseif state.carried then
        -- A rough reading can sit still while the ride goes on.
        state.calmAt = state.calmAt or now
        state.exactAt = exact and (state.exactAt or now) or nil
        if now - state.calmAt >= ROUGH_SECONDS
                or state.exactAt and now - state.exactAt >= SETTLE_SECONDS then
            state.carried = false
            NotePace("no longer carried", pace, OwnSpeed())
        end
    end
end

-- The close button and the corner grips show while the cursor is over the
-- dial.
local function ShowHover(hovered)
    state.hovered = hovered
    dial.close:SetShown(hovered)
    Grips.Refresh(dial)
end

local OnDialUpdate

local function BuildDial()
    dial = CreateFrame("Frame", nil, UIParent)
    dial:SetSize(DIAL_SIZE, DIAL_SIZE)
    dial:SetFrameStrata("LOW")
    dial:SetClampedToScreen(true)
    dial:SetMovable(true)
    dial:EnableMouse(true)
    dial:RegisterForDrag("LeftButton")
    dial:SetScript("OnDragStart", function(self) self:StartMoving() end)
    dial:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePosition()
        ApplyPosition()
    end)

    DrawFace(dial)
    dial.check = dial:CreateTexture(nil, "ARTWORK")
    dial.check:SetTexture(CHECK_TEXTURE)
    dial.check:SetSize(CHECK_SIZE, CHECK_SIZE)
    dial.check:SetPoint("CENTER")
    dial.check:Hide()
    MakeBossSkull(dial)
    dial.pause = {}
    for index = 1, 2 do
        local bar = dial:CreateTexture(nil, "ARTWORK")
        bar:SetSize(PAUSE_WIDTH, PAUSE_HEIGHT)
        bar:SetPoint("CENTER", dial, "CENTER", (index * 2 - 3) * (PAUSE_WIDTH + PAUSE_GAP) / 2, 0)
        bar:Hide()
        dial.pause[index] = bar
    end
    dial.combat = dial:CreateTexture(nil, "ARTWORK")
    dial.combat:SetAtlas(COMBAT_ATLAS)
    dial.combat:SetSize(COMBAT_SIZE, COMBAT_SIZE)
    dial.combat:SetPoint("CENTER")
    dial.combat:Hide()

    -- The game's arrow is drawn only inside its copy of the map, at the
    -- player's spot, so the copy slides to keep that spot on the dial's middle.
    dial.copy = CreateFrame("UnitPositionFrame", nil, dial)
    dial.copy:SetFrameLevel(dial:GetFrameLevel() + 2)
    if dial.copy.EnableMouse then dial.copy:EnableMouse(false) end

    -- Shown on hover: a way to switch it off.
    dial.close = UI.MakeRetroCloseButton(dial)
    dial.close:SetSize(HOVER_ICON, HOVER_ICON)
    dial.close:SetPoint("BOTTOMRIGHT", dial, "TOPRIGHT", 0, 0)
    dial.close:SetFrameLevel(dial:GetFrameLevel() + 10)
    dial.close:SetScript("OnClick", function()
        RR:SetSetting("routeDial", false)
        RR:RefreshRouteDial()
        RR:Print(RR.L["Radar Dial disabled. It can be re-enabled in Settings -> Radar."])
        if UI.RefreshSettingsControls then UI.RefreshSettingsControls() end
    end)

    -- Corner grips scale it. A dial still docked to the panel stays docked
    -- unless the drag had to move it.
    Grips.Attach(dial, {
        inset = GRIP_SIZE / 2, size = GRIP_SIZE,
        lit = function() return state.hovered == true end,
        commit = function(_, scale, reanchored)
            RR:SetSetting("routeDialScale", scale)
            if reanchored or RR:GetSetting("routeDialAnchor", nil) then SavePosition() end
            ApplyPosition()
            if UI.RefreshSettingsControls then UI.RefreshSettingsControls() end
        end,
    })

    dial:SetScript("OnUpdate", OnDialUpdate)
    dial:Hide()
    ApplyPosition()
    PaintDial()
    ShowHover(false)
end

-- A new floor: its size in yards, and the arrow's copy sized to it. A ride
-- under way goes on across it.
local function SetFloor(uiMapID)
    state.floor, state.mapX, state.mapY, state.worldX = uiMapID, nil, nil, nil
    state.tint, state.tintStep, state.arrivedX, state.nearBoss = nil, nil, nil, false
    state.paceFrom, state.fastRun = nil, 0
    state.box = uiMapID and RR.LocatorFloorBox(uiMapID) or nil
    dial.copy:Hide()
    if not state.box then return end
    state.yardsAcross = math.abs(state.box.leftY - state.box.rightY)
    state.yardsDown = math.abs(state.box.topX - state.box.bottomX)
    DressCopy(dial.copy, uiMapID, state.box, ARROW_ATLAS, ARROW_SIZE)
end

-- Green on course, through yellow, to red when heading away. White, the
-- arrow's own color, while standing: there is no travel to judge by.
local function CourseTint(aimX, aimY, fromX, fromY, reach)
    local speed = math.sqrt(state.travelX ^ 2 + state.travelY ^ 2)
    if speed < TRAVEL_LEAST then return 1, 1, 1 end
    local along = ((aimX - fromX) * state.travelX + (aimY - fromY) * state.travelY) / (reach * speed)
    local degrees = math.deg(math.acos(math.max(-1, math.min(1, along))))
    local share = (degrees - ON_COURSE_DEGREES) / (OFF_COURSE_DEGREES - ON_COURSE_DEGREES) * 2
    share = math.max(0, math.min(2, share))
    local from, to = TINT_ON, TINT_NEAR
    if share > 1 then from, to, share = TINT_NEAR, TINT_OFF, share - 1 end
    return from[1] + (to[1] - from[1]) * share, from[2] + (to[2] - from[2]) * share,
           from[3] + (to[3] - from[3]) * share
end

-- Eases the player's arrow toward a color.
local function TintArrow(red, green, blue, elapsed)
    local tint = state.tint
    if not tint then
        tint = { red, green, blue }
        state.tint = tint
    else
        local blend = math.min(1, elapsed * TINT_PER_SECOND)
        tint[1] = tint[1] + (red - tint[1]) * blend
        tint[2] = tint[2] + (green - tint[2]) * blend
        tint[3] = tint[3] + (blue - tint[3]) * blend
    end
    local step = math.floor(tint[1] * TINT_STEPS + 0.5) * 10000
        + math.floor(tint[2] * TINT_STEPS + 0.5) * 100 + math.floor(tint[3] * TINT_STEPS + 0.5)
    if step ~= state.tintStep then
        state.tintStep = step
        dial.copy:SetUnitColor("player", tint[1], tint[2], tint[3], 1)
    end
end

-- "here" at the boss, "ahead" on the way to it and close, else false. endX,
-- endY is where the stretch being followed ends. A boss that roams the floor
-- is "here" anywhere on it.
local function BossNearness(playerX, playerY, endX, endY, yardsLeft)
    local boss, was = state.bossAhead, state.nearBoss
    if not boss or Gap(endX, endY, boss.lineEnd[1], boss.lineEnd[2]) >= 1 then return false end
    if boss.roams then return "here" end
    local toWalk = yardsLeft - boss.past
    local toBoss = YardsToBoss(boss, playerX, playerY)
    if toBoss <= BOSS_YARDS and toWalk <= BOSS_PATH_YARDS
            or was == "here" and toBoss <= BOSS_LEAVE_YARDS then
        return "here"
    end
    local toIcon = Gap(playerX, playerY, boss.icon[1], boss.icon[2])
    if toIcon <= SKULL_YARDS and toWalk <= SKULL_PATH_YARDS
            or was and toIcon <= SKULL_LEAVE_YARDS then
        return "ahead"
    end
    return false
end

-- Each drawn frame: the arrow held on the middle and tinted, and the pointer
-- turned to the aim.
OnDialUpdate = function(_, elapsed)
    local hovered = dial:IsMouseOver() or dial.close:IsMouseOver()
    if hovered ~= state.hovered then ShowHover(hovered) end

    local now = GetTime()
    local mapID, mapX, mapY, grade = Locator.Spot()
    local jumped = false
    if state.box and mapID == state.floor and grade and grade > 0 then
        WatchPace(now, mapX * state.yardsAcross, mapY * state.yardsDown, grade == 2)
        local jump = state.mapX and Gap(state.mapX * state.yardsAcross, state.mapY * state.yardsDown,
            mapX * state.yardsAcross, mapY * state.yardsDown)
        if not jump or jump > SNAP_YARDS then
            state.mapX, state.mapY, jumped = mapX, mapY, true
        else
            local blend = math.min(1, elapsed * GLIDE_PER_SECOND)
            state.mapX = state.mapX + (mapX - state.mapX) * blend
            state.mapY = state.mapY + (mapY - state.mapY) * blend
        end
        state.seenAt = now
    elseif state.mapX and now - (state.seenAt or 0) > HOLD_SECONDS then
        state.mapX, state.mapY = nil, nil
    end

    -- A boss fight, a flight, a ride, no reading, or being carried: on hold.
    if state.paused or not state.mapX or state.carried then
        ShowHold(true, state.fighting)
        return
    end
    ShowHold(false)
    SlideCopy(dial.copy, dial, state.mapX, state.mapY)
    -- What the settings sample mirrors.
    state.live, state.arrived, state.aimRight, state.aimUp, state.yardsText = true, false, nil, nil, ""

    local box = state.box
    local playerX, playerY = RR.LocatorMapToWorld(box.topX, box.leftY, box.bottomX, box.rightY,
        state.mapX, state.mapY)
    if state.worldX and not jumped and elapsed > 0 then
        local blend = math.min(1, elapsed * TRAVEL_PER_SECOND)
        state.travelX = state.travelX + ((playerX - state.worldX) / elapsed - state.travelX) * blend
        state.travelY = state.travelY + ((playerY - state.worldY) / elapsed - state.travelY) * blend
    else
        state.travelX, state.travelY = 0, 0
    end
    state.worldX, state.worldY = playerX, playerY

    local aimX, aimY, yardsLeft, endX, endY, nearX, nearY =
        RR.RouteDialAim(state.polylines, state.spots, playerX, playerY)
    if not aimX then
        state.arrivedX, state.nearBoss = nil, false
        ShowMiddle("arrow")
        ShowPointer(false)
        dial.yards:SetText("")
        TintArrow(1, 1, 1, elapsed)
        return
    end
    -- At the boss: the skull alone, until the fight or the player is well clear.
    state.nearBoss = BossNearness(playerX, playerY, endX, endY, yardsLeft)
    if state.nearBoss == "here" then
        state.arrivedX = nil
        ShowMiddle("skull")
        ShowPointer(false)
        dial.yards:SetText("")
        TintArrow(1, 1, 1, elapsed)
        return
    end
    state.yardsText = RR.L["%d yd"]:format(math.floor(yardsLeft + 0.5))
    dial.yards:SetText(state.yardsText)
    -- Once arrived it stays arrived until the player is well clear of that
    -- end, or the route has a new one.
    local endGap = Gap(playerX, playerY, endX, endY)
    local sameEnd = state.arrivedX ~= nil and Gap(endX, endY, state.arrivedX, state.arrivedY) < 1
    -- In the lane the pointer follows the route's own direction; further out,
    -- and as the route's end nears, it points from where the player stands.
    local fromX, fromY = playerX, playerY
    if nearX then
        local stray = (Gap(playerX, playerY, nearX, nearY) - LANE_YARDS) / LANE_YARDS
        local closing = 1 - Gap(nearX, nearY, aimX, aimY) / AIM_YARDS
        local share = math.max(0, math.min(1, math.max(stray, closing)))
        fromX, fromY = nearX + (playerX - nearX) * share, nearY + (playerY - nearY) * share
    end
    local right, up = RR.LocatorMinimapOffset(aimX, aimY, fromX, fromY, 1)
    local reach = math.sqrt(right * right + up * up)
    local arrived = endGap < ARRIVE_YARDS or (sameEnd and endGap < LEAVE_YARDS)
    if arrived or reach < 1 then
        state.arrivedX, state.arrivedY = arrived and endX or nil, arrived and endY or nil
        state.arrived = arrived
        ShowMiddle(arrived and "check" or state.nearBoss and "skull" or "arrow")
        ShowPointer(false)
        TintArrow(1, 1, 1, elapsed)
        return
    end
    state.arrivedX = nil
    ShowMiddle(state.nearBoss and "skull" or "arrow")
    local red, green, blue = CourseTint(aimX, aimY, fromX, fromY, reach)
    TintArrow(red, green, blue, elapsed)
    right, up = right / reach, up / reach

    state.aimRight, state.aimUp = right, up
    AimPointer(dial, right, up)

    ShowPointer(true)
end

-------------------------------------------------------------------------------
-- Starting and stopping
-------------------------------------------------------------------------------

local Tick

local function HideDial()
    if dial then
        dial:Hide()
        ShowHover(false)
    end
    state.mapX, state.mapY, state.worldX, state.live = nil, nil, nil, false
    state.paceFrom, state.fastRun, state.carried, state.nearBoss = nil, 0, false, false
end

local function Schedule(token, seconds)
    state.waitID = (state.waitID or 0) + 1
    local waitID = state.waitID
    C_Timer.After(seconds, function()
        if waitID == state.waitID then Tick(token) end
    end)
end

-- Keeps the route on the current floor up to date, and the player's spot
-- watched for as long as the dial has a route to point along.
Tick = function(token)
    if token ~= state.token then return end
    local following = RR:GetSetting("radarEnabled", true) ~= false
        and RR:GetSetting("routeDial", true) == true and IsInInstance()
        and Locator.Alone() and RR.currentRaid
        and not RR:IsRouteStoodDownRun() and not RR:IsActiveRouteComplete()
    Locator.Watch(following and true or false, "dial")
    -- Hidden when the game is not answering at all; a boss fight only holds it.
    if not following or (Locator.Down() and not Locator.Paused()) then
        HideDial()
        state.floor, state.box = nil, nil
        return Schedule(token, IsInInstance() and ACTIVE_SECONDS or IDLE_SECONDS)
    end
    state.fighting = Locator.Paused()
    -- A vehicle the game steers is a ride, like a flight.
    local inVehicle, steering = VehicleRide()
    local riding = inVehicle and not steering
    if inVehicle ~= (state.inVehicle or false) or riding ~= (state.riding or false) then
        state.inVehicle, state.riding = inVehicle, riding
        if RR.ZoneLog then
            RR:ZoneLog("[Radar] " .. (riding and "a ride: on hold"
                or inVehicle and "in a vehicle, steering" or "out of the vehicle"))
        end
    end
    state.paused = state.fighting or riding or (UnitOnTaxi and UnitOnTaxi("player")) or false
    local uiMapID = C_Map.GetBestMapForUnit("player")
    if IsSecret(uiMapID) then uiMapID = nil end
    if not dial then BuildDial() end
    if uiMapID ~= state.floor then SetFloor(uiMapID) end
    state.polylines, state.spots, state.bossAhead = ReadRoute(uiMapID)
    if #state.polylines == 0 and #state.spots == 0 then
        HideDial()
        return Schedule(token, ACTIVE_SECONDS)
    end
    PaintDial()
    dial:Show()
    Schedule(token, ACTIVE_SECONDS)
end

-- Starts the dial when the setting is on and stops it when off.
function RR:RefreshRouteDial()
    state.token = state.token + 1
    HideDial()
    state.floor, state.box = nil, nil
    if self:GetSetting("radarEnabled", true) ~= false and self:GetSetting("routeDial", true) then
        Tick(state.token)
    else
        Locator.Watch(false, "dial")
    end
end

-- Re-applies the dial's saved place, size, background and distance line.
function RR:ApplyRouteDialLook()
    if not dial then return end
    ApplyPosition()
    PaintDial()
end

-------------------------------------------------------------------------------
-- The samples on the Radar settings page: a minimap with a route across it,
-- and the dial as it is set. Both carry the player's own arrow, and the dial
-- mirrors the real one while that is pointing.
-------------------------------------------------------------------------------

local SAMPLE_MAP     = 96
local SAMPLE_GROUND  = { 0.24, 0.20, 0.15 }
-- From the minimap's middle, in pixels right and up.
local SAMPLE_ROUTE   = { { 0, 0 }, { 14, 30 }, { 40, 12 } }
local SAMPLE_STRIDE  = 12
local SAMPLE_YARDS   = 42
local SAMPLE_OFF     = 0.35
local SAMPLE_SCALE_MOST = 1.2
-- From the map sample's middle to the dial sample's.
local SAMPLE_GAP        = 180
local SAMPLE_MAP_ARROW  = 20

-- Where the player is: the dial's own spot while it runs, else the
-- tracker's, else the game's, which it gives outside instances.
local function SampleSpot()
    if state.live then return state.floor, state.mapX, state.mapY end
    local mapID, mapX, mapY, grade = Locator.Spot()
    if grade and grade > 0 then return mapID, mapX, mapY end
    mapID = C_Map.GetBestMapForUnit("player")
    if not mapID or IsSecret(mapID) then return nil end
    local position = C_Map.GetPlayerMapPosition(mapID, "player")
    if not position then return nil end
    mapX, mapY = position:GetXY()
    if not mapX or IsSecret(mapX) then return nil end
    return mapID, mapX, mapY
end

local function MakeSampleArrow(frame)
    local copy = CreateFrame("UnitPositionFrame", nil, frame)
    copy:SetFrameLevel(frame:GetFrameLevel() + 2)
    if copy.EnableMouse then copy:EnableMouse(false) end
    copy:Hide()
    return copy
end

-- Holds a sample's arrow on its frame's middle, or hides it with no spot.
local function PlaceSampleArrow(copy, frame, size, mapID, mapX, mapY)
    if mapID and copy.mapID ~= mapID then
        local box = RR.LocatorFloorBox(mapID)
        copy.mapID = box and mapID or nil
        if box then DressCopy(copy, mapID, box, ARROW_ATLAS, size) end
    end
    if not mapID or copy.mapID ~= mapID then
        copy:Hide()
        return
    end
    SlideCopy(copy, frame, mapX, mapY)
    copy:Show()
end

function UI.BuildLocatorPreview(host)
    local preview = CreateFrame("Frame", nil, host)
    preview:SetAllPoints(host)

    local map = CreateFrame("Frame", nil, preview)
    map:SetSize(SAMPLE_MAP, SAMPLE_MAP)
    map:SetPoint("CENTER")
    local ground = map:CreateTexture(nil, "BACKGROUND")
    ground:SetTexture(DISC_TEXTURE)
    ground:SetAllPoints()
    ground:SetVertexColor(SAMPLE_GROUND[1], SAMPLE_GROUND[2], SAMPLE_GROUND[3], 1)
    map.lines, map.chevrons = {}, {}
    for index = 1, #SAMPLE_ROUTE - 1 do
        local from, to = SAMPLE_ROUTE[index], SAMPLE_ROUTE[index + 1]
        local line = map:CreateLine(nil, "ARTWORK")
        line:SetThickness(2.5)
        line:SetStartPoint("CENTER", map, from[1], from[2])
        line:SetEndPoint("CENTER", map, to[1], to[2])
        map.lines[index] = line
        local deltaX, deltaY = to[1] - from[1], to[2] - from[2]
        local length = math.sqrt(deltaX * deltaX + deltaY * deltaY)
        for along = SAMPLE_STRIDE, length - SAMPLE_STRIDE / 2, SAMPLE_STRIDE do
            local chevron = map:CreateTexture(nil, "OVERLAY", nil, 1)
            chevron:SetTexture(ICON_PATH .. "Chevron")
            chevron:SetSize(10, 10)
            chevron:SetPoint("CENTER", map, "CENTER", from[1] + deltaX * along / length,
                from[2] + deltaY * along / length)
            chevron:SetRotation(atan2(deltaX, -deltaY))
            map.chevrons[#map.chevrons + 1] = chevron
        end
    end
    local last, before = SAMPLE_ROUTE[#SAMPLE_ROUTE], SAMPLE_ROUTE[#SAMPLE_ROUTE - 1]
    map.endFill = map:CreateTexture(nil, "OVERLAY", nil, 3)
    map.endFill:SetTexture(ICON_PATH .. "EndTriangleFill")
    map.endRim = map:CreateTexture(nil, "OVERLAY", nil, 4)
    map.endRim:SetTexture(ICON_PATH .. "EndTriangleRim")
    for _, marker in ipairs({ map.endFill, map.endRim }) do
        marker:SetSize(12, 12)
        marker:SetPoint("CENTER", map, "CENTER", last[1], last[2])
        marker:SetRotation(atan2(last[1] - before[1], -(last[2] - before[2])))
    end
    map.arrow = MakeSampleArrow(map)

    local sample = CreateFrame("Frame", nil, preview)
    sample:SetSize(DIAL_SIZE, DIAL_SIZE)
    DrawFace(sample)
    sample.check = sample:CreateTexture(nil, "ARTWORK")
    sample.check:SetTexture(CHECK_TEXTURE)
    sample.check:SetSize(CHECK_SIZE, CHECK_SIZE)
    sample.check:SetPoint("CENTER")
    sample.check:Hide()
    MakeBossSkull(sample)
    sample.arrow = MakeSampleArrow(sample)
    local first, second = SAMPLE_ROUTE[1], SAMPLE_ROUTE[2]
    local reach = math.sqrt((second[1] - first[1]) ^ 2 + (second[2] - first[2]) ^ 2)
    local sampleRight, sampleUp = (second[1] - first[1]) / reach, (second[2] - first[2]) / reach

    -- Each drawn frame: the arrows on the player's spot, and the dial's
    -- pointer, check, skull and distance as the real dial has them.
    local function Mirror()
        local mapID, mapX, mapY = SampleSpot()
        PlaceSampleArrow(map.arrow, map, SAMPLE_MAP_ARROW, mapID, mapX, mapY)
        PlaceSampleArrow(sample.arrow, sample, ARROW_SIZE, mapID, mapX, mapY)
        local live = state.live == true
        local arrived = live and state.arrived == true
        local nearBoss = live and not arrived and state.nearBoss and true or false
        sample.check:SetShown(arrived)
        ShowBossSkull(sample, nearBoss)
        if arrived or nearBoss then sample.arrow:Hide() end
        local pointing = not live or state.aimRight ~= nil
        if live and state.aimRight then
            AimPointer(sample, state.aimRight, state.aimUp)
        else
            AimPointer(sample, sampleRight, sampleUp)
        end
        sample.pointer:SetShown(pointing)
        sample.pointerRim:SetShown(pointing)
        sample.yards:SetText(live and state.yardsText or RR.L["%d yd"]:format(SAMPLE_YARDS))
        local tint = live and state.tint
        local step = tint and state.tintStep or 0
        if step ~= sample.tintStep and sample.arrow.mapID then
            sample.tintStep = step
            sample.arrow:SetUnitColor("player", tint and tint[1] or 1, tint and tint[2] or 1,
                tint and tint[3] or 1, 1)
        end
    end

    function preview:Refresh()
        local lineColor = PaintFace(sample)
        local arrowColor = RR:GetRouteColor("routeArrowColor")
        for _, line in ipairs(map.lines) do
            line:SetColorTexture(lineColor[1], lineColor[2], lineColor[3], 1)
        end
        for _, chevron in ipairs(map.chevrons) do
            chevron:SetVertexColor(arrowColor[1], arrowColor[2], arrowColor[3], 1)
        end
        map.endFill:SetVertexColor(arrowColor[1], arrowColor[2], arrowColor[3], 1)
        map.endRim:SetVertexColor(lineColor[1], lineColor[2], lineColor[3], 1)
        private.SettleRouteComet(map.chevrons, #map.chevrons)
        local radarOn = RR:GetSetting("radarEnabled", true) ~= false
        map:SetAlpha(radarOn and RR:GetSetting("minimapRoute", true) == true and 1 or SAMPLE_OFF)
        -- The dial at its own size, up to what the strip has room for.
        local scale = math.min(SAMPLE_SCALE_MOST,
            Grips.ClampScale(RR:GetSetting("routeDialScale", START_SCALE)))
        sample:SetScale(scale)
        -- The pair centered in the strip, from the map's left edge to the
        -- dial's right edge at the dial's size.
        local mapCenter = -(SAMPLE_GAP - SAMPLE_MAP / 2 + DIAL_SIZE * scale / 2) / 2
        map:ClearAllPoints()
        map:SetPoint("CENTER", preview, "CENTER", mapCenter, 0)
        sample:ClearAllPoints()
        sample:SetPoint("CENTER", preview, "CENTER", (mapCenter + SAMPLE_GAP) / scale, 0)
        sample:SetAlpha(radarOn and RR:GetSetting("routeDial", true) == true and 1 or SAMPLE_OFF)
    end
    -- While the samples show inside an instance the tracker is asked for the
    -- spot, so the arrows draw with the dial off or no route on the floor.
    preview:SetScript("OnShow", function(self)
        Locator.Watch(IsInInstance() and Locator.Alone(), "sample")
        self:Refresh()
    end)
    preview:SetScript("OnHide", function() Locator.Watch(false, "sample") end)
    preview:SetScript("OnUpdate", Mirror)
    return preview
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", function() RR:RefreshRouteDial() end)
