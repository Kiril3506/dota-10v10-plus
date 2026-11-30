murasakibara_power_dash = class({})

function murasakibara_power_dash:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()
    local direction = (target_pos - caster:GetAbsOrigin()):Normalized()
    local distance = 600
    local speed = 1600
    local radius = 250

    -- Урон зависит от макс. HP (например, 15%)
    local hp_damage_pct = self:GetSpecialValueFor("hp_damage_pct") or 15

    local projectile = {
        Ability = self,
        EffectName = "particles/units/heroes/hero_spirit_breaker/spirit_breaker_charge_target.vpcf",
        vSpawnOrigin = caster:GetAbsOrigin(),
        fDistance = distance,
        fStartRadius = radius,
        fEndRadius = radius,
        Source = caster,
        iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
        iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        vVelocity = direction * speed,
    }
    
    ProjectileManager:CreateLinearProjectile(projectile)
    caster:EmitSound("Hero_Spirit_Breaker.Charge")
end

function murasakibara_power_dash:OnProjectileHit(target, location)
    if target then
        local caster = self:GetCaster()
        local damage_val = caster:GetMaxHealth() * (self:GetSpecialValueFor("hp_damage_pct") / 100)

        ApplyDamage({
            victim = target,
            attacker = caster,
            damage = damage_val,
            damage_type = DAMAGE_TYPE_MAGICAL,
            ability = self
        })

        -- Расталкивание (Knockback)
        local knockback = {
            center_x = location.x,
            center_y = location.y,
            center_z = location.z,
            duration = 0.4,
            knockback_duration = 0.4,
            knockback_distance = 200,
            knockback_height = 70
        }
        target:AddNewModifier(caster, self, "modifier_knockback", knockback)
    end
    return false
end