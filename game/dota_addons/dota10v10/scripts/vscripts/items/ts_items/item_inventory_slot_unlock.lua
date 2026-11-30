local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__ArraySplice = ____lualib.__TS__ArraySplice
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__ArrayFindIndex = ____lualib.__TS__ArrayFindIndex
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
____exports.MODIFIER_NAME = "modifier_item_inventory_slot_unlock"
____exports.MAX_UNLOCKED_ITEM_SLOTS = 3
local FIRST_BACKPACK_SLOT = DOTA_ITEM_SLOT_7
local LAST_BACKPACK_SLOT = DOTA_ITEM_SLOT_9
local INVENTORY_SYNC_INTERVAL = 0.1
--- 不参与槽位锁定与装备状态管理的物品，按排除原因分组。
local UNMANAGED_BACKPACK_ITEMS = {
    "item_roshans_banner",
    "item_cheese",
    "item_refresher_shard",
    "item_dust",
    "item_smoke_of_deceit",
    "item_tome_of_knowledge",
    "item_tome_of_agility",
    "item_tome_of_intelligence",
    "item_tome_of_strength",
    "item_tome_of_luoshu",
    "item_tome_of_ability_reset",
    "item_skill_reset",
    "item_collector",
    "item_awaken_stone",
    "item_passive_skill_tome",
    "item_inventory_slot_unlock",
    "item_aegis"
}
--- 扩容之书
____exports.ItemInventorySlotUnlock = __TS__Class()
local ItemInventorySlotUnlock = ____exports.ItemInventorySlotUnlock
ItemInventorySlotUnlock.name = "ItemInventorySlotUnlock"
__TS__ClassExtends(ItemInventorySlotUnlock, BaseItem)
function ItemInventorySlotUnlock.prototype.unlockedSlotCount(self)
    local caster = self:GetCaster()
    if not caster or not caster:IsHero() then
        return 0
    end
    return caster:GetModifierStackCount(____exports.MODIFIER_NAME, caster)
end
function ItemInventorySlotUnlock.prototype.CastFilterResult(self)
    local ____temp_0
    if self:unlockedSlotCount() >= ____exports.MAX_UNLOCKED_ITEM_SLOTS then
        ____temp_0 = UF_FAIL_CUSTOM
    else
        ____temp_0 = UF_SUCCESS
    end
    return ____temp_0
end
function ItemInventorySlotUnlock.prototype.GetCustomCastError(self)
    return "#dota_hud_error_inventory_slot_unlock_max_usage"
end
function ItemInventorySlotUnlock.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    if not caster or not caster:IsHero() then
        return
    end
    local modifier = caster:FindModifierByName(____exports.MODIFIER_NAME)
    if not modifier then
        modifier = caster:AddNewModifier(caster, self, ____exports.MODIFIER_NAME, {})
    end
    if not modifier or modifier:GetStackCount() >= ____exports.MAX_UNLOCKED_ITEM_SLOTS then
        return
    end
    modifier:SetStackCount(modifier:GetStackCount() + 1)
    modifier:SynchronizeInventory()
    caster:CalculateStatBonus(true)
    EmitSoundOn("Item.TomeOfKnowledge", caster)
    self:SpendCharge(1)
end
ItemInventorySlotUnlock = __TS__DecorateLegacy(
    {registerAbility(nil, "item_inventory_slot_unlock")},
    ItemInventorySlotUnlock
)
____exports.ItemInventorySlotUnlock = ItemInventorySlotUnlock
____exports.ModifierItemInventorySlotUnlock = __TS__Class()
local ModifierItemInventorySlotUnlock = ____exports.ModifierItemInventorySlotUnlock
ModifierItemInventorySlotUnlock.name = "ModifierItemInventorySlotUnlock"
__TS__ClassExtends(ModifierItemInventorySlotUnlock, BaseModifier)
function ModifierItemInventorySlotUnlock.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.forcedUnequippedItems = {}
    self.observedInventoryItems = {}
    self.inventoryState = {}
end
function ModifierItemInventorySlotUnlock.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    self:StartIntervalThink(INVENTORY_SYNC_INTERVAL)
    self:SynchronizeInventory()
end
function ModifierItemInventorySlotUnlock.prototype.OnDestroy(self)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    for ____, record in ipairs(self.forcedUnequippedItems) do
        do
            local item = EntIndexToHScript(record.entIndex)
            if not item or not IsValidEntity(item) or item:IsNull() then
                goto __continue14
            end
            item:SetActivated(record.wasActivated)
            item:SetCanBeUsedOutOfInventory(false)
            local slot = item:GetItemSlot()
            if item:GetCaster() == parent and slot >= 0 and slot < FIRST_BACKPACK_SLOT then
                item:SetItemState(1)
                item:OnEquip()
            end
        end
        ::__continue14::
    end
    self.forcedUnequippedItems = {}
    self.observedInventoryItems = {}
