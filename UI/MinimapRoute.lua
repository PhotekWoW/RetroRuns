-------------------------------------------------------------------------------
-- RetroRuns -- MinimapRoute.lua
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Draws the active step's route on the minimap inside instances, placed from
-- where the player stands on the current floor.
-------------------------------------------------------------------------------

local _, private = ...
local RR = RetroRuns
local Locator = private.Locator

local ACTIVE_SECONDS = 0.25
local IDLE_SECONDS   = 1
local HOLD_SECONDS   = 2
local GRACE_SECONDS  = 10

local ICON_PATH      = "Interface\\AddOns\\RetroRuns\\Media\\Icons\\"
local SKULL_TEXTURE  = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8"
local STAR_TEXTURE   = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1"
local DOT_TEXTURE    = "Interface\\MINIMAP\\TempleofKotmogu_ball_cyan"
local TRIANGLE_FILL  = ICON_PATH .. "EndTriangleFill"
local TRIANGLE_RIM   = ICON_PATH .. "EndTriangleRim"
local RARE_TINT      = { 0.949, 0.349, 0.780 }
-- A finished marker and a finished ring, as on the world map.
local DONE_TINT      = { 0.45, 0.45, 0.45, 0.7 }
local DONE_RING_TINT = { 0.61, 0.61, 0.61 }
local MARK_TEXTURES  = {
    vendor = ICON_PATH .. "CoinStack", quest = ICON_PATH .. "QuestMarker",
    chest = ICON_PATH .. "ChestIcon", key = ICON_PATH .. "KeyIcon",
    door = ICON_PATH .. "DoorIcon", rare = SKULL_TEXTURE,
    talk = "Interface\\GossipFrame\\GossipGossipIcon",
}

local LINE_POOL, CHEVRON_POOL, ICON_POOL, RING_POOL, PULSE_POOL, RIM_POOL = 64, 96, 32, 8, 8, 8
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
-- The chevrons' pulse, as on the world map: a bright head runs out along the
-- route a beat per chevron, each fading to the floor behind it.
local COMET_BEAT, COMET_TAIL, COMET_FLOOR, COMET_PERIOD = 0.11, 1.0, 0.25, 2.2
local SNAP_YARDS        = 8
local FAR_JUMP_YARDS    = 60
-- A mark is finished from this close at most.
local FINISH_YARDS      = 30
-- A path's end arrow goes once the player is this close to it along the path.
local ARRIVED_YARDS     = 5

local atan2    = math.atan2 or math.atan
local IsSecret = issecretvalue or function() return false end

local route = { token = 0, reached = {}, refreshedAt = 0, graceUntil = 0 }

-------------------------------------------------------------------------------
-- When the route draws
-------------------------------------------------------------------------------

local function MinimapRotates()
    local readCVar = (C_CVar and C_CVar.GetCVar) or GetCVar
    return readCVar("rotateMinimap") == "1"
end

-- "off" when the player has disabled the Radar, "down" while the game is
-- not answering the locator, else "on".
function RR:RadarStatus()
    if self:GetSetting("radarEnabled", true) == false then return "off" end
    return Locator.Down() and "down" or "on"
end

-- True inside an instance, alone, with the Radar and the setting on and the
-- minimap north up.
function RR:MinimapRouteAllowed(ignoreRotation)
    if self:GetSetting("radarEnabled", true) == false then return false end
    if not self:GetSetting("minimapRoute", true) or not IsInInstance() or not Locator.Alone() then return false end
    return ignoreRotation or not MinimapRotates()
end

-------------------------------------------------------------------------------
-- The route on the current floor
-------------------------------------------------------------------------------

local function ToWorld(box, point)
    local worldX, worldY = RR.LocatorMapToWorld(box.topX, box.leftY, box.bottomX,
        box.rightY, point[1], point[2])
    return { worldX, worldY }
end

