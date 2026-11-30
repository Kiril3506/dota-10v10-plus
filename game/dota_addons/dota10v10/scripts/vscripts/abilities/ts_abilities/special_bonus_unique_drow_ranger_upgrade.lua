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
--- 卓尔游侠 裂影箭-觉醒：普攻有概率分裂出箭矢射向主目标周围的敌人，
-- 各造成本次攻击伤害的百分比并附带霜冻之箭减速。还原老版精准箭分裂手感。
____exports.SpecialBonusUniqueDrowRangerUpgrade = __TS__Class()
local SpecialBonusUniqueDrowRangerUpgrade = ____exports.SpecialBonusUniqueDrowRangerUpgrade
SpecialBonusUniqueDrowRangerUpgrade.name = "SpecialBonusUniqueDrowRangerUpgrade"
__TS__ClassExtends(SpecialBonusUniqueDrowRangerUpgrade, BaseAbility)
function SpecialBonusUniqueDrowRangerUpgrade.prototype.GetIntrinsicModifierName(self)
    return "modifier_special_bonus_unique_drow_ranger_upgrade"
end
SpecialBonusUniqueDrowRangerUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_drow_ranger_upgrade")},
    SpecialBonusUniqueDrowRangerUpgrade
)
____exports.SpecialBonusUniqueDrowRangerUpgrade = SpecialBonusUniqueDrowRangerUpgrade
____exports.modifier_special_bonus_unique_drow_ranger_upgrade = __TS__Class()
local modifier_special_bonus_unique_drow_ranger_upgrade = ____exports.modifier_special_bonus_unique_drow_ranger_upgrade
modifier_special_bonus_unique_drow_ranger_upgrade.name = "modifier_special_bonus_unique_drow_ranger_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_drow_ranger_upgrade, BaseModifier)
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ATTACK, MODIFIER_PROPERTY_TOOLTIP}
end
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.OnTooltip(self)
    local ____opt_0 = self:GetAbility()
    return ____opt_0 and ____opt_0:GetSpecialValueFor("splinter_chance") or 0
end
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.OnAttack(self, event)
    if not IsServer() then
        return
    end
    local attack = self:getSplinterAttack(event)
    if not attack then
        return
    end
    local parent = attack.parent
    local target = attack.target
    local ability = attack.ability
    local damage = attack.damage
    local fateRoulette = parent:FindModifierByName("modifier_ability_fate_roulette_counter")
    local fateEffect = fateRoulette and fateRoulette:GetInheritedRouletteEffect(event.record) or 0
    local fateAbility = parent:FindAbilityByName("ability_fate_roulette")
    local fateCriticalDamage = fateAbility and fateAbility:GetSpecialValueFor("critical_damage") or 0
    local frostArrows = parent:FindAbilityByName("drow_ranger_frost_arrows")
    local enemies = self:findSplinterTargets(parent, target, ability)
    self:fireSplinters(
        enemies,
        parent,
        target,
        ability,
        damage,
        frostArrows,
        fateRoulette,
        event.record,
        fateEffect,
        fateCriticalDamage
    )
end
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.getSplinterAttack(self, event)
    local parent = self:GetParent()
    if event.attacker ~= parent or parent:IsIllusion() then
        return nil
    end
    local target = event.target
    if not target or target:IsNull() or not target:IsAlive() then
        return nil
    end
    if target:GetTeamNumber() == parent:GetTeamNumber() then
        return nil
    end
    local ability = self:GetAbility()
    if not ability or ability:GetLevel() <= 0 then
        return nil
    end
    if not RollPseudoRandomPercentage(
        ability:GetSpecialValueFor("splinter_chance"),
        0,
        parent
    ) then
        return nil
    end
    local damage = parent:GetAverageTrueAttackDamage(target) * ability:GetSpecialValueFor("splinter_damage_pct") * 0.01
    if damage <= 0 then
        return nil
    end
    return {parent = parent, target = target, ability = ability, damage = damage}
end
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.findSplinterTargets(self, parent, target, ability)
    return FindUnitsInRadius(
        parent:GetTeamNumber(),
        target:GetAbsOrigin(),
        nil,
        ability:GetSpecialValueFor("splinter_radius"),
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_CLOSEST,
        false
    )
end
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.fireSplinters(self, enemies, parent, target, ability, damage, frostArrows, fateRoulette, attackRecord, fateEffect, fateCriticalDamage)
    local maxTargets = ability:GetSpecialValueFor("splinter_targets")
    local projectileSpeed = ability:GetSpecialValueFor("projectile_speed")
    local slowDuration = ability:GetSpecialValueFor("slow_duration")
    local hit = 0
    for ____, enemy in ipairs(enemies) do
        do
            if enemy == target or enemy:IsNull() or not enemy:IsAlive() then
                goto __continue20
            end
            self:fireSplinter(
                parent,
                ability,
                enemy,
                damage,
                projectileSpeed,
                slowDuration,
                frostArrows,
                fateRoulette,
                attackRecord,
                fateEffect,
                fateCriticalDamage
            )
            hit = hit + 1
            if hit >= maxTargets then
                break
            end
        end
        ::__continue20::
    end
end
function modifier_special_bonus_unique_drow_ranger_upgrade.prototype.fireSplinter(self, parent, ability, enemy, damage, projectileSpeed, slowDuration, frostArrows, fateRoulette, attackRecord, fateEffect, fateCriticalDamage)
    ProjectileManager:CreateTrackingProjectile({
        Target = enemy,
        Source = parent,
        Ability = ability,
        EffectName = "particles/units/heroes/hero_drow/drow_marksmanship_attack.vpcf",
        iMoveSpeed = projectileSpeed,
        bDodgeable = false
    })
    local inheritedDamage = fateEffect == 1 and fateCriticalDamage > 0 and damage * fateCriticalDamage * 0.01 or damage
    ApplyDamage({
        victim = enemy,
        attacker = parent,
        damage = inheritedDamage,
        damage_type = DAMAGE_TYPE_PHYSICAL,
        damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_IGNORES_BASE_PHYSICAL_ARMOR,
        ability = ability
    })
    if fateRoulette ~= nil then
        fateRoulette:PlayInheritedRouletteEffect(enemy, attackRecord)
    end
    if frostArrows and frostArrows:GetLevel() > 0 then
        enemy:AddNewModifier(parent, frostArrows, "modifier_drow_ranger_frost_arrows_slow", {duration = slowDuration})
    end
end
modifier_special_bonus_unique_drow_ranger_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_drow_ranger_upgrade")},
    modifier_special_bonus_unique_drow_ranger_upgrade
)
____exports.modifier_special_bonus_unique_drow_ranger_upgrade = modifier_special_bonus_unique_drow_ranger_upgrade
return ____exports
