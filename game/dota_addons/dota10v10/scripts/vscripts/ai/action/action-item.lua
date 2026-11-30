local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____ability_2Dcast = require("ai.ability.ability-cast")
local GetFullCastRange = ____ability_2Dcast.GetFullCastRange
local ____cast_2Dcondition = require("ai.action.cast-condition")
local CheckUnitConditionFailure = ____cast_2Dcondition.CheckUnitConditionFailure
local IsAbilityBehavior = ____cast_2Dcondition.IsAbilityBehavior
____exports.ActionItem = __TS__Class()
local ActionItem = ____exports.ActionItem
ActionItem.name = "ActionItem"
function ActionItem.prototype.____constructor(self)
end
function ActionItem.UseItemOnTarget(self, hero, itemName, target, condition)
    if target == nil then
        return false
    end
    local item = self:FindItemInInventoryUseable(hero, itemName)
    if not item then
        return false
    end
    local ____CheckUnitConditionFailure_5 = CheckUnitConditionFailure
    local ____hero_4 = hero
    local ____opt_0 = condition and condition.self
    if ____CheckUnitConditionFailure_5(nil, ____hero_4, ____opt_0 and ____opt_0.unitCondition) then
        return false
    end
    local distance = hero:GetRangeToUnit(target)
    local castRange = GetFullCastRange(nil, hero, item)
    if distance > castRange then
        return false
    end
    if IsAbilityBehavior(nil, item, DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) then
        print(("[AI] UseItemOnTarget " .. itemName) .. " on target")
        hero:CastAbilityOnTarget(
            target,
            item,
            hero:GetPlayerOwnerID()
        )
        return true
    elseif IsAbilityBehavior(nil, item, DOTA_ABILITY_BEHAVIOR_POINT) then
        print(("[AI] UseItemOnTarget " .. itemName) .. " on point")
        hero:CastAbilityOnPosition(
            target:GetAbsOrigin(),
            item,
            hero:GetPlayerOwnerID()
        )
        return true
    elseif IsAbilityBehavior(nil, item, DOTA_ABILITY_BEHAVIOR_AOE) then
        print(("[AI] UseItemOnTarget " .. itemName) .. " on position")
        hero:CastAbilityOnPosition(
            target:GetAbsOrigin(),
            item,
            hero:GetPlayerOwnerID()
        )
        return true
    elseif IsAbilityBehavior(nil, item, DOTA_ABILITY_BEHAVIOR_NO_TARGET) then
        print(("[AI] UseItemOnTarget " .. itemName) .. " no target")
        hero:CastAbilityNoTarget(
            item,
            hero:GetPlayerOwnerID()
        )
        return true
    else
        print(("[AI] ERROR UseItemOnTarget " .. itemName) .. " not found behavior")
    end
    return false
end
function ActionItem.UseItemNoTarget(self, hero, itemName)
    local item = self:FindItemInInventoryUseable(hero, itemName)
    if not item then
        return false
    end
    hero:CastAbilityNoTarget(
        item,
        hero:GetPlayerOwnerID()
    )
    print("[AI] UseItemNoTarget " .. itemName)
    return true
end
function ActionItem.FindItemInInventoryUseable(self, hero, itemName)
    local item = hero:FindItemInInventory(itemName)
    if not item then
        return nil
    end
    local itemSlot = item:GetItemSlot()
    if itemSlot >= DOTA_ITEM_SLOT_7 and itemSlot <= DOTA_ITEM_SLOT_9 then
        return nil
    end
    if self:IsItemCastable(hero, item) == false then
        return nil
    end
    return item
end
function ActionItem.IsItemCastable(self, hero, item)
    if item:GetCooldownTimeRemaining() > 0 then
        return false
    end
    if item:GetAbilityChargeRestoreTime(-1) > 0 and item:GetCurrentCharges() == 0 then
        return false
    end
    local manaCost = item:GetManaCost(-1)
    if manaCost > hero:GetMana() then
        return false
    end
    return true
end
return ____exports
