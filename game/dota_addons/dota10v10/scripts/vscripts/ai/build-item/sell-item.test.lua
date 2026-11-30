local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__ArraySort = ____lualib.__TS__ArraySort
local ____exports = {}
local ____item_2Dtier_2Dconfig = require("ai.build-item.item-tier-config")
local BuildItemReplaceMap = ____item_2Dtier_2Dconfig.BuildItemReplaceMap
local InitializeItemReplaceMap = ____item_2Dtier_2Dconfig.InitializeItemReplaceMap
local ItemTier = ____item_2Dtier_2Dconfig.ItemTier
local ____sell_2Ditem = require("ai.build-item.sell-item")
local SellItem = ____sell_2Ditem.SellItem
global.print = jest:fn()
global.GetItemCost = jest:fn(function() return 100 end)
global.UTIL_RemoveImmediate = jest:fn()
local function createBuildState(self, overrides)
    if overrides == nil then
        overrides = {}
    end
    return __TS__ObjectAssign({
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
        tomePurchaseCap = 6,
        heroPrimaryAttribute = DOTA_ATTRIBUTE_STRENGTH,
        tomeCycleIndex = 0
    }, overrides)
end
describe(
    nil,
    "SellItem.RemoveCurrentTierItems",
    function()
        it(
            nil,
            "tomePhase 为 false 时，只保护 currentTier 的装备",
            function()
                local buildState = createBuildState(nil, {currentTier = ItemTier.T4, resolvedItems = {
                    [ItemTier.T1] = {"item_boots"},
                    [ItemTier.T2] = {"item_blink"},
                    [ItemTier.T3] = {"item_heart"},
                    [ItemTier.T4] = {"item_black_king_bar_2"},
                    [ItemTier.T5] = {}
                }})
                local itemsMap = __TS__New(Map, {{"item_boots", {}}, {"item_blink", {}}, {"item_heart", {}}, {"item_black_king_bar_2", {}}})
                SellItem:RemoveCurrentTierItems(itemsMap, buildState)
                expect(
                    nil,
                    itemsMap:has("item_boots")
                ):toBe(true)
                expect(
                    nil,
                    itemsMap:has("item_blink")
                ):toBe(true)
                expect(
                    nil,
                    itemsMap:has("item_heart")
                ):toBe(true)
                expect(
                    nil,
                    itemsMap:has("item_black_king_bar_2")
                ):toBe(false)
            end
        )
        it(
            nil,
            "tomePhase 为 true（T5 因难度不足被跳过）时，T1~T4 已购买的装备全部受保护，不再被当作过期装备卖掉",
            function()
                local buildState = createBuildState(nil, {currentTier = ItemTier.T5, tomePhase = true, resolvedItems = {
                    [ItemTier.T1] = {"item_boots"},
                    [ItemTier.T2] = {"item_blink"},
                    [ItemTier.T3] = {"item_heart"},
                    [ItemTier.T4] = {"item_black_king_bar_2"},
                    [ItemTier.T5] = {}
                }})
                local itemsMap = __TS__New(Map, {{"item_boots", {}}, {"item_blink", {}}, {"item_heart", {}}, {"item_black_king_bar_2", {}}})
                SellItem:RemoveCurrentTierItems(itemsMap, buildState)
                expect(nil, itemsMap.size):toBe(0)
            end
        )
    end
)
describe(
    nil,
    "SellItem.GetSellThreshold",
    function()
        it(
            nil,
            "没有特殊消耗品时，阈值为 7",
            function()
                local itemsMap = __TS__New(
                    Map,
                    {
                        {
                            "item_black_king_bar_2",
                            {{GetName = function() return "item_black_king_bar_2" end}}
                        },
                        {
                            "item_shivas_guard_2",
                            {{GetName = function() return "item_shivas_guard_2" end}}
                        }
                    }
                )
                expect(
                    nil,
                    SellItem:GetSellThreshold(itemsMap)
                ):toBe(7)
            end
        )
        it(
            nil,
            "持有特殊消耗品时，阈值按数量提升，封顶 9",
            function()
                local dummyItem = {{GetName = function() return "item_tome_of_luoshu" end}}
                local itemsMap = __TS__New(
                    Map,
                    {
                        {"item_tome_of_luoshu", dummyItem},
                        {
                            "item_ward_observer",
                            {{GetName = function() return "item_ward_observer" end}}
                        },
                        {
                            "item_smoke_of_deceit",
                            {{GetName = function() return "item_smoke_of_deceit" end}}
                        }
                    }
                )
                expect(
                    nil,
                    SellItem:GetSellThreshold(itemsMap)
                ):toBe(9)
            end
        )
    end
)
local function fixtureItem(self, baseItems)
    return {
        name = "item_fixture",
        nameCN = "测试装备",
        tier = ItemTier.T1,
        cost = 100,
        baseItems = baseItems
    }
