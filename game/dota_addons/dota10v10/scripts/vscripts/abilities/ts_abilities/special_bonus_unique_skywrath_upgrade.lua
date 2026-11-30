local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerAbility = ____dota_ts_adapter.registerAbility
local ____auto_2Dcast_2Dability = require("abilities.ts_abilities.shared.auto-cast-ability")
local AutoCastAbility = ____auto_2Dcast_2Dability.AutoCastAbility
local castImmediatelyOnTarget = ____auto_2Dcast_2Dability.castImmediatelyOnTarget
local findAutoCastTarget = ____auto_2Dcast_2Dability.findAutoCastTarget
local findEnemiesInRange = ____auto_2Dcast_2Dability.findEnemiesInRange
local getFullCastRange = ____auto_2Dcast_2Dability.getFullCastRange
local willReflect = ____auto_2Dcast_2Dability.willReflect
local SHARD_MODIFIER = "modifier_item_aghanims_shard"
--- 天怒法师 天裔之杖-觉醒：四个主动技能的自动施法开关。冷却缩减由觉醒一并发放的原版 skywrath_mage_staff_of_the_scion 提供。
____exports.SpecialBonusUniqueSkywrathUpgrade = __TS__Class()
local SpecialBonusUniqueSkywrathUpgrade = ____exports.SpecialBonusUniqueSkywrathUpgrade
SpecialBonusUniqueSkywrathUpgrade.name = "SpecialBonusUniqueSkywrathUpgrade"
__TS__ClassExtends(SpecialBonusUniqueSkywrathUpgrade, AutoCastAbility)
function SpecialBonusUniqueSkywrathUpgrade.prototype.OnAutoCastThink(self, caster)
    if self:castConcussiveShot(caster) then
        return
    end
    if self:castMysticFlare(caster) then
        return
    end
    if self:castAncientSeal(caster) then
        return
    end
    if self:castArcaneBolt(caster) then
        return
    end
end
function SpecialBonusUniqueSkywrathUpgrade.prototype.castAncientSeal(self, caster)
    local seal = caster:FindAbilityByName("skywrath_mage_ancient_seal")
    if not seal or not seal:IsFullyCastable() then
        return false
    end
    local target = unpack(__TS__ArrayFilter(
        findEnemiesInRange(
            nil,
            caster,
            getFullCastRange(nil, caster, seal),
            1
        ),
        function(____, enemy) return not willReflect(nil, enemy) end
    ))
    if target == nil then
        return false
    end
    castImmediatelyOnTarget(nil, caster, seal, target)
    return true
end
function SpecialBonusUniqueSkywrathUpgrade.prototype.castMysticFlare(self, caster)
    local flare = caster:FindAbilityByName("skywrath_mage_mystic_flare")
    if not flare or not flare:IsFullyCastable() then
        return false
    end
    local target = unpack(findEnemiesInRange(
        nil,
        caster,
        getFullCastRange(nil, caster, flare),
        DOTA_UNIT_TARGET_HERO
    ))
    if target == nil then
        return false
    end
    self:castAtPosition(
        caster,
        flare,
        target:GetAbsOrigin()
    )
    return true
end
function SpecialBonusUniqueSkywrathUpgrade.prototype.castArcaneBolt(self, caster)
    local bolt = caster:FindAbilityByName("skywrath_mage_arcane_bolt")
    if not bolt or not bolt:IsFullyCastable() then
        return false
    end
    local ____temp_0
    if bolt:GetSpecialValueFor("pierce_spell_immunity") > 0 then
        ____temp_0 = DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
    else
        ____temp_0 = DOTA_UNIT_TARGET_FLAG_NONE
    end
    local flags = ____temp_0
    local target = findAutoCastTarget(
        nil,
        caster,
        getFullCastRange(nil, caster, bolt),
        caster:HasModifier(SHARD_MODIFIER),
        flags,
        willReflect
    )
    if not target then
        return false
    end
    castImmediatelyOnTarget(nil, caster, bolt, target)
    return true
end
function SpecialBonusUniqueSkywrathUpgrade.prototype.castConcussiveShot(self, caster)
    local shot = caster:FindAbilityByName("skywrath_mage_concussive_shot")
    if not shot or not shot:IsFullyCastable() then
        return false
    end
    local launchRadius = shot:GetSpecialValueFor("launch_radius")
    local searchRange = shot:GetSpecialValueFor("launch_global") > 0 and FIND_UNITS_EVERYWHERE or (launchRadius > 0 and launchRadius or getFullCastRange(nil, caster, shot))
    if #findEnemiesInRange(nil, caster, searchRange, DOTA_UNIT_TARGET_HERO) == 0 then
        return false
    end
    caster:CastAbilityImmediately(
        shot,
        caster:GetPlayerOwnerID()
    )
    return true
end
function SpecialBonusUniqueSkywrathUpgrade.prototype.castAtPosition(self, caster, ability, position)
    caster:SetCursorPosition(position)
    caster:CastAbilityImmediately(
        ability,
        caster:GetPlayerOwnerID()
    )
end
SpecialBonusUniqueSkywrathUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_skywrath_upgrade")},
    SpecialBonusUniqueSkywrathUpgrade
)
____exports.SpecialBonusUniqueSkywrathUpgrade = SpecialBonusUniqueSkywrathUpgrade
return ____exports