-- A counter that goes up as a seg's marks are dealt with finishes the mark
-- the player is at.
local function NoteFinishedMarks(step, uiMapID, box)
    for _, seg in ipairs(step.segments) do
        local progress = seg.when and seg.when.mapID == uiMapID and RR:MarkProgress(step, seg)
        if progress then
            local count = RR:ReadWidgetNumber(seg.markDoneWidget)
            if count and progress.count and count < progress.count then progress.finished = {} end
            local mapID, mapX, mapY, grade = Locator.Spot()
            if count and progress.count and count > progress.count
                    and mapID == uiMapID and grade and grade > 0 then
                local player = ToWorld(box, { mapX, mapY })
                local nearest, nearestGap
                for index, point in ipairs(seg.points) do
                    local spot = ToWorld(box, point)
                    local gap = math.sqrt((spot[1] - player[1]) ^ 2 + (spot[2] - player[2]) ^ 2)
                    if not progress.finished[index] and gap <= FINISH_YARDS
                            and (not nearestGap or gap < nearestGap) then
                        nearest, nearestGap = index, gap
                    end
                end
                if nearest then progress.finished[nearest] = true end
                RR:ZoneLog(("[Radar] counter %d: %d to %d, %s"):format(seg.markDoneWidget, progress.count,
                    count, nearest and ("marker %d finished"):format(nearest) or "no marker close enough"))
            elseif count and count ~= progress.count then
                RR:ZoneLog(("[Radar] counter %d reads %d"):format(seg.markDoneWidget, count))
            end
            progress.count = count or progress.count or 0
        end
    end
end

