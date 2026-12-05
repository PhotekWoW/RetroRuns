-------------------------------------------------------------------------------
-- RetroRuns -- Locator.lua
-- Copyright (c) 2026 Chris Trost (Photek). All rights reserved. See LICENSE.
-- Works out where the player stands inside an instance from the distances
-- the game reports to tracked flight masters, and the geometry for drawing
-- that position and a route on the minimap.
-------------------------------------------------------------------------------

local RR = RetroRuns

RR.LocatorData = RetroRuns_LocatorData

local atan2 = math.atan2 or math.atan

-------------------------------------------------------------------------------
-- Fitting a position to measured distances
-------------------------------------------------------------------------------

local function FactionMatches(nodeFaction, factionMask)
    return nodeFaction == 3 or factionMask == 3 or nodeFaction == factionMask
end

-- Flight masters around a point: the nearest first, then whichever widens the
-- spread of directions most. Nodes are { nodeID, x, y, z, faction }.
function RR.LocatorPickAnchors(nodes, centerX, centerY, factionMask, count, poolSize)
    local pool = {}
    for _, node in ipairs(nodes or {}) do
        if FactionMatches(node[5], factionMask) then
            local deltaX, deltaY = node[2] - centerX, node[3] - centerY
            pool[#pool + 1] = {
                nodeID  = node[1], x = node[2], y = node[3], z = node[4],
                range   = math.sqrt(deltaX * deltaX + deltaY * deltaY),
                bearing = atan2(deltaY, deltaX),
            }
        end
    end
    table.sort(pool, function(left, right) return left.range < right.range end)
    for index = #pool, poolSize + 1, -1 do pool[index] = nil end

    local chosen, used = {}, {}
    while #chosen < count and #chosen < #pool do
        local bestIndex, bestGap
        for index, candidate in ipairs(pool) do
            if not used[index] then
                local gap = math.huge
                for _, picked in ipairs(chosen) do
                    local difference = math.abs(candidate.bearing - picked.bearing) % (2 * math.pi)
                    if difference > math.pi then difference = 2 * math.pi - difference end
                    if difference < gap then gap = difference end
                end
                if not bestGap or gap > bestGap + 1e-9 then
                    bestIndex, bestGap = index, gap
                end
            end
        end
        used[bestIndex] = true
        chosen[#chosen + 1] = pool[bestIndex]
    end
    return chosen
end

local function SolveSystem(matrix, vector, size)
    local rows = {}
    for row = 1, size do
        rows[row] = {}
        for column = 1, size do rows[row][column] = matrix[row][column] end
        rows[row][size + 1] = vector[row]
    end
    for column = 1, size do
        local pivot = column
        for row = column + 1, size do
            if math.abs(rows[row][column]) > math.abs(rows[pivot][column]) then pivot = row end
        end
        if math.abs(rows[pivot][column]) < 1e-12 then return nil end
        rows[column], rows[pivot] = rows[pivot], rows[column]
        for row = 1, size do
            if row ~= column then
                local factor = rows[row][column] / rows[column][column]
                for entry = column, size + 1 do
                    rows[row][entry] = rows[row][entry] - factor * rows[column][entry]
                end
            end
        end
    end
    local solution = {}
    for row = 1, size do solution[row] = rows[row][size + 1] / rows[row][row] end
    return solution
end

local function FitCost(anchors, point, useHeight)
    local total = 0
    for _, anchor in ipairs(anchors) do
        local deltaX, deltaY = point[1] - anchor.x, point[2] - anchor.y
        local deltaZ = useHeight and (point[3] - anchor.z) or 0
        local miss = math.sqrt(deltaX * deltaX + deltaY * deltaY + deltaZ * deltaZ) - anchor.distance
        total = total + miss * miss
    end
    return total
end

-- Least-squares fit of one point to the measured distances, from one start.
local function FitFrom(anchors, startX, startY, startZ, useHeight)
    local dimensions = useHeight and 3 or 2
    local point = { startX, startY, startZ }
    local cost = FitCost(anchors, point, useHeight)
    for _ = 1, 60 do
        local normal, rhs = {}, {}
        for row = 1, dimensions do
            normal[row] = {}
            rhs[row] = 0
            for column = 1, dimensions do normal[row][column] = 0 end
        end
        for _, anchor in ipairs(anchors) do
            local delta = { point[1] - anchor.x, point[2] - anchor.y,
                            useHeight and (point[3] - anchor.z) or 0 }
            local length = math.sqrt(delta[1] ^ 2 + delta[2] ^ 2 + delta[3] ^ 2)
            if length < 1e-6 then length = 1e-6 end
            local miss = anchor.distance - length
            for row = 1, dimensions do
                local gradient = delta[row] / length
                rhs[row] = rhs[row] + gradient * miss
                for column = 1, dimensions do
                    normal[row][column] = normal[row][column] + gradient * delta[column] / length
                end
            end
        end
        local step = SolveSystem(normal, rhs, dimensions)
        if not step then break end
        local scale, accepted = 1, false
        for _ = 1, 20 do
            local trial = { point[1] + step[1] * scale, point[2] + step[2] * scale,
                            point[3] + (useHeight and step[3] * scale or 0) }
            local trialCost = FitCost(anchors, trial, useHeight)
            if trialCost <= cost then
                point, cost, accepted = trial, trialCost, true
                break
            end
            scale = scale / 2
        end
        if not accepted then break end
        local stepLength = scale * math.sqrt(step[1] ^ 2 + step[2] ^ 2
            + (useHeight and step[3] ^ 2 or 0))
        if stepLength < 1e-4 then break end
    end
    return point, math.sqrt(cost / #anchors)
end

-- Anchors carry x, y, z and the measured distance. Four or more solve height
-- too; three give a flat fit. Returns x, y, z, rms miss in yards, height used.
function RR.LocatorFit(anchors, centerX, centerY)
    if #anchors < 3 then return nil end
    local useHeight = #anchors >= 4
    local averageZ = 0
    for _, anchor in ipairs(anchors) do averageZ = averageZ + anchor.z end
    averageZ = averageZ / #anchors
    local bestPoint, bestMiss
    for _, offset in ipairs(useHeight and { -200, -100, 0, 100, 200 } or { 0 }) do
        local point, miss = FitFrom(anchors, centerX, centerY, averageZ + offset, useHeight)
        if not bestMiss or miss < bestMiss then bestPoint, bestMiss = point, miss end
    end
    return bestPoint[1], bestPoint[2], bestPoint[3], bestMiss, useHeight
end

-- A fit for readings taken at different moments, with the height held: the
-- position at referenceTime, and the velocity too when solveVelocity is set.
-- Readings carry x, y, z, distance and time. Returns x, y, speedX, speedY and
-- the rms miss in yards.
function RR.LocatorFitMoving(readings, height, startX, startY, referenceTime, solveVelocity)
    local dimensions = solveVelocity and 4 or 2
    if #readings < dimensions + 1 then return nil end
    local state = { startX, startY, 0, 0 }
    local function Cost(candidate)
        local total = 0
        for _, reading in ipairs(readings) do
            local lag = reading.time - referenceTime
            local deltaX = candidate[1] + candidate[3] * lag - reading.x
            local deltaY = candidate[2] + candidate[4] * lag - reading.y
            local deltaZ = height - reading.z
            local miss = math.sqrt(deltaX * deltaX + deltaY * deltaY + deltaZ * deltaZ) - reading.distance
            total = total + miss * miss
        end
        return total
    end
    local cost = Cost(state)
    for _ = 1, 60 do
        local normal, rhs = {}, {}
        for row = 1, dimensions do
            normal[row] = {}
            rhs[row] = 0
            for column = 1, dimensions do normal[row][column] = 0 end
        end
        for _, reading in ipairs(readings) do
            local lag = reading.time - referenceTime
            local deltaX = state[1] + state[3] * lag - reading.x
            local deltaY = state[2] + state[4] * lag - reading.y
            local deltaZ = height - reading.z
            local length = math.sqrt(deltaX * deltaX + deltaY * deltaY + deltaZ * deltaZ)
            if length < 1e-6 then length = 1e-6 end
            local miss = reading.distance - length
            local gradient = { deltaX / length, deltaY / length,
                               deltaX / length * lag, deltaY / length * lag }
            for row = 1, dimensions do
                rhs[row] = rhs[row] + gradient[row] * miss
                for column = 1, dimensions do
                    normal[row][column] = normal[row][column] + gradient[row] * gradient[column]
                end
            end
        end
        -- A light hold on the velocity terms.
        for row = 3, dimensions do normal[row][row] = normal[row][row] + 1e-4 end
        local step = SolveSystem(normal, rhs, dimensions)
        if not step then break end
        local scale, accepted = 1, false
        for _ = 1, 20 do
            local trial = { state[1] + step[1] * scale, state[2] + step[2] * scale,
                            state[3] + (step[3] or 0) * scale, state[4] + (step[4] or 0) * scale }
            local trialCost = Cost(trial)
            if trialCost <= cost then
                state, cost, accepted = trial, trialCost, true
                break
            end
            scale = scale / 2
        end
        if not accepted then break end
        local stepLength = 0
        for row = 1, dimensions do stepLength = stepLength + step[row] * step[row] end
        if math.sqrt(stepLength) * scale < 1e-5 then break end
    end
    return state[1], state[2], state[3], state[4], math.sqrt(cost / #readings)
end

-- A velocity slowed to at most limit yards a second, keeping its direction.
function RR.LocatorCapSpeed(speedX, speedY, limit)
    local speed = math.sqrt(speedX * speedX + speedY * speedY)
    if speed == 0 or speed <= limit then return speedX, speedY end
    local scale = math.max(limit, 0) / speed
    return speedX * scale, speedY * scale
end

-- The spot the most readings agree on: every set of four is fitted, and the
-- fit the most readings land within tolerance of wins. Returns x, y, z, rms
-- over the agreeing readings, and per reading whether it agrees.
function RR.LocatorBestConsistent(readings, centerX, centerY, tolerance)
    local count = #readings
    if count < 4 then return nil end
    local function Agreeing(pointX, pointY, pointZ)
        local flags, agreeing = {}, 0
        for index, reading in ipairs(readings) do
            local deltaX, deltaY, deltaZ = pointX - reading.x, pointY - reading.y, pointZ - reading.z
            local miss = math.abs(math.sqrt(deltaX * deltaX + deltaY * deltaY + deltaZ * deltaZ)
                - reading.distance)
            flags[index] = miss <= tolerance
            if flags[index] then agreeing = agreeing + 1 end
        end
        return flags, agreeing
    end
    local bestFlags, bestCount, bestMiss
    for first = 1, count - 3 do
        for second = first + 1, count - 2 do
            for third = second + 1, count - 1 do
                for fourth = third + 1, count do
                    local subset = { readings[first], readings[second], readings[third], readings[fourth] }
                    local pointX, pointY, pointZ, miss = RR.LocatorFit(subset, centerX, centerY)
                    if pointX and miss <= tolerance then
                        local flags, agreeing = Agreeing(pointX, pointY, pointZ)
                        if not bestCount or agreeing > bestCount
                                or (agreeing == bestCount and miss < bestMiss) then
                            bestFlags, bestCount, bestMiss = flags, agreeing, miss
                        end
                    end
                end
            end
        end
    end
    if not bestFlags then return nil end
    local agreeingReadings = {}
    for index, reading in ipairs(readings) do
        if bestFlags[index] then agreeingReadings[#agreeingReadings + 1] = reading end
    end
    local pointX, pointY, pointZ, miss = RR.LocatorFit(agreeingReadings, centerX, centerY)
    if not pointX then return nil end
    local flags = Agreeing(pointX, pointY, pointZ)
    return pointX, pointY, pointZ, miss, flags
end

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

-- World position to a floor's 0-1 map position. World x runs north and world
-- y runs west, so both axes flip.
function RR.LocatorWorldToMap(topX, leftY, bottomX, rightY, worldX, worldY)
    return (leftY - worldY) / (leftY - rightY), (topX - worldX) / (topX - bottomX)
end

-- A floor's 0-1 map position to world x, y.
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
-- The player's own tracked target
-------------------------------------------------------------------------------

function RR.LocatorSaveTracking()
    local tracker = C_SuperTrack
    local saved = {}
    if tracker.GetSuperTrackedMapPin then
        saved.pinType, saved.pinID = tracker.GetSuperTrackedMapPin()
    end
    if tracker.IsSuperTrackingUserWaypoint then
        saved.userWaypoint = tracker.IsSuperTrackingUserWaypoint()
    end
    if tracker.GetSuperTrackedVignette then
        saved.vignette = tracker.GetSuperTrackedVignette()
    end
    if tracker.GetSuperTrackedContent then
        saved.contentType, saved.contentID = tracker.GetSuperTrackedContent()
    end
    if tracker.GetSuperTrackedQuestID then
        saved.questID = tracker.GetSuperTrackedQuestID()
    end
    return saved
end

function RR.LocatorRestoreTracking(saved)
    local tracker = C_SuperTrack
    tracker.ClearSuperTrackedMapPin()
    if saved.pinType and saved.pinID then
        tracker.SetSuperTrackedMapPin(saved.pinType, saved.pinID)
    elseif saved.userWaypoint and tracker.SetSuperTrackedUserWaypoint then
        tracker.SetSuperTrackedUserWaypoint(true)
    elseif saved.vignette and tracker.SetSuperTrackedVignette then
        tracker.SetSuperTrackedVignette(saved.vignette)
    elseif saved.contentType and saved.contentID and tracker.SetSuperTrackedContent then
        tracker.SetSuperTrackedContent(saved.contentType, saved.contentID)
    elseif saved.questID and saved.questID ~= 0 and tracker.SetSuperTrackedQuestID then
        tracker.SetSuperTrackedQuestID(saved.questID)
    end
end

local IsSecretValue = issecretvalue or function() return false end

local function AnySecret(saved)
    for _, value in pairs(saved) do
        if IsSecretValue(value) then return true end
    end
    return false
end

-- The Focused quest in a saved tracking state. Nil for anything else, for
-- nothing, or when unreadable.
function RR.LocatorFocusPart(saved)
    if AnySecret(saved) then return nil end
    if (saved.pinType and saved.pinID) or saved.userWaypoint or saved.vignette
            or (saved.contentType and saved.contentID and saved.contentID ~= 0) then
        return nil
    end
    if saved.questID and saved.questID ~= 0 then return { questID = saved.questID } end
    return nil
end

-- True when a saved tracking state holds nothing; false when unsure.
function RR.LocatorNothingTracked(saved)
    if AnySecret(saved) then return false end
    return not ((saved.pinType and saved.pinID) or saved.userWaypoint or saved.vignette
        or (saved.contentType and saved.contentID and saved.contentID ~= 0)
        or (saved.questID and saved.questID ~= 0))
end
