--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 判断目标是否可以触发吸血效果
local function canLifestealFromTarget(self, target, isAttack)
    if not target then
        return false
    end
    if target:IsBuilding() then
        return false
    end
    if not isAttack and target:IsIllusion() then
        return false
    end
    if target:IsInvulnerable() then
        return false
    end
    if target:IsOther() then
        return false
    end
    if target:IsWard() then
        return false
    end
    if target:IsCourier() then
        return false
    end
    return true
end
--- 判断伤害是否可以触发吸血效果
-- 
-- @param damageEvent 伤害事件
-- @param isAttack 是否是攻击
-- @returns 是否可以触发吸血效果
local function canLifestealFromDamage(self, damageEvent, isAttack)
    if bit.band(damageEvent.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) == DOTA_DAMAGE_FLAG_REFLECTION then
        return false
    end
    if bit.band(damageEvent.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) == DOTA_DAMAGE_FLAG_HPLOSS then
        return false
    end
    if bit.band(damageEvent.damage_flags, DOTA_DAMAGE_FLAG_SECONDARY_PROJECTILE_ATTACK) == DOTA_DAMAGE_FLAG_SECONDARY_PROJECTILE_ATTACK then
        return false
    end
    if not isAttack then
        if bit.band(damageEvent.damage_flags, DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION) == DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION then
            return false
        end
    end
    return true
end
--- 计算实际吸血量
local function calculateLifesteal(self, damage, lifeStealPercent, isHeroTarget, isSpellLifesteal)
    local finalLifesteal = damage * (lifeStealPercent / 100)
    if not isHeroTarget then
        finalLifesteal = finalLifesteal * (isSpellLifesteal and 0.2 or 0.6)
    end
    return finalLifesteal
end
--- 应用吸血效果和特效
local function applyLifesteal(self, owner, heal, ability, isSpellLifesteal)
    if heal <= 0 then
        return
    end
    owner:HealWithParams(
        heal,
        ability or ({}),
        true,
        true,
        owner,
        isSpellLifesteal
    )
    local particleId = ParticleManager:CreateParticle(isSpellLifesteal and "particles/items3_fx/octarine_core_lifesteal.vpcf" or "particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, owner)
    ParticleManager:ReleaseParticleIndex(particleId)
end
--- 处理攻击吸血
local function handleAttackLifesteal(self, event, lifeStealPercent, owner)
    local attacker = event.attacker
    if attacker ~= owner then
        return
    end
    local ability = event.inflictor
    if event.inflictor then
        return
    end
    if event.damage_type ~= DAMAGE_TYPE_PHYSICAL then
        return
    end
    local target = event.unit
    if target:GetTeam() == owner:GetTeam() then
        return
    end
    if not canLifestealFromDamage(nil, event, true) then
        return
    end
    if not canLifestealFromTarget(nil, target, true) then
        return
    end
    local heal = calculateLifesteal(
        nil,
        event.damage,
        lifeStealPercent,
        target:IsHero(),
        false
    )
    applyLifesteal(
        nil,
        owner,
        heal,
        ability,
        false
    )
end
--- 处理技能吸血
local function handleSpellLifesteal(self, event, lifeStealPercent, owner)
    local attacker = event.attacker
    if attacker ~= owner then
        return
    end
    if event.damage_type == DAMAGE_TYPE_PURE then
        return
    end
    local ability = event.inflictor
    if not ability and event.damage_type == DAMAGE_TYPE_PHYSICAL then
        return
    end
    local target = event.unit
    if target:GetTeam() == owner:GetTeam() then
        return
    end
    if not canLifestealFromDamage(nil, event, false) then
        return
    end
    if not canLifestealFromTarget(nil, target, false) then
        return
    end
    local heal = calculateLifesteal(
        nil,
        event.damage,
        lifeStealPercent,
        target:IsHero(),
        true
    )
    applyLifesteal(
        nil,
        owner,
        heal,
        ability,
        true
    )
end
_G.TsLifeStealOnAttackLanded = function(____, event, lifeStealPercent, owner)
    handleAttackLifesteal(nil, event, lifeStealPercent, owner)
end
_G.TsSpellLifeSteal = function(____, event, lifeStealPercent, owner)
    handleSpellLifesteal(nil, event, lifeStealPercent, owner)
end
return ____exports
