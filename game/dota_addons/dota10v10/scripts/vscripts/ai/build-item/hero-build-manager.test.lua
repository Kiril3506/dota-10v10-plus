local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____hero_2Dbuild_2Dconfig_2Dtemplate = require("ai.build-item.hero-build-config-template")
local GetTomePurchaseCap = ____hero_2Dbuild_2Dconfig_2Dtemplate.GetTomePurchaseCap
local ____hero_2Dbuild_2Dmanager = require("ai.build-item.hero-build-manager")
local HeroBuildManager = ____hero_2Dbuild_2Dmanager.HeroBuildManager
local ____item_2Dtier_2Dconfig = require("ai.build-item.item-tier-config")
local ItemTier = ____item_2Dtier_2Dconfig.ItemTier
global.print = jest:fn()
global.GameRules = {Option = {direGoldXpMultiplier = 1}}
global.GetItemCost = jest:fn(function() return 100 end)
global.RandomFloat = function(____, min, max) return min + math.random() * (max - min) end
local function createMockHero(self, ownedItems)
    if ownedItems == nil then
        ownedItems = {}
    end
    return {
        GetUnitName = function() return "npc_dota_hero_test" end,
        GetGold = function() return 999999 end,
        GetItemInSlot = function(____, slot)
            local itemName = ownedItems[slot + 1]
            return itemName ~= nil and ({
                IsNull = function() return false end,
                GetName = function() return itemName end
            }) or nil
        end,
        AddItemByName = function(____, itemName) return {GetName = function() return itemName end} end,
        SpendGold = jest:fn(),
        CastAbilityNoTarget = jest:fn(),
        GetPlayerOwnerID = function() return 0 end
    }
end
local function createBuildState(self, overrides)
    if overrides == nil then
        overrides = {}
    end
    return __TS__ObjectAssign(
        {
            currentTier = ItemTier.T5,
            resolvedItems = {
                [ItemTier.T1] = {},
                [ItemTier.T2] = {},
                [ItemTier.T3] = {},
                [ItemTier.T4] = {},
                [ItemTier.T5] = {}
            },
            consumables = {
                [ItemTier.T1] = {},
                [ItemTier.T2] = {},
                [ItemTier.T3] = {},
                [ItemTier.T4] = {},
                [ItemTier.T5] = {}
            },
            tomePhase = false,
            luoshuPurchased = false,
            tomePurchasedCount = 0,
            tomePurchaseCap = GetTomePurchaseCap(nil, 1),
            heroPrimaryAttribute = DOTA_ATTRIBUTE_STRENGTH,
            tomeCycleIndex = 0
        },
        overrides
    )
