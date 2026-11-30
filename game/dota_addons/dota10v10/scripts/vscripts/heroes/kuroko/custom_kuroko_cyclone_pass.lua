custom_kuroko_cyclone_pass = class({})

LinkLuaModifier("modifier_custom_kuroko_cyclone_pass_air", "heroes/kuroko/custom_kuroko_cyclone_pass", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_custom_kuroko_cyclone_pass_slow", "heroes/kuroko/custom_kuroko_cyclone_pass", LUA_MODIFIER_MOTION_NONE)

function custom_kuroko_cyclone_pass:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

function custom_kuroko_cyclone_pass:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local target_point = self:GetCursorPosition()
    local radius = self:GetSpecialValueFor("radius")
    local air_duration = self:GetSpecialValueFor("air_duration")

    caster:EmitSound("Hero_Brewmaster.Storm.Cyclone")
    
    -- Партикл Земли
    local pfx_ground = ParticleManager:CreateParticle("particles/units/heroes/hero_invoker/invoker_tornado_ground.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx_ground, 0, target_point)
    ParticleManager:SetParticleControl(pfx_ground, 1, Vector(radius, 0, 0))
    ParticleManager:DestroyParticle(pfx_ground, false)
    ParticleManager:ReleaseParticleIndex(pfx_ground)

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        target_point,
        nil,
        radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        if enemy and not enemy:IsMagicImmune() then
            enemy:AddNewModifier(caster, self, "modifier_custom_kuroko_cyclone_pass_air", { duration = air_duration })
        end
    end
end

--------------------------------------------------------------------------------
-- Модификатор подброса в воздух (Cyclone)
--------------------------------------------------------------------------------
modifier_custom_kuroko_cyclone_pass_air = class({})

function modifier_custom_kuroko_cyclone_pass_air:IsHidden() return false end
function modifier_custom_kuroko_cyclone_pass_air:IsDebuff() return true end
function modifier_custom_kuroko_cyclone_pass_air:IsPurgable() return true end

function modifier_custom_kuroko_cyclone_pass_air:OnCreated()
    if not IsServer() then return end

    self.height = 350
    self.duration = self:GetDuration()
    self.time_elapsed = 0

    self:GetParent():EmitSound("Buff.Cyclone")

    -- Партикл Циклона
    self.pfx = ParticleManager:CreateParticle("particles/items_fx/cyclone.vpcf", PATTACH_CUSTOMORIGIN, self:GetParent())
    ParticleManager:SetParticleControlEnt(self.pfx, 0, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, nil, self:GetParent():GetAbsOrigin(), true)
    
    self:StartIntervalThink(0.03)
end

function modifier_custom_kuroko_cyclone_pass_air:OnIntervalThink()
    if not IsServer() then return end

    local parent = self:GetParent()
    self.time_elapsed = self.time_elapsed + 0.03

    local progress = self.time_elapsed / self.duration
    local current_height = math.sin(progress * math.pi) * self.height

    local pos = parent:GetAbsOrigin()
    pos.z = GetGroundHeight(pos, parent) + current_height
    parent:SetAbsOrigin(pos)

    parent:SetForwardVector(RotatePosition(Vector(0,0,0), QAngle(0, 30, 0), parent:GetForwardVector()))
end

function modifier_custom_kuroko_cyclone_pass_air:OnDestroy()
    if not IsServer() then return end

    local parent = self:GetParent()
    local caster = self:GetCaster()
    local ability = self:GetAbility()

    -- Возвращаем на землю
    local pos = parent:GetAbsOrigin()
    pos.z = GetGroundHeight(pos, parent)
    parent:SetAbsOrigin(pos)

    -- Удаление эффекта (true = мгновенно без зависания ghost-моделей)
    if self.pfx then
        ParticleManager:DestroyParticle(self.pfx, true)
        ParticleManager:ReleaseParticleIndex(self.pfx)
        self.pfx = nil
    end

    parent:StopSound("Buff.Cyclone")

    if not ability or ability:IsNull() then return end

    -- Урон при падении
    local damage = ability:GetSpecialValueFor("damage")
    ApplyDamage({
        victim = parent,
        attacker = caster,
        damage = damage,
        damage_type = ability:GetAbilityDamageType(),
        ability = ability
    })

    -- Накладываем замедление
    local slow_duration = ability:GetSpecialValueFor("slow_duration")
    parent:AddNewModifier(caster, ability, "modifier_custom_kuroko_cyclone_pass_slow", { duration = slow_duration })

    parent:EmitSound("Hero_Invoker.Tornado.Target")
end

function modifier_custom_kuroko_cyclone_pass_air:CheckState()
    return {
        [MODIFIER_STATE_DISARMED] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_SILENCED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
    }
end

--------------------------------------------------------------------------------
-- Модификатор замедления при приземлении
--------------------------------------------------------------------------------
modifier_custom_kuroko_cyclone_pass_slow = class({})

function modifier_custom_kuroko_cyclone_pass_slow:IsHidden() return false end
function modifier_custom_kuroko_cyclone_pass_slow:IsDebuff() return true end
function modifier_custom_kuroko_cyclone_pass_slow:IsPurgable() return true end

function modifier_custom_kuroko_cyclone_pass_slow:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_custom_kuroko_cyclone_pass_slow:GetModifierMoveSpeedBonus_Percentage()
    if self:GetAbility() then
        return self:GetAbility():GetSpecialValueFor("slow_pct")
    end
    return -30
end