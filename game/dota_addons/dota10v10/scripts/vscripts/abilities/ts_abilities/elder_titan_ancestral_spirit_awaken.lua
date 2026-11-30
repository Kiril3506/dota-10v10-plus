local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____hero_2Dutil = require("ai.hero.hero-util")
local HeroUtil = ____hero_2Dutil.HeroUtil
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local SCRIPT_PATH = "abilities/ts_abilities/elder_titan_ancestral_spirit_awaken"
local AWAKEN_ABILITY = "elder_titan_ancestral_spirit_awaken"
local NATIVE_SPIRIT_ABILITY = "elder_titan_ancestral_spirit"
local RETURN_SPIRIT_ABILITY = "elder_titan_return_spirit"
local CONTROLLER_MODIFIER = "modifier_elder_titan_ancestral_spirit_awaken_controller"
____exports.ElderTitanAncestralSpiritAwaken = __TS__Class()
local ElderTitanAncestralSpiritAwaken = ____exports.ElderTitanAncestralSpiritAwaken
ElderTitanAncestralSpiritAwaken.name = "ElderTitanAncestralSpiritAwaken"
__TS__ClassExtends(ElderTitanAncestralSpiritAwaken, BaseAbility)
function ElderTitanAncestralSpiritAwaken.prototype.____constructor(self, ...)
    BaseAbility.prototype.____constructor(self, ...)
    self.waitingForSpiritReturn = false
end
function ElderTitanAncestralSpiritAwaken.prototype.GetIntrinsicModifierName(self)
    return CONTROLLER_MODIFIER
end
function ElderTitanAncestralSpiritAwaken.prototype.GetBehavior(self)
    return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AUTOCAST
end
function ElderTitanAncestralSpiritAwaken.prototype.GetAOERadius(self)
    return self:GetSpecialValueFor("radius")
end
function ElderTitanAncestralSpiritAwaken.prototype.OnUpgrade(self)
    if not IsServer() then
        return
    end
    self:ensureNativeSpiritAbility()
end
function ElderTitanAncestralSpiritAwaken.prototype.OnOwnerSpawned(self)
    if not IsServer() then
        return
    end
    self:ensureNativeSpiritAbility()
end
function ElderTitanAncestralSpiritAwaken.prototype.OnSpellStart(self)
    if not IsServer() then
        return
    end
    self:castNativeSpiritAt(self:GetCursorPosition())
end
function ElderTitanAncestralSpiritAwaken.prototype.ensureNativeSpiritAbility(self)
    local caster = self:GetCaster()
    local nativeSpirit = caster:FindAbilityByName(NATIVE_SPIRIT_ABILITY)
    if not nativeSpirit then
        nativeSpirit = caster:AddAbility(NATIVE_SPIRIT_ABILITY)
        if nativeSpirit ~= nil then
            nativeSpirit:SetHidden(true)
        end
    end
    if not nativeSpirit then
        return nil
    end
    if nativeSpirit:GetLevel() ~= self:GetLevel() then
        nativeSpirit:SetLevel(self:GetLevel())
    end
    return nativeSpirit
end
function ElderTitanAncestralSpiritAwaken.prototype.trackPendingSpiritReturn(self)
    if self.waitingForSpiritReturn then
        return
    end
    local returnSpirit = self:GetCaster():FindAbilityByName(RETURN_SPIRIT_ABILITY)
    if not returnSpirit then
        return
    end
    self.waitingForSpiritReturn = not returnSpirit:IsHidden()
end
function ElderTitanAncestralSpiritAwaken.prototype.restoreWrapperAfterReturn(self)
    if not self.waitingForSpiritReturn then
        return
    end
    local caster = self:GetCaster()
    local nativeSpirit = caster:FindAbilityByName(NATIVE_SPIRIT_ABILITY)
    local returnSpirit = caster:FindAbilityByName(RETURN_SPIRIT_ABILITY)
    if not nativeSpirit or not returnSpirit then
        return
    end
    if not returnSpirit:IsHidden() then
        return
    end
    self.waitingForSpiritReturn = false
    caster:SwapAbilities(NATIVE_SPIRIT_ABILITY, AWAKEN_ABILITY, false, true)
    nativeSpirit:SetHidden(true)
end
function ElderTitanAncestralSpiritAwaken.prototype.isAutoTriggerBlocked(self)
    local caster = self:GetCaster()
    if HeroUtil:NotActionable(caster) or caster:IsSilenced() then
        return true
    end
    if caster:IsChanneling() then
        return true
    end
    return false
