local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local __TS__Delete = ____lualib.__TS__Delete
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local registerAbility = ____dota_ts_adapter.registerAbility
local ____lich_2Dchain_2Dfrost_2Dtargeting = require("abilities.ts_abilities.lich-chain-frost-targeting")
local selectChainFrostNextTarget = ____lich_2Dchain_2Dfrost_2Dtargeting.selectChainFrostNextTarget
local ICE_SPIRE_UNIT = "npc_dota_lich_ice_spire"
local CHAIN_FROST_PROJECTILE = "particles/units/heroes/hero_lich/lich_chain_frost.vpcf"
local CHAIN_FROST_SLOW = "modifier_lich_chainfrost_slow"
local CHAIN_FROST_FROSTBOUND = "modifier_lich_chainfrost_frostbound"
function ____exports.createLichChainFrostState(self, baseDamage, jumps)
    return {damage = baseDamage, remainingJumps = jumps}
end
function ____exports.advanceLichChainFrostState(self, state, bonusDamage, killBonus)
    return {damage = state.damage + bonusDamage, remainingJumps = state.remainingJumps - 1 + killBonus}
end
function ____exports.isLichIceSpire(self, unitName)
    return unitName == ICE_SPIRE_UNIT
end
--- 觉醒连环霜冻：自行控制下一跳，确保英雄和寒冰尖柱优先级不被普通单位抢占。
____exports.LichChainFrostAwakened = __TS__Class()
local LichChainFrostAwakened = ____exports.LichChainFrostAwakened
LichChainFrostAwakened.name = "LichChainFrostAwakened"
__TS__ClassExtends(LichChainFrostAwakened, BaseAbility)
function LichChainFrostAwakened.prototype.____constructor(self, ...)
    BaseAbility.prototype.____constructor(self, ...)
    self.nextCastId = 1
    self.castStates = {}
end
function LichChainFrostAwakened.prototype.OnSpellStart(self)
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if not target or target:IsNull() or target:TriggerSpellAbsorb(self) then
        return
    end
    local castId = self.nextCastId
    self.nextCastId = self.nextCastId + 1
    self.castStates[castId] = ____exports.createLichChainFrostState(
        nil,
        self:GetSpecialValueFor("damage"),
        self:GetSpecialValueFor("jumps")
    )
    caster:EmitSound("Hero_Lich.ChainFrost")
    self:fireProjectile(
        caster,
        target,
        self:GetSpecialValueFor("initial_projectile_speed"),
        castId
    )
end
function LichChainFrostAwakened.prototype.OnProjectileHit_ExtraData(self, target, _location, extraData)
    local castId = extraData.castId
    local state = self.castStates[castId]
    if not state then
        return true
    end
    if not target or target:IsNull() or not target:IsAlive() then
        self:clearCast(castId)
        return true
    end
    local caster = self:GetCaster()
    local hitIceSpire = ____exports.isLichIceSpire(
        nil,
        target:GetUnitName()
    )
    local killBonus = 0
    if not hitIceSpire then
        self:applyHit(caster, target, state.damage)
        if not target:IsAlive() then
            killBonus = target:IsRealHero() and not target:IsIllusion() and self:GetSpecialValueFor("bonus_jumps_per_hero_killed") or self:GetSpecialValueFor("bonus_jumps_per_creep_killed")
        end
    end
    local nextState = ____exports.advanceLichChainFrostState(
        nil,
        state,
        self:GetSpecialValueFor("bonus_jump_damage"),
        killBonus
    )
    if nextState.remainingJumps < 0 then
        self:clearFrostbound(caster, target)
        self:clearCast(castId)
        return true
    end
    local nextTarget = self:findNextTarget(caster, target)
    if not nextTarget then
        self:clearCast(castId)
        return true
    end
    self.castStates[castId] = nextState
    self:fireProjectile(
        target,
        nextTarget,
        self:GetSpecialValueFor("projectile_speed"),
        castId
    )
    return true
