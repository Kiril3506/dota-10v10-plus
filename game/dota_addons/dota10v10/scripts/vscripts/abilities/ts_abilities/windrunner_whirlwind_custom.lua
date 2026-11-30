local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__Delete = ____lualib.__TS__Delete
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
____exports.WindrunnerWhirlwindCustom = __TS__Class()
local WindrunnerWhirlwindCustom = ____exports.WindrunnerWhirlwindCustom
WindrunnerWhirlwindCustom.name = "WindrunnerWhirlwindCustom"
__TS__ClassExtends(WindrunnerWhirlwindCustom, BaseAbility)
function WindrunnerWhirlwindCustom.prototype.GetIntrinsicModifierName(self)
    return "modifier_windrunner_whirlwind_custom_windrun_stealth"
end
function WindrunnerWhirlwindCustom.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    caster:AddNewModifier(
        caster,
        self,
        "modifier_windrunner_whirlwind_custom",
        {duration = self:GetSpecialValueFor("duration")}
    )
end
WindrunnerWhirlwindCustom = __TS__DecorateLegacy(
    {registerAbility(nil, "windrunner_whirlwind_custom")},
    WindrunnerWhirlwindCustom
)
____exports.WindrunnerWhirlwindCustom = WindrunnerWhirlwindCustom
--- 风行者 觉醒：学会旋风后，施放风行(windrunner_windrun)借用隐刺的隐身效果，限时生效。
-- 迁移自原 special_bonus_unique_windrunner_upgrade。
____exports.modifier_windrunner_whirlwind_custom_windrun_stealth = __TS__Class()
local modifier_windrunner_whirlwind_custom_windrun_stealth = ____exports.modifier_windrunner_whirlwind_custom_windrun_stealth
modifier_windrunner_whirlwind_custom_windrun_stealth.name = "modifier_windrunner_whirlwind_custom_windrun_stealth"
__TS__ClassExtends(modifier_windrunner_whirlwind_custom_windrun_stealth, BaseModifier)
function modifier_windrunner_whirlwind_custom_windrun_stealth.prototype.IsHidden(self)
    return true
end
function modifier_windrunner_whirlwind_custom_windrun_stealth.prototype.IsPurgable(self)
    return false
end
function modifier_windrunner_whirlwind_custom_windrun_stealth.prototype.RemoveOnDeath(self)
    return false
end
function modifier_windrunner_whirlwind_custom_windrun_stealth.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end
function modifier_windrunner_whirlwind_custom_windrun_stealth.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    if event.unit ~= parent then
        return
    end
    local ability = event.ability
    if ability:GetAbilityName() ~= "windrunner_windrun" then
        return
    end
    local duration = ability:GetSpecialValueFor("AbilityDuration")
    if duration <= 0 then
        return
    end
    local selfAbility = self:GetAbility()
    local fadeDelay = selfAbility and selfAbility:GetSpecialValueFor("fade_delay") or 0
    local invis = parent:AddNewModifier(parent, selfAbility, "modifier_riki_backstab", {duration = duration, fade_delay = fadeDelay})
    if not invis then
        return
    end
    Timers:CreateTimer(
        duration,
        function()
            if invis:IsNull() then
                return
            end
            invis:Destroy()
        end
    )
end
modifier_windrunner_whirlwind_custom_windrun_stealth = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/windrunner_whirlwind_custom")},
    modifier_windrunner_whirlwind_custom_windrun_stealth
)
____exports.modifier_windrunner_whirlwind_custom_windrun_stealth = modifier_windrunner_whirlwind_custom_windrun_stealth
____exports.modifier_windrunner_whirlwind_custom = __TS__Class()
local modifier_windrunner_whirlwind_custom = ____exports.modifier_windrunner_whirlwind_custom
modifier_windrunner_whirlwind_custom.name = "modifier_windrunner_whirlwind_custom"
__TS__ClassExtends(modifier_windrunner_whirlwind_custom, BaseModifier)
function modifier_windrunner_whirlwind_custom.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.attacksPerSecond = 0
    self.damageReduction = 0
    self.searchRadiusBonus = 0
    self.repeatBlockCount = 0
    self.recentTargets = {}
    self.registeringWhirlwindAttack = false
    self.whirlwindAttackRecords = {}
end
function modifier_windrunner_whirlwind_custom.prototype.IsHidden(self)
    return false
end
function modifier_windrunner_whirlwind_custom.prototype.IsPurgable(self)
    return false
end
function modifier_windrunner_whirlwind_custom.prototype.GetTexture(self)
    return "windrunner_focusfire"
end
function modifier_windrunner_whirlwind_custom.prototype.OnCreated(self)
    self:refreshValues()
    if not IsServer() then
        return
    end
    self.recentTargets = {}
    self.whirlwindAttackRecords = {}
    self:tryFireAttack()
    self:StartIntervalThink(1 / self.attacksPerSecond)
end
function modifier_windrunner_whirlwind_custom.prototype.OnRefresh(self)
    self:refreshValues()
    if not IsServer() then
        return
    end
    self.recentTargets = {}
    self:tryFireAttack()
    self:StartIntervalThink(1 / self.attacksPerSecond)
