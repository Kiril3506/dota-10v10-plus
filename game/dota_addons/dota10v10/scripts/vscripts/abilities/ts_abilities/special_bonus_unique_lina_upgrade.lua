local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
--- 莉娜 神灭斩-觉醒：莉娜每次施放神灭斩，对目标额外造成等同大招当前伤害的纯粹伤害（吃技能增强）。
-- 用 FULLY_CAST 而非 ABILITY_START，确保前摇走完真正释放才结算，避免取消前摇白嫖。
____exports.SpecialBonusUniqueLinaUpgrade = __TS__Class()
local SpecialBonusUniqueLinaUpgrade = ____exports.SpecialBonusUniqueLinaUpgrade
SpecialBonusUniqueLinaUpgrade.name = "SpecialBonusUniqueLinaUpgrade"
__TS__ClassExtends(SpecialBonusUniqueLinaUpgrade, BaseAbility)
function SpecialBonusUniqueLinaUpgrade.prototype.GetIntrinsicModifierName(self)
    return "modifier_special_bonus_unique_lina_upgrade"
end
SpecialBonusUniqueLinaUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_lina_upgrade")},
    SpecialBonusUniqueLinaUpgrade
)
____exports.SpecialBonusUniqueLinaUpgrade = SpecialBonusUniqueLinaUpgrade
____exports.modifier_special_bonus_unique_lina_upgrade = __TS__Class()
local modifier_special_bonus_unique_lina_upgrade = ____exports.modifier_special_bonus_unique_lina_upgrade
modifier_special_bonus_unique_lina_upgrade.name = "modifier_special_bonus_unique_lina_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_lina_upgrade, BaseModifier)
function modifier_special_bonus_unique_lina_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_lina_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_lina_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_lina_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end
function modifier_special_bonus_unique_lina_upgrade.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    if event.unit ~= parent then
        return
    end
    local ability = event.ability
    if ability:GetAbilityName() ~= "lina_laguna_blade" then
        return
    end
    local target = ability:GetCursorTarget()
    if not target or target:IsNull() or not target:IsAlive() then
        return
    end
    if target:GetTeamNumber() == parent:GetTeamNumber() then
        return
    end
    local damage = ability:GetSpecialValueFor("damage")
    if damage <= 0 then
        return
    end
    ApplyDamage({
        victim = target,
        attacker = parent,
        damage = damage,
        damage_type = DAMAGE_TYPE_PURE,
        ability = ability
    })
end
modifier_special_bonus_unique_lina_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_lina_upgrade")},
    modifier_special_bonus_unique_lina_upgrade
)
____exports.modifier_special_bonus_unique_lina_upgrade = modifier_special_bonus_unique_lina_upgrade
return ____exports