-- The active step's paths and marks on one floor, in world coordinates.
local function CollectRoute(uiMapID, box)
    local collected = { lines = {}, marks = {} }
    if RR:IsRouteStoodDownRun() or RR:IsActiveRouteComplete() then return collected end
    local step = RR.state and RR.state.activeStep
    local detecting = RR:IsDetectingLayout()
    if detecting then step = RR:LayoutStartStep() end
    if not step or not step.segments then return collected end
    local stepIndex = step.step or step.priority or 0
    collected.key = stepIndex .. ":" .. uiMapID
    collected.segCount, collected.bossIndex = #step.segments, step.bossIndex
    if not detecting then NoteFinishedMarks(step, uiMapID, box) end
    -- What the player is past, where the leg the panel shows ends, and whether
    -- the Radar sits that leg out. A step whose segs are alternatives by place
    -- has none of these.
    if not detecting and not step.skipToLocation then
        collected.behind = RR:SegsBehind(step)
        local legStart, legEnd = RR:ShownLeg(step)
        local shownSeg = step.segments[legStart]
        collected.legEnd = legEnd
        collected.hideRadar = shownSeg and shownSeg.hideRadar
    end
    -- A step drawn one leg at a time has only the leg the panel shows.
    local onlyFrom, onlyTo
    if step.drawCurrentSegOnly and not detecting then onlyFrom, onlyTo = RR:ShownLeg(step) end
    for _, seg in ipairs(RR:PickLineSegs(step, uiMapID) or {}) do
        local segIndex = 0
        for index, candidate in ipairs(step.segments) do
            if candidate == seg then segIndex = index end
        end
        local open = not seg.drawWhenOpen
            or RR:IsSegGateOpen(stepIndex, seg, segIndex, step.segments)
        if onlyFrom and (segIndex < onlyFrom or segIndex > onlyTo) then open = false end
        local points = open and RR:ResolveSegPoints(seg)
        if points and #points > 0 then
            if seg.kind ~= "poi" then
                local polyline = {}
                for index, point in ipairs(points) do polyline[index] = ToWorld(box, point) end
                collected.lines[#collected.lines + 1] = {
                    points = polyline, segIndex = segIndex,
                    dest = seg.navPoint and ToWorld(box, seg.navPoint) or polyline[#polyline],
                    skull = seg.endpointKind == "skull",
                    bossRoams = seg.bossRoams,
                }
            end
            local done = RR:IsSegMarkerDone(step, seg)
            if seg.highlightCircle then
                -- Rings as on the world map: every point of a markAllPoints seg,
                -- less any whose `ringVignette` map icon is gone.
                local ringPoints = seg.markAllPoints and points or { seg.navPoint or points[#points] }
                local iconPositions = seg.ringVignette
                    and RR:VignettePositions(seg.ringVignette, uiMapID)
                for _, point in ipairs(ringPoints) do
                    if RR.RingPointShown(point, iconPositions) then
                        collected.marks[#collected.marks + 1] = { segIndex = segIndex, ring = true,
                            done = done and seg.completionCheck or nil,
                            point = ToWorld(box, point) }
                    end
                end
            end
            local marks = seg.markAllPoints and points or { seg.navPoint or points[#points] }
            if seg.kind == "poi" and not seg.noMarker then
                -- Stars and talk bubbles pulse until done; the other kinds
                -- hold still.
                local texture = seg.poiIcon or MARK_TEXTURES[seg.poiKind]
                local pulses = not texture or seg.poiKind == "talk"
                local progress = seg.markAllPoints and RR:MarkProgress(step, seg)
                for index, point in ipairs(marks) do
                    local finished = progress and progress.finished[index]
                    local markDone = done or finished
                    collected.marks[#collected.marks + 1] = { segIndex = segIndex,
                        point = ToWorld(box, point), texture = texture or STAR_TEXTURE,
                        pulse = pulses and not markDone and ICON_SIZE or nil, finished = finished,
                        tint = markDone and DONE_TINT or seg.poiKind == "rare" and RARE_TINT or nil }
                end
            elseif seg.kind == "poi" and seg.mapLabel and not seg.highlightCircle then
                -- A spot marked only by its label on the world map gets a small star.
                for _, point in ipairs(marks) do
                    collected.marks[#collected.marks + 1] = { segIndex = segIndex,
                        point = ToWorld(box, point), texture = STAR_TEXTURE,
                        pulse = not done and LABEL_STAR_SIZE or nil,
                        size = LABEL_STAR_SIZE, tint = done and DONE_TINT or nil }
                end
            end
        end
    end
    return collected
end
private.CollectRoute = CollectRoute

-------------------------------------------------------------------------------
-- Drawing
-------------------------------------------------------------------------------

local function MakeLine(layer)
    local line = layer:CreateLine(nil, "ARTWORK")
    line:SetThickness(LINE_THICKNESS)
    return line
end

local function MakeChevron(layer)
    local texture = layer:CreateTexture(nil, "OVERLAY", nil, 1)
    texture:SetTexture(ICON_PATH .. "Chevron")
    texture:SetSize(CHEVRON_SIZE, CHEVRON_SIZE)
    return texture
end

local function MakeIcon(layer)
    return layer:CreateTexture(nil, "OVERLAY", nil, 3)
end

-- Above the still icons, so a finished marker never covers a live one.
local function MakePulse(layer)
    return layer:CreateTexture(nil, "OVERLAY", nil, 5)
end

local function MakeRim(layer)
    local texture = layer:CreateTexture(nil, "OVERLAY", nil, 4)
    texture:SetTexture(TRIANGLE_RIM)
    texture:SetSize(END_SIZE, END_SIZE)
    return texture
end

local function MakeRing(layer)
    local texture = layer:CreateTexture(nil, "OVERLAY", nil, 2)
    texture:SetTexture(ICON_PATH .. "RingCircle")
    texture:SetVertexColor(1, 0, 0, 1)
    texture:SetSize(RING_SIZE, RING_SIZE)
    return texture
end

-- Runs the pulse along the first `shown` chevrons of a pool and stills the
-- rest. Each starts where the clock puts it, so the pulse keeps its pace as
-- chevrons come and go.
local function SettleComet(pool, shown)
    local running = RR:GetSetting("minimapRouteComet", true) ~= false
    for index, chevron in ipairs(pool) do
        local comet = chevron.comet
        if running and index <= shown then
            if not comet then
                comet = chevron:CreateAnimationGroup()
                comet:SetLooping("REPEAT")
                local fade = comet:CreateAnimation("Alpha")
                fade:SetFromAlpha(1.0)
                fade:SetToAlpha(COMET_FLOOR)
                fade:SetDuration(COMET_TAIL)
                fade:SetSmoothing("IN_OUT")
                fade:SetOrder(1)
                local hold = comet:CreateAnimation("Alpha")
                hold:SetFromAlpha(COMET_FLOOR)
                hold:SetToAlpha(COMET_FLOOR)
                hold:SetDuration(COMET_PERIOD - COMET_TAIL)
                hold:SetOrder(2)
                chevron.comet = comet
            end
            if not comet:IsPlaying() then
                comet:Play(false, (GetTime() - (index - 1) * COMET_BEAT) % COMET_PERIOD)
            end
        elseif comet and comet:IsPlaying() then
            comet:Stop()
        end
    end
end
private.SettleRouteComet = SettleComet

local function GetLayer()
    if route.layer then return route.layer end
    local layer = CreateFrame("Frame", nil, Minimap)
    layer:SetAllPoints(Minimap)
    layer:SetFrameLevel(Minimap:GetFrameLevel() + 5)
    layer.lines, layer.chevrons, layer.icons = {}, {}, {}
    layer.rings, layer.pulses, layer.rims = {}, {}, {}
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
    SettleComet(layer.chevrons, 0)
    HideFrom(layer.icons, 1)
    HideFrom(layer.rings, 1)
    HideFrom(layer.pulses, 1)
    HideFrom(layer.rims, 1)
end

local function PlaceIcon(used, spotX, spotY, texture, size, rotation, tint)
    if used.icons >= ICON_POOL then return end
    used.icons = used.icons + 1
    local icon = PoolItem("icons", used.icons, MakeIcon)
    icon:SetTexture(texture)
    icon:SetVertexColor(tint and tint[1] or 1, tint and tint[2] or 1, tint and tint[3] or 1,
        tint and tint[4] or 1)
    icon:SetSize(size, size)
    icon:SetRotation(rotation or 0)
    icon:ClearAllPoints()
    icon:SetPoint("CENTER", Minimap, "CENTER", spotX, spotY)
    icon:Show()
end

-- Chevrons every CHEVRON_STRIDE pixels, counted from the leg's own start.
local function PlaceChevrons(used, pixels, startOffset, inside, color)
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
                chevron:SetVertexColor(color[1], color[2], color[3], 1)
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
    local lineColor, arrowColor = route.lineColor, route.arrowColor
    local function Offset(point)
        return RR.LocatorMinimapOffset(point[1], point[2], shownX, shownY, pixelsPerYard)
    end
    local function Inside(spotX, spotY, margin)
        local limit = edge - margin
        if square then return math.abs(spotX) <= limit and math.abs(spotY) <= limit end
        return spotX * spotX + spotY * spotY <= limit * limit
    end
    local used = { lines = 0, chevrons = 0, icons = 0, rings = 0, pulses = 0, rims = 0 }

    local polylines = {}
    for index, line in ipairs(collected.lines) do polylines[index] = line.points end
    local matchLine, matchPiece, matchFraction, matchDistance =
        RR.LocatorNearestOnRoute(polylines, shownX, shownY, TRIM_SLACK)
    local trimmed = matchLine and matchDistance <= TRIM_RANGE
    -- Away from the route, what was walked stays trimmed where the player
    -- left it.
    local reached = route.reached
    if trimmed then
        reached.key, reached.segIndex = collected.key, collected.lines[matchLine].segIndex
        reached.piece, reached.fraction = matchPiece, matchFraction
    elseif reached.key and reached.key == collected.key then
        for index, line in ipairs(collected.lines) do
            if line.segIndex == reached.segIndex and reached.piece <= #line.points then
                matchLine, matchPiece, matchFraction, trimmed = index, reached.piece, reached.fraction, true
            end
        end
    end
    local firstSeg = trimmed and collected.lines[matchLine].segIndex or 0

    for lineIndex, line in ipairs(collected.lines) do
        if not trimmed or lineIndex >= matchLine then
            local pixels, startOffset = {}, 0
            local onThisLeg = trimmed and lineIndex == matchLine
            local endReached = false
            if onThisLeg then
                local from, to = line.points[matchPiece - 1], line.points[matchPiece]
                local walked = 0
                for index = 2, matchPiece - 1 do
                    walked = walked + math.sqrt((line.points[index][1] - line.points[index - 1][1]) ^ 2
                        + (line.points[index][2] - line.points[index - 1][2]) ^ 2)
                end
                local pieceYards = math.sqrt((to[1] - from[1]) ^ 2 + (to[2] - from[2]) ^ 2)
                startOffset = (walked + pieceYards * matchFraction) * pixelsPerYard
                local last = line.points[#line.points]
                local left = pieceYards * (1 - matchFraction)
                    + math.sqrt((line.dest[1] - last[1]) ^ 2 + (line.dest[2] - last[2]) ^ 2)
                for index = matchPiece + 1, #line.points do
                    left = left + math.sqrt((line.points[index][1] - line.points[index - 1][1]) ^ 2
                        + (line.points[index][2] - line.points[index - 1][2]) ^ 2)
                end
                endReached = left <= ARRIVED_YARDS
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
                    segmentLine:SetColorTexture(lineColor[1], lineColor[2], lineColor[3], 1)
                    segmentLine:SetStartPoint("CENTER", Minimap, startX, startY)
                    segmentLine:SetEndPoint("CENTER", Minimap, endX, endY)
                    segmentLine:Show()
                end
            end
            PlaceChevrons(used, pixels, startOffset, Inside, arrowColor)

            if not onThisLeg and Inside(pixels[1][1], pixels[1][2], DOT_SIZE / 2) then
                PlaceIcon(used, pixels[1][1], pixels[1][2], DOT_TEXTURE, DOT_SIZE, 0, { 0.2, 1, 1 })
            end
            -- The end marker: a skull, or the triangle with its fill in the
            -- arrow color and its rim in the line color. A reached triangle
            -- goes with the walked line.
            local destX, destY = Offset(line.dest)
            if Inside(destX, destY, END_SIZE / 2) and (line.skull or not endReached) then
                if line.skull then
                    PlaceIcon(used, destX, destY, SKULL_TEXTURE, END_SIZE, 0)
                else
                    local rotation = 0
                    local before = pixels[#pixels - 1]
                    if before then rotation = atan2(destX - before[1], -(destY - before[2])) end
                    PlaceIcon(used, destX, destY, TRIANGLE_FILL, END_SIZE, rotation, arrowColor)
                    if used.rims < RIM_POOL then
                        used.rims = used.rims + 1
                        local rim = PoolItem("rims", used.rims, MakeRim)
                        rim:SetVertexColor(lineColor[1], lineColor[2], lineColor[3], 1)
                        rim:SetRotation(rotation)
                        rim:ClearAllPoints()
                        rim:SetPoint("CENTER", Minimap, "CENTER", destX, destY)
                        rim:Show()
                    end
                end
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
                    if mark.done then
                        ring:SetVertexColor(DONE_RING_TINT[1], DONE_RING_TINT[2], DONE_RING_TINT[3], 1)
                    else
                        ring:SetVertexColor(1, 0, 0, 1)
                    end
                    RR.UI.SetBreathing(ring, not mark.done, 0.55)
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
            else
                local size = mark.size or ICON_SIZE
                if Inside(markX, markY, size / 2) then
                    PlaceIcon(used, markX, markY, mark.texture, size, 0, mark.tint)
                end
            end
        end
    end

    HideFrom(layer.lines, used.lines + 1)
    HideFrom(layer.chevrons, used.chevrons + 1)
    SettleComet(layer.chevrons, used.chevrons)
    HideFrom(layer.icons, used.icons + 1)
    HideFrom(layer.rings, used.rings + 1)
    HideFrom(layer.pulses, used.pulses + 1)
    HideFrom(layer.rims, used.rims + 1)
end

-- Each frame the drawn spot follows the player: a glide for a step, a jump
-- for anything longer. It holds for a moment when the reading drops out.
local function OnLayerUpdate(_, elapsed)
    local box = route.box
    local mapID, mapX, mapY, grade = Locator.Spot()
    if box and mapID == route.floor and grade and grade > 0 then
        local worldX, worldY = RR.LocatorMapToWorld(box.topX, box.leftY, box.bottomX,
            box.rightY, mapX, mapY)
        local gap = route.shownX and math.sqrt((worldX - route.shownX) ^ 2 + (worldY - route.shownY) ^ 2)
        if not gap or gap > SNAP_YARDS then
            route.shownX, route.shownY = worldX, worldY
            if gap and gap > FAR_JUMP_YARDS then route.reached = {} end
            if not route.drawnNoted then
                route.drawnNoted = true
                RR:ZoneLog(("[MinimapRoute] drawing %.1f s after loading"):format(GetTime() - route.refreshedAt))
            end
        else
            local blend = math.min(1, elapsed * SMOOTH_PER_SECOND)
            route.shownX = route.shownX + (worldX - route.shownX) * blend
            route.shownY = route.shownY + (worldY - route.shownY) * blend
        end
        route.seenAt = GetTime()
    elseif route.shownX and GetTime() - (route.seenAt or 0) > HOLD_SECONDS then
        route.shownX, route.shownY = nil, nil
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
    route.shownX, route.shownY, route.collected = nil, nil, nil
    route.reached = {}
end

-------------------------------------------------------------------------------
-- Starting and stopping
-------------------------------------------------------------------------------

local Tick

-- One chat line per visit when the only thing keeping the route off the
-- minimap is Rotate Minimap.
local function NoteRotation(instanceMapID)
    if not IsInInstance() then
        route.rotationNoted = nil
        return
    end
    if route.rotationNoted == instanceMapID or not MinimapRotates()
            or not RR:MinimapRouteAllowed(true) then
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

-- Keeps the route on the current floor up to date, and the player's spot
-- watched for as long as a route is being followed.
Tick = function(token)
    if token ~= route.token then return end
    local _, _, _, _, _, _, _, instanceMapID = GetInstanceInfo()
    local allowed = RR:MinimapRouteAllowed()
    local following = allowed and RR.currentRaid
        and not RR:IsRouteStoodDownRun() and not RR:IsActiveRouteComplete()
    -- On arrival the spot is watched while the route is still loading, so it
    -- is ready when the route is.
    local arriving = allowed and not RR.currentRaid and GetTime() < route.graceUntil
        and RR:GetRaidByInstanceID(instanceMapID) ~= nil
    Locator.Watch((following or arriving) and true or false)
    if not following then
        HideLayer()
        NoteRotation(instanceMapID)
        route.floor, route.box = nil, nil
        return Schedule(token, IsInInstance() and ACTIVE_SECONDS or IDLE_SECONDS)
    end
    if not route.readyNoted then
        route.readyNoted = true
        RR:ZoneLog(("[MinimapRoute] route ready %.1f s after loading"):format(GetTime() - route.refreshedAt))
    end
    local uiMapID = C_Map.GetBestMapForUnit("player")
    if IsSecret(uiMapID) then uiMapID = nil end
    if uiMapID ~= route.floor then
        HideLayer()
        route.floor = uiMapID
        route.box = uiMapID and RR.LocatorFloorBox(uiMapID)
    end
    local collected = route.box and CollectRoute(uiMapID, route.box)
    if not collected or (#collected.lines == 0 and #collected.marks == 0) then
        HideLayer()
        return Schedule(token, ACTIVE_SECONDS)
    end
    route.collected = collected
    route.lineColor = RR:GetRouteColor("routeLineColor")
    route.arrowColor = RR:GetRouteColor("routeArrowColor")
    ShowLayer()
    Schedule(token, ACTIVE_SECONDS)
end

-- Starts the route when the setting is on and stops it when off.
function RR:RefreshMinimapRoute()
    route.token = route.token + 1
    HideLayer()
    route.floor, route.box = nil, nil
    route.refreshedAt = GetTime()
    route.graceUntil = route.refreshedAt + GRACE_SECONDS
    route.readyNoted, route.drawnNoted = nil, nil
    if self:GetSetting("radarEnabled", true) ~= false and self:GetSetting("minimapRoute", true) then
        Tick(route.token)
    else
        Locator.Watch(false)
    end
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:SetScript("OnEvent", function() RR:RefreshMinimapRoute() end)
