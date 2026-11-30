local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____lifesteal = require("modules.lifesteal.lifesteal")
local Lifesteal = ____lifesteal.Lifesteal
local ____modifier_2Devent_2Dhub = require("modules.modifier-event.modifier-event-hub")
local ModifierEventHub = ____modifier_2Devent_2Dhub.ModifierEventHub
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateStatusResistedDuration = ____damage_2Dcalculation.calculateStatusResistedDuration
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseItem = ____dota_ts_adapter.BaseItem
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____base_item_modifier = require("items.ts_items.base_item_modifier")
local BaseItemModifier = ____base_item_modifier.BaseItemModifier
____exports.ItemHeavensHalberdV2 = __TS__Class()
local ItemHeavensHalberdV2 = ____exports.ItemHeavensHalberdV2
ItemHeavensHalberdV2.name = "ItemHeavensHalberdV2"
__TS__ClassExtends(ItemHeavensHalberdV2, BaseItem)
function ItemHeavensHalberdV2.prototype.GetIntrinsicModifierName(self)
    return "modifier_item_heavens_halberd_v2"
end
function ItemHeavensHalberdV2.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    caster:EmitSound("DOTA_Item.MeteorHammer.Cast")
    local particle = ParticleManager:CreateParticle("particles/neutral_fx/roshan_slam.vpcf", PATTACH_POINT, caster)
    local origin = caster:GetAbsOrigin()
    ParticleManager:SetParticleControl(particle, 0, origin)
    ParticleManager:SetParticleControl(particle, 1, origin)
    ParticleManager:SetParticleControl(particle, 2, origin)
    ParticleManager:SetParticleControl(particle, 3, origin)
    ParticleManager:ReleaseParticleIndex(particle)
    caster:StartGesture(ACT_DOTA_TELEPORT_END)
    local durBase = self:GetSpecialValueFor("disarm_con_base")
    local durStr = caster:GetStrength() / self:GetSpecialValueFor("disarm_con_per_str")
    local durMax = self:GetSpecialValueFor("disarm_con_max")
    local dur = math.min(durBase + durStr, durMax)
    local knockbackRange = self:GetSpecialValueFor("knockback_range")
    local knockbackDistance = self:GetSpecialValueFor("knockback_distance")
    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        knockbackRange,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        bit.bor(DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_BASIC),
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    for ____, enemy in ipairs(enemies) do
        local knockback = {
            should_stun = 0.01,
            knockback_duration = 0.5,
            duration = 0.5,
            knockback_distance = knockbackDistance,
            knockback_height = 100,
            center_x = caster:GetAbsOrigin().x,
            center_y = caster:GetAbsOrigin().y,
            center_z = caster:GetAbsOrigin().z
        }
        enemy:AddNewModifier(enemy, self, "modifier_knockback", knockback)
        local finalDur = calculateStatusResistedDuration(nil, dur, enemy)
        enemy:AddNewModifier(enemy, self, "modifier_heavens_halberd_debuff", {duration = finalDur})
    end
end
ItemHeavensHalberdV2 = __TS__DecorateLegacy(
    {registerAbility(nil, "item_heavens_halberd_v2")},
    ItemHeavensHalberdV2
)
____exports.ItemHeavensHalberdV2 = ItemHeavensHalberdV2
____exports.ModifierItemHeavensHalberdV2 = __TS__Class()
local ModifierItemHeavensHalberdV2 = ____exports.ModifierItemHeavensHalberdV2
ModifierItemHeavensHalberdV2.name = "ModifierItemHeavensHalberdV2"
__TS__ClassExtends(ModifierItemHeavensHalberdV2, BaseItemModifier)
function ModifierItemHeavensHalberdV2.prototype.____constructor(self, ...)
    BaseItemModifier.prototype.____constructor(self, ...)
    self.statsModifierName = "modifier_item_heavens_halberd_v2_stats"
    self.disarmed = true
    self.cd = 5
