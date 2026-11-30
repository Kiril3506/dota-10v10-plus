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
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateStatusResistedDuration = ____damage_2Dcalculation.calculateStatusResistedDuration
local BLINK_ABILITY = "antimage_blink"
local MANA_BREAK_ABILITY = "antimage_mana_break"
local MANA_VOID_ABILITY = "antimage_mana_void"
local COUNTERSPELL_ABILITY = "antimage_counterspell"
local NATIVE_MANA_LOCK_MODIFIER = "modifier_antimage_empowered_mana_break_debuff"
--- 敌法师 法力禁域觉醒：闪烁压制附近敌人魔法，法力虚空对范围内英雄按各自缺失魔法结算。
____exports.SpecialBonusUniqueAntimageManaSuppressionAwaken = __TS__Class()
local SpecialBonusUniqueAntimageManaSuppressionAwaken = ____exports.SpecialBonusUniqueAntimageManaSuppressionAwaken
SpecialBonusUniqueAntimageManaSuppressionAwaken.name = "SpecialBonusUniqueAntimageManaSuppressionAwaken"
__TS__ClassExtends(SpecialBonusUniqueAntimageManaSuppressionAwaken, BaseAbility)
function SpecialBonusUniqueAntimageManaSuppressionAwaken.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_special_bonus_unique_antimage_mana_suppression_awaken.name
end
SpecialBonusUniqueAntimageManaSuppressionAwaken = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_antimage_mana_suppression_awaken")},
    SpecialBonusUniqueAntimageManaSuppressionAwaken
)
____exports.SpecialBonusUniqueAntimageManaSuppressionAwaken = SpecialBonusUniqueAntimageManaSuppressionAwaken
____exports.modifier_special_bonus_unique_antimage_mana_suppression_awaken = __TS__Class()
local modifier_special_bonus_unique_antimage_mana_suppression_awaken = ____exports.modifier_special_bonus_unique_antimage_mana_suppression_awaken
modifier_special_bonus_unique_antimage_mana_suppression_awaken.name = "modifier_special_bonus_unique_antimage_mana_suppression_awaken"
__TS__ClassExtends(modifier_special_bonus_unique_antimage_mana_suppression_awaken, BaseModifier)
function modifier_special_bonus_unique_antimage_mana_suppression_awaken.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_antimage_mana_suppression_awaken.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_antimage_mana_suppression_awaken.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_antimage_mana_suppression_awaken.prototype.GetTexture(self)
    return BLINK_ABILITY
end
function modifier_special_bonus_unique_antimage_mana_suppression_awaken.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end
function modifier_special_bonus_unique_antimage_mana_suppression_awaken.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    local antiMage = self:GetParent()
    if event.unit ~= antiMage then
        return
    end
    local abilityName = event.ability:GetAbilityName()
    if abilityName == BLINK_ABILITY then
        self:suppressMana(antiMage)
        self:castCounterspell(antiMage)
    elseif abilityName == MANA_VOID_ABILITY then
        self:topUpManaVoidDamage(antiMage, event.ability)
    end
end
function modifier_special_bonus_unique_antimage_mana_suppression_awaken.prototype.castCounterspell(self, antiMage)
    local counterspell = antiMage:FindAbilityByName(COUNTERSPELL_ABILITY)
    if counterspell == nil or counterspell:GetLevel() == 0 then
        return
    end
    if not counterspell:IsFullyCastable() then
        return
    end
    antiMage:CastAbilityNoTarget(
        counterspell,
        antiMage:GetPlayerOwnerID()
    )
end
function modifier_special_bonus_unique_antimage_mana_suppression_awaken.prototype.suppressMana(self, antiMage)
    local awaken = self:GetAbility()
    local manaBreak = antiMage:FindAbilityByName(MANA_BREAK_ABILITY)
    if awaken == nil or manaBreak == nil then
        return
    end
    local duration = awaken:GetSpecialValueFor("mana_lock_duration")
    local manaLossRatio = awaken:GetSpecialValueFor("current_mana_loss_pct") / 100
    local enemies = FindUnitsInRadius(
        antiMage:GetTeamNumber(),
        antiMage:GetAbsOrigin(),
        nil,
        awaken:GetSpecialValueFor("blink_radius"),
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    for ____, enemy in ipairs(enemies) do
        do
            if not enemy:IsRealHero() then
                goto __continue18
            end
            enemy:AddNewModifier(
                antiMage,
                manaBreak,
                NATIVE_MANA_LOCK_MODIFIER,
                {duration = calculateStatusResistedDuration(nil, duration, enemy)}
            )
            enemy:SetMana(enemy:GetMana() * (1 - manaLossRatio))
        end
        ::__continue18::
    end
end
function modifier_special_bonus_unique_antimage_mana_suppression_awaken.prototype.topUpManaVoidDamage(self, antiMage, manaVoid)
    local primaryTarget = manaVoid:GetCursorTarget()
    if primaryTarget == nil then
        return
    end
    local damagePerMana = manaVoid:GetSpecialValueFor("mana_void_damage_per_mana")
    local primaryMissingMana = primaryTarget:GetMaxMana() - primaryTarget:GetMana()
    local heroes = FindUnitsInRadius(
        antiMage:GetTeamNumber(),
        primaryTarget:GetAbsOrigin(),
        nil,
        manaVoid:GetSpecialValueFor("mana_void_aoe_radius"),
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    for ____, hero in ipairs(heroes) do
        do
            if not hero:IsRealHero() then
                goto __continue23
            end
            local extraMissingMana = hero:GetMaxMana() - hero:GetMana() - primaryMissingMana
            if extraMissingMana <= 0 then
                goto __continue23
            end
            ApplyDamage({
                victim = hero,
                attacker = antiMage,
                damage = extraMissingMana * damagePerMana,
                damage_type = manaVoid:GetAbilityDamageType(),
                ability = manaVoid
            })
        end
        ::__continue23::
    end
end
modifier_special_bonus_unique_antimage_mana_suppression_awaken = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_antimage_mana_suppression_awaken")},
    modifier_special_bonus_unique_antimage_mana_suppression_awaken
)
____exports.modifier_special_bonus_unique_antimage_mana_suppression_awaken = modifier_special_bonus_unique_antimage_mana_suppression_awaken
return ____exports
