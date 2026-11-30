local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____item_inventory_slot_unlock = require("items.ts_items.item_inventory_slot_unlock")
local INVENTORY_SLOT_UNLOCK_MODIFIER = ____item_inventory_slot_unlock.MODIFIER_NAME
local MAX_UNLOCKED_ITEM_SLOTS = ____item_inventory_slot_unlock.MAX_UNLOCKED_ITEM_SLOTS
____exports.ModifierHelper = __TS__Class()
local ModifierHelper = ____exports.ModifierHelper
ModifierHelper.name = "ModifierHelper"
function ModifierHelper.prototype.____constructor(self)
end
function ModifierHelper.refreshItemDataDrivenModifier(self, item, modifierName)
    if not item or item:IsNull() then
        return
    end
    local caster = item:GetCaster()
    local itemName = item:GetName()
    Timers:CreateTimer(
        0.1,
        function()
            if not caster or caster:IsNull() then
                return
            end
            local unlockedBackpackSlots = math.min(
                caster:GetModifierStackCount(INVENTORY_SLOT_UNLOCK_MODIFIER, caster),
                MAX_UNLOCKED_ITEM_SLOTS
            )
            local countedSlotLimit = DOTA_ITEM_SLOT_7 + unlockedBackpackSlots
            local itemCount = 0
            do
                local i = 0
                while i < countedSlotLimit do
                    local itemInSlot = caster:GetItemInSlot(i)
                    if itemInSlot and itemInSlot:GetName() == itemName then
                        itemCount = itemCount + 1
                    end
                    i = i + 1
                end
            end
            local modifiers = caster:FindAllModifiersByName(modifierName)
            local modifierCount = #modifiers
            if itemCount > modifierCount then
                do
                    local i = 0
                    while i < itemCount - modifierCount do
                        self.GLOBAL_APPLY_MODIFIERS_ITEM:ApplyDataDrivenModifier(caster, caster, modifierName, {})
                        i = i + 1
                    end
                end
            end
            if itemCount < modifierCount then
                do
                    local i = 0
                    while i < modifierCount - itemCount do
                        modifiers[i + 1]:Destroy()
                        i = i + 1
                    end
                end
            end
        end
    )
end
function ModifierHelper.applyItemDataDrivenModifier(self, caster, target, modifierName, modifierTable)
    self.GLOBAL_APPLY_MODIFIERS_ITEM:ApplyDataDrivenModifier(caster, target, modifierName, modifierTable)
end
function ModifierHelper.refreshGlobalModifier(self, unit, modifierName)
    unit:RemoveModifierByName(modifierName)
    self:applyGlobalModifier(unit, modifierName)
end
function ModifierHelper.applyGlobalModifier(self, unit, modifierName)
    self:applyDataDrivenModifier(unit, self.ITEM_GLOBAL_MODIFIERS, modifierName, {duration = -1})
end
function ModifierHelper.applyTowerModifier(self, unit, modifierName, level)
    self:applyDataDrivenModifier(
        unit,
        self.ITEM_TOWER_MODIFIER,
        modifierName,
        {duration = -1},
        level
    )
end
function ModifierHelper.applyDataDrivenModifier(self, unit, dataDrivenItem, modifierName, modifierTable, level)
    if level == nil then
        level = 1
    end
    dataDrivenItem:SetLevel(level)
    dataDrivenItem:ApplyDataDrivenModifier(unit, unit, modifierName, modifierTable)
end
ModifierHelper.GLOBAL_APPLY_MODIFIERS_ITEM = CreateItem("item_apply_modifiers", nil, nil)
ModifierHelper.ITEM_GLOBAL_MODIFIERS = CreateItem("item_global_modifiers", nil, nil)
ModifierHelper.ITEM_TOWER_MODIFIER = CreateItem("item_tower_modifiers", nil, nil)
_G.RefreshItemDataDrivenModifier = function(____, item, modifierName)
    ____exports.ModifierHelper:refreshItemDataDrivenModifier(item, modifierName)
end
_G.ApplyItemDataDrivenModifier = function(____, caster, target, modifierName, modifierTable) return ____exports.ModifierHelper:applyItemDataDrivenModifier(caster, target, modifierName, modifierTable) end
return ____exports
