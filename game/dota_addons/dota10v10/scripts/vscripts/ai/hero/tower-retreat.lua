--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local function gap(self, a, b)
    return math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y))
end
local function unit(self, dx, dy)
    local length = math.sqrt(dx * dx + dy * dy)
    return length < 1 and ({x = 0, y = 0}) or ({x = dx / length, y = dy / length})
end
--- 退出塔区的落脚点：同时背离附近每一座危险的塔，再偏向自家泉水。
-- 只背离一座塔时，夹在两座塔中间会被两边来回赶，走不出去。
function ____exports.retreatPointFromTowers(self, origin, towers, fountain, distance)
    local dx = 0
    local dy = 0
    for ____, tower in ipairs(towers) do
        local away = unit(nil, origin.x - tower.x, origin.y - tower.y)
        dx = dx + away.x
        dy = dy + away.y
    end
    local home = unit(nil, fountain.x - origin.x, fountain.y - origin.y)
    local direction = unit(nil, dx + home.x, dy + home.y)
    if direction.x == 0 and direction.y == 0 then
        direction = home
    end
    return {x = origin.x + direction.x * distance, y = origin.y + direction.y * distance}
end
local DIVE_MARGIN = 1.5
--- 越塔抓人：在塔打死一个队友之前就能把人打死才值得，人多输出高就敢越，塔太强就不去。
function ____exports.canDiveTower(self, input)
    if input.teamDps <= 0 then
        return false
    end
    if input.towerDps <= 0 then
        return true
    end
    return input.enemyHealth / input.teamDps * DIVE_MARGIN <= input.diverHealth / input.towerDps
end
local OUTLAST_MARGIN = 1.2
--- 顶着塔打：照塔打自己的速度，能撑到塔被打倒才值得，够肉的后期英雄不必兵线一没就走。
function ____exports.canOutlastTower(self, input)
    if input.teamDpsOnTower <= 0 then
        return false
    end
    if input.towerDpsOnHero <= 0 then
        return true
    end
    local survive = (input.heroHealth - input.heroReserve) / input.towerDpsOnHero
    local fall = input.towerHealth / input.teamDpsOnTower
    return survive >= fall * OUTLAST_MARGIN
end
--- 去目的地的直线是否穿过这座塔周围这么大的范围。
function ____exports.passesTower(self, origin, destination, tower, radius)
    local sx = destination.x - origin.x
    local sy = destination.y - origin.y
    local lengthSquared = sx * sx + sy * sy
    if lengthSquared < 1 then
        return false
    end
    local t = ((tower.x - origin.x) * sx + (tower.y - origin.y) * sy) / lengthSquared
    local clamped = math.max(
        0,
        math.min(1, t)
    )
    return gap(nil, {x = origin.x + sx * clamped, y = origin.y + sy * clamped}, tower) < radius
end
return ____exports