end
describe(
    nil,
    "BuildItemReplaceMap",
    function()
        it(
            nil,
            "单层 baseItems：owner 替代其直接下位装备",
            function()
                local config = {
                    item_high = fixtureItem(nil, {"item_low"}),
                    item_low = fixtureItem(nil)
                }
                local map = BuildItemReplaceMap(nil, config)
                expect(
                    nil,
                    map:get("item_high")
                ):toEqual({"item_low"})
                expect(
                    nil,
                    map:has("item_low")
                ):toBe(false)
            end
        )
        it(
            nil,
            "多层 baseItems：传递闭包沿链条一路展开",
            function()
                local config = {
                    item_top = fixtureItem(nil, {"item_mid"}),
                    item_mid = fixtureItem(nil, {"item_bottom"}),
                    item_bottom = fixtureItem(nil)
                }
                local map = BuildItemReplaceMap(nil, config)
                local ____opt_0 = map:get("item_top")
                expect(
                    nil,
                    ____opt_0 and __TS__ArraySort(map:get("item_top"))
                ):toEqual({"item_bottom", "item_mid"})
            end
        )
        it(
            nil,
            "多材料合成（钻石型收敛）：共同的下位装备只出现一次",
            function()
                local config = {
                    item_final = fixtureItem(nil, {"item_branch_a", "item_branch_b"}),
                    item_branch_a = fixtureItem(nil, {"item_shared"}),
                    item_branch_b = fixtureItem(nil, {"item_shared"}),
                    item_shared = fixtureItem(nil)
                }
                local map = BuildItemReplaceMap(nil, config)
                local ____opt_2 = map:get("item_final")
                expect(
                    nil,
                    ____opt_2 and __TS__ArraySort(map:get("item_final"))
                ):toEqual(__TS__ArraySort({"item_branch_a", "item_branch_b", "item_shared"}))
            end
        )
        it(
            nil,
            "没有 baseItems 的装备不出现在结果 Map 中",
            function()
                local config = {item_base = fixtureItem(nil)}
                local map = BuildItemReplaceMap(nil, config)
                expect(
                    nil,
                    map:has("item_base")
                ):toBe(false)
            end
        )
    end
)
describe(
    nil,
    "SellItem.SellReplacedItems",
    function()
        beforeAll(
            nil,
            function()
                InitializeItemReplaceMap(nil)
            end
        )
        it(
            nil,
            "拥有上位装备（动力鞋）时，检测到下位装备（速度之靴）需要出售",
            function()
                local itemsMap = __TS__New(
                    Map,
                    {
                        {
                            "item_power_treads",
                            {{GetName = function() return "item_power_treads" end}}
                        },
                        {
                            "item_boots",
                            {{GetName = function() return "item_boots" end}}
                        }
                    }
                )
                local hero = {
                    GetUnitName = function() return "npc_dota_hero_test" end,
                    ModifyGold = jest:fn()
                }
                local result = SellItem:SellReplacedItems(hero, itemsMap)
                expect(nil, result):toBe(true)
            end
        )
        it(
            nil,
            "只有下位装备、没有对应上位装备时不出售",
            function()
                local itemsMap = __TS__New(
                    Map,
                    {{
                        "item_boots",
                        {{GetName = function() return "item_boots" end}}
                    }}
                )
                local hero = {
                    GetUnitName = function() return "npc_dota_hero_test" end,
                    ModifyGold = jest:fn()
                }
                local result = SellItem:SellReplacedItems(hero, itemsMap)
                expect(nil, result):toBe(false)
            end
        )
    end
)
describe(
    nil,
    "SellItem.SellOutdatedTierItems",
    function()
        it(
            nil,
            "从最低 tier 开始，卖出第一件仍在出装表中且当前拥有的过期装备",
            function()
                local buildState = createBuildState(nil, {currentTier = ItemTier.T3, resolvedItems = {
                    [ItemTier.T1] = {"item_falcon_blade"},
                    [ItemTier.T2] = {"item_blink"},
                    [ItemTier.T3] = {},
                    [ItemTier.T4] = {},
                    [ItemTier.T5] = {}
                }})
                local itemsMap = __TS__New(
                    Map,
                    {{
                        "item_blink",
                        {{GetName = function() return "item_blink" end}}
                    }}
                )
                local hero = {
                    GetUnitName = function() return "npc_dota_hero_test" end,
                    ModifyGold = jest:fn()
                }
                local result = SellItem:SellOutdatedTierItems(hero, itemsMap, buildState)
                expect(nil, result):toBe(true)
            end
        )
        it(
            nil,
            "出装表中的装备均不在身上时不出售",
            function()
                local buildState = createBuildState(nil, {currentTier = ItemTier.T2, resolvedItems = {
                    [ItemTier.T1] = {"item_falcon_blade"},
                    [ItemTier.T2] = {},
                    [ItemTier.T3] = {},
                    [ItemTier.T4] = {},
                    [ItemTier.T5] = {}
                }})
                local itemsMap = __TS__New(Map)
                local hero = {
                    GetUnitName = function() return "npc_dota_hero_test" end,
                    ModifyGold = jest:fn()
                }
                local result = SellItem:SellOutdatedTierItems(hero, itemsMap, buildState)
                expect(nil, result):toBe(false)
            end
        )
    end
)
return ____exports
