local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____action_2Ditem = require("ai.action.action-item")
local ActionItem = ____action_2Ditem.ActionItem
local function createMockItem(self, overrides)
    if overrides == nil then
        overrides = {}
    end
    return __TS__ObjectAssign(
        {
            GetItemSlot = jest:fn():mockReturnValue(DOTA_ITEM_SLOT_1),
            GetCooldownTimeRemaining = jest:fn():mockReturnValue(0),
            GetAbilityChargeRestoreTime = jest:fn():mockReturnValue(0),
            GetCurrentCharges = jest:fn():mockReturnValue(1),
            GetManaCost = jest:fn():mockReturnValue(0)
        },
        overrides
    )
end
local function createMockHero(self, item)
    return {
        FindItemInInventory = jest:fn():mockReturnValue(item),
        GetMana = jest:fn():mockReturnValue(100)
    }
end
describe(
    nil,
    "ActionItem.FindItemInInventoryUseable",
    function()
        local tomeItemNames = {"item_tome_of_luoshu", "item_tome_of_strength", "item_tome_of_agility", "item_tome_of_intelligence"}
        it:each(tomeItemNames)(
            nil,
            "%s in backpack slot (SLOT_8) is still returned as useable",
            function(____, itemName)
                local item = createMockItem(
                    nil,
                    {GetItemSlot = jest:fn():mockReturnValue(DOTA_ITEM_SLOT_8)}
                )
                local hero = createMockHero(nil, item)
                expect(
                    nil,
                    ActionItem:FindItemInInventoryUseable(hero, itemName)
                ):toBe(item)
            end
        )
        it(
            nil,
            "non-tome item in backpack slot (SLOT_8) is still excluded (regression)",
            function()
                local item = createMockItem(
                    nil,
                    {GetItemSlot = jest:fn():mockReturnValue(DOTA_ITEM_SLOT_8)}
                )
                local hero = createMockHero(nil, item)
                expect(
                    nil,
                    ActionItem:FindItemInInventoryUseable(hero, "item_black_king_bar_2")
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "tome item in main inventory (SLOT_1) is returned as useable",
            function()
                local item = createMockItem(
                    nil,
                    {GetItemSlot = jest:fn():mockReturnValue(DOTA_ITEM_SLOT_1)}
                )
                local hero = createMockHero(nil, item)
                expect(
                    nil,
                    ActionItem:FindItemInInventoryUseable(hero, "item_tome_of_luoshu")
                ):toBe(item)
            end
        )
        it(
            nil,
            "tome item in backpack slot but still on cooldown is not useable",
            function()
                local item = createMockItem(
                    nil,
                    {
                        GetItemSlot = jest:fn():mockReturnValue(DOTA_ITEM_SLOT_8),
                        GetCooldownTimeRemaining = jest:fn():mockReturnValue(5)
                    }
                )
                local hero = createMockHero(nil, item)
                expect(
                    nil,
                    ActionItem:FindItemInInventoryUseable(hero, "item_tome_of_luoshu")
                ):toBeUndefined()
            end
        )
    end
)
return ____exports
