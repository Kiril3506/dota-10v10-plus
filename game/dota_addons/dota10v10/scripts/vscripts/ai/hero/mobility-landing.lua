--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local MIN_RANGE = 600
local ENGAGE_MIN_GAP = 500
local function along(self, here, dx, dy, length, distance)
    return {x = here.x + dx * length / distance, y = here.y + dy * length / distance}
end
--- 朝目的地位移满距离的落点；剩下的路不够位移一次满距离时不交，留给切入或逃跑。
function ____exports.landingToward(self, here, destination, range)
    local dx = destination.x - here.x
    local dy = destination.y - here.y
    local distance = math.sqrt(dx * dx + dy * dy)
    if range < MIN_RANGE or distance < range then
        return nil
    end
    return along(
        nil,
        here,
        dx,
        dy,
        range,
        distance
    )
end
--- 切入落点：近战落在目标身上，远程落在离目标 standOff 处，不贴脸送；够不着或已经够近时不跳。
function ____exports.engageLanding(self, here, target, range, standOff)
    local dx = target.x - here.x
    local dy = target.y - here.y
    local distance = math.sqrt(dx * dx + dy * dy)
    local gap = distance - standOff
    if gap < ENGAGE_MIN_GAP or gap > range then
        return nil
    end
    return along(
        nil,
        here,
        dx,
        dy,
        gap,
        distance
    )
end
return ____exports