end
function modifier_windrunner_whirlwind_custom.prototype.OnIntervalThink(self)
    self:tryFireAttack()
end
function modifier_windrunner_whirlwind_custom.prototype.DeclareFunctions(self)
    return {
        MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_EVENT_ON_ATTACK_RECORD,
        MODIFIER_EVENT_ON_ATTACK_RECORD_DESTROY,
        MODIFIER_PROPERTY_TOOLTIP,
        MODIFIER_PROPERTY_TOOLTIP2
    }
end
function modifier_windrunner_whirlwind_custom.prototype.OnAttackRecord(self, event)
    if not IsServer() then
        return
    end
    if event.attacker ~= self:GetParent() or not self.registeringWhirlwindAttack then
        return
    end
    self.whirlwindAttackRecords[event.record] = true
end
function modifier_windrunner_whirlwind_custom.prototype.OnAttackRecordDestroy(self, event)
    if not IsServer() then
        return
    end
    __TS__Delete(self.whirlwindAttackRecords, event.record)
end
function modifier_windrunner_whirlwind_custom.prototype.IsRegisteringWhirlwindAttack(self)
    return self.registeringWhirlwindAttack
end
function modifier_windrunner_whirlwind_custom.prototype.IsWhirlwindAttackRecord(self, record)
    return self.whirlwindAttackRecords[record] == true
end
function modifier_windrunner_whirlwind_custom.prototype.GetModifierDamageOutgoing_Percentage(self, event)
    return self.whirlwindAttackRecords[event.record] and self.damageReduction or 0
end
function modifier_windrunner_whirlwind_custom.prototype.OnTooltip(self)
    return self.attacksPerSecond
end
function modifier_windrunner_whirlwind_custom.prototype.OnTooltip2(self)
    return -self.damageReduction
end
function modifier_windrunner_whirlwind_custom.prototype.refreshValues(self)
    local ability = self:GetAbility()
    if not ability then
        return
    end
    self.attacksPerSecond = ability:GetSpecialValueFor("attacks_per_second")
    self.damageReduction = ability:GetSpecialValueFor("damage_reduction")
    self.searchRadiusBonus = ability:GetSpecialValueFor("search_radius_bonus")
    self.repeatBlockCount = ability:GetSpecialValueFor("repeat_block_count")
end
function modifier_windrunner_whirlwind_custom.prototype.tryFireAttack(self)
    local parent = self:GetParent()
    if not parent:IsAlive() or parent:IsDisarmed() or parent:IsStunned() or parent:IsHexed() or parent:IsChanneling() then
        return
    end
    local target = self:selectTarget(parent)
    if not target then
        return
    end
    self:rememberTarget(target)
    self.registeringWhirlwindAttack = true
    parent:PerformAttack(
        target,
        true,
        true,
        true,
        false,
        parent:IsRangedAttacker(),
        false,
        false
    )
    self.registeringWhirlwindAttack = false
end
function modifier_windrunner_whirlwind_custom.prototype.selectTarget(self, parent)
    local enemies = __TS__ArrayFilter(
        FindUnitsInRadius(
            parent:GetTeamNumber(),
            parent:GetAbsOrigin(),
            nil,
            parent:Script_GetAttackRange() + self.searchRadiusBonus,
            2,
            1 + 18,
            128 + 256,
            0,
            false
        ),
        function(____, enemy) return self:isValidTarget(enemy) end
    )
    local priorityTargets = __TS__ArrayFilter(
        enemies,
        function(____, enemy) return enemy:IsHero() or enemy:IsBoss() end
    )
    local targetPool = #priorityTargets > 0 and priorityTargets or enemies
    if #targetPool == 0 then
        return nil
    end
    local freshTargets = __TS__ArrayFilter(
        targetPool,
        function(____, enemy) return not self:wasRecentlyTargeted(enemy) end
    )
    local candidates = #freshTargets > 0 and freshTargets or targetPool
    return candidates[RandomInt(0, #candidates - 1) + 1]
end
function modifier_windrunner_whirlwind_custom.prototype.isValidTarget(self, target)
    return not target:IsNull() and target:IsAlive() and not target:IsBuilding() and not target:IsWard() and not target:IsInvulnerable()
end
function modifier_windrunner_whirlwind_custom.prototype.wasRecentlyTargeted(self, target)
    local targetIndex = target:entindex()
    for ____, recentTarget in ipairs(self.recentTargets) do
        if recentTarget == targetIndex then
            return true
        end
    end
    return false
end
function modifier_windrunner_whirlwind_custom.prototype.rememberTarget(self, target)
    local ____self_recentTargets_2 = self.recentTargets
    ____self_recentTargets_2[#____self_recentTargets_2 + 1] = target:entindex()
    while #self.recentTargets > self.repeatBlockCount do
        table.remove(self.recentTargets, 1)
    end
end
modifier_windrunner_whirlwind_custom = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/windrunner_whirlwind_custom")},
    modifier_windrunner_whirlwind_custom
)
____exports.modifier_windrunner_whirlwind_custom = modifier_windrunner_whirlwind_custom
return ____exports