end
function ModifierItemInventorySlotUnlock.prototype.OnStackCountChanged(self)
    if IsServer() then
        self:SynchronizeInventory()
    end
end
function ModifierItemInventorySlotUnlock.prototype.OnIntervalThink(self)
    if not IsServer() then
        return
    end
    if self:RefreshInventoryState() then
        self:SynchronizeInventory()
    end
end
function ModifierItemInventorySlotUnlock.prototype.SynchronizeInventory(self)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    local unlockedSlots = math.min(
        self:GetStackCount(),
        ____exports.MAX_UNLOCKED_ITEM_SLOTS
    )
    self:restoreItemsOutsideLockedBackpack(parent, unlockedSlots)
    self:activateUsableInventoryItems(parent, unlockedSlots)
    self:deactivateLockedBackpackItems(parent, unlockedSlots)
    parent:CalculateStatBonus(true)
    self.observedInventoryItems = self:buildObservedInventoryItems(parent)
    self:RefreshInventoryState()
end
function ModifierItemInventorySlotUnlock.prototype.restoreItemsOutsideLockedBackpack(self, parent, unlockedSlots)
    do
        local index = #self.forcedUnequippedItems - 1
        while index >= 0 do
            do
                local record = self.forcedUnequippedItems[index + 1]
                local item = EntIndexToHScript(record.entIndex)
                if not item or not IsValidEntity(item) or item:IsNull() then
                    __TS__ArraySplice(self.forcedUnequippedItems, index, 1)
                    goto __continue26
                end
                if __TS__ArrayIncludes(
                    UNMANAGED_BACKPACK_ITEMS,
                    item:GetAbilityName()
                ) then
                    goto __continue26
                end
                local slot = item:GetItemSlot()
                if self:isLockedBackpackSlot(slot, unlockedSlots) then
                    goto __continue26
                end
                item:SetActivated(record.wasActivated)
                local ownedByParent = item:GetCaster() == parent
                local inUnlockedBackpack = ownedByParent and slot >= FIRST_BACKPACK_SLOT and slot < FIRST_BACKPACK_SLOT + unlockedSlots
                local inMainInventory = ownedByParent and slot >= 0 and slot < FIRST_BACKPACK_SLOT
                item:SetCanBeUsedOutOfInventory(inUnlockedBackpack)
                if inMainInventory then
                    item:SetItemState(1)
                    item:OnEquip()
                elseif not inUnlockedBackpack then
                    item:SetItemState(0)
                end
                __TS__ArraySplice(self.forcedUnequippedItems, index, 1)
            end
            ::__continue26::
            index = index - 1
        end
    end
end
function ModifierItemInventorySlotUnlock.prototype.activateUsableInventoryItems(self, parent, unlockedSlots)
    do
        local slot = 0
        while slot < FIRST_BACKPACK_SLOT + unlockedSlots do
            do
                local item = parent:GetItemInSlot(slot)
                if not item or __TS__ArrayIncludes(
                    UNMANAGED_BACKPACK_ITEMS,
                    item:GetAbilityName()
                ) then
                    goto __continue33
                end
                local previousSlot = self:findObservedItemSlot(item:entindex())
                local movedOrEntered = previousSlot == nil or previousSlot ~= slot
                local inUnlockedBackpack = slot >= FIRST_BACKPACK_SLOT
                item:SetCanBeUsedOutOfInventory(inUnlockedBackpack)
                item:SetItemState(1)
                if movedOrEntered then
                    item:OnEquip()
                end
            end
            ::__continue33::
            slot = slot + 1
        end
    end
end
function ModifierItemInventorySlotUnlock.prototype.deactivateLockedBackpackItems(self, parent, unlockedSlots)
    do
        local offset = 0
        while offset < ____exports.MAX_UNLOCKED_ITEM_SLOTS do
            do
                local slot = FIRST_BACKPACK_SLOT + offset
                local item = parent:GetItemInSlot(slot)
                if not item or __TS__ArrayIncludes(
                    UNMANAGED_BACKPACK_ITEMS,
                    item:GetAbilityName()
                ) then
                    goto __continue37
                end
                local record = self:findForcedUnequippedItem(item:entindex())
                if offset < unlockedSlots then
                    if record ~= nil then
                        item:SetActivated(record.wasActivated)
                        self:removeForcedUnequippedItem(item:entindex())
                    end
                    goto __continue37
                end
                local needsUnequip = item:IsActivated() or item:GetItemState() ~= 0
                if not record then
                    local ____self_forcedUnequippedItems_1 = self.forcedUnequippedItems
                    ____self_forcedUnequippedItems_1[#____self_forcedUnequippedItems_1 + 1] = {
                        entIndex = item:entindex(),
                        wasActivated = item:IsActivated()
                    }
                end
                item:SetActivated(false)
                item:SetCanBeUsedOutOfInventory(false)
                item:SetItemState(0)
                if not record or needsUnequip then
                    item:OnUnequip()
                end
            end
            ::__continue37::
            offset = offset + 1
        end
    end
