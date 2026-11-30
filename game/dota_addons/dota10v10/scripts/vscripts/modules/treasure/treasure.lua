local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Iterator = ____lualib.__TS__Iterator
local Set = ____lualib.Set
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____ga4_2Dtreasure_2Dtracker = require("api.analytics.ga4.ga4-treasure-tracker")
local GA4TreasureTracker = ____ga4_2Dtreasure_2Dtracker.GA4TreasureTracker
local TreasureTier = ____ga4_2Dtreasure_2Dtracker.TreasureTier
local ____modifier_treasure_chest = require("modifiers.global.modifier_treasure_chest")
local modifier_treasure_chest = ____modifier_treasure_chest.modifier_treasure_chest
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local ____item_2Dlottery_2Dhelper = require("modules.lottery.item.item-lottery-helper")
local ItemLotteryPool = ____item_2Dlottery_2Dhelper.ItemLotteryPool
____exports.Treasure = __TS__Class()
local Treasure = ____exports.Treasure
Treasure.name = "Treasure"
function Treasure.prototype.____constructor(self)
    self.activeChests = __TS__New(Map)
    self.spawnCount = 0
    self.openCount = 0
    ListenToGameEvent(
        "game_rules_state_change",
        function()
            local state = GameRules:State_Get()
            if state == DOTA_GAMERULES_STATE_PRE_GAME then
                self:spawnOne()
            elseif state == DOTA_GAMERULES_STATE_GAME_IN_PROGRESS then
                local interval = ____exports.Treasure:getRespawnInterval()
                Timers:CreateTimer(
                    0,
                    function()
                        self:spawnOne()
                        return interval
                    end
                )
            end
        end,
        nil
    )
end
function Treasure.getRespawnInterval(self)
    return PlayerHelper:GetHumamPlayerCount() <= 1 and ____exports.Treasure.RESPAWN_INTERVAL_SINGLE or ____exports.Treasure.RESPAWN_INTERVAL_MULTI
end
function Treasure.prototype.spawnOne(self)
    self:cleanupInvalidChests()
    if self.activeChests.size >= ____exports.Treasure.MAX_ACTIVE_CHESTS then
        return
    end
    self:spawnAt(self:getRandomSpawnPoint())
end
function Treasure.prototype.debugSpawnAt(self, point)
    self:spawnAt(point)
end
function Treasure.prototype.cleanupInvalidChests(self)
    for ____, entIndex in __TS__Iterator(self.activeChests:keys()) do
        local entity = EntIndexToHScript(entIndex)
        if not entity or entity:IsNull() or not entity:IsBaseNPC() or entity:GetUnitName() ~= ____exports.Treasure.UNIT_NAME or not entity:IsAlive() then
            self.activeChests:delete(entIndex)
        end
    end
end
function Treasure.prototype.debugSpawnInitial(self)
    self:spawnOne()
end
function Treasure.prototype.spawnAt(self, point)
    local chest = CreateUnitByName(
        ____exports.Treasure.UNIT_NAME,
        point,
        true,
        nil,
        nil,
        DOTA_TEAM_NEUTRALS
    )
    if not chest then
        return
    end
    chest:SetIdleAcquire(false)
    chest:SetAcquisitionRange(0)
    chest:AddNewModifier(chest, nil, modifier_treasure_chest.name, {})
    local origin = chest:GetAbsOrigin()
    chest:SetAbsOrigin(Vector(origin.x, origin.y, origin.z - ____exports.Treasure.Z_SINK))
    self.activeChests:set(
        chest:GetEntityIndex(),
        point
    )
    self.spawnCount = self.spawnCount + 1
    print(((((((("[Treasure] #" .. tostring(self.spawnCount)) .. " spawned at (") .. tostring(point.x)) .. ", ") .. tostring(point.y)) .. ", ") .. tostring(point.z)) .. ")")
