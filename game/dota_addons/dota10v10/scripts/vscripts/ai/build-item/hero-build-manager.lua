local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayIndexOf = ____lualib.__TS__ArrayIndexOf
local __TS__ArraySplice = ____lualib.__TS__ArraySplice
local ____exports = {}
local ____item_2Dtier_2Dconfig = require("ai.build-item.item-tier-config")
local ItemTier = ____item_2Dtier_2Dconfig.ItemTier
--- 洛书（属性全能之书），T5 装备买完后优先购买一次
local TOME_OF_LUOSHU = "item_tome_of_luoshu"
--- 三种单属性之书，供 tome 循环阶段按主属性加权购买
local ATTRIBUTE_TOME_ITEMS = {strength = "item_tome_of_strength", agility = "item_tome_of_agility", intelligence = "item_tome_of_intelligence"}
--- 出装管理器
____exports.HeroBuildManager = __TS__Class()
local HeroBuildManager = ____exports.HeroBuildManager
HeroBuildManager.name = "HeroBuildManager"
function HeroBuildManager.prototype.____constructor(self)
end
function HeroBuildManager.DetermineCurrentTier(self, hero, buildState)
    local currentItems = self:GetHeroItems(hero)
    local currentTier = buildState.currentTier
    local currentTierItems = buildState.resolvedItems[currentTier]
    local allBought = true
    for ____, itemName in ipairs(currentTierItems) do
        if not __TS__ArrayIncludes(currentItems, itemName) then
            allBought = false
            break
        end
    end
    if allBought and currentTier < ItemTier.T5 then
        local nextTier = currentTier + 1
        return nextTier
    end
    if allBought and currentTier == ItemTier.T5 and not buildState.tomePhase then
        buildState.tomePhase = true
    end
    return currentTier
end
function HeroBuildManager.GetHeroItems(self, hero)
    local items = {}
    do
        local i = 0
        while i < 15 do
            local item = hero:GetItemInSlot(i)
            if item and not item:IsNull() then
                items[#items + 1] = item:GetName()
            end
            i = i + 1
        end
    end
    return items
end
function HeroBuildManager.GetFieldItemCount(self, hero)
    local count = 0
    do
        local i = 0
        while i < 9 do
            local item = hero:GetItemInSlot(i)
            if item and not item:IsNull() then
                count = count + 1
            end
            i = i + 1
        end
    end
    return count
end
function HeroBuildManager.TryPurchaseItem(self, hero, buildState)
    local currentItems = self:GetHeroItems(hero)
    buildState.currentTier = self:DetermineCurrentTier(hero, buildState)
    if self:TryPurchaseConsumable(hero, buildState, currentItems) then
        return true
    end
    if self:TryPurchaseNormalItem(hero, buildState, currentItems) then
        return true
    end
    if self:TryPurchaseTome(hero, buildState, currentItems) then
        return true
    end
    return false
end
function HeroBuildManager.TryPurchaseConsumable(self, hero, buildState, currentItems)
    local currentTier = buildState.currentTier
    local currentTierConsumables = buildState.consumables[currentTier]
    if not currentTierConsumables then
        return false
    end
    for ____, itemName in ipairs(currentTierConsumables) do
        local result = self:BuyItem(hero, itemName, currentItems)
        if result then
            local index = __TS__ArrayIndexOf(currentTierConsumables, itemName)
            if index ~= -1 then
                __TS__ArraySplice(currentTierConsumables, index, 1)
            end
            buildState.currentTier = self:DetermineCurrentTier(hero, buildState)
            return true
        end
    end
    return false
end
function HeroBuildManager.TryPurchaseNormalItem(self, hero, buildState, currentItems)
    local currentTier = buildState.currentTier
    local currentTierItems = buildState.resolvedItems[currentTier]
    if not currentTierItems then
        return false
    end
    for ____, itemName in ipairs(currentTierItems) do
        local result = self:BuyItem(hero, itemName, currentItems)
        if result then
            buildState.currentTier = self:DetermineCurrentTier(hero, buildState)
            return true
        end
    end
    return false
end
function HeroBuildManager.TryPurchaseTome(self, hero, buildState, currentItems)
    if not buildState.tomePhase then
        return false
    end
    if not buildState.luoshuPurchased then
        local result = self:BuyItem(hero, TOME_OF_LUOSHU, currentItems)
        if result then
            buildState.luoshuPurchased = true
        end
        return result
    end
    local cap = buildState.tomePurchaseCap
    if buildState.tomePurchasedCount >= cap then
        return false
    end
    local tomeCycle = {[DOTA_ATTRIBUTE_STRENGTH] = {"strength", "agility", "intelligence", "strength"}, [DOTA_ATTRIBUTE_AGILITY] = {"agility", "strength", "intelligence", "agility"}, [DOTA_ATTRIBUTE_INTELLECT] = {"intelligence", "strength", "agility", "intelligence"}, [DOTA_ATTRIBUTE_ALL] = {"strength", "agility", "intelligence"}}
    local cycle = tomeCycle[buildState.heroPrimaryAttribute]
    if not cycle or #cycle == 0 then
        return false
    end
    local attribute = cycle[buildState.tomeCycleIndex % #cycle + 1]
    buildState.tomeCycleIndex = buildState.tomeCycleIndex + 1
    local tomeItemName = ATTRIBUTE_TOME_ITEMS[attribute]
    local result = self:BuyItem(hero, tomeItemName, currentItems)
    if result then
        buildState.tomePurchasedCount = buildState.tomePurchasedCount + 1
    end
    return result
end
function HeroBuildManager.BuyItem(self, hero, itemName, currentItems)
    if __TS__ArrayIncludes(currentItems, itemName) then
        return false
    end
    if self:GetFieldItemCount(hero) >= 9 then
        return false
    end
    local cost = GetItemCost(itemName)
    if cost > hero:GetGold() then
        return false
    end
    local addedItem = hero:AddItemByName(itemName)
    if not addedItem then
        return false
    end
    hero:SpendGold(cost, DOTA_ModifyGold_PurchaseItem)
    return true
end
return ____exports
