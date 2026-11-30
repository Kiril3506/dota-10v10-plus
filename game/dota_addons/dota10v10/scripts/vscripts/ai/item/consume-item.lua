local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____cast_2Dcondition = require("ai.action.cast-condition")
local IsAbilityBehavior = ____cast_2Dcondition.IsAbilityBehavior
--- 购买后自动消耗、无需战斗时机判断的永久消耗品：CD/蓝耗满足就立刻用。
local CONSUME_ITEMS = {
    {itemName = "item_wings_of_haste"},
    {itemName = "item_ultimate_scepter_2"},
    {itemName = "item_moon_shard_datadriven"},
    {itemName = "item_tome_of_strength", usableFromBackpack = true},
    {itemName = "item_tome_of_agility", usableFromBackpack = true},
    {itemName = "item_tome_of_intelligence", usableFromBackpack = true},
    {itemName = "item_tome_of_luoshu", usableFromBackpack = true},
    {itemName = "item_inventory_slot_unlock", usableFromBackpack = true}
}
____exports.ConsumeItem = __TS__Class()
local ConsumeItem = ____exports.ConsumeItem
ConsumeItem.name = "ConsumeItem"
function ConsumeItem.prototype.____constructor(self)
end
function ConsumeItem.TryConsumeItem(self, hero, itemName, usableFromBackpack)
    local item = hero:FindItemInInventory(itemName)
    if not item then
        return false
    end
    if not usableFromBackpack and item:GetItemSlot() > DOTA_ITEM_SLOT_6 then
        hero:SwapItems(
            item:GetItemSlot(),
            DOTA_ITEM_SLOT_6
        )
    end
    if not item:IsFullyCastable() then
        return false
    end
    if IsAbilityBehavior(nil, item, DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) then
        hero:CastAbilityOnTarget(
            hero,
            item,
            hero:GetPlayerOwnerID()
        )
        return true
    end
    if IsAbilityBehavior(nil, item, DOTA_ABILITY_BEHAVIOR_NO_TARGET) then
        if itemName == "item_inventory_slot_unlock" and item:CastFilterResult() ~= UF_SUCCESS then
            return false
        end
        hero:CastAbilityNoTarget(
            item,
            hero:GetPlayerOwnerID()
        )
        return true
    end
    return false
end
function ConsumeItem.ConsumeKnownItems(self, hero)
    if hero:IsMuted() then
        return false
    end
    for ____, ____value in ipairs(CONSUME_ITEMS) do
        local itemName = ____value.itemName
        local usableFromBackpack = ____value.usableFromBackpack
        if self:TryConsumeItem(hero, itemName, usableFromBackpack) then
            return true
        end
    end
    return false
end
return ____exports
