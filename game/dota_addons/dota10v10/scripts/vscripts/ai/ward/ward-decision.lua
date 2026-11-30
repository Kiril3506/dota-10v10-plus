--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 一律用平面距离：高台眼位的 z 差异不应影响施法距离与去重
function ____exports.hasPointWithin(self, center, points, radius)
    for ____, point in ipairs(points) do
        if point:__sub(center):Length2D() <= radius then
            return true
        end
    end
    return false
end
--- castRange 内且附近没有己方同类眼的全部预设眼位，由调用方随机取一个。
-- 返回全集而非首个命中，是为了消除旧实现「永远偏向眼位表表头」的偏差。
function ____exports.findAvailableCandidates(self, heroPos, positions, castRange, existingWards, sameWardRadius)
    local available = {}
    for ____, position in ipairs(positions) do
        do
            if position:__sub(heroPos):Length2D() > castRange then
                goto __continue7
            end
            if ____exports.hasPointWithin(nil, position, existingWards, sameWardRadius) then
                goto __continue7
            end
            available[#available + 1] = position
        end
        ::__continue7::
    end
    return available
end
--- 脚下插眼须过全部范围条件，与预设眼位只查同类眼去重相对
function ____exports.canPlaceAtHeroPosition(self, input)
    if input.inNoCastZone then
        return false
    end
    local config = input.config
    if ____exports.hasPointWithin(nil, input.heroPos, input.existingWards, config.sameWardRadius) then
        return false
    end
    if ____exports.hasPointWithin(nil, input.heroPos, input.friendTowers, config.friendTowerRadius) then
        return false
    end
    if ____exports.hasPointWithin(nil, input.heroPos, input.friendForts, config.friendFortRadius) then
        return false
    end
    if ____exports.hasPointWithin(nil, input.heroPos, input.enemyTowers, config.enemyTowerRadius) then
        return false
    end
    return true
end
--- 本队的眼不够时，挑战力最低、买得起且有地方放的 bot 买一个：辅助插眼，核心留着钱出装。
function ____exports.pickWardBuyer(self, buyers, supply)
    if supply.owned >= supply.cap or supply.stock <= supply.reserve then
        return nil
    end
    local best
    for ____, buyer in ipairs(buyers) do
        do
            if buyer.gold < supply.cost or not buyer.hasRoom then
                goto __continue19
            end
            if not best or buyer.power < best.power then
                best = buyer
            end
        end
        ::__continue19::
    end
    return best and best.id
end
return ____exports
