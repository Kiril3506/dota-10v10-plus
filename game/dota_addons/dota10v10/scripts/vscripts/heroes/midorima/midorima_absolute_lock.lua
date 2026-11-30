LinkLuaModifier("modifier_midorima_absolute_lock_flow_debuff", "heroes/midorima/midorima_absolute_lock", LUA_MODIFIER_MOTION_NONE)

midorima_absolute_lock = class({})

local MARK_MODIFIER_NAME = "modifier_midorima_passive_mark"

function midorima_absolute_lock:Precache(ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_vengeful/vengeful_magic_missile.vpcf", ctx)
    PrecacheResource("particle", "particles/units/heroes/hero_vengeful/vengeful_magic_missile_impact.vpcf", ctx)
end

-- В Потоке кулдаун снижается на 3 секунды
function midorima_absolute_lock:GetCooldown(iLevel)
    local cd = self.BaseClass.GetCooldown(self, iLevel)
    local caster = self:GetCaster()
    if caster and caster:HasModifier("modifier_midorima_flow") then
        return math.max(0, cd - 3)
    end
    return cd
end

function midorima_absolute_lock:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    if not target then return end

    local speed = self:GetSpecialValueFor("projectile_speed")
    caster:EmitSound("Hero_Vengeful.MagicMissile")

    local projectile_info = {
        Target = target,
        Source = caster,
        Ability = self,
        EffectName = "particles/units/heroes/hero_vengeful/vengeful_magic_missile.vpcf",
        iMoveSpeed = speed,
        bDodgeable = true,
        bVisibleToEnemies = true,
        bProvidesVision = false,
        iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1
    }

    ProjectileManager:CreateTrackingProjectile(projectile_info)
end

function midorima_absolute_lock:OnProjectileHit(hTarget, vLocation)
    if not hTarget or hTarget:IsNull() or hTarget:IsInvulnerable() or hTarget:IsMagicImmune() then
        return true
    end

    if hTarget:TriggerSpellAbsorb(self) then
        return true
    end

    local caster = self:GetCaster()
    local is_flow = caster:HasModifier("modifier_midorima_flow")

    local base_damage = self:GetSpecialValueFor("damage")
    local stun_duration = self:GetSpecialValueFor("stun_duration")
    local bonus_damage = self:GetSpecialValueFor("bonus_damage")
    local bonus_stun = self:GetSpecialValueFor("bonus_stun")

    local is_marked = hTarget:HasModifier(MARK_MODIFIER_NAME)

    local final_damage = base_damage
    local final_stun = stun_duration

    -- В Потоке урон и стан по метке срабатывают ВСЕГДА
    if is_marked or is_flow then
        final_damage = final_damage + bonus_damage
        final_stun = final_stun + bonus_stun
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL, hTarget, final_damage, nil)
    end

    -- В Потоке стан дольше на 0.7 сек
    if is_flow then
        final_stun = final_stun + 0.7
    end

    -- Нанесение урона
    ApplyDamage({
        victim = hTarget,
        attacker = caster,
        damage = final_damage,
        damage_type = self:GetAbilityDamageType(),
        ability = self
    })

    local actual_stun = final_stun * (1 - hTarget:GetStatusResistance())

    -- Наложение оглушения
    hTarget:AddNewModifier(caster, self, "modifier_stunned", {
        duration = actual_stun
    })

    -- В Потоке: 40% замедление + 20% снижение маг. резиста на 2 секунды ПОСЛЕ стана
    if is_flow then
        hTarget:AddNewModifier(caster, self, "modifier_midorima_absolute_lock_flow_debuff", {
            duration = actual_stun + (2.0 * (1 - hTarget:GetStatusResistance())),
            delay = actual_stun
        })
    end

    hTarget:EmitSound("Hero_Vengeful.MagicMissileImpact")

    local hit_pfx = ParticleManager:CreateParticle(
        "particles/units/heroes/hero_vengeful/vengeful_magic_missile_impact.vpcf",
        PATTACH_ABSORIGIN_FOLLOW,
        hTarget
    )
    ParticleManager:ReleaseParticleIndex(hit_pfx)

    return true
end

--------------------------------------------------------------------------------
-- Дебафф после стана (Поток): 40% замедление + 20% снижение маг. резиста
--------------------------------------------------------------------------------
modifier_midorima_absolute_lock_flow_debuff = class({})

function modifier_midorima_absolute_lock_flow_debuff:IsHidden() return not self.is_active end
function modifier_midorima_absolute_lock_flow_debuff:IsDebuff() return true end
function modifier_midorima_absolute_lock_flow_debuff:IsPurgable() return true end

function modifier_midorima_absolute_lock_flow_debuff:OnCreated(params)
    if not IsServer() then return end
    self.delay = params.delay or 0
    self.is_active = false
    self:StartIntervalThink(self.delay)
end

function modifier_midorima_absolute_lock_flow_debuff:OnIntervalThink()
    self.is_active = true
    self:StartIntervalThink(-1)
end

function modifier_midorima_absolute_lock_flow_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_midorima_absolute_lock_flow_debuff:GetModifierMoveSpeedBonus_Percentage()
    if self.is_active then return -40 end
    return 0
end

function modifier_midorima_absolute_lock_flow_debuff:GetModifierMagicalResistanceBonus()
    if self.is_active then return -20 end
    return 0
end