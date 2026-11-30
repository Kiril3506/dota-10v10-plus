kise_perfect_steal = class({})

LinkLuaModifier("modifier_kise_perfect_steal_dash", "heroes/kise/kise_perfect_steal", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_kise_perfect_steal_debuff", "heroes/kise/kise_perfect_steal", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kise_perfect_steal_buff", "heroes/kise/kise_perfect_steal", LUA_MODIFIER_MOTION_NONE)

function kise_perfect_steal:OnSpellStart()
    local caster = self:GetCaster()
    local point = self:GetCursorPosition()
    
    local direction = (point - caster:GetAbsOrigin()):Normalized()
    direction.z = 0

    caster:EmitSound("Hero_VoidSpirit.AstralStep.Start")

    -- Добавляем горизонтальное перемещение
    caster:AddNewModifier(caster, self, "modifier_kise_perfect_steal_dash", {
        dir_x = direction.x,
        dir_y = direction.y,
        dir_z = direction.z
    })
end

function kise_perfect_steal:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(2, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР РЫВКА
--------------------------------------------------------------------------------
modifier_kise_perfect_steal_dash = class({})

function modifier_kise_perfect_steal_dash:IsHidden() return true end
function modifier_kise_perfect_steal_dash:IsPurgable() return false end

function modifier_kise_perfect_steal_dash:OnCreated(kv)
    if not IsServer() then return end

    self.caster = self:GetCaster()
    self.ability = self:GetAbility()
    
    self.direction = Vector(kv.dir_x, kv.dir_y, kv.dir_z)
    self.speed = self.ability:GetSpecialValueFor("dash_speed")
    self.distance = self.ability:GetSpecialValueFor("dash_distance")
    self.radius = self.ability:GetSpecialValueFor("hit_radius")
    
    self.traveled_distance = 0
    self.hit_target = false

    if not self:ApplyHorizontalMotionController() then
        self:Destroy()
    end
end

function modifier_kise_perfect_steal_dash:OnDestroy()
    if not IsServer() then return end
    self.caster:RemoveHorizontalMotionController()
    FindClearSpaceForUnit(self.caster, self.caster:GetAbsOrigin(), true)
end

function modifier_kise_perfect_steal_dash:UpdateHorizontalMotion(me, dt)
    if not IsServer() then return end

    local current_pos = me:GetAbsOrigin()
    local step = self.direction * self.speed * dt
    local next_pos = current_pos + step

    me:SetAbsOrigin(next_pos)
    self.traveled_distance = self.traveled_distance + step:Length2D()

    -- Поиск первой жертвы на пути
    local enemies = FindUnitsInRadius(
        me:GetTeamNumber(),
        next_pos,
        nil,
        self.radius,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_CLOSEST,
        false
    )

    for _, enemy in pairs(enemies) do
        if not enemy:IsMagicImmune() then
            self:ApplyImpact(enemy)
            self.hit_target = true
            break
        end
    end

    -- Завершаем рывок, если кого-то задели или пролетели всю дистанцию
    if self.hit_target or self.traveled_distance >= self.distance then
        self:Destroy()
    end
end

function modifier_kise_perfect_steal_dash:ApplyImpact(target)
    local damage = self.ability:GetSpecialValueFor("damage")
    local disarm_dur = self.ability:GetSpecialValueFor("disarm_duration")
    local steal_dur = self.ability:GetSpecialValueFor("steal_duration")
    local ministun_dur = self.ability:GetSpecialValueFor("ministun_duration")

    -- Сбивание каста (микро-оглушение)
    target:AddNewModifier(self.caster, self.ability, "modifier_stunned", { duration = ministun_dur })

    -- Нанесение урона
    ApplyDamage({
        victim = target,
        attacker = self.caster,
        damage = damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        ability = self.ability
    })

    -- Наложение дебаффа и баффа
    target:AddNewModifier(self.caster, self.ability, "modifier_kise_perfect_steal_debuff", { duration = disarm_dur })
    self.caster:AddNewModifier(self.caster, self.ability, "modifier_kise_perfect_steal_buff", { duration = steal_dur })

    target:EmitSound("Hero_VoidSpirit.AstralStep.Impact")
    
    local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_void_spirit/astral_step/void_spirit_astral_step_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
    ParticleManager:ReleaseParticleIndex(pfx)
end

function modifier_kise_perfect_steal_dash:OnHorizontalMotionInterrupted()
    self:Destroy()
end

--------------------------------------------------------------------------------
-- ДЕБАФФ (Безоружие и замедление скорости)
--------------------------------------------------------------------------------
modifier_kise_perfect_steal_debuff = class({})

function modifier_kise_perfect_steal_debuff:IsHidden() return false end
function modifier_kise_perfect_steal_debuff:IsDebuff() return true end
function modifier_kise_perfect_steal_debuff:IsPurgable() return true end

function modifier_kise_perfect_steal_debuff:CheckState()
    return {
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_kise_perfect_steal_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_kise_perfect_steal_debuff:GetModifierMoveSpeedBonus_Percentage()
    if self:GetAbility() then
        return -self:GetAbility():GetSpecialValueFor("ms_steal_pct")
    end
    return 0
end

--------------------------------------------------------------------------------
-- БАФФ (Кража скорости для Кисе)
--------------------------------------------------------------------------------
modifier_kise_perfect_steal_buff = class({})

function modifier_kise_perfect_steal_buff:IsHidden() return false end
function modifier_kise_perfect_steal_buff:IsDebuff() return false end
function modifier_kise_perfect_steal_buff:IsPurgable() return true end

function modifier_kise_perfect_steal_buff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
    }
end

function modifier_kise_perfect_steal_buff:GetModifierMoveSpeedBonus_Percentage()
    if self:GetAbility() then
        return self:GetAbility():GetSpecialValueFor("ms_steal_pct")
    end
    return 0
end