end
function Treasure.prototype.openChest(self, chest, opener)
    local entIndex = chest:GetEntityIndex()
    local point = self.activeChests:get(entIndex)
    if point == nil then
        return
    end
    self.activeChests:delete(entIndex)
    local fx = ParticleManager:CreateParticle(____exports.Treasure.OPEN_PARTICLE, PATTACH_ABSORIGIN, chest)
    ParticleManager:ReleaseParticleIndex(fx)
    EmitSoundOn(____exports.Treasure.OPEN_SOUND, chest)
    UTIL_Remove(chest)
    print("[Treasure] opened by " .. opener:GetUnitName())
    self.openCount = self.openCount + 1
    local pointTier = ____exports.Treasure:getPointTier(point)
    GA4TreasureTracker:SendOpen(opener, self.spawnCount, point, pointTier)
    local pool = ____exports.Treasure:mapToLotteryPool(self.openCount)
    local otherPool = ____exports.Treasure:lowerPoolByOne(pool)
    local openerPlayerId = opener:GetPlayerOwnerID()
    PlayerHelper:ForEachPlayer(function(____, playerId)
        if not PlayerHelper:IsHumanPlayerByPlayerId(playerId) then
            return
        end
        local hero = PlayerResource:GetSelectedHeroEntity(playerId)
        if not hero then
            return
        end
        GameRules.Lottery.Item:onTriggered(hero, playerId == openerPlayerId and pool or otherPool)
    end)
