local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateStatusResistedDuration = ____damage_2Dcalculation.calculateStatusResistedDuration
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____lich_2Dawaken_2Dmath = require("abilities.ts_abilities.lich-awaken-math")
local calculateLichAwakenDamage = ____lich_2Dawaken_2Dmath.calculateLichAwakenDamage
local calculateLichAwakenDetonationDamage = ____lich_2Dawaken_2Dmath.calculateLichAwakenDetonationDamage
local isLichAwakenMarkTarget = ____lich_2Dawaken_2Dmath.isLichAwakenMarkTarget
local CHAIN_FROST = "lich_chain_frost"
local FROST_NOVA = "lich_frost_nova"
local ICE_SPIRE = "lich_ice_spire"
local AWAKEN_MODIFIER = "modifier_special_bonus_unique_lich_upgrade"
local MARK_MODIFIER = "modifier_special_bonus_unique_lich_upgrade_mark"
--- 巫妖觉醒：连环霜冻智力附伤、寒灾印记引爆，寒冰尖柱已解锁时自动施放。
____exports.SpecialBonusUniqueLichUpgrade = __TS__Class()
local SpecialBonusUniqueLichUpgrade = ____exports.SpecialBonusUniqueLichUpgrade
SpecialBonusUniqueLichUpgrade.name = "SpecialBonusUniqueLichUpgrade"
__TS__ClassExtends(SpecialBonusUniqueLichUpgrade, BaseAbility)
function SpecialBonusUniqueLichUpgrade.prototype.GetIntrinsicModifierName(self)
    return AWAKEN_MODIFIER
end
SpecialBonusUniqueLichUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_lich_upgrade")},
    SpecialBonusUniqueLichUpgrade
)
____exports.SpecialBonusUniqueLichUpgrade = SpecialBonusUniqueLichUpgrade
____exports.modifier_special_bonus_unique_lich_upgrade = __TS__Class()
local modifier_special_bonus_unique_lich_upgrade = ____exports.modifier_special_bonus_unique_lich_upgrade
modifier_special_bonus_unique_lich_upgrade.name = "modifier_special_bonus_unique_lich_upgrade"
__TS__ClassExtends(modifier_special_bonus_unique_lich_upgrade, BaseModifier)
function modifier_special_bonus_unique_lich_upgrade.prototype.____constructor(self, ...)
    BaseModifier.prototype.____constructor(self, ...)
    self.resolvingAwakenDamage = false
end
function modifier_special_bonus_unique_lich_upgrade.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_lich_upgrade.prototype.GetTexture(self)
    return CHAIN_FROST
end
function modifier_special_bonus_unique_lich_upgrade.prototype.IsPurgable(self)
    return false
end
function modifier_special_bonus_unique_lich_upgrade.prototype.RemoveOnDeath(self)
    return false
end
function modifier_special_bonus_unique_lich_upgrade.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end
function modifier_special_bonus_unique_lich_upgrade.prototype.OnTakeDamage(self, event)
    if not IsServer() or self.resolvingAwakenDamage then
        return
    end
    local lich = self:GetParent()
    local awaken = self:GetAbility()
    local target = event.unit
    local inflictor = event.inflictor
    if event.attacker ~= lich or not awaken or awaken:IsNull() or awaken:GetLevel() <= 0 or not awaken:IsActivated() or lich:PassivesDisabled() or not target or target:IsNull() or event.damage <= 0 or not inflictor or inflictor:IsNull() then
        return
    end
    local abilityName = inflictor:GetAbilityName()
    if abilityName == CHAIN_FROST then
        self:onChainFrostDamage(lich, awaken, inflictor, target)
    elseif abilityName == FROST_NOVA then
        self:onFrostNovaDamage(lich, awaken, target)
    end
end
function modifier_special_bonus_unique_lich_upgrade.prototype.onChainFrostDamage(self, lich, awaken, chainFrost, target)
    if not self:isValidDamageTarget(lich, target) then
        return
    end
    self:maybeAutoCastIceSpire(lich, chainFrost, target)
    local bonusDamage = calculateLichAwakenDamage(
        nil,
        lich:GetIntellect(false),
        awaken:GetSpecialValueFor("intelligence_damage_multiplier")
    )
    if bonusDamage > 0 then
        self.resolvingAwakenDamage = true
        ApplyDamage({
            victim = target,
            attacker = lich,
            damage = bonusDamage,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = awaken
        })
        self.resolvingAwakenDamage = false
    end
    if target:IsAlive() and isLichAwakenMarkTarget(
        nil,
        self:isRoshan(target),
        target:IsRealHero(),
        target:IsIllusion()
    ) then
        self:addMark(lich, awaken, target)
    end
end
function modifier_special_bonus_unique_lich_upgrade.prototype.onFrostNovaDamage(self, lich, awaken, target)
    if not self:isValidDamageTarget(lich, target) then
        return
    end
    local mark = target:FindModifierByNameAndCaster(MARK_MODIFIER, lich)
    if not mark or mark:IsNull() then
        return
    end
    local consumedStacks = mark:GetStackCount()
    if consumedStacks <= 0 then
        return
    end
    mark:Destroy()
    local damage = calculateLichAwakenDetonationDamage(
        nil,
        lich:GetIntellect(false),
        awaken:GetSpecialValueFor("nova_detonation_multiplier_per_stack"),
        consumedStacks
    )
    self:detonate(lich, awaken, target, damage)
