local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____modifier_2Devent_2Dhub = require("modules.modifier-event.modifier-event-hub")
local ModifierEventHub = ____modifier_2Devent_2Dhub.ModifierEventHub
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____base_item_modifier = require("items.ts_items.base_item_modifier")
local BaseItemModifier = ____base_item_modifier.BaseItemModifier
local AEON_DISK_BUFF = "modifier_item_aeon_disk_buff"
local ACTIVE_MODIFIER = "modifier_item_withered_spring_active"
--- 生命之心：保命判定交给原版永恒之盘，触发瞬间连带跑一次主动的群体回复。
____exports.ItemWitheredSpring = __TS__Class()
local ItemWitheredSpring = ____exports.ItemWitheredSpring
ItemWitheredSpring.name = "ItemWitheredSpring"
__TS__ClassExtends(ItemWitheredSpring, BaseItem)
function ItemWitheredSpring.prototype.GetIntrinsicModifierName(self)
    return ____exports.ModifierItemWitheredSpringPassive.name
end
function ItemWitheredSpring.prototype.OnSpellStart(self)
    self:Replenish(self:GetCaster())
end
function ItemWitheredSpring.prototype.Replenish(self, caster)
    if not IsServer() then
        return
    end
    caster:EmitSound("Item.GuardianGreaves.Activate")
    local casterFx = ParticleManager:CreateParticle("particles/items3_fx/warmage.vpcf", PATTACH_ABSORIGIN, caster)
    ParticleManager:ReleaseParticleIndex(casterFx)
    ApplyItemDataDrivenModifier(
        nil,
        caster,
        caster,
        ACTIVE_MODIFIER,
        {duration = self:GetSpecialValueFor("active_duration")}
    )
    caster:Purge(
        false,
        true,
        false,
        true,
        true
    )
    local replenishHealth = self:GetSpecialValueFor("replenish_health")
    local replenishHealthPct = self:GetSpecialValueFor("replenish_health_pct")
    local replenishMana = self:GetSpecialValueFor("replenish_mana")
    local allies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        self:GetSpecialValueFor("replenish_radius"),
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS,
        FIND_ANY_ORDER,
        false
    )
    for ____, ally in ipairs(allies) do
        local healAmount = replenishHealth + ally:GetMaxHealth() * replenishHealthPct / 100
        ally:Heal(healAmount, self)
        ally:GiveMana(replenishMana)
        SendOverheadEventMessage(
            nil,
            OVERHEAD_ALERT_HEAL,
            ally,
            healAmount,
            nil
        )
        SendOverheadEventMessage(
            nil,
            OVERHEAD_ALERT_MANA_ADD,
            ally,
            replenishMana,
            nil
        )
        local allyFx = ParticleManager:CreateParticle("particles/items3_fx/warmage_recipient.vpcf", PATTACH_ABSORIGIN_FOLLOW, ally)
        ParticleManager:ReleaseParticleIndex(allyFx)
    end
end
ItemWitheredSpring = __TS__DecorateLegacy(
    {registerAbility(nil, "item_withered_spring")},
    ItemWitheredSpring
)
____exports.ItemWitheredSpring = ItemWitheredSpring
____exports.ModifierItemWitheredSpringPassive = __TS__Class()
local ModifierItemWitheredSpringPassive = ____exports.ModifierItemWitheredSpringPassive
ModifierItemWitheredSpringPassive.name = "ModifierItemWitheredSpringPassive"
__TS__ClassExtends(ModifierItemWitheredSpringPassive, BaseItemModifier)
function ModifierItemWitheredSpringPassive.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.statsModifierName = "modifier_item_withered_spring_stats"
    self.vanillaModifierNames = {"modifier_item_aeon_disk"}
    self.healthRegenPct = 0
end
function ModifierItemWitheredSpringPassive.prototype.OnCreated(self)
    BaseItemModifier.prototype.OnCreated(self)
    local ability = self:GetAbility()
    if ability then
        self.healthRegenPct = ability:GetSpecialValueFor("health_regen_pct")
    end
    if IsServer() then
        ModifierEventHub:RegisterModifierAdded(
            self:GetParent(),
            self,
            function(event) return self:OnParentModifierAdded(event) end
        )
    end
end
function ModifierItemWitheredSpringPassive.prototype.OnDestroy(self)
    BaseItemModifier.prototype.OnDestroy(self)
    if IsServer() then
        ModifierEventHub:UnregisterModifierAdded(
            self:GetParent(),
            self
        )
    end
end
function ModifierItemWitheredSpringPassive.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE_UNIQUE}
end
function ModifierItemWitheredSpringPassive.prototype.GetModifierHealthRegenPercentageUnique(self)
    return self.healthRegenPct
end
function ModifierItemWitheredSpringPassive.prototype.OnParentModifierAdded(self, event)
    if event.added_buff:GetName() ~= AEON_DISK_BUFF then
        return
    end
    local buffAbility = event.added_buff:GetAbility()
    local ability = self:GetAbility()
    if buffAbility ~= nil and buffAbility ~= ability then
        return
    end
    if ability ~= nil then
        ability:Replenish(self:GetParent())
    end
end
ModifierItemWitheredSpringPassive = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_withered_spring", "modifier_item_withered_spring")},
    ModifierItemWitheredSpringPassive
)
____exports.ModifierItemWitheredSpringPassive = ModifierItemWitheredSpringPassive
return ____exports