end
function ElderTitanAncestralSpiritAwaken.prototype.tryAutoCastSpirit(self)
    if not self:GetAutoCastState() or self.waitingForSpiritReturn then
        return
    end
    if self:GetCooldownTimeRemaining() > 0 then
        return
    end
    if self:isAutoTriggerBlocked() then
        return
    end
    local caster = self:GetCaster()
    local target = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        self:GetCastRange(
            caster:GetAbsOrigin(),
            nil
        ) + caster:GetCastRangeBonus(),
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE + DOTA_UNIT_TARGET_FLAG_NO_INVIS,
        FIND_FARTHEST,
        false
    )[1]
    if not target then
        return
    end
    self:UseResources(true, false, false, true)
    self:castNativeSpiritAt(target:GetAbsOrigin())
end
function ElderTitanAncestralSpiritAwaken.prototype.tryAutoReturnSpirit(self)
    if not self:GetAutoCastState() or not self.waitingForSpiritReturn then
        return
    end
    if self:isAutoTriggerBlocked() then
        return
    end
    local returnSpirit = self:GetCaster():FindAbilityByName(RETURN_SPIRIT_ABILITY)
    if not returnSpirit or not returnSpirit:IsFullyCastable() then
        return
    end
    returnSpirit:OnSpellStart()
end
function ElderTitanAncestralSpiritAwaken.prototype.castNativeSpiritAt(self, location)
    local caster = self:GetCaster()
    local nativeSpirit = self:ensureNativeSpiritAbility()
    if not nativeSpirit then
        return
    end
    nativeSpirit:SetActivated(true)
    caster:SetCursorPosition(location)
    nativeSpirit:OnSpellStart()
    local returnSpirit = caster:FindAbilityByName(RETURN_SPIRIT_ABILITY)
    if not returnSpirit then
        return
    end
    returnSpirit:SetLevel(math.max(
        1,
        self:GetLevel()
    ))
    self.waitingForSpiritReturn = true
    caster:SwapAbilities(AWAKEN_ABILITY, RETURN_SPIRIT_ABILITY, false, true)
end
ElderTitanAncestralSpiritAwaken = __TS__DecorateLegacy(
    {registerAbility(nil, AWAKEN_ABILITY)},
    ElderTitanAncestralSpiritAwaken
)
____exports.ElderTitanAncestralSpiritAwaken = ElderTitanAncestralSpiritAwaken
____exports.modifier_elder_titan_ancestral_spirit_awaken_controller = __TS__Class()
local modifier_elder_titan_ancestral_spirit_awaken_controller = ____exports.modifier_elder_titan_ancestral_spirit_awaken_controller
modifier_elder_titan_ancestral_spirit_awaken_controller.name = "modifier_elder_titan_ancestral_spirit_awaken_controller"
__TS__ClassExtends(modifier_elder_titan_ancestral_spirit_awaken_controller, BaseModifier)
function modifier_elder_titan_ancestral_spirit_awaken_controller.prototype.IsHidden(self)
    return true
end
function modifier_elder_titan_ancestral_spirit_awaken_controller.prototype.IsPurgable(self)
    return false
end
function modifier_elder_titan_ancestral_spirit_awaken_controller.prototype.RemoveOnDeath(self)
    return false
end
function modifier_elder_titan_ancestral_spirit_awaken_controller.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    local ability = self:GetAbility()
    ability:ensureNativeSpiritAbility()
    ability:trackPendingSpiritReturn()
    self:StartIntervalThink(0.3)
end
function modifier_elder_titan_ancestral_spirit_awaken_controller.prototype.OnIntervalThink(self)
    if not IsServer() then
        return
    end
    local ability = self:GetAbility()
    ability:ensureNativeSpiritAbility()
    ability:trackPendingSpiritReturn()
    ability:restoreWrapperAfterReturn()
    ability:tryAutoReturnSpirit()
    ability:tryAutoCastSpirit()
end
modifier_elder_titan_ancestral_spirit_awaken_controller = __TS__DecorateLegacy(
    {registerModifier(nil, SCRIPT_PATH)},
    modifier_elder_titan_ancestral_spirit_awaken_controller
)
____exports.modifier_elder_titan_ancestral_spirit_awaken_controller = modifier_elder_titan_ancestral_spirit_awaken_controller
return ____exports