end
function ModifierItemInventorySlotUnlock.prototype.isLockedBackpackSlot(self, slot, unlockedSlots)
    return slot >= FIRST_BACKPACK_SLOT + unlockedSlots and slot <= LAST_BACKPACK_SLOT
end
function ModifierItemInventorySlotUnlock.prototype.findForcedUnequippedItem(self, entIndex)
    return __TS__ArrayFind(
        self.forcedUnequippedItems,
        function(____, record) return record.entIndex == entIndex end
    )
end
function ModifierItemInventorySlotUnlock.prototype.removeForcedUnequippedItem(self, entIndex)
    local index = __TS__ArrayFindIndex(
        self.forcedUnequippedItems,
        function(____, record) return record.entIndex == entIndex end
    )
    if index >= 0 then
        __TS__ArraySplice(self.forcedUnequippedItems, index, 1)
    end
end
function ModifierItemInventorySlotUnlock.prototype.findObservedItemSlot(self, entIndex)
    local ____opt_2 = __TS__ArrayFind(
        self.observedInventoryItems,
        function(____, record) return record.entIndex == entIndex end
    )
    return ____opt_2 and ____opt_2.slot
end
function ModifierItemInventorySlotUnlock.prototype.buildObservedInventoryItems(self, parent)
    local items = {}
    do
        local slot = 0
        while slot <= LAST_BACKPACK_SLOT do
            local item = parent:GetItemInSlot(slot)
            if item then
                items[#items + 1] = {
                    entIndex = item:entindex(),
                    slot = slot
                }
            end
            slot = slot + 1
        end
    end
    return items
end
function ModifierItemInventorySlotUnlock.prototype.RefreshInventoryState(self)
    local parent = self:GetParent()
    local state = self.inventoryState
    local changed = false
    local unlockedSlots = math.min(
        self:GetStackCount(),
        ____exports.MAX_UNLOCKED_ITEM_SLOTS
    )
    if state[1] ~= unlockedSlots then
        state[1] = unlockedSlots
        changed = true
    end
    local index = 1
    do
        local slot = 0
        while slot <= LAST_BACKPACK_SLOT do
            local item = parent:GetItemInSlot(slot)
            local entIndex = item and item:entindex() or -1
            local itemState = item and item:GetItemState() or -1
            local activated = item and item:IsActivated() and 1 or 0
            if state[index + 1] ~= entIndex or state[index + 1 + 1] ~= itemState or state[index + 2 + 1] ~= activated then
                state[index + 1] = entIndex
                state[index + 1 + 1] = itemState
                state[index + 2 + 1] = activated
                changed = true
            end
            index = index + 3
            slot = slot + 1
        end
    end
    return changed
end
function ModifierItemInventorySlotUnlock.prototype.IsHidden(self)
    return false
end
function ModifierItemInventorySlotUnlock.prototype.IsPurgable(self)
    return false
end
function ModifierItemInventorySlotUnlock.prototype.IsPurgeException(self)
    return false
end
function ModifierItemInventorySlotUnlock.prototype.RemoveOnDeath(self)
    return false
end
function ModifierItemInventorySlotUnlock.prototype.AllowIllusionDuplicate(self)
    return false
end
function ModifierItemInventorySlotUnlock.prototype.IsPermanent(self)
    return true
end
function ModifierItemInventorySlotUnlock.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_PACK_RAT, MODIFIER_PROPERTY_TOOLTIP}
end
function ModifierItemInventorySlotUnlock.prototype.CheckState(self)
    return {[MODIFIER_STATE_CAN_USE_BACKPACK_ITEMS] = true}
end
function ModifierItemInventorySlotUnlock.prototype.GetModifierIsPackRat(self)
    return 1
end
function ModifierItemInventorySlotUnlock.prototype.OnTooltip(self)
    return math.min(
        self:GetStackCount(),
        ____exports.MAX_UNLOCKED_ITEM_SLOTS
    )
end
function ModifierItemInventorySlotUnlock.prototype.GetTexture(self)
    return "item_inventory_slot_unlock"
end
ModifierItemInventorySlotUnlock = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_inventory_slot_unlock", ____exports.MODIFIER_NAME)},
    ModifierItemInventorySlotUnlock
)
____exports.ModifierItemInventorySlotUnlock = ModifierItemInventorySlotUnlock
return ____exports