end
function modifier_special_bonus_unique_lich_upgrade.prototype.addMark(self, lich, awaken, target)
    local duration = awaken:GetSpecialValueFor("mark_duration")
    local maxStacks = math.max(
        1,
        awaken:GetSpecialValueFor("mark_max_stacks")
    )
    local existing = target:FindModifierByNameAndCaster(MARK_MODIFIER, lich)
    local stacks = 1
    if existing and not existing:IsNull() then
        stacks = math.min(
            existing:GetStackCount() + 1,
            maxStacks
        )
        existing:SetStackCount(stacks)
        existing:SetDuration(duration, true)
    else
        local added = target:AddNewModifier(lich, awaken, MARK_MODIFIER, {duration = duration})
        if not added then
            return
        end
        added:SetStackCount(1)
    end
    if stacks < maxStacks then
        return
    end
    local mark = target:FindModifierByNameAndCaster(MARK_MODIFIER, lich)
    if mark and not mark:IsNull() then
        mark:Destroy()
    end
    local damage = calculateLichAwakenDetonationDamage(
        nil,
        lich:GetIntellect(false),
        awaken:GetSpecialValueFor("nova_detonation_multiplier_per_stack"),
        maxStacks
    )
    self:detonate(lich, awaken, target, damage)
end
function modifier_special_bonus_unique_lich_upgrade.prototype.detonate(self, lich, awaken, center, damage)
    if damage <= 0 then
        return
    end
    local radius = awaken:GetSpecialValueFor("detonation_radius")
    local freezeDuration = awaken:GetSpecialValueFor("freeze_duration")
    local enemies = FindUnitsInRadius(
        lich:GetTeamNumber(),
        center:GetAbsOrigin(),
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        bit.bor(DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_BASIC),
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    self.resolvingAwakenDamage = true
    for ____, enemy in ipairs(enemies) do
        do
            if not self:isValidDamageTarget(lich, enemy) then
                goto __continue29
            end
            ApplyDamage({
                victim = enemy,
                attacker = lich,
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = awaken
            })
            if not self:isRoshan(enemy) and enemy:IsAlive() and freezeDuration > 0 then
                enemy:AddNewModifier(
                    lich,
                    awaken,
                    "modifier_stunned",
                    {duration = calculateStatusResistedDuration(nil, freezeDuration, enemy)}
                )
            end
        end
        ::__continue29::
    end
    self.resolvingAwakenDamage = false
end
function modifier_special_bonus_unique_lich_upgrade.prototype.isRoshan(self, unit)
    return unit:GetUnitName() == "npc_dota_roshan"
end
function modifier_special_bonus_unique_lich_upgrade.prototype.isValidDamageTarget(self, lich, target)
    return target:GetTeamNumber() ~= lich:GetTeamNumber() and not target:IsBuilding() and not target:IsWard() and not target:IsOther() and not target:IsInvulnerable()
end
function modifier_special_bonus_unique_lich_upgrade.prototype.maybeAutoCastIceSpire(self, lich, chainFrost, target)
    local iceSpire = lich:FindAbilityByName(ICE_SPIRE)
    if not iceSpire or iceSpire:GetLevel() <= 0 or not iceSpire:IsFullyCastable() then
        return
    end
    local nearbyHeroes = __TS__ArrayFilter(
        FindUnitsInRadius(
            lich:GetTeamNumber(),
            target:GetAbsOrigin(),
            nil,
            chainFrost:GetSpecialValueFor("jump_range"),
            2,
            1,
            128 + 256,
            1,
            false
        ),
        function(____, enemy) return enemy:IsAlive() and enemy:IsRealHero() and not enemy:IsIllusion() end
    )
    if #nearbyHeroes ~= 1 then
        return
    end
    lich:SetCursorPosition(nearbyHeroes[1]:GetAbsOrigin())
    lich:CastAbilityImmediately(
        iceSpire,
        lich:GetPlayerOwnerID()
    )
end
modifier_special_bonus_unique_lich_upgrade = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_lich_upgrade")},
    modifier_special_bonus_unique_lich_upgrade
)
____exports.modifier_special_bonus_unique_lich_upgrade = modifier_special_bonus_unique_lich_upgrade
____exports.modifier_special_bonus_unique_lich_upgrade_mark = __TS__Class()
local modifier_special_bonus_unique_lich_upgrade_mark = ____exports.modifier_special_bonus_unique_lich_upgrade_mark
modifier_special_bonus_unique_lich_upgrade_mark.name = "modifier_special_bonus_unique_lich_upgrade_mark"
__TS__ClassExtends(modifier_special_bonus_unique_lich_upgrade_mark, BaseModifier)
function modifier_special_bonus_unique_lich_upgrade_mark.prototype.IsHidden(self)
    return false
end
function modifier_special_bonus_unique_lich_upgrade_mark.prototype.IsDebuff(self)
    return true
end
function modifier_special_bonus_unique_lich_upgrade_mark.prototype.IsPurgable(self)
    return true
end
function modifier_special_bonus_unique_lich_upgrade_mark.prototype.GetAttributes(self)
    return MODIFIER_ATTRIBUTE_MULTIPLE
end
function modifier_special_bonus_unique_lich_upgrade_mark.prototype.GetTexture(self)
    return "lich_chain_frost"
end
modifier_special_bonus_unique_lich_upgrade_mark = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/special_bonus_unique_lich_upgrade")},
    modifier_special_bonus_unique_lich_upgrade_mark
)
____exports.modifier_special_bonus_unique_lich_upgrade_mark = modifier_special_bonus_unique_lich_upgrade_mark
return ____exports