end
describe(
    nil,
    "HeroBuildManager.TryPurchaseItem - tome 阶段",
    function()
        beforeEach(
            nil,
            function()
                jest:clearAllMocks()
                global.GameRules = {Option = {direGoldXpMultiplier = 1}}
            end
        )
        it(
            nil,
            "currentTier 不是 T5 时，不触发 tome 分支",
            function()
                local hero = createMockHero(nil)
                local buildState = createBuildState(nil, {currentTier = ItemTier.T3, resolvedItems = {
                    [ItemTier.T1] = {},
                    [ItemTier.T2] = {},
                    [ItemTier.T3] = {},
                    [ItemTier.T4] = {},
                    [ItemTier.T5] = {}
                }})
                HeroBuildManager:TryPurchaseItem(hero, buildState)
                expect(nil, buildState.tomePhase):toBe(false)
            end
        )
        it(
            nil,
            "currentTier === T5 但 resolvedItems[T5] 里还有背包没有的装备时，不进入 tome 阶段",
            function()
                local hero = createMockHero(nil)
                local buildState = createBuildState(nil, {currentTier = ItemTier.T5, resolvedItems = {
                    [ItemTier.T1] = {},
                    [ItemTier.T2] = {},
                    [ItemTier.T3] = {},
                    [ItemTier.T4] = {},
                    [ItemTier.T5] = {"item_time_gem"}
                }})
                HeroBuildManager:TryPurchaseItem(hero, buildState)
                expect(nil, buildState.tomePhase):toBe(false)
            end
        )
        it(
            nil,
            "T5 常规装备全部买完、luoshuPurchased 为 false 时，下一次 TryPurchaseItem 购买洛书",
            function()
                local hero = createMockHero(nil, {"item_time_gem"})
                local buildState = createBuildState(nil, {currentTier = ItemTier.T5, resolvedItems = {
                    [ItemTier.T1] = {},
                    [ItemTier.T2] = {},
                    [ItemTier.T3] = {},
                    [ItemTier.T4] = {},
                    [ItemTier.T5] = {"item_time_gem"}
                }, luoshuPurchased = false, tomePurchasedCount = 0})
                local result = HeroBuildManager:TryPurchaseItem(hero, buildState)
                expect(nil, result):toBe(true)
                expect(nil, buildState.tomePhase):toBe(true)
                expect(nil, buildState.luoshuPurchased):toBe(true)
                expect(nil, buildState.tomePurchasedCount):toBe(0)
            end
        )
        it(
            nil,
            "luoshuPurchased 为 true 且 tomePurchasedCount 小于难度上限时，购买属性书",
            function()
                local hero = createMockHero(nil)
                local buildState = createBuildState(
                    nil,
                    {
                        currentTier = ItemTier.T5,
                        tomePhase = true,
                        luoshuPurchased = true,
                        tomePurchasedCount = 5,
                        tomePurchaseCap = GetTomePurchaseCap(nil, 6)
                    }
                )
                local result = HeroBuildManager:TryPurchaseItem(hero, buildState)
                expect(nil, result):toBe(true)
                expect(nil, buildState.tomePurchasedCount):toBe(6)
                expect(nil, buildState.luoshuPurchased):toBe(true)
            end
        )
        it(
            nil,
            "tomePurchasedCount 已达到冻结上限时，不再购买属性书",
            function()
                local hero = createMockHero(nil)
                local buildState = createBuildState(
                    nil,
                    {
                        currentTier = ItemTier.T5,
                        tomePhase = true,
                        luoshuPurchased = true,
                        tomePurchasedCount = 20,
                        tomePurchaseCap = GetTomePurchaseCap(nil, 6)
                    }
                )
                local result = HeroBuildManager:TryPurchaseItem(hero, buildState)
                expect(nil, result):toBe(false)
                expect(nil, buildState.tomePurchasedCount):toBe(20)
            end
        )
        it(
            nil,
            "冻结的 tomePurchaseCap 与实时难度倍率算出的上限不同时，购买判定使用冻结值而非实时重新计算",
            function()
                global.GameRules.Option.direGoldXpMultiplier = 6
                local hero = createMockHero(nil)
                local buildState = createBuildState(nil, {
                    currentTier = ItemTier.T5,
                    tomePhase = true,
                    luoshuPurchased = true,
                    tomePurchasedCount = 5,
                    tomePurchaseCap = 5
                })
                local result = HeroBuildManager:TryPurchaseItem(hero, buildState)
                expect(nil, result):toBe(false)
                expect(nil, buildState.tomePurchasedCount):toBe(5)
            end
        )
        it(
            nil,
            "heroPrimaryAttribute 不在 PrimaryAttributeTomeWeights 映射中时，不购买且不抛出",
            function()
                local hero = createMockHero(nil)
                local buildState = createBuildState(
                    nil,
                    {
                        currentTier = ItemTier.T5,
                        tomePhase = true,
                        luoshuPurchased = true,
                        tomePurchasedCount = 5,
                        tomePurchaseCap = GetTomePurchaseCap(nil, 6),
                        heroPrimaryAttribute = DOTA_ATTRIBUTE_INVALID
                    }
                )
                local result
                expect(
                    nil,
                    function()
                        result = HeroBuildManager:TryPurchaseItem(hero, buildState)
                    end
                )["not"]:toThrow()
                expect(nil, result):toBe(false)
                expect(nil, buildState.tomePurchasedCount):toBe(5)
            end
        )
        it(
            nil,
            "难度过低导致 T5 未解锁（resolvedItems[T5] 为空数组）时，T4 买完后立即进入 tome 阶段并购买洛书",
            function()
                global.GameRules.Option.direGoldXpMultiplier = 5
                local hero = createMockHero(nil)
                local buildState = createBuildState(nil, {currentTier = ItemTier.T5, resolvedItems = {
                    [ItemTier.T1] = {},
                    [ItemTier.T2] = {},
                    [ItemTier.T3] = {},
                    [ItemTier.T4] = {},
                    [ItemTier.T5] = {}
                }, luoshuPurchased = false, tomePurchasedCount = 0})
                local result = HeroBuildManager:TryPurchaseItem(hero, buildState)
                expect(nil, result):toBe(true)
                expect(nil, buildState.tomePhase):toBe(true)
                expect(nil, buildState.luoshuPurchased):toBe(true)
            end
        )
    end
)
return ____exports
