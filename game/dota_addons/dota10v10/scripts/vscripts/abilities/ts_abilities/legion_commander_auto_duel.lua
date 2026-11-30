local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____damage_2Dcalculation = require("utils.damage-calculation")
local calculateAttackDPS = ____damage_2Dcalculation.calculateAttackDPS
local calculateStatusResistedDuration = ____damage_2Dcalculation.calculateStatusResistedDuration
local ____awaken_2Dmagic_2Dimmunity = require("abilities.ts_abilities.shared.awaken-magic-immunity")
local applyAwakenMagicImmunity = ____awaken_2Dmagic_2Dimmunity.applyAwakenMagicImmunity
local ____auto_2Dcast_2Dability = require("abilities.ts_abilities.shared.auto-cast-ability")
local AutoCastAbility = ____auto_2Dcast_2Dability.AutoCastAbility
local breakSpellAbsorb = ____auto_2Dcast_2Dability.breakSpellAbsorb
local castImmediatelyOnTarget = ____auto_2Dcast_2Dability.castImmediatelyOnTarget
local findEnemiesInRange = ____auto_2Dcast_2Dability.findEnemiesInRange
local getFullCastRange = ____auto_2Dcast_2Dability.getFullCastRange
local modifier_autocast_think = ____auto_2Dcast_2Dability.modifier_autocast_think
local ____warlock_2Dawaken_2Dmath = require("abilities.ts_abilities.warlock-awaken-math")
local isWarlockInfernalUnitName = ____warlock_2Dawaken_2Dmath.isWarlockInfernalUnitName
local KILL_TIME_DUEL_DURATION_RATIO = 0.8
local LATE_GAME_LEVEL = 30
local KILL_TIME_DUEL_DURATION_RATIO_LATE = 1
local MIN_SURVIVING_HEALTH_RATIO = 0.3
local function canWinDuel(self, caster, target, duelDuration)
    local casterDPS = calculateAttackDPS(nil, caster, target)
    if casterDPS <= 0 then
        return false
    end
    local timeToKill = target:GetHealth() / casterDPS
    local effectiveDuration = calculateStatusResistedDuration(nil, duelDuration, target)
    local killTimeRatio = caster:GetLevel() >= LATE_GAME_LEVEL and KILL_TIME_DUEL_DURATION_RATIO_LATE or KILL_TIME_DUEL_DURATION_RATIO
    if timeToKill > effectiveDuration * killTimeRatio then
        return false
    end
    local targetDPS = calculateAttackDPS(nil, target, caster)
    local survivingHealth = caster:GetHealth() - targetDPS * timeToKill
    return survivingHealth >= caster:GetMaxHealth() * MIN_SURVIVING_HEALTH_RATIO
end
--- 军团指挥官 自动决斗-觉醒：复用决斗完成自动目标选择与施放。
____exports.LegionCommanderAutoDuel = __TS__Class()
local LegionCommanderAutoDuel = ____exports.LegionCommanderAutoDuel
LegionCommanderAutoDuel.name = "LegionCommanderAutoDuel"
__TS__ClassExtends(LegionCommanderAutoDuel, AutoCastAbility)
function LegionCommanderAutoDuel.prototype.GetIntrinsicModifierName(self)
    return "modifier_legion_commander_auto_duel_intrinsic"
end
function LegionCommanderAutoDuel.prototype.OnAutoCastThink(self, caster)
    local duel = caster:FindAbilityByName("legion_commander_duel")
    if not duel or not duel:IsFullyCastable() then
        return
    end
    if caster:GetHealthPercent() < MIN_SURVIVING_HEALTH_RATIO * 100 then
        return
    end
    local duration = duel:GetSpecialValueFor("duration")
    local bonusCastRange = self:GetSpecialValueFor("bonus_cast_range")
    local enemies = findEnemiesInRange(
        nil,
        caster,
        getFullCastRange(nil, caster, duel) + bonusCastRange,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_NOT_ILLUSIONS
    )
    local target = __TS__ArrayFind(
        enemies,
        function(____, enemy) return not enemy:IsIllusion() and not isWarlockInfernalUnitName(
            nil,
            enemy:GetUnitName()
        ) and canWinDuel(nil, caster, enemy, duration) end
    )
    if not target then
        return
    end
    breakSpellAbsorb(nil, target, duel)
    castImmediatelyOnTarget(nil, caster, duel, target)
end
LegionCommanderAutoDuel = __TS__DecorateLegacy(
    {registerAbility(nil, "legion_commander_auto_duel")},
    LegionCommanderAutoDuel
)
____exports.LegionCommanderAutoDuel = LegionCommanderAutoDuel
--- 自动决斗-觉醒的 intrinsic：继承共享的 autocast 思考，额外监听决斗（含手动施放）真正释放后追加真实 BKB。
____exports.modifier_legion_commander_auto_duel_intrinsic = __TS__Class()
local modifier_legion_commander_auto_duel_intrinsic = ____exports.modifier_legion_commander_auto_duel_intrinsic
modifier_legion_commander_auto_duel_intrinsic.name = "modifier_legion_commander_auto_duel_intrinsic"
__TS__ClassExtends(modifier_legion_commander_auto_duel_intrinsic, modifier_autocast_think)
function modifier_legion_commander_auto_duel_intrinsic.prototype.DeclareFunctions(self)
    return {MODIFIER_EVENT_ON_ABILITY_FULLY_CAST}
end
function modifier_legion_commander_auto_duel_intrinsic.prototype.OnAbilityFullyCast(self, event)
    if not IsServer() then
        return
    end
    local parent = self:GetParent()
    if event.unit ~= parent then
        return
    end
    if event.ability:GetAbilityName() ~= "legion_commander_duel" then
        return
    end
    local ability = self:GetAbility()
    if not ability then
        return
    end
    applyAwakenMagicImmunity(
        nil,
        parent,
        ability,
        event.ability:GetSpecialValueFor("duration")
    )
end
modifier_legion_commander_auto_duel_intrinsic = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/legion_commander_auto_duel")},
    modifier_legion_commander_auto_duel_intrinsic
)
____exports.modifier_legion_commander_auto_duel_intrinsic = modifier_legion_commander_auto_duel_intrinsic
return ____exports
