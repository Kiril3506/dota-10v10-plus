local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArraySome = ____lualib.__TS__ArraySome
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
--- 全图建筑与塔射程的缓存：建筑只会减少，有一座倒了就重扫，并定期重扫兜底。
local BUILDING_CLASSES = {"npc_dota_tower", "npc_dota_barracks", "npc_dota_fort"}
local REFRESH_SECONDS = 30
local buildings = {}
local towers = {}
local refreshAt = -math.huge
local attackRanges = __TS__New(Map)
local function IsGone(self, unit)
    return unit:IsNull() or not unit:IsAlive()
end
--- 双方所有存活的塔、兵营与基地。
function ____exports.CachedBuildings(self)
    local now = GameRules:GetGameTime()
    if now < refreshAt and not __TS__ArraySome(buildings, IsGone) then
        return buildings
    end
    buildings = {}
    for ____, className in ipairs(BUILDING_CLASSES) do
        for ____, unit in ipairs(Entities:FindAllByClassname(className)) do
            if not IsGone(nil, unit) then
                buildings[#buildings + 1] = unit
            end
        end
    end
    towers = __TS__ArrayFilter(
        buildings,
        function(____, unit) return unit:GetClassname() == "npc_dota_tower" end
    )
    refreshAt = now + REFRESH_SECONDS
    return buildings
end
--- 双方所有存活的塔。
function ____exports.CachedTowers(self)
    ____exports.CachedBuildings(nil)
    return towers
end
function ____exports.TowerAttackRange(self, tower)
    local index = tower:GetEntityIndex()
    local range = attackRanges:get(index)
    if range == nil then
        range = tower:Script_GetAttackRange()
        attackRanges:set(index, range)
    end
    return range
end
local outposts = {}
--- 全图的前哨：开局就在、位置不变，只找一次；归属随占领变化，用时再读。
function ____exports.CachedOutposts(self)
    if #outposts == 0 then
        outposts = Entities:FindAllByClassname("npc_dota_watch_tower")
    end
    return __TS__ArrayFilter(
        outposts,
        function(____, unit) return IsValidEntity(unit) end
    )
end
return ____exports
