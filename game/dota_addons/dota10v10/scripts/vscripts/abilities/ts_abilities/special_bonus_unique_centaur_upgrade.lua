local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____modifier_2Devent_2Dhub = require("modules.modifier-event.modifier-event-hub")
local ModifierEventHub = ____modifier_2Devent_2Dhub.ModifierEventHub
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____centaur_2Dawaken_2Dmath = require("abilities.ts_abilities.centaur-awaken-math")
local calculateNormalDoubleEdgeDamage = ____centaur_2Dawaken_2Dmath.calculateNormalDoubleEdgeDamage
local calculateShieldAmount = ____centaur_2Dawaken_2Dmath.calculateShieldAmount
local calculateStoredDamage = ____centaur_2Dawaken_2Dmath.calculateStoredDamage
local filterRecentDamage = ____centaur_2Dawaken_2Dmath.filterRecentDamage
local mergeShieldAmount = ____centaur_2Dawaken_2Dmath.mergeShieldAmount
local sumRecentDamage = ____centaur_2Dawaken_2Dmath.sumRecentDamage
local DOUBLE_EDGE_ABILITY = "centaur_double_edge"
local EDGE_DAMAGE_KEY = "edge_damage"
local STACK_REFRESH_INTERVAL = 0.5
--- 半人马战行者 觉醒
____exports.SpecialBonusUniqueCentaurUpgrade = __TS__Class()
local SpecialBonusUniqueCentaurUpgrade = ____exports.SpecialBonusUniqueCentaurUpgrade
SpecialBonusUniqueCentaurUpgrade.name = "SpecialBonusUniqueCentaurUpgrade"
__TS__ClassExtends(SpecialBonusUniqueCentaurUpgrade, BaseAbility)
function SpecialBonusUniqueCentaurUpgrade.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_centaur_upgrade.name
end
SpecialBonusUniqueCentaurUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_centaur_upgrade")},
    SpecialBonusUniqueCentaurUpgrade
)
____exports.SpecialBonusUniqueCentaurUpgrade = SpecialBonusUniqueCentaurUpgrade
--- 技能本身隐藏不进技能栏，常驻图标的层数显示当前反击之力
____exports.modifier_special_bonus_unique_centaur_upgrade = __TS__Class()
local modifier_special_bonus_unique_centaur_upgrade = ____exports.modifier_special_bonus_unique_centaur_upgrade
modifier_special_bonus_unique_centaur_upgrade.name = "modifier_special_bonus_unique_centaur_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_centaur_upgrade, BaseModifier)
function modifier_special_bonus_unique_centaur_upgrade.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.samples = {}
    self.settling = false
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.GetTexture(self)
    return DOUBLE_EDGE_ABILITY
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL, MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE, MODIFIER_PROPERTY_TOOLTIP}
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.OnTooltip(self)
    return self:GetStackCount()
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    ModifierEventHub:RegisterDamageByVictim(
        parent,
        self,
        function(event) return self:OnParentTakeDamage(event) end
    )
    ModifierEventHub:RegisterDamageByAttacker(
        parent,
        self,
        function(event) return self:OnParentDealDamage(event) end
    )
    self:StartIntervalThink(STACK_REFRESH_INTERVAL)
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.OnDestroy(self)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    ModifierEventHub:UnregisterDamageByVictim(parent, self)
    ModifierEventHub:UnregisterDamageByAttacker(parent, self)
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.OnIntervalThink(self)
    if not self:GetParent():IsAlive() then
        self.samples = {}
    else
        self.samples = filterRecentDamage(
            nil,
            self.samples,
            GameRules:GetGameTime(),
            self:getWindow()
        )
    end
    self:SetStackCount(math.ceil(self:getStoredDamage()))
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.GetModifierOverrideAbilitySpecial(self, event)
    if not IsServer() then
        return 0
    end
    return event.ability_special_value == EDGE_DAMAGE_KEY and event.ability:GetAbilityName() == DOUBLE_EDGE_ABILITY and 1 or 0
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.GetModifierOverrideAbilitySpecialValue(self, event)
    return event.ability:GetLevelSpecialValueNoOverride(event.ability_special_value, event.ability_special_level) + self:getStoredDamage()
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.OnParentTakeDamage(self, event)
    local parent = self:GetParent()
    local attacker = event.attacker
    if not parent:IsRealHero() or parent:PassivesDisabled() or not attacker or attacker:IsNull() or attacker:GetTeamNumber() == parent:GetTeamNumber() or bit.band(
        event.damage_flags,
        bit.bor(DOTA_DAMAGE_FLAG_HPLOSS, DOTA_DAMAGE_FLAG_REFLECTION)
    ) ~= 0 then
        return
    end
    local doubleEdge = parent:FindAbilityByName(DOUBLE_EDGE_ABILITY)
    if not doubleEdge or doubleEdge:GetLevel() <= 0 then
        return
    end
    local now = GameRules:GetGameTime()
    self.samples = filterRecentDamage(
        nil,
        self.samples,
        now,
        self:getWindow()
    )
    local ____self_samples_0 = self.samples
    ____self_samples_0[#____self_samples_0 + 1] = {time = now, damage = event.damage}
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.OnParentDealDamage(self, event)
    local parent = self:GetParent()
    local inflictor = event.inflictor
    local target = event.unit
    if self.settling or not inflictor or inflictor:IsNull() or inflictor:GetAbilityName() ~= DOUBLE_EDGE_ABILITY or not target or target:IsNull() or target == parent or target:GetTeamNumber() == parent:GetTeamNumber() then
        return
    end
    self.settling = true
    local consumed = self:getStoredDamage()
    Timers:CreateTimer(
        0,
        function()
            self.settling = false
            if self:IsNull() then
                return
            end
            self.samples = {}
            self:SetStackCount(0)
            self:grantShield(consumed)
        end
    )
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.grantShield(self, consumed)
    local ability = self:GetAbility()
    if not ability or ability:IsNull() then
        return
    end
    local shield = calculateShieldAmount(
        nil,
        consumed,
        ability:GetSpecialValueFor("shield_pct")
    )
    if shield <= 0 then
        return
    end
    local parent = self:GetParent()
    parent:AddNewModifier(
        parent,
        ability,
        ____exports.modifier_special_bonus_unique_centaur_upgrade_shield.name,
        {
            duration = ability:GetSpecialValueFor("shield_duration"),
            shield = shield
        }
    )
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.getWindow(self)
    local ____opt_1 = self:GetAbility()
    return ____opt_1 and ____opt_1:GetSpecialValueFor("damage_window") or 0
end
function modifier_special_bonus_unique_centaur_upgrade.prototype.getStoredDamage(self)
    local ability = self:GetAbility()
    local parent = self:GetParent()
    local doubleEdge = parent:FindAbilityByName(DOUBLE_EDGE_ABILITY)
    if not ability or ability:IsNull() or not doubleEdge or doubleEdge:GetLevel() <= 0 then
        return 0
    end
    local normalDamage = calculateNormalDoubleEdgeDamage(
        nil,
        doubleEdge:GetLevelSpecialValueNoOverride(
            EDGE_DAMAGE_KEY,
            doubleEdge:GetLevel() - 1
        ),
        parent:IsHero() and parent:GetStrength() or 0,
        doubleEdge:GetSpecialValueFor("strength_damage")
    )
    return calculateStoredDamage(
        nil,
        sumRecentDamage(
            nil,
            self.samples,
            GameRules:GetGameTime(),
            self:getWindow()
        ),
        ability:GetSpecialValueFor("damage_conversion_pct"),
        normalDamage,
        ability:GetSpecialValueFor("stored_damage_cap_pct")
    )
end
modifier_special_bonus_unique_centaur_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_centaur_upgrade")},
    modifier_special_bonus_unique_centaur_upgrade
)
____exports.modifier_special_bonus_unique_centaur_upgrade = modifier_special_bonus_unique_centaur_upgrade
--- 全伤害护盾，层数显示剩余量
____exports.modifier_special_bonus_unique_centaur_upgrade_shield = __TS__Class()
local modifier_special_bonus_unique_centaur_upgrade_shield = ____exports.modifier_special_bonus_unique_centaur_upgrade_shield
modifier_special_bonus_unique_centaur_upgrade_shield.name = "modifier_special_bonus_unique_centaur_upgrade_shield"
__TS__ClassExtends(modifier_special_bonus_unique_centaur_upgrade_shield, BaseModifier)
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.remainingShield = 0
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.IsBuff(self)
    return true
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.GetTexture(self)
    return "centaur_return"
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.OnCreated(self, params)
    self:refreshShield(params)
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.OnRefresh(self, params)
    self:refreshShield(params)
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.DeclareFunctions(self)
    return {MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT, MODIFIER_PROPERTY_TOOLTIP}
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.OnTooltip(self)
    return self:GetStackCount()
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.GetModifierIncomingDamageConstant(self, event)
    if not IsServer() then
        return self:GetStackCount()
    end
    if event.damage <= 0 or bit.band(event.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) ~= 0 then
        return 0
    end
    local blockedDamage = math.min(event.damage, self.remainingShield)
    self.remainingShield = self.remainingShield - blockedDamage
    self:SetStackCount(math.ceil(self.remainingShield))
    if self.remainingShield <= 0 then
        Timers:CreateTimer(
            0,
            function()
                if not self:IsNull() then
                    self:Destroy()
                end
            end
        )
    end
    return -blockedDamage
end
function modifier_special_bonus_unique_centaur_upgrade_shield.prototype.refreshShield(self, params)
    if not IsServer() then
        return
    end
    self.remainingShield = mergeShieldAmount(nil, self.remainingShield, params.shield or 0)
    self:SetStackCount(math.ceil(self.remainingShield))
end
modifier_special_bonus_unique_centaur_upgrade_shield = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_centaur_upgrade")},
    modifier_special_bonus_unique_centaur_upgrade_shield
)
____exports.modifier_special_bonus_unique_centaur_upgrade_shield = modifier_special_bonus_unique_centaur_upgrade_shield
return ____exports
