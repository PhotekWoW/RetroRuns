-------------------------------------------------------------------------------
-- RetroRuns -- MinimapRoute.lua
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Draws the active step's route on the minimap inside instances, placed from
-- a position fix taken a few times a second while the player moves.
-------------------------------------------------------------------------------

local RR = RetroRuns

local ANCHOR_COUNT     = 5
local HELD_COUNT       = 3
local CANDIDATE_POOL   = 10
local ROUTED_TOLERANCE = 1.5
local FIX_RATE         = 4
local FULL_FIX_SECONDS = 10
local IDLE_SECONDS     = 1
local REST_SECONDS     = 0.1
local FOCUS_RETURN_SECONDS = 2
local FOCUS_RETURN_TRIES = 5
local TAXI_PIN_TYPE    = (Enum and Enum.SuperTrackingMapPinType
    and Enum.SuperTrackingMapPinType.TaxiNode) or 2

local ICON_PATH      = "Interface\\AddOns\\RetroRuns\\Media\\Icons\\"
local SKULL_TEXTURE  = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8"
local STAR_TEXTURE   = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"
local DOT_TEXTURE    = "Interface\\MINIMAP\\TempleofKotmogu_ball_cyan"
local LINE_COLOR     = { 0.95, 0.35, 0.78 }
local CHEVRON_COLOR  = { 0.30, 0.80, 1.00 }
local RARE_TINT      = { 0.949, 0.349, 0.780 }
local MARK_TEXTURES  = {
    vendor = ICON_PATH .. "CoinStack", quest = ICON_PATH .. "QuestMarker",
    chest = ICON_PATH .. "ChestIcon", key = ICON_PATH .. "KeyIcon",
    door = ICON_PATH .. "DoorIcon", rare = SKULL_TEXTURE,
    talk = "Interface\\GossipFrame\\GossipGossipIcon",
}

local LINE_POOL, CHEVRON_POOL, ICON_POOL, RING_POOL, PULSE_POOL = 64, 96, 32, 8, 8
local LINE_THICKNESS    = 2.5
local CHEVRON_SIZE      = 10
local CHEVRON_STRIDE    = 14
local CHEVRON_PAD       = 6
local CHEVRON_MIN       = 30
local ICON_SIZE         = 15
local LABEL_STAR_SIZE   = 10
local END_SIZE          = 12
local DOT_SIZE          = 7
local RING_SIZE         = 20
local TRIM_RANGE        = 25
local TRIM_SLACK        = 5
local SMOOTH_PER_SECOND = 12
local SNAP_YARDS        = 60
local JUMP_SLACK        = 8
local TOP_SPEED         = 60

local atan2    = math.atan2 or math.atan
local IsSecret = issecretvalue or function() return false end

local route = { token = 0, routed = {}, velocityX = 0, velocityY = 0 }

-------------------------------------------------------------------------------
-- When the route draws
-------------------------------------------------------------------------------

local function MinimapRotates()
    local readCVar = (C_CVar and C_CVar.GetCVar) or GetCVar
    return readCVar("rotateMinimap") == "1"
end

-- True when this instance may take fixes: the setting is on, the minimap is
-- north up, and the instance has flight masters to measure against.
function RR:MinimapRouteAllowed(instanceMapID, ignoreRotation)
    if not self:GetSetting("minimapRoute", true) or self.locatorPaused then return false end
    if not IsInInstance() or (MinimapRotates() and not ignoreRotation) then return false end
    local data = self.LocatorData
    if not data or not instanceMapID or not data.homeContinent[instanceMapID] then return false end
    if data.flickers[instanceMapID] and not self:GetSetting("minimapRouteFlicker", false) then
        return false
    end
    return true
end

-------------------------------------------------------------------------------
-- The route on the current floor
-------------------------------------------------------------------------------

local function ToWorld(box, point)
    local worldX, worldY = RR.LocatorMapToWorld(box.topX, box.leftY, box.bottomX,
        box.rightY, point[1], point[2])
    return { worldX, worldY }
end