end
function LichChainFrostAwakened.prototype.applyHit(self, caster, target, damage)
    self:refreshOrAddModifier(
        caster,
        target,
        CHAIN_FROST_SLOW,
        self:GetSpecialValueFor("slow_duration")
    )
    self:refreshOrAddModifier(
        caster,
        target,
        CHAIN_FROST_FROSTBOUND,
        self:GetSpecialValueFor("frostbound_duration")
    )
    ApplyDamage({
        victim = target,
        attacker = caster,
        damage = damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self
    })
end
function LichChainFrostAwakened.prototype.refreshOrAddModifier(self, caster, target, modifierName, duration)
    local existing = target:FindModifierByNameAndCaster(modifierName, caster)
    if existing and not existing:IsNull() then
        existing:SetDuration(duration, true)
        return
    end
    target:AddNewModifier(caster, self, modifierName, {duration = duration})
end
function LichChainFrostAwakened.prototype.findNextTarget(self, caster, current)
    local candidates = self:collectCandidates(caster, current)
    local selected = selectChainFrostNextTarget(nil, candidates)
    return selected and selected.unit
end
function LichChainFrostAwakened.prototype.collectCandidates(self, caster, current)
    local jumpRange = self:GetSpecialValueFor("jump_range")
    local units = {}
    for ____, enemy in ipairs(FindUnitsInRadius(
        caster:GetTeamNumber(),
        current:GetAbsOrigin(),
        nil,
        jumpRange,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_CLOSEST,
        false
    )) do
        self:addUniqueUnit(units, enemy)
    end
    for ____, ally in ipairs(FindUnitsInRadius(
        caster:GetTeamNumber(),
        current:GetAbsOrigin(),
        nil,
        jumpRange,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_ALL,
        DOTA_UNIT_TARGET_FLAG_INVULNERABLE,
        FIND_CLOSEST,
        false
    )) do
        if ____exports.isLichIceSpire(
            nil,
            ally:GetUnitName()
        ) then
            self:addUniqueUnit(units, ally)
        end
    end
    self:addUniqueUnit(units, current)
    return __TS__ArrayMap(
        units,
        function(____, unit)
            local iceSpire = ____exports.isLichIceSpire(
                nil,
                unit:GetUnitName()
            )
            local illusion = unit:IsIllusion()
            local realHero = unit:IsRealHero() and not illusion
            return {
                id = unit:entindex(),
                distance = current:GetRangeToUnit(unit),
                current = unit == current,
                valid = not unit:IsNull() and unit:IsAlive(),
                realHero = realHero,
                illusion = illusion,
                iceSpire = iceSpire,
                ordinary = not realHero and not iceSpire,
                unit = unit
            }
        end
    )
end
function LichChainFrostAwakened.prototype.addUniqueUnit(self, units, unit)
    if not __TS__ArrayIncludes(units, unit) then
        units[#units + 1] = unit
    end
end
function LichChainFrostAwakened.prototype.fireProjectile(self, source, target, speed, castId)
    ProjectileManager:CreateTrackingProjectile({
        Target = target,
        Source = source,
        Ability = self,
        EffectName = CHAIN_FROST_PROJECTILE,
        iMoveSpeed = speed,
        bDodgeable = true,
        bProvidesVision = true,
        iVisionRadius = 100,
        iVisionTeamNumber = self:GetCaster():GetTeamNumber(),
        ExtraData = {castId = castId}
    })
end
function LichChainFrostAwakened.prototype.clearFrostbound(self, caster, target)
    target:RemoveModifierByNameAndCaster(CHAIN_FROST_FROSTBOUND, caster)
end
function LichChainFrostAwakened.prototype.clearCast(self, castId)
    __TS__Delete(self.castStates, castId)
end
LichChainFrostAwakened = __TS__DecorateLegacy(
    {registerAbility(nil, "lich_chain_frost_awakened")},
    LichChainFrostAwakened
)
____exports.LichChainFrostAwakened = LichChainFrostAwakened
return ____exports