end
function Treasure.prototype.getRandomSpawnPoint(self)
    local pool = self:pickPool()
    local occupied = __TS__New(
        Set,
        self.activeChests:values()
    )
    local candidates = __TS__ArrayFilter(
        pool,
        function(____, p) return not occupied:has(p) end
    )
    local finalPool = #candidates > 0 and candidates or pool
    local index = RandomInt(0, #finalPool - 1)
    return finalPool[index + 1]
end
function Treasure.prototype.pickPool(self)
    if self.spawnCount == 0 then
        return ____exports.Treasure.SPAWN_POINTS_INITIAL
    end
    if self.spawnCount <= 3 then
        return ____exports.Treasure.SPAWN_POINTS_RADIANT_EASY
    end
    if self.spawnCount <= 11 then
        local ____array_0 = __TS__SparseArrayNew(unpack(____exports.Treasure.SPAWN_POINTS_RADIANT_EASY))
        __TS__SparseArrayPush(
            ____array_0,
            unpack(____exports.Treasure.SPAWN_POINTS_RADIANT_JUNGLE)
        )
        return {__TS__SparseArraySpread(____array_0)}
    end
    local ____array_1 = __TS__SparseArrayNew(unpack(____exports.Treasure.SPAWN_POINTS_RADIANT_EASY))
    __TS__SparseArrayPush(
        ____array_1,
        unpack(____exports.Treasure.SPAWN_POINTS_RADIANT_JUNGLE)
    )
    __TS__SparseArrayPush(
        ____array_1,
        unpack(____exports.Treasure.SPAWN_POINTS_RADIANT_HARD)
    )
    return {__TS__SparseArraySpread(____array_1)}
end
function Treasure.getPointTier(self, point)
    if __TS__ArrayIncludes(____exports.Treasure.SPAWN_POINTS_INITIAL, point) then
        return TreasureTier.INITIAL
    end
    if __TS__ArrayIncludes(____exports.Treasure.SPAWN_POINTS_RADIANT_EASY, point) then
        return TreasureTier.EASY
    end
    if __TS__ArrayIncludes(____exports.Treasure.SPAWN_POINTS_RADIANT_JUNGLE, point) then
        return TreasureTier.JUNGLE
    end
    if __TS__ArrayIncludes(____exports.Treasure.SPAWN_POINTS_RADIANT_HARD, point) then
        return TreasureTier.HARD
    end
    return TreasureTier.UNKNOWN
end
function Treasure.mapToLotteryPool(self, openCount)
    if openCount <= 1 then
        return ItemLotteryPool.INITIAL
    end
    if openCount >= 10 then
        return ItemLotteryPool.ULTRA
    end
    if openCount >= 5 then
        return ItemLotteryPool.PREMIUM
    end
    return ItemLotteryPool.DEFAULT
end
function Treasure.lowerPoolByOne(self, pool)
    repeat
        local ____switch39 = pool
        local ____cond39 = ____switch39 == ItemLotteryPool.ULTRA
        if ____cond39 then
            return ItemLotteryPool.PREMIUM
        end
        ____cond39 = ____cond39 or ____switch39 == ItemLotteryPool.PREMIUM
        if ____cond39 then
            return ItemLotteryPool.DEFAULT
        end
        ____cond39 = ____cond39 or ____switch39 == ItemLotteryPool.DEFAULT
        if ____cond39 then
            return ItemLotteryPool.INITIAL
        end
        ____cond39 = ____cond39 or ____switch39 == ItemLotteryPool.INITIAL
        do
            return ItemLotteryPool.INITIAL
        end
    until true
end
function Treasure.prototype.getActiveChestCount(self)
    return self.activeChests.size
end
function Treasure.prototype.getSpawnCount(self)
    return self.spawnCount
end
Treasure.UNIT_NAME = "npc_treasure_chest"
Treasure.RESPAWN_INTERVAL_SINGLE = 180
Treasure.RESPAWN_INTERVAL_MULTI = 180
Treasure.MAX_ACTIVE_CHESTS = 2
Treasure.Z_SINK = 64
Treasure.OPEN_PARTICLE = "particles/items2_fx/hand_of_midas.vpcf"
Treasure.OPEN_SOUND = "ui.treasure_01"
Treasure.SPAWN_POINTS_INITIAL = {
    Vector(-7314, -5346, 256),
    Vector(-7548, -3274, 256),
    Vector(-4255, -7043, 256)
}
Treasure.SPAWN_POINTS_RADIANT_EASY = {
    Vector(-5235, -726, 256),
    Vector(-5491, 167, 128),
    Vector(-5301, 1588, 128),
    Vector(-3159, 434, 256),
    Vector(-4449, -1329, 256),
    Vector(-89, -3109, 136),
    Vector(-1829, -2422, 128),
    Vector(-2488, -4818, 128),
    Vector(-2208, -4192, 128),
    Vector(4761, -4554, 128),
    Vector(3073, -5553, 128)
}
Treasure.SPAWN_POINTS_RADIANT_JUNGLE = {
    Vector(-8590, 1771, 0),
    Vector(-7887, 753, 0),
    Vector(-8345, -2464, 256),
    Vector(-7424, -421, 256),
    Vector(-7157, 1058, 128),
    Vector(-6837, 2328, 128),
    Vector(-5285, -207, 256),
    Vector(-2137, -319, 128),
    Vector(-2061, -847, 128),
    Vector(747, -2375, 256),
    Vector(-3597, -4776, 128),
    Vector(1866, -3496, 256),
    Vector(3033, -4200, 256),
    Vector(2573, -5352, 256),
    Vector(-110, -7129, 128),
    Vector(2039, -7166, 128),
    Vector(-360, -8686, 128),
    Vector(-1927, -8665, 128),
    Vector(6368, -8416, 0),
    Vector(-3, -8447, 128),
    Vector(4640, -7205, 128),
    Vector(-7497, 3299, 128)
}
Treasure.SPAWN_POINTS_RADIANT_HARD = {
    Vector(-5527, -6858, 256),
    Vector(-8672, -2592, 256),
    Vector(-8416, 96, 256),
    Vector(4332, -3348, 128),
    Vector(-224, -2464, 256),
    Vector(7692, -7822, 256),
    Vector(-7456, 3552, 128),
    Vector(1041, 8227, 128),
    Vector(-3470, 5430, 128),
    Vector(7200, 1312, 128),
    Vector(7320, 2627, 256),
    Vector(3765, 7214, 262)
}
Treasure = __TS__DecorateLegacy({reloadable}, Treasure)
____exports.Treasure = Treasure
return ____exports