-- The active step's paths and marks on one floor, in world coordinates.
local function CollectRoute(uiMapID, box)
    local collected = { lines = {}, marks = {} }
    if RR:IsRouteStoodDownRun() or RR:IsActiveRouteComplete() then return collected end
    local step = RR.state and RR.state.activeStep
    if RR:IsDetectingLayout() then step = RR:LayoutStartStep() end
    if not step or not step.segments then return collected end
    local stepIndex = step.step or step.priority or 0
    for _, seg in ipairs(RR:PickLineSegs(step, uiMapID) or {}) do
        local segIndex = 0
        for index, candidate in ipairs(step.segments) do
            if candidate == seg then segIndex = index end
        end
        local open = not seg.drawWhenOpen
            or RR:IsSegGateOpen(stepIndex, seg, segIndex, step.segments)
        local points = open and RR:ResolveSegPoints(seg)
        if points and #points > 0 then
            if seg.kind ~= "poi" then
                local polyline = {}
                for index, point in ipairs(points) do polyline[index] = ToWorld(box, point) end
                collected.lines[#collected.lines + 1] = {
                    points = polyline, segIndex = segIndex,
                    dest = seg.navPoint and ToWorld(box, seg.navPoint) or polyline[#polyline],
                    skull = seg.endpointKind == "skull",
                }
            end
            if seg.highlightCircle then
                collected.marks[#collected.marks + 1] = { segIndex = segIndex, ring = true,
                    point = ToWorld(box, seg.navPoint or points[#points]) }
            end
            local marks = seg.markAllPoints and points or { seg.navPoint or points[#points] }
            if seg.kind == "poi" and not seg.noMarker then
                -- Stars and talk bubbles pulse; the other kinds hold still.
                local texture = seg.poiIcon or MARK_TEXTURES[seg.poiKind]
                local pulses = not texture or seg.poiKind == "talk"
                for _, point in ipairs(marks) do
                    collected.marks[#collected.marks + 1] = { segIndex = segIndex,
                        point = ToWorld(box, point), texture = texture or STAR_TEXTURE,
                        pulse = pulses and ICON_SIZE or nil,
                        tint = seg.poiKind == "rare" and RARE_TINT or nil }
                end
            elseif seg.kind == "poi" and seg.mapLabel and not seg.highlightCircle then
                -- A spot marked only by its label on the world map gets a small star.
                for _, point in ipairs(marks) do
                    collected.marks[#collected.marks + 1] = { segIndex = segIndex,
                        point = ToWorld(box, point), texture = STAR_TEXTURE,
                        pulse = LABEL_STAR_SIZE }
                end
            end
        end
    end
    return collected
end

-------------------------------------------------------------------------------
-- Drawing
-------------------------------------------------------------------------------

local function MakeLine(layer)
    local line = layer:CreateLine(nil, "ARTWORK")
    line:SetThickness(LINE_THICKNESS)
    line:SetColorTexture(LINE_COLOR[1], LINE_COLOR[2], LINE_COLOR[3], 1)
    return line
end

local function MakeChevron(layer)
    local texture = layer:CreateTexture(nil, "OVERLAY", nil, 1)
    texture:SetTexture(ICON_PATH .. "Chevron")
    texture:SetVertexColor(CHEVRON_COLOR[1], CHEVRON_COLOR[2], CHEVRON_COLOR[3], 1)
    texture:SetSize(CHEVRON_SIZE, CHEVRON_SIZE)
    return texture
end

local function MakeIcon(layer)
    return layer:CreateTexture(nil, "OVERLAY", nil, 3)
end

local function MakePulse(layer)
    return layer:CreateTexture(nil, "OVERLAY", nil, 3)
end

local function MakeRing(layer)
    local texture = layer:CreateTexture(nil, "OVERLAY", nil, 2)
    texture:SetTexture(ICON_PATH .. "RingCircle")
    texture:SetVertexColor(1, 0, 0, 1)
    texture:SetSize(RING_SIZE, RING_SIZE)
    return texture
end

local function GetLayer()
    if route.layer then return route.layer end
    local layer = CreateFrame("Frame", nil, Minimap)
    layer:SetAllPoints(Minimap)
    layer:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    layer.lines, layer.chevrons, layer.icons, layer.rings, layer.pulses = {}, {}, {}, {}, {}
    route.layer = layer
    return layer
end

local function PoolItem(poolName, index, make)
    local pool = route.layer[poolName]
    local item = pool[index]
    if not item then
        item = make(route.layer)
        pool[index] = item
    end
    return item
end

local function HideFrom(pool, firstIndex)
    for index = firstIndex, #pool do pool[index]:Hide() end
end

local function HideEverything()
    local layer = route.layer
    if not layer then return end
    HideFrom(layer.lines, 1)
    HideFrom(layer.chevrons, 1)
    HideFrom(layer.icons, 1)
    HideFrom(layer.rings, 1)
    HideFrom(layer.pulses, 1)
end

local function PlaceIcon(used, spotX, spotY, texture, size, rotation, tint)
    if used.icons >= ICON_POOL then return end
    used.icons = used.icons + 1
    local icon = PoolItem("icons", used.icons, MakeIcon)
    icon:SetTexture(texture)
    icon:SetVertexColor(tint and tint[1] or 1, tint and tint[2] or 1, tint and tint[3] or 1, 1)
    icon:SetSize(size, size)
    icon:SetRotation(rotation or 0)
    icon:ClearAllPoints()
    icon:SetPoint("CENTER", Minimap, "CENTER", spotX, spotY)
    icon:Show()
end

-- Chevrons every CHEVRON_STRIDE pixels, counted from the leg's own start.
local function PlaceChevrons(used, pixels, startOffset, inside)
    local lengths, total = {}, 0
    for index = 2, #pixels do
        local deltaX = pixels[index][1] - pixels[index - 1][1]
        local deltaY = pixels[index][2] - pixels[index - 1][2]
        lengths[index] = math.sqrt(deltaX * deltaX + deltaY * deltaY)
        total = total + lengths[index]
    end
    if total + startOffset < CHEVRON_MIN then return end
    local target = CHEVRON_STRIDE - (startOffset % CHEVRON_STRIDE)
    if startOffset == 0 and target < CHEVRON_PAD then target = CHEVRON_PAD end
    local travelled = 0
    for index = 2, #pixels do
        local pieceLength = lengths[index]
        local from, to = pixels[index - 1], pixels[index]
        local deltaX, deltaY = to[1] - from[1], to[2] - from[2]
        while pieceLength > 0 and target <= travelled + pieceLength
                and target <= total - CHEVRON_PAD do
            local fraction = (target - travelled) / pieceLength
            local spotX, spotY = from[1] + deltaX * fraction, from[2] + deltaY * fraction
            if inside(spotX, spotY, CHEVRON_SIZE / 2) and used.chevrons < CHEVRON_POOL then
                used.chevrons = used.chevrons + 1
                local chevron = PoolItem("chevrons", used.chevrons, MakeChevron)
                chevron:ClearAllPoints()
                chevron:SetPoint("CENTER", Minimap, "CENTER", spotX, spotY)
                chevron:SetRotation(atan2(deltaX, -deltaY))
                chevron:Show()
            end
            target = target + CHEVRON_STRIDE
        end
        travelled = travelled + pieceLength
    end
end

-- The route around the drawn spot, with what lies behind the player trimmed.
local function DrawRoute()
    local layer = route.layer
    local collected = route.collected
    local radiusYards = C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius()
    if not layer or not collected or not route.shownX or not radiusYards or radiusYards <= 0
            or MinimapRotates() then
        HideEverything()
        return
    end
    local halfWidth = Minimap:GetWidth() / 2
    local pixelsPerYard = halfWidth / radiusYards
    local square = _G.GetMinimapShape and _G.GetMinimapShape() == "SQUARE"
    local clipTo = square and RR.LocatorClipToSquare or RR.LocatorClipToCircle
    local edge = halfWidth - 2
    local shownX, shownY = route.shownX, route.shownY
    local function Offset(point)
        return RR.LocatorMinimapOffset(point[1], point[2], shownX, shownY, pixelsPerYard)
    end
    local function Inside(spotX, spotY, margin)
        local limit = edge - margin
        if square then return math.abs(spotX) <= limit and math.abs(spotY) <= limit end
        return spotX * spotX + spotY * spotY <= limit * limit
    end
    local used = { lines = 0, chevrons = 0, icons = 0, rings = 0, pulses = 0 }

    local polylines = {}
    for index, line in ipairs(collected.lines) do polylines[index] = line.points end
    local matchLine, matchPiece, matchFraction, matchDistance =
        RR.LocatorNearestOnRoute(polylines, shownX, shownY, TRIM_SLACK)
    local trimmed = matchLine and matchDistance <= TRIM_RANGE
    local firstSeg = trimmed and collected.lines[matchLine].segIndex or 0

    for lineIndex, line in ipairs(collected.lines) do
        if not trimmed or lineIndex >= matchLine then
            local pixels, startOffset = {}, 0
            local onThisLeg = trimmed and lineIndex == matchLine
            if onThisLeg then
                local from, to = line.points[matchPiece - 1], line.points[matchPiece]
                local walked = 0
                for index = 2, matchPiece - 1 do
                    walked = walked + math.sqrt((line.points[index][1] - line.points[index - 1][1]) ^ 2
                        + (line.points[index][2] - line.points[index - 1][2]) ^ 2)
                end
                local pieceYards = math.sqrt((to[1] - from[1]) ^ 2 + (to[2] - from[2]) ^ 2)
                startOffset = (walked + pieceYards * matchFraction) * pixelsPerYard
                pixels[1] = { Offset({ from[1] + (to[1] - from[1]) * matchFraction,
                                       from[2] + (to[2] - from[2]) * matchFraction }) }
                for index = matchPiece, #line.points do
                    pixels[#pixels + 1] = { Offset(line.points[index]) }
                end
            else
                for index, point in ipairs(line.points) do pixels[index] = { Offset(point) } end
            end

            for index = 2, #pixels do
                local startX, startY, endX, endY = clipTo(pixels[index - 1][1],
                    pixels[index - 1][2], pixels[index][1], pixels[index][2], edge)
                if startX and used.lines < LINE_POOL then
                    used.lines = used.lines + 1
                    local segmentLine = PoolItem("lines", used.lines, MakeLine)
                    segmentLine:SetStartPoint("CENTER", Minimap, startX, startY)
                    segmentLine:SetEndPoint("CENTER", Minimap, endX, endY)
                    segmentLine:Show()
                end
            end
            PlaceChevrons(used, pixels, startOffset, Inside)

            if not onThisLeg and Inside(pixels[1][1], pixels[1][2], DOT_SIZE / 2) then
                PlaceIcon(used, pixels[1][1], pixels[1][2], DOT_TEXTURE, DOT_SIZE, 0, { 0.2, 1, 1 })
            end
            local destX, destY = Offset(line.dest)
            if Inside(destX, destY, END_SIZE / 2) then
                local rotation = 0
                local before = pixels[#pixels - 1]
                if not line.skull and before then
                    rotation = atan2(destX - before[1], -(destY - before[2]))
                end
                PlaceIcon(used, destX, destY, line.skull and SKULL_TEXTURE or (ICON_PATH .. "EndTriangle"),
                    END_SIZE, rotation)
            end
        end
    end

    for _, mark in ipairs(collected.marks) do
        if not trimmed or mark.segIndex >= firstSeg then
            local markX, markY = Offset(mark.point)
            if mark.ring then
                if Inside(markX, markY, RING_SIZE / 2) and used.rings < RING_POOL then
                    used.rings = used.rings + 1
                    local ring = PoolItem("rings", used.rings, MakeRing)
                    ring:ClearAllPoints()
                    ring:SetPoint("CENTER", Minimap, "CENTER", markX, markY)
                    ring:Show()
                    RR.UI.SetBreathing(ring, true, 0.55)
                end
            elseif mark.pulse then
                if Inside(markX, markY, mark.pulse / 2) and used.pulses < PULSE_POOL then
                    used.pulses = used.pulses + 1
                    local pulsing = PoolItem("pulses", used.pulses, MakePulse)
                    if pulsing.shownTexture ~= mark.texture then
                        pulsing:SetTexture(mark.texture)
                        pulsing.shownTexture = mark.texture
                    end
                    pulsing:SetSize(mark.pulse, mark.pulse)
                    pulsing:ClearAllPoints()
                    pulsing:SetPoint("CENTER", Minimap, "CENTER", markX, markY)
                    pulsing:Show()
                    RR.UI.SetBreathing(pulsing, true)
                end
            elseif Inside(markX, markY, ICON_SIZE / 2) then
                PlaceIcon(used, markX, markY, mark.texture, ICON_SIZE, 0, mark.tint)
            end
        end
    end

    HideFrom(layer.lines, used.lines + 1)
    HideFrom(layer.chevrons, used.chevrons + 1)
    HideFrom(layer.icons, used.icons + 1)
    HideFrom(layer.rings, used.rings + 1)
    HideFrom(layer.pulses, used.pulses + 1)
end

-- Each frame the drawn spot glides toward the newest fix, carried on at the
-- last speed while the player is moving.
local function OnLayerUpdate(_, elapsed)
    local fix = route.fix
    if fix then
        local speed = GetUnitSpeed("player")
        local readable = speed ~= nil and not IsSecret(speed)
        local moving = not readable or speed > 0
        local ahead = moving and math.min(GetTime() - fix.time, 1 / FIX_RATE + 0.1) or 0
        -- Carried no faster than the player's own movement speed.
        local velocityX, velocityY = route.velocityX, route.velocityY
        if readable then
            velocityX, velocityY = RR.LocatorCapSpeed(velocityX, velocityY, speed)
        end
        local targetX = fix.x + velocityX * ahead
        local targetY = fix.y + velocityY * ahead
        if not route.shownX then
            route.shownX, route.shownY = targetX, targetY
        else
            local blend = math.min(1, elapsed * SMOOTH_PER_SECOND)
            route.shownX = route.shownX + (targetX - route.shownX) * blend
            route.shownY = route.shownY + (targetY - route.shownY) * blend
        end
    end
    DrawRoute()
end

local function ShowLayer()
    local layer = GetLayer()
    if not layer:GetScript("OnUpdate") then layer:SetScript("OnUpdate", OnLayerUpdate) end
end

local function HideLayer()
    if route.layer then route.layer:SetScript("OnUpdate", nil) end
    HideEverything()
    route.fix, route.shownX, route.shownY, route.collected = nil, nil, nil, nil
end

-------------------------------------------------------------------------------
-- Taking fixes
-------------------------------------------------------------------------------

-- The on-screen tracking marker sits under a hidden holder while fixes are
-- taken.
local markerHolder

local function HideTrackingMarker()
    local navFrame = _G.SuperTrackedFrame
    if not navFrame or route.markerParent then return end
    if not markerHolder then
        markerHolder = CreateFrame("Frame")
        markerHolder:Hide()
    end
    route.markerParent = navFrame:GetParent()
    navFrame:SetParent(markerHolder)
end

local function RestoreTrackingMarker()
    local navFrame = _G.SuperTrackedFrame
    if navFrame and route.markerParent then navFrame:SetParent(route.markerParent) end
    route.markerParent = nil
end

local function ReadDistance()
    local distance = C_Navigation.GetDistance()
    if IsSecret(distance) or not distance or distance <= 0 then return nil end
    return distance
end

-- Switches the tracked target to one flight master and reads its distance on
-- the next frame.
local function SwitchAndRead(token, anchor, onRead)
    local ok = pcall(C_SuperTrack.SetSuperTrackedMapPin, TAXI_PIN_TYPE, anchor.nodeID)
    local pinType, pinID = C_SuperTrack.GetSuperTrackedMapPin()
    local accepted = ok and not IsSecret(pinID) and pinType == TAXI_PIN_TYPE
        and pinID == anchor.nodeID
    C_Timer.After(0, function()
        if token ~= route.token then return end
        local distance = accepted and ReadDistance() or nil
        onRead({ x = anchor.x, y = anchor.y, z = anchor.z, time = GetTime(),
                 nodeID = anchor.nodeID, distance = distance })
    end)
end

local function GiveBackTracking()
    if route.savedTracking then
        pcall(RR.LocatorRestoreTracking, route.savedTracking)
        route.savedTracking = nil
    end
    RestoreTrackingMarker()
end

-- Switches through the flight masters on consecutive frames, then gives the
-- player's own tracked target back.
local function BurstFix(token, anchors, onDone)
    route.bursting = true
    route.savedTracking = RR.LocatorSaveTracking()
    HideTrackingMarker()
    local readings, index = {}, 0
    local function NextAnchor()
        index = index + 1
        if index > #anchors then
            route.bursting = false
            GiveBackTracking()
            return onDone(readings)
        end
        SwitchAndRead(token, anchors[index], function(reading)
            readings[#readings + 1] = reading
            NextAnchor()
        end)
    end
    NextAnchor()
end

local function ApplySolution(worldX, worldY, worldTime, speedX, speedY)
    local previous = route.fix
    if previous then
        local seconds = worldTime - previous.time
        local jump = math.sqrt((worldX - previous.x) ^ 2 + (worldY - previous.y) ^ 2)
        local unitSpeed = GetUnitSpeed("player")
        local walkable = unitSpeed ~= nil and not IsSecret(unitSpeed)
            and unitSpeed * math.max(seconds, 0) + JUMP_SLACK
        if jump > SNAP_YARDS or seconds <= 0 or (walkable and jump > walkable) then
            speedX, speedY, route.shownX = 0, 0, nil
        elseif not speedX then
            speedX = (worldX - previous.x) / seconds
            speedY = (worldY - previous.y) / seconds
        end
    end
    route.velocityX, route.velocityY = RR.LocatorCapSpeed(speedX or 0, speedY or 0, TOP_SPEED)
    route.fix = { x = worldX, y = worldY, time = worldTime }
end

local function Usable(readings)
    local usable = {}
    for _, reading in ipairs(readings) do
        if reading.distance then usable[#usable + 1] = reading end
    end
    return usable
end

local function MarkRouted(reading)
    if not reading.nodeID then return end
    route.routed[reading.nodeID] = true
    route.repick = true
end

-- A five-reading fix that misses keeps what most readings agree on and drops
-- the flight masters measured along a route rather than straight.
local function SolveFull(readings)
    local usable = Usable(readings)
    local box = route.box
    local worldX, worldY, worldZ, miss = RR.LocatorFit(usable, box.centerX, box.centerY)
    if not worldX then return end
    if miss > ROUTED_TOLERANCE then
        local agreedX, agreedY, agreedZ, _, flags = RR.LocatorBestConsistent(usable,
            box.centerX, box.centerY, ROUTED_TOLERANCE)
        if not agreedX then
            local marked = false
            for first = 1, #usable do
                for second = first + 1, #usable do
                    if math.abs(usable[first].distance - usable[second].distance) < 0.01 then
                        MarkRouted(usable[first])
                        MarkRouted(usable[second])
                        marked = true
                    end
                end
            end
            if not marked then
                local worst, worstMiss
                for _, reading in ipairs(usable) do
                    local readingMiss = math.abs(math.sqrt((worldX - reading.x) ^ 2
                        + (worldY - reading.y) ^ 2 + (worldZ - reading.z) ^ 2) - reading.distance)
                    if not worstMiss or readingMiss > worstMiss then
                        worst, worstMiss = reading, readingMiss
                    end
                end
                if worst then MarkRouted(worst) end
            end
            return
        end
        for index, reading in ipairs(usable) do
            if not flags[index] then MarkRouted(reading) end
        end
        worldX, worldY, worldZ = agreedX, agreedY, agreedZ
    end
    route.height, route.heightTime = worldZ, GetTime()
    ApplySolution(worldX, worldY, GetTime())
end

-- Three readings with the height held from the last full fix.
local function SolveHeld(readings)
    local usable = Usable(readings)
    local box = route.box
    local startX = route.fix and route.fix.x or box.centerX
    local startY = route.fix and route.fix.y or box.centerY
    local latest = 0
    for _, reading in ipairs(usable) do
        if reading.time > latest then latest = reading.time end
    end
    local worldX, worldY, _, _, miss = RR.LocatorFitMoving(usable, route.height,
        startX, startY, latest, false)
    if not worldX then return end
    if miss > ROUTED_TOLERANCE then
        route.height = nil
        return
    end
    ApplySolution(worldX, worldY, latest)
end

local function PickAnchors(instanceMapID)
    local data = RR.LocatorData
    local nodes = {}
    for _, node in ipairs(data.nodes[data.homeContinent[instanceMapID]] or {}) do
        if not route.routed[node[1]] then nodes[#nodes + 1] = node end
    end
    local box = route.box
    route.anchorsFull = RR.LocatorPickAnchors(nodes, box.centerX, box.centerY, 3,
        ANCHOR_COUNT, CANDIDATE_POOL)
    route.anchorsHeld = RR.LocatorPickAnchors(nodes, box.centerX, box.centerY, 3,
        HELD_COUNT, CANDIDATE_POOL)
end

local Tick

-- A Focused quest is set aside while readings run and given back once they
-- stop; saved per character across reloads.
local function HeldFocus()
    local held = RetroRunsDB and RetroRunsDB.minimapFocus
    return held and held[UnitGUID("player")]
end

-- The quest's name in the highlight orange, or nil before its data loads.
local function QuestTitle(questID)
    local title = C_QuestLog and C_QuestLog.GetTitleForQuestID and C_QuestLog.GetTitleForQuestID(questID)
    return title and ("|cff%s%s|r"):format(RR.C_ORANGE, title)
end

-- A quest in the player's log that the quest list shows (not a hidden one).
local function QuestListed(questID)
    local index = C_QuestLog and C_QuestLog.GetLogIndexForQuestID
        and C_QuestLog.GetLogIndexForQuestID(questID)
    if not index then return false end
    local info = C_QuestLog.GetInfo and C_QuestLog.GetInfo(index)
    return not (info and info.isHidden)
end

local function HoldFocus()
    if route.focusHeld then return end
    route.focusHeld = true
    if HeldFocus() then return end
    local focus = RR.LocatorFocusPart(RR.LocatorSaveTracking())
    if not focus or not QuestListed(focus.questID) then return end
    RetroRunsDB.minimapFocus = RetroRunsDB.minimapFocus or {}
    RetroRunsDB.minimapFocus[UnitGUID("player")] = focus
    pcall(C_SuperTrack.SetSuperTrackedQuestID, 0)
    local title = QuestTitle(focus.questID)
    if title then
        RR:Print((RR.L["Focus auto-disabled on Quest %d %s to eliminate stutter from minimap routing."]):format(
            focus.questID, title))
    else
        RR:Print((RR.L["Focus auto-disabled on Quest %d to eliminate stutter from minimap routing."]):format(
            focus.questID))
    end
    RR:Print(RR.L["It will automatically re-enable when you complete the dungeon or zone out."])
end

local function DropFocus()
    RetroRunsDB.minimapFocus[UnitGUID("player")] = nil
end

-- Gives the Focus back once a loading screen settles and the player is alive,
-- retrying until it takes; dropped if the quest is gone or something else is tracked.
local function ReleaseFocus()
    route.focusHeld = nil
    if route.focusReturning or not HeldFocus() then return end
    route.focusReturning = true
    C_Timer.After(FOCUS_RETURN_SECONDS, function()
        route.focusReturning = nil
        local focus = HeldFocus()
        if route.focusHeld or not focus or UnitIsDeadOrGhost("player") then return end
        -- A hidden quest the game tracked on its own is not the player's choice.
        local current = RR.LocatorSaveTracking()
        if current.questID and not IsSecret(current.questID) and current.questID ~= 0
                and not QuestListed(current.questID) then
            current.questID = nil
        end
        if not QuestListed(focus.questID) or not RR.LocatorNothingTracked(current) then
            return DropFocus()
        end
        pcall(RR.LocatorRestoreTracking, focus)
        local current = C_SuperTrack.GetSuperTrackedQuestID()
        if IsSecret(current) or current ~= focus.questID then
            focus.tries = (focus.tries or 0) + 1
            if focus.tries >= FOCUS_RETURN_TRIES then DropFocus() end
            return
        end
        DropFocus()
        local title = QuestTitle(focus.questID)
        if title then
            RR:Print((RR.L["Focus re-enabled on Quest %d %s."]):format(focus.questID, title))
        else
            RR:Print((RR.L["Focus re-enabled on Quest %d."]):format(focus.questID))
        end
    end)
end

-- One chat line per visit when the only thing keeping the route off the
-- minimap is Rotate Minimap.
local function NoteRotation(instanceMapID)
    if not IsInInstance() then
        route.rotationNoted = nil
        return
    end
    if route.rotationNoted == instanceMapID or not MinimapRotates()
            or not RR:MinimapRouteAllowed(instanceMapID, true) then
        return
    end
    if not RR.currentRaid or RR:IsRouteStoodDownRun() or RR:IsActiveRouteComplete() then return end
    route.rotationNoted = instanceMapID
    RR:Print(RR.L["Minimap route lines are hidden while Rotate Minimap is on. Turn it off in Edit Mode > Minimap to see them."])
end

-- One pending wait at a time; a newer Schedule replaces it.
local function Schedule(token, seconds)
    route.waitID = (route.waitID or 0) + 1
    local waitID = route.waitID
    C_Timer.After(seconds, function()
        if waitID == route.waitID then Tick(token) end
    end)
end

Tick = function(token)
    if token ~= route.token then return end
    local _, _, _, _, _, _, _, instanceMapID = GetInstanceInfo()
    if not RR:MinimapRouteAllowed(instanceMapID) then
        HideLayer()
        ReleaseFocus()
        NoteRotation(instanceMapID)
        route.floor, route.instanceMapID = nil, nil
        return Schedule(token, IDLE_SECONDS)
    end
    if instanceMapID ~= route.instanceMapID then
        route.instanceMapID, route.routed, route.floor = instanceMapID, {}, nil
    end
    local uiMapID = C_Map.GetBestMapForUnit("player")
    if uiMapID ~= route.floor then
        HideLayer()
        route.floor = uiMapID
        route.box = uiMapID and RR.LocatorFloorBox(uiMapID)
        route.height, route.velocityX, route.velocityY = nil, 0, 0
        route.repick = true
    end
    if route.repick and route.box then
        route.repick = false
        PickAnchors(instanceMapID)
    end
    if not route.box or not route.anchorsFull or #route.anchorsFull < 4 then
        HideLayer()
        return Schedule(token, IDLE_SECONDS)
    end
    route.collected = CollectRoute(uiMapID, route.box)
    if #route.collected.lines == 0 and #route.collected.marks == 0 then
        HideLayer()
        if RR:IsRouteStoodDownRun() or RR:IsActiveRouteComplete() then ReleaseFocus() end
        return Schedule(token, IDLE_SECONDS)
    end
    ShowLayer()

    -- Standing still, one fix after stopping or casting, then none until the
    -- player moves.
    local speed = GetUnitSpeed("player")
    local standing = speed ~= nil and not IsSecret(speed) and speed == 0
    local castSinceFix = route.castAt and (not route.fix or route.castAt > route.fix.time)
    if not standing then
        route.stoodSince = nil
    elseif not route.stoodSince then
        route.stoodSince = GetTime()
    elseif route.fix and route.fix.time >= route.stoodSince and not castSinceFix then
        return Schedule(token, REST_SECONDS)
    end

    local needFull = not route.height or GetTime() - (route.heightTime or 0) > FULL_FIX_SECONDS
    local burstStarted = GetTime()
    HoldFocus()
    BurstFix(token, needFull and route.anchorsFull or route.anchorsHeld, function(readings)
        -- Readings taken across a cast are dropped and taken again at once.
        local castDuringBurst = route.castAt and route.castAt >= burstStarted
        if not castDuringBurst then
            if needFull then SolveFull(readings) else SolveHeld(readings) end
        end
        Schedule(token, castDuringBurst and 0 or 1 / FIX_RATE)
    end)
end

-------------------------------------------------------------------------------
-- Starting and stopping
-------------------------------------------------------------------------------

-- Starts the route when the setting is on; when off, stops it and gives the
-- Focus back. A burst cut short gives its tracked target back either way.
function RR:RefreshMinimapRoute()
    route.token = route.token + 1
    route.bursting = false
    GiveBackTracking()
    HideLayer()
    route.floor, route.instanceMapID = nil, nil
    if self:GetSetting("minimapRoute", true) and not self.locatorPaused then
        Tick(route.token)
    else
        ReleaseFocus()
    end
end

-- After any cast, the next fix comes on the next frame.
local function OnPlayerCast()
    route.castAt = GetTime()
    if route.bursting or not (route.layer and route.layer:GetScript("OnUpdate")) then return end
    Schedule(route.token, 0)
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
events:SetScript("OnEvent", function(_, event)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then return OnPlayerCast() end
    RR:RefreshMinimapRoute()
end)
