local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Delete = ____lualib.__TS__Delete
local __TS__ObjectKeys = ____lualib.__TS__ObjectKeys
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__ArraySetLength = ____lualib.__TS__ArraySetLength
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local ____exports = {}
local ____item_2Dlottery_2Dhelper = require("modules.lottery.item.item-lottery-helper")
local ItemLotteryPool = ____item_2Dlottery_2Dhelper.ItemLotteryPool
local ____treasure = require("modules.treasure.treasure")
local Treasure = ____treasure.Treasure
jest:mock(
    "../../modifiers/global/modifier_treasure_chest",
    function() return {modifier_treasure_chest = {name = "modifier_treasure_chest"}} end
)
jest:mock(
    "../../api/analytics/ga4/ga4-treasure-tracker",
    function() return {
        GA4TreasureTracker = {SendOpen = jest:fn()},
        TreasureTier = {
            UNKNOWN = 0,
            INITIAL = 1,
            EASY = 2,
            JUNGLE = 3,
            HARD = 4
        }
    } end
)
global.print = jest:fn()
local listeners = {}
global.ListenToGameEvent = jest:fn(function(____, event, cb)
    listeners[event] = cb
end)
global.GameState = {
    INIT = 0,
    WAIT_FOR_PLAYERS_TO_LOAD = 1,
    CUSTOM_GAME_SETUP = 2,
    PLAYER_DRAFT = 3,
    HERO_SELECTION = 4,
    STRATEGY_TIME = 5,
    TEAM_SHOWCASE = 6,
    WAIT_FOR_MAP_TO_LOAD = 7,
    PRE_GAME = 8,
    SCENARIO_SETUP = 9,
    GAME_IN_PROGRESS = 10,
    POST_GAME = 11,
    DISCONNECT = 12
}
global.DotaTeam = {NEUTRALS = 5}
global.ParticleAttachment = {ABSORIGIN = 0}
global.Vector = jest:fn(function(____, x, y, z) return {x = x, y = y, z = z} end)
global.RandomInt = jest:fn(function(____, min, _max) return min end)
global.Timers = {CreateTimer = jest:fn()}
global.ParticleManager = {
    CreateParticle = jest:fn(function() return 1 end),
    ReleaseParticleIndex = jest:fn()
}
global.EmitSoundOn = jest:fn()
global.EmitSoundOnClient = jest:fn()
global.UTIL_Remove = jest:fn()
local entityIndexCounter = 1
local createdUnits = {}
local entitiesByIndex = __TS__New(Map)
global.EntIndexToHScript = jest:fn(function(____, index) return entitiesByIndex:get(index) end)
global.CreateUnitByName = jest:fn(function()
    local ____entityIndexCounter_0 = entityIndexCounter
    entityIndexCounter = ____entityIndexCounter_0 + 1
    local idx = ____entityIndexCounter_0
    local alive = true
    local unit = {
        GetEntityIndex = function() return idx end,
        GetUnitName = function() return "npc_treasure_chest" end,
        IsNull = function() return false end,
        IsBaseNPC = function() return true end,
        IsAlive = function() return alive end,
        Kill = jest:fn(function()
            alive = false
        end),
        SetIdleAcquire = jest:fn(),
        SetAcquisitionRange = jest:fn(),
        AddNewModifier = jest:fn(),
        GetAbsOrigin = function() return {x = 0, y = 0, z = 256} end,
        SetAbsOrigin = jest:fn()
    }
    createdUnits[#createdUnits + 1] = unit
    entitiesByIndex:set(idx, unit)
    return unit
end)
local mockState = global.GameState.CUSTOM_GAME_SETUP
global.GameRules = {
    State_Get = function() return mockState end,
    Lottery = {Item = {onTriggered = jest:fn()}}
}
global.DOTA_MAX_TEAM_PLAYERS = 1
local fakeTeamHero = {GetUnitName = function() return "npc_dota_hero_axe" end}
global.PlayerResource = {
    IsValidPlayer = function() return true end,
    GetPlayer = function() return {} end,
    GetSteamAccountID = function() return 1000 end,
    GetSelectedHeroEntity = function() return fakeTeamHero end
}
describe(
    nil,
    "Treasure",
    function()
        local treasure
        local fakeOpener = {
            GetUnitName = function() return "npc_dota_hero_axe" end,
            GetPlayerOwner = function() return {} end,
            GetPlayerOwnerID = function() return 0 end
        }
        beforeEach(
            nil,
            function()
                __TS__ArrayForEach(
                    __TS__ObjectKeys(listeners),
                    function(____, k) return __TS__Delete(listeners, k) end
                )
                __TS__ArraySetLength(createdUnits, 0)
                entityIndexCounter = 1
                entitiesByIndex:clear()
                mockState = global.GameState.CUSTOM_GAME_SETUP
                global.DOTA_MAX_TEAM_PLAYERS = 1
                global.CreateUnitByName:mockClear()
                global.Timers.CreateTimer:mockClear()
                global.GameRules.Lottery.Item.onTriggered:mockClear()
                treasure = __TS__New(Treasure)
            end
        )
        describe(
            nil,
            "spawn 上限与计数",
            function()
                it(
                    nil,
                    "场上无宝箱时正常 spawn",
                    function()
                        treasure:spawnOne()
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(1)
                        expect(
                            nil,
                            treasure:getSpawnCount()
                        ):toBe(1)
                    end
                )
                it(
                    nil,
                    "场上未达到上限时仍可再刷 1 只（救济兜底），spawnCount 继续累加",
                    function()
                        treasure:spawnOne()
                        treasure:spawnOne()
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(Treasure.MAX_ACTIVE_CHESTS)
                        expect(
                            nil,
                            treasure:getSpawnCount()
                        ):toBe(Treasure.MAX_ACTIVE_CHESTS)
                    end
                )
                it(
                    nil,
                    "场上达到上限时跳过，且 spawnCount 不增",
                    function()
                        treasure:spawnOne()
                        treasure:spawnOne()
                        treasure:spawnOne()
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(Treasure.MAX_ACTIVE_CHESTS)
                        expect(
                            nil,
                            treasure:getSpawnCount()
                        ):toBe(Treasure.MAX_ACTIVE_CHESTS)
                    end
                )
                it(
                    nil,
                    "被外部击杀的宝箱不会永久占用 active slot",
                    function()
                        treasure:spawnOne()
                        treasure:spawnOne()
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(Treasure.MAX_ACTIVE_CHESTS)
                        expect(
                            nil,
                            treasure:getSpawnCount()
                        ):toBe(2)
                        createdUnits[1]:Kill()
                        treasure:spawnOne()
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(Treasure.MAX_ACTIVE_CHESTS)
                        expect(
                            nil,
                            treasure:getSpawnCount()
                        ):toBe(3)
                        expect(nil, global.CreateUnitByName):toHaveBeenCalledTimes(3)
                    end
                )
                it(
                    nil,
                    "开启后允许下次 spawn",
                    function()
                        treasure:spawnOne()
                        treasure:openChest(createdUnits[1], fakeOpener)
                        treasure:spawnOne()
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(1)
                        expect(
                            nil,
                            treasure:getSpawnCount()
                        ):toBe(2)
                    end
                )
            end
        )
        describe(
            nil,
            "点位池切换",
            function()
                local function advance(____, n)
                    do
                        local i = 0
                        while i < n do
                            treasure:spawnOne()
                            treasure:openChest(createdUnits[#createdUnits], fakeOpener)
                            i = i + 1
                        end
                    end
                end
                it(
                    nil,
                    "spawnCount === 0 用 INITIAL 池",
                    function()
                        local point = treasure:getRandomSpawnPoint()
                        expect(nil, Treasure.SPAWN_POINTS_INITIAL):toContain(point)
                    end
                )
                it(
                    nil,
                    "spawnCount === 1 切到 EASY 池",
                    function()
                        advance(nil, 1)
                        local point = treasure:getRandomSpawnPoint()
                        expect(nil, Treasure.SPAWN_POINTS_RADIANT_EASY):toContain(point)
                    end
                )
                it(
                    nil,
                    "spawnCount === 4 进入 EASY+JUNGLE 过渡池",
                    function()
                        advance(nil, 4)
                        local point = treasure:getRandomSpawnPoint()
                        local ____array_1 = __TS__SparseArrayNew(unpack(Treasure.SPAWN_POINTS_RADIANT_EASY))
                        __TS__SparseArrayPush(
                            ____array_1,
                            unpack(Treasure.SPAWN_POINTS_RADIANT_JUNGLE)
                        )
                        local merged = {__TS__SparseArraySpread(____array_1)}
                        expect(nil, merged):toContain(point)
                    end
                )
                local function pickLastOfPool()
                    global.RandomInt = jest:fn(function(____, _min, max) return max end)
                    local point = treasure:getRandomSpawnPoint()
                    global.RandomInt = jest:fn(function(____, min, _max) return min end)
                    return point
                end
                it(
                    nil,
                    "spawnCount === 11 仍是 EASY+JUNGLE 池，不刷 HARD",
                    function()
                        advance(nil, 11)
                        local jungle = Treasure.SPAWN_POINTS_RADIANT_JUNGLE
                        expect(
                            nil,
                            treasure:getRandomSpawnPoint()
                        ):toBe(Treasure.SPAWN_POINTS_RADIANT_EASY[1])
                        expect(
                            nil,
                            pickLastOfPool(nil)
                        ):toBe(jungle[#jungle])
                    end
                )
                it(
                    nil,
                    "spawnCount === 12 进入 EASY+JUNGLE+HARD 全池",
                    function()
                        advance(nil, 12)
                        local hard = Treasure.SPAWN_POINTS_RADIANT_HARD
                        expect(
                            nil,
                            treasure:getRandomSpawnPoint()
                        ):toBe(Treasure.SPAWN_POINTS_RADIANT_EASY[1])
                        expect(
                            nil,
                            pickLastOfPool(nil)
                        ):toBe(hard[#hard])
                    end
                )
            end
        )
        describe(
            nil,
            "物品抽奖池映射",
            function()
                it(
                    nil,
                    "第 1 个藏宝箱使用 INITIAL 池",
                    function()
                        expect(
                            nil,
                            Treasure:mapToLotteryPool(1)
                        ):toBe(ItemLotteryPool.INITIAL)
                    end
                )
                it(
                    nil,
                    "第 2~ 个藏宝箱使用 DEFAULT 池",
                    function()
                        expect(
                            nil,
                            Treasure:mapToLotteryPool(2)
                        ):toBe(ItemLotteryPool.DEFAULT)
                    end
                )
                it(
                    nil,
                    "第 ~9 个藏宝箱使用 PREMIUM 池",
                    function()
                        expect(
                            nil,
                            Treasure:mapToLotteryPool(9)
                        ):toBe(ItemLotteryPool.PREMIUM)
                    end
                )
                it(
                    nil,
                    "第 10 个起使用 ULTRA 池",
                    function()
                        expect(
                            nil,
                            Treasure:mapToLotteryPool(10)
                        ):toBe(ItemLotteryPool.ULTRA)
                    end
                )
            end
        )
        describe(
            nil,
            "lowerPoolByOne 降级映射",
            function()
                it(
                    nil,
                    "ULTRA 降为 PREMIUM",
                    function()
                        expect(
                            nil,
                            Treasure:lowerPoolByOne(ItemLotteryPool.ULTRA)
                        ):toBe(ItemLotteryPool.PREMIUM)
                    end
                )
                it(
                    nil,
                    "PREMIUM 降为 DEFAULT",
                    function()
                        expect(
                            nil,
                            Treasure:lowerPoolByOne(ItemLotteryPool.PREMIUM)
                        ):toBe(ItemLotteryPool.DEFAULT)
                    end
                )
                it(
                    nil,
                    "DEFAULT 降为 INITIAL",
                    function()
                        expect(
                            nil,
                            Treasure:lowerPoolByOne(ItemLotteryPool.DEFAULT)
                        ):toBe(ItemLotteryPool.INITIAL)
                    end
                )
                it(
                    nil,
                    "INITIAL 已是最低档，保持 INITIAL",
                    function()
                        expect(
                            nil,
                            Treasure:lowerPoolByOne(ItemLotteryPool.INITIAL)
                        ):toBe(ItemLotteryPool.INITIAL)
                    end
                )
            end
        )
        describe(
            nil,
            "openChest",
            function()
                it(
                    nil,
                    "清空 active，不影响 spawnCount",
                    function()
                        treasure:spawnOne()
                        treasure:openChest(createdUnits[1], fakeOpener)
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(0)
                        expect(
                            nil,
                            treasure:getSpawnCount()
                        ):toBe(1)
                    end
                )
                it(
                    nil,
                    "未追踪的 chest 调用是 no-op（防重复 open）",
                    function()
                        treasure:spawnOne()
                        local fakeChest = {
                            GetEntityIndex = function() return 999 end,
                            GetUnitName = function() return "npc_treasure_chest" end
                        }
                        treasure:openChest(fakeChest, fakeOpener)
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(1)
                    end
                )
            end
        )
        describe(
            nil,
            "生命周期事件",
            function()
                it(
                    nil,
                    "PRE_GAME 时触发 spawn",
                    function()
                        mockState = global.GameState.PRE_GAME
                        local ____opt_2 = listeners.game_rules_state_change
                        if ____opt_2 ~= nil then
                            ____opt_2(listeners, {})
                        end
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(1)
                    end
                )
                local function enterGameWithHumanCount(____, count)
                    global.DOTA_MAX_TEAM_PLAYERS = count
                    mockState = global.GameState.GAME_IN_PROGRESS
                    local ____opt_4 = listeners.game_rules_state_change
                    if ____opt_4 ~= nil then
                        ____opt_4(listeners, {})
                    end
                    return global.Timers.CreateTimer.mock.calls[1]
                end
                it(
                    nil,
                    "GAME_IN_PROGRESS 时立即刷新一次并挂上周期 timer",
                    function()
                        local delay, callback = unpack(enterGameWithHumanCount(nil, 1))
                        expect(nil, delay):toBe(0)
                        callback(nil)
                        expect(
                            nil,
                            treasure:getActiveChestCount()
                        ):toBe(1)
                    end
                )
                it(
                    nil,
                    "单人局使用较短的刷新间隔",
                    function()
                        local ____, callback = unpack(enterGameWithHumanCount(nil, 1))
                        expect(
                            nil,
                            callback(nil)
                        ):toBe(Treasure.RESPAWN_INTERVAL_SINGLE)
                    end
                )
                it(
                    nil,
                    "多人局使用较长的刷新间隔",
                    function()
                        local ____, callback = unpack(enterGameWithHumanCount(nil, 2))
                        expect(
                            nil,
                            callback(nil)
                        ):toBe(Treasure.RESPAWN_INTERVAL_MULTI)
                    end
                )
            end
        )
    end
)
return ____exports
