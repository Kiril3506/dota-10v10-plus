--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
____exports.LANES = {"top", "mid", "bot"}
function ____exports.distance(self, a, b)
    local dx = a.x - b.x
    local dy = a.y - b.y
    return math.sqrt(dx * dx + dy * dy)
end
function ____exports.buildLanePath(self, lane, points)
    local length = 0
    do
        local i = 1
        while i < #points do
            length = length + ____exports.distance(nil, points[i], points[i + 1])
            i = i + 1
        end
    end
    return {lane = lane, points = points, length = length}
end
function ____exports.projectOnLane(self, path, point)
    local best = {progress = 0, offset = math.huge}
    local walked = 0
    do
        local i = 1
        while i < #path.points do
            local a = path.points[i]
            local b = path.points[i + 1]
            local segment = ____exports.distance(nil, a, b)
            local t = 0
            if segment > 0 then
                t = ((point.x - a.x) * (b.x - a.x) + (point.y - a.y) * (b.y - a.y)) / (segment * segment)
                t = math.max(
                    0,
                    math.min(1, t)
                )
            end
            local foot = {x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t}
            local offset = ____exports.distance(nil, point, foot)
            if offset < best.offset then
                best = {progress = walked + segment * t, offset = offset}
            end
            walked = walked + segment
            i = i + 1
        end
    end
    return best
end
function ____exports.pointAtProgress(self, path, progress)
    local remaining = math.max(
        0,
        math.min(path.length, progress)
    )
    do
        local i = 1
        while i < #path.points do
            local a = path.points[i]
            local b = path.points[i + 1]
            local segment = ____exports.distance(nil, a, b)
            if remaining <= segment or i == #path.points - 1 then
                local t = segment > 0 and math.min(1, remaining / segment) or 0
                return {x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t}
            end
            remaining = remaining - segment
            i = i + 1
        end
    end
    return path.points[#path.points]
end
--- 找离这个点最近的一路；离所有兵线都太远（野区、高地深处）时返回 undefined。
function ____exports.nearestLane(self, paths, point, maxOffset)
    local result
    for ____, path in ipairs(paths) do
        do
            local projection = ____exports.projectOnLane(nil, path, point)
            if projection.offset > maxOffset then
                goto __continue13
            end
            if not result or projection.offset < result.projection.offset then
                result = {path = path, projection = projection}
            end
        end
        ::__continue13::
    end
    return result
end
--- 把「沿兵线前进」统一成己方视角：天辉从 0 往上走，夜魇从另一端往回走。
-- 返回值越大，说明越靠近敌方高地。
function ____exports.forwardProgress(self, path, progress, isRadiant)
    return isRadiant and progress or path.length - progress
end
function ____exports.progressFromForward(self, path, forward, isRadiant)
    return isRadiant and forward or path.length - forward
end
local LANE_ENTRY_STEP = 1000
--- 直走会穿过敌方塔区时的兵线入口：从出发点在这路上的位置（不超过目的地）往己方一侧退，
-- 取第一个直走过去不被挡的点，再顺着兵线过去。
function ____exports.laneEntry(self, path, from, maxForward, isRadiant, blocked)
    local start = ____exports.forwardProgress(
        nil,
        path,
        ____exports.projectOnLane(nil, path, from).progress,
        isRadiant
    )
    do
        local forward = math.min(start, maxForward)
        while forward >= 0 do
            local point = ____exports.pointAtProgress(
                nil,
                path,
                ____exports.progressFromForward(nil, path, forward, isRadiant)
            )
            if not blocked(nil, point) then
                return point
            end
            forward = forward - LANE_ENTRY_STEP
        end
    end
    return nil
end
return ____exports
