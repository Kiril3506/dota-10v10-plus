local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local BaseAbility = ____dota_ts_adapter.BaseAbility
local BaseModifier = ____dota_ts_adapter.BaseModifier
local registerAbility = ____dota_ts_adapter.registerAbility
local registerModifier = ____dota_ts_adapter.registerModifier
local ____auto_2Dcast_2Dability = require("abilities.ts_abilities.shared.auto-cast-ability")
local findEnemiesInRange = ____auto_2Dcast_2Dability.findEnemiesInRange
local getFullCastRange = ____auto_2Dcast_2Dability.getFullCastRange
local NATIVE_SUNDER = "terrorblade_sunder"
local SUNDER_PARTICLE = "particles/units/heroes/hero_terrorblade/terrorblade_sunder.vpcf"
--- 恐怖利刃 魂断觉醒：原生魂断保留在原槽位，本技能只负责低血自动触发。
____exports.TerrorbladeSunderAwakenedStatus = __TS__Class()
local TerrorbladeSunderAwakenedStatus = ____exports.TerrorbladeSunderAwakenedStatus
TerrorbladeSunderAwakenedStatus.name = "TerrorbladeSunderAwakenedStatus"
__TS__ClassExtends(TerrorbladeSunderAwakenedStatus, BaseAbility)
function TerrorbladeSunderAwakenedStatus.prototype.GetIntrinsicModifierName(self)
    return ____exports.modifier_terrorblade_sunder_awakened_status.name
end
TerrorbladeSunderAwakenedStatus = __TS__DecorateLegacy(
    {registerAbility(nil, "terrorblade_sunder_awakened_status")},
    TerrorbladeSunderAwakenedStatus
)
____exports.TerrorbladeSunderAwakenedStatus = TerrorbladeSunderAwakenedStatus
____exports.modifier_terrorblade_sunder_awakened_status = __TS__Class()
local modifier_terrorblade_sunder_awakened_status = ____exports.modifier_terrorblade_sunder_awakened_status
modifier_terrorblade_sunder_awakened_status.name = "modifier_terrorblade_sunder_awakened_status"
__TS__ClassExtends(modifier_terrorblade_sunder_awakened_status, BaseModifier)
function modifier_terrorblade_sunder_awakened_status.prototype.IsHidden(self)
    return false
end
function modifier_terrorblade_sunder_awakened_status.prototype.IsPurgable(self)
    return false
end
function modifier_terrorblade_sunder_awakened_status.prototype.RemoveOnDeath(self)
    return false
end
function modifier_terrorblade_sunder_awakened_status.prototype.GetTexture(self)
    return "terrorblade_sunder"
end
function modifier_terrorblade_sunder_awakened_status.prototype.OnCreated(self)
    if not IsServer() then
        return
    end
    self:StartIntervalThink(0.3)
end
function modifier_terrorblade_sunder_awakened_status.prototype.OnIntervalThink(self)
    if not IsServer() then
        return
    end
    local caster = self:GetParent()
    if not caster:IsRealHero() or not caster:IsAlive() then
        return
    end
    local ability = self:GetAbility()
    if ability == nil then
        return
    end
    if caster:GetHealthPercent() >= ability:GetSpecialValueFor("auto_trigger_health_pct") then
        return
    end
    local sunder = caster:FindAbilityByName(NATIVE_SUNDER)
    if sunder == nil or sunder:GetLevel() <= 0 or not sunder:IsCooldownReady() or not sunder:IsOwnersManaEnough() then
        return
    end
    local target = self:findBestTarget(caster, sunder)
    if target == nil then
        return
    end
    self:swapHealth(caster, target, sunder)
    sunder:UseResources(true, false, false, true)
end
function modifier_terrorblade_sunder_awakened_status.prototype.swapHealth(self, caster, target, sunder)
    local minimumRatio = sunder:GetSpecialValueFor("hit_point_minimum_pct") / 100
    local casterRatio = math.max(
        caster:GetHealth() / caster:GetMaxHealth(),
        minimumRatio
    )
    local targetRatio = math.max(
        target:GetHealth() / target:GetMaxHealth(),
        minimumRatio
    )
    caster:SetHealth(math.max(
        1,
        caster:GetMaxHealth() * targetRatio
    ))
    if not target:IsDebuffImmune() then
        target:SetHealth(math.max(
            1,
            target:GetMaxHealth() * casterRatio
        ))
    end
    local particle = ParticleManager:CreateParticle(SUNDER_PARTICLE, PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:SetParticleControlEnt(
        particle,
        0,
        caster,
        PATTACH_POINT_FOLLOW,
        "attach_hitloc",
        caster:GetAbsOrigin(),
        true
    )
    ParticleManager:SetParticleControlEnt(
        particle,
        1,
        target,
        PATTACH_POINT_FOLLOW,
        "attach_hitloc",
        target:GetAbsOrigin(),
        true
    )
    ParticleManager:ReleaseParticleIndex(particle)
    caster:EmitSound("Hero_Terrorblade.Sunder.Cast")
    target:EmitSound("Hero_Terrorblade.Sunder.Target")
end
function modifier_terrorblade_sunder_awakened_status.prototype.findBestTarget(self, caster, sunder)
    local range = getFullCastRange(nil, caster, sunder)
    local enemies = __TS__ArrayFilter(
        findEnemiesInRange(
            nil,
            caster,
            range,
            1,
            16 + 8192
        ),
        function(____, unit) return unit:IsRealHero() and unit:IsAlive() end
    )
    local best
    local bestHealthPct = caster:GetHealthPercent()
    for ____, enemy in ipairs(enemies) do
        local healthPct = enemy:GetHealthPercent()
        if healthPct > bestHealthPct then
            bestHealthPct = healthPct
            best = enemy
        end
    end
    return best
end
modifier_terrorblade_sunder_awakened_status = __TS__DecorateLegacy(
    {registerModifier(nil, "abilities/ts_abilities/terrorblade_sunder_awakened_status")},
    modifier_terrorblade_sunder_awakened_status
)
____exports.modifier_terrorblade_sunder_awakened_status = modifier_terrorblade_sunder_awakened_status
return ____exports
