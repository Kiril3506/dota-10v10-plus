local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local Map = ____lualib.Map
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__New = ____lualib.__TS__New
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local ____exports = {}
local ____item_2Dtier_2Dconfig = require("ai.build-item.item-tier-config")
local GetReplacedItems = ____item_2Dtier_2Dconfig.GetReplacedItems
local ItemTier = ____item_2Dtier_2Dconfig.ItemTier
local ____sell_2Ditem_2Dconfig = require("ai.build-item.sell-item-config")
local NeverSellItems = ____sell_2Ditem_2Dconfig.NeverSellItems
local SellItemCommonJunkList = ____sell_2Ditem_2Dconfig.SellItemCommonJunkList
local SpecialConsumableItems = ____sell_2Ditem_2Dconfig.SpecialConsumableItems
local ValueBasedSellItemsList = ____sell_2Ditem_2Dconfig.ValueBasedSellItemsList
--- 出售物品功能类
____exports.SellItem = __TS__Class()
local SellItem = ____exports.SellItem
SellItem.name = "SellItem"
function SellItem.prototype.____constructor(self)
end
function SellItem.GetSellThreshold(self, itemsMap)
    local consumableCount = 0
    for ____, items in __TS__Iterator(itemsMap:values()) do
        for ____, item in ipairs(items) do
            if __TS__ArrayIncludes(
                SpecialConsumableItems,
                item:GetName()
            ) then
                consumableCount = consumableCount + 1
            end
        end
    end
    local threshold = 7
    return math.min(threshold + consumableCount, 9)
