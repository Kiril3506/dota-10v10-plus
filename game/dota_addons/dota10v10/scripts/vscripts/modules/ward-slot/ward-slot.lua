local ____lualib = require("lualib_bundle")
local Set = ____lualib.Set
local __TS__New = ____lualib.__TS__New
local __TS__Class = ____lualib.__TS__Class
local __TS__ObjectValues = ____lualib.__TS__ObjectValues
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____player_2Dhelper = require("modules.helper.player-helper")
local PlayerHelper = ____player_2Dhelper.PlayerHelper
local global = _G
if not global.wardSlotProcessedItemEntIndexes then
    global.wardSlotProcessedItemEntIndexes = __TS__New(Set)
end
--- 真假眼额外槽位（issue #1812）：人类玩家成功获得商店真假眼后，删除入包物品，
-- 转为英雄身上隐藏 slot ability 的一层充能。充能/冷却走 ability 自带 charge 系统。
____exports.WardSlot = __TS__Class()
local WardSlot = ____exports.WardSlot
WardSlot.name = "WardSlot"
function WardSlot.prototype.____constructor(self)
    self.processedItemEntIndexes = global.wardSlotProcessedItemEntIndexes
    GameRules:GetGameModeEntity():ClearItemAddedToInventoryFilter()
    ListenToGameEvent(
        "npc_spawned",
        function(____, keys) return self:onNpcSpawned(keys) end,
        self
    )
    ListenToGameEvent(
        "dota_inventory_item_added",
        function(____, keys) return self:onInventoryItemAdded(keys) end,
        self
    )
end
function WardSlot.prototype.onNpcSpawned(self, keys)
    local npc = EntIndexToHScript(keys.entindex)
    if not npc or not npc:IsRealHero() or keys.is_respawn == 1 then
        return
    end
    if not PlayerHelper:IsHumanPlayer(npc) then
        return
    end
    local hero = npc
    self:ensureSlotAbilities(hero)
    Timers:CreateTimer(
        0,
        function() return self:convertExistingWardItems(hero) end
    )
end
function WardSlot.prototype.ensureSlotAbilities(self, hero)
    for ____, abilityName in ipairs(__TS__ObjectValues(____exports.WardSlot.WARD_ITEM_TO_ABILITY)) do
        local ability = hero:FindAbilityByName(abilityName)
        local isNewAbility = ability == nil
        if not ability then
            ability = hero:AddAbility(abilityName)
        end
        ability:SetLevel(1)
        ability:SetActivated(true)
        if isNewAbility then
            ability:SetCurrentAbilityCharges(0)
        end
    end
end
function WardSlot.prototype.onInventoryItemAdded(self, event)
    local isDispenser = event.itemname == "item_ward_dispenser"
    local abilityName = ____exports.WardSlot.WARD_ITEM_TO_ABILITY[event.itemname]
    if not abilityName and not isDispenser then
        return
    end
    local playerId = event.inventory_player_id
    if not PlayerResource:IsValidPlayerID(playerId) or not PlayerHelper:IsHumanPlayerByPlayerId(playerId) then
        return
    end
    local hero = PlayerResource:GetSelectedHeroEntity(playerId)
    if not hero or not hero:IsRealHero() then
        return
    end
    self:ensureSlotAbilities(hero)
    local inventoryParent = EntIndexToHScript(event.inventory_parent_entindex)
    local owner = inventoryParent and inventoryParent:IsBaseNPC() and inventoryParent or hero
    Timers:CreateTimer(
        0,
        function() return self:convertExistingWardItems(hero, owner) end
    )
end
function WardSlot.prototype.convertExistingWardItems(self, hero, owner)
    if owner == nil then
        owner = hero
    end
    do
        local slot = DOTA_ITEM_SLOT_1
        while slot <= DOTA_STASH_SLOT_6 do
            do
                local item = owner:GetItemInSlot(slot)
                if not item then
                    goto __continue21
                end
                local itemName = item:GetAbilityName()
                local isDispenser = itemName == "item_ward_dispenser"
                local abilityName = ____exports.WardSlot.WARD_ITEM_TO_ABILITY[itemName]
                if not abilityName and not isDispenser then
                    goto __continue21
                end
                local itemEntIndex = item:GetEntityIndex()
                if self.processedItemEntIndexes:has(itemEntIndex) then
                    goto __continue21
                end
                self.processedItemEntIndexes:add(itemEntIndex)
                self:addWardItemCharges(hero, item, isDispenser, abilityName)
                owner:RemoveItem(item)
            end
            ::__continue21::
            slot = slot + 1
        end
    end
end
function WardSlot.prototype.addWardItemCharges(self, hero, item, isDispenser, abilityName)
    if isDispenser then
        self:addAbilityCharges(
            hero,
            "ability_ward_observer_slot",
            math.max(
                0,
                item:GetCurrentCharges()
            )
        )
        self:addAbilityCharges(
            hero,
            "ability_ward_sentry_slot",
            math.max(
                0,
                item:GetSecondaryCharges()
            )
        )
    elseif abilityName ~= nil then
        self:addAbilityCharges(
            hero,
            abilityName,
            math.max(
                1,
                item:GetCurrentCharges()
            )
        )
    end
end
function WardSlot.prototype.addAbilityCharges(self, hero, abilityName, charges)
    if charges <= 0 then
        return
    end
    local ability = hero:FindAbilityByName(abilityName)
    if ability ~= nil then
        ability:SetCurrentAbilityCharges(ability:GetCurrentAbilityCharges() + charges)
    end
end
WardSlot.WARD_ITEM_TO_ABILITY = {item_ward_observer = "ability_ward_observer_slot", item_ward_sentry = "ability_ward_sentry_slot"}
WardSlot = __TS__DecorateLegacy({reloadable}, WardSlot)
____exports.WardSlot = WardSlot
return ____exports