end
function ModifierItemHeavensHalberdV2.prototype.OnCreated(self)
    self.ability = self:GetAbility()
    self.bonusEvasion = self.ability:GetSpecialValueFor("bonus_evasion")
    self.hpRegenAmp = self.ability:GetSpecialValueFor("hp_regen_amp")
    self.attch = self.ability:GetSpecialValueFor("attch")
    self.disarm = self.ability:GetSpecialValueFor("disarm")
    self.statusResistance = self.ability:GetSpecialValueFor("status_resistance")
    self.spellResist = self.ability:GetSpecialValueFor("spell_resist")
    self.spellLifesteal = self.ability:GetSpecialValueFor("spell_lifesteal")
    self.mpRe = self.ability:GetSpecialValueFor("mana_re")
    BaseItemModifier.prototype.OnCreated(self)
    if IsServer() then
        local parent = self:GetParent()
        Lifesteal:Set(parent, self, 0, self.spellLifesteal)
        ModifierEventHub:RegisterAttackLandedByAttacker(
            parent,
            self,
            function(event) return self:OnParentAttackLanded(event) end
        )
    end
end
function ModifierItemHeavensHalberdV2.prototype.OnDestroy(self)
    BaseItemModifier.prototype.OnDestroy(self)
    if IsServer() then
        local parent = self:GetParent()
        Lifesteal:Remove(parent, self)
        ModifierEventHub:UnregisterAttackLandedByAttacker(parent, self)
    end
end
function ModifierItemHeavensHalberdV2.prototype.OnIntervalThink(self)
    self.disarmed = true
    self:StartIntervalThink(-1)
end
function ModifierItemHeavensHalberdV2.prototype.OnParentAttackLanded(self, event)
    if not self.disarmed then
        return
    end
    if event.attacker == self:GetParent() and not event.attacker:IsIllusion() and not event.target:IsBuilding() and not event.target:IsMagicImmune() then
        if RollPseudoRandomPercentage(
            self.attch,
            0,
            self.ability:GetCaster()
        ) then
            if self.disarmed then
                self.disarmed = false
                self:StartIntervalThink(self.cd)
                local duration = calculateStatusResistedDuration(nil, self.disarm, event.target)
                event.target:AddNewModifier(
                    self:GetParent(),
                    self.ability,
                    "modifier_heavens_halberd_debuff",
                    {duration = duration}
                )
            end
        end
    end
end
function ModifierItemHeavensHalberdV2.prototype.DeclareFunctions(self)
    return {
        MODIFIER_PROPERTY_EVASION_CONSTANT,
        MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
        MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
        MODIFIER_PROPERTY_MANA_REGEN_CONSTANT
    }
end
function ModifierItemHeavensHalberdV2.prototype.GetModifierEvasion_Constant(self)
    return self.bonusEvasion
end
function ModifierItemHeavensHalberdV2.prototype.GetModifierHPRegenAmplify_Percentage(self)
    return self.hpRegenAmp
end
function ModifierItemHeavensHalberdV2.prototype.GetModifierConstantManaRegen(self)
    return self.mpRe
end
function ModifierItemHeavensHalberdV2.prototype.GetModifierHealAmplify_PercentageTarget(self)
    return self.hpRegenAmp
end
function ModifierItemHeavensHalberdV2.prototype.GetModifierStatusResistanceStacking(self)
    return self.statusResistance
end
function ModifierItemHeavensHalberdV2.prototype.GetModifierMagicalResistanceBonus(self)
    return self.spellResist
end
ModifierItemHeavensHalberdV2 = __TS__DecorateLegacy(
    {registerModifier(nil, "items/ts_items/item_heavens_halberd_v2", "modifier_item_heavens_halberd_v2")},
    ModifierItemHeavensHalberdV2
)
____exports.ModifierItemHeavensHalberdV2 = ModifierItemHeavensHalberdV2
return ____exports