end
function SellItem.GetItemsMapIncludeStash(self, hero)
    local itemsMap = __TS__New(Map)
    do
        local i = 0
        while i < 15 do
            local item = hero:GetItemInSlot(i)
            if item then
                local itemName = item:GetName()
                if not itemsMap:has(itemName) then
                    itemsMap:set(itemName, {})
                end
                local ____temp_0 = itemsMap:get(itemName)
                ____temp_0[#____temp_0 + 1] = item
            end
            i = i + 1
        end
    end
    return itemsMap
end
function SellItem.GetFieldItemsMap(self, hero)
    local itemsMap = __TS__New(Map)
    do
        local i = 0
        while i < 9 do
            local item = hero:GetItemInSlot(i)
            if item then
                local itemName = item:GetName()
                if not itemsMap:has(itemName) then
                    itemsMap:set(itemName, {})
                end
                local ____temp_1 = itemsMap:get(itemName)
                ____temp_1[#____temp_1 + 1] = item
            end
            i = i + 1
        end
    end
    return itemsMap
end
function SellItem.SellItem(self, hero, items, itemName, fullPrice)
    if fullPrice == nil then
        fullPrice = false
    end
    if not items then
        return false
    end
    local item = items[1]
    if not item then
        return false
    end
    local originalCost = GetItemCost(itemName)
    local sellPrice = fullPrice and originalCost or math.floor(originalCost / 2)
    hero:ModifyGold(sellPrice, true, DOTA_ModifyGold_SellItem)
    UTIL_RemoveImmediate(item)
    return true
end
function SellItem.SellConsumedItems(self, hero, itemsMap)
    local aghanimsShardItem = "item_aghanims_shard"
    if itemsMap:has(aghanimsShardItem) and hero:HasModifier("modifier_item_aghanims_shard") then
        local shardItems = itemsMap:get(aghanimsShardItem)
        return self:SellItem(hero, shardItems, aghanimsShardItem, true)
    end
    if hero:HasModifier("modifier_item_wings_of_haste_consumed") then
        local bootsList = {"item_power_treads", "item_arcane_boots", "item_tranquil_boots"}
        for ____, bootItem in ipairs(bootsList) do
            if itemsMap:has(bootItem) then
                local items = itemsMap:get(bootItem)
                return self:SellItem(hero, items, bootItem, true)
            end
        end
    end
    if hero:HasModifier("modifier_item_ultimate_scepter_2_consumed") then
        local aghanimsScepter = "item_ultimate_scepter"
        if itemsMap:has(aghanimsScepter) then
            local items = itemsMap:get(aghanimsScepter)
            return self:SellItem(hero, items, aghanimsScepter, true)
        end
        local ultimateScepter = "item_ultimate_scepter_2"
        if itemsMap:has(ultimateScepter) then
            local items = itemsMap:get(ultimateScepter)
            return self:SellItem(hero, items, ultimateScepter, true)
        end
    end
    return false
end
function SellItem.SellRecipeItems(self, hero, itemsMap)
    for ____, ____value in __TS__Iterator(itemsMap) do
        local itemName = ____value[1]
        local items = ____value[2]
        if __TS__StringIncludes(itemName, "recipe") then
            return self:SellItem(hero, items, itemName, true)
        end
    end
    return false
end
function SellItem.SellCommonJunkItems(self, hero, itemsMap)
    for ____, itemName in ipairs(SellItemCommonJunkList) do
        if itemsMap:has(itemName) then
            local items = itemsMap:get(itemName)
            return self:SellItem(hero, items, itemName, true)
        end
    end
    return false
end
function SellItem.SellDuplicateItems(self, hero, itemsMap)
    for ____, ____value in __TS__Iterator(itemsMap) do
        local itemName = ____value[1]
        local items = ____value[2]
        do
            if __TS__ArrayIncludes(NeverSellItems, itemName) then
                goto __continue38
            end
            if #items > 1 then
                return self:SellItem(hero, items, itemName, true)
            end
        end
        ::__continue38::
    end
    return false
end
function SellItem.SellItemsByValue(self, hero, itemsMap)
    for ____, itemName in ipairs(ValueBasedSellItemsList) do
        if itemsMap:has(itemName) then
            local items = itemsMap:get(itemName)
            return self:SellItem(hero, items, itemName, true)
        end
    end
    return false
end
function SellItem.SellReplacedItems(self, hero, itemsMap)
    for ____, ownedItem in __TS__Iterator(itemsMap:keys()) do
        local replacedItems = GetReplacedItems(nil, ownedItem)
        for ____, replacedItem in ipairs(replacedItems) do
            if itemsMap:has(replacedItem) then
                local items = itemsMap:get(replacedItem)
                return self:SellItem(hero, items, replacedItem, true)
            end
        end
    end
    return false
end
function SellItem.SellOutdatedTierItems(self, hero, itemsMap, buildState)
    do
        local tier = ItemTier.T1
        while tier < buildState.currentTier do
            local tierItems = buildState.resolvedItems[tier]
            for ____, itemName in ipairs(tierItems) do
                if itemsMap:has(itemName) then
                    local items = itemsMap:get(itemName)
                    return self:SellItem(hero, items, itemName, true)
                end
            end
            tier = tier + 1
        end
    end
    return false
end
function SellItem.RemoveCurrentTierItems(self, itemsMap, buildState)
    local tiers = buildState.tomePhase and ({
        ItemTier.T1,
        ItemTier.T2,
        ItemTier.T3,
        ItemTier.T4,
        ItemTier.T5
    }) or ({buildState.currentTier})
    for ____, tier in ipairs(tiers) do
        for ____, itemName in ipairs(buildState.resolvedItems[tier]) do
            itemsMap:delete(itemName)
        end
    end
end
function SellItem.SellExtraItems(self, hero, buildState)
    local fieldItemsMap = self:GetFieldItemsMap(hero)
    local fieldItemCount = 0
    for ____, items in __TS__Iterator(fieldItemsMap:values()) do
        fieldItemCount = fieldItemCount + #items
    end
    local sellThreshold = self:GetSellThreshold(fieldItemsMap)
    if fieldItemCount < sellThreshold then
        return false
    end
    local itemsMap = self:GetItemsMapIncludeStash(hero)
    if buildState then
        self:RemoveCurrentTierItems(itemsMap, buildState)
    end
    if self:SellConsumedItems(hero, itemsMap) then
        return true
    end
    if self:SellRecipeItems(hero, itemsMap) then
        return true
    end
    if self:SellDuplicateItems(hero, itemsMap) then
        return true
    end
    if self:SellCommonJunkItems(hero, itemsMap) then
        return true
    end
    if self:SellReplacedItems(hero, itemsMap) then
        return true
    end
    if buildState and self:SellOutdatedTierItems(hero, itemsMap, buildState) then
        return true
    end
    if self:SellItemsByValue(hero, itemsMap) then
        return true
    end
    return false
end
return ____exports
