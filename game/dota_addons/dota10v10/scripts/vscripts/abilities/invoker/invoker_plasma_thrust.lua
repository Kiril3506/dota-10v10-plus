invoker_plasma_thrust = class({})

LinkLuaModifier("modifier_invoker_plasma_thrust_dash", "abilities/invoker/invoker_plasma_thrust", LUA_MODIFIER_MOTION_HORIZONTAL)
LinkLuaModifier("modifier_invoker_plasma_thrust_disarm", "abilities/invoker/invoker_plasma_thrust", LUA_MODIFIER_MOTION_NONE)

function invoker_plasma_thrust:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()
    
    local wex = caster:FindAbilityByName("invoker_wex_lua")
    local quas = caster:FindAbilityByName("invoker_quas_lua")
    local exort = caster:FindAbilityByName("invoker_exort_lua")
    local wex_level = wex and wex:GetLevel() or 1
    local quas_level = quas and quas:GetLevel() or 1
    local exort_level = exort and exort:GetLevel() or 1
    
    local wex_ability = caster:FindAbilityByName("invoker_wex")
    if wex_ability and wex_ability:GetLevel() > 0 then wex_level = wex_ability:GetLevel() end
    
    local exort_ability = caster:FindAbilityByName("invoker_exort")
    if exort_ability and exort_ability:GetLevel() > 0 then exort_level = exort_ability:GetLevel() end

    -- Считываем параметры
    local dash_range = self:GetLevelSpecialValueFor("dash_range", wex_level - 1)
    local speed = self:GetSpecialValueFor("speed")
    
    local direction = (target_pos - caster:GetAbsOrigin()):Normalized()
    direction.z = 0
    
    local end_pos = caster:GetAbsOrigin() + direction * dash_range

    -- Применяем горизонтальное движение к Инвокеру
    caster:AddNewModifier(caster, self, "modifier_invoker_plasma_thrust_dash", {
        duration = dash_range / speed,
        x = direction.x,
        y = direction.y,
        wex_level = wex_level,
        exort_level = exort_level
    })
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР РЫВКА (ОБРАБОТКА ДВИЖЕНИЯ И ЗАДЕТЫХ ЦЕЛЕЙ)
--------------------------------------------------------------------------------
modifier_invoker_plasma_thrust_dash = class({})

function modifier_invoker_plasma_thrust_dash:IsHidden() return true end

function modifier_invoker_plasma_thrust_dash:OnCreated(kv)
    if not IsServer() then return end
    self.direction = Vector(kv.x, kv.y, 0)
    self.speed = self:GetAbility():GetSpecialValueFor("speed")
    self.width = self:GetAbility():GetSpecialValueFor("width")
    
    self.wex_level = kv.wex_level
    self.exort_level = kv.exort_level
    
    self.damaged_units = {}

    if self:ApplyHorizontalMotionController() == false then
        self:Destroy()
    end
    
    -- Партикл огненного шлейфа рывка
    self.pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ember_spirit/ember_spirit_sleightoffist_trail.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
end

function modifier_invoker_plasma_thrust_dash:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():RemoveHorizontalMotionController(self)
    if self.pfx then ParticleManager:ReleaseParticleIndex(self.pfx) end
    
    -- В точке финиша стягиваем всех задетых врагов к себе
    local caster = self:GetCaster()
    local caster_pos = caster:GetAbsOrigin()
    local ability = self:GetAbility()
    
    local damage = ability:GetLevelSpecialValueFor("damage", self.exort_level - 1)
    local disarm_dur = ability:GetLevelSpecialValueFor("disarm_duration", self.wex_level - 1)

    caster:EmitSound("Hero_Invoker.Blast.Impact")

    for _, enemy in pairs(self.damaged_units) do
        if enemy and not enemy:IsNull() and enemy:IsAlive() then
            -- Стягивание (Vacuum эффект) к конечной точке
            local enemy_pos = enemy:GetAbsOrigin()
            local pull_dir = (caster_pos - enemy_pos):Normalized()
            FindClearSpaceForUnit(enemy, caster_pos - pull_dir * 50, true)
            
            -- Наносим урон
            ApplyDamage({
                victim = enemy,
                attacker = caster,
                damage = damage,
                damage_type = DAMAGE_TYPE_MAGICAL,
                ability = ability
            })
            
            -- Вешаем бессилие
            enemy:AddNewModifier(caster, ability, "modifier_invoker_plasma_thrust_disarm", { duration = disarm_dur })
        end
    end
end

function modifier_invoker_plasma_thrust_dash:UpdateHorizontalMotion(me, dt)
    if not IsServer() then return end
    
    local old_pos = me:GetAbsOrigin()
    local new_pos = old_pos + self.direction * self.speed * dt
    me:SetAbsOrigin(new_pos)
    
    -- Ищем врагов по пути рывка
    local enemies = FindUnitsInRadius(
        me:GetTeamNumber(),
        new_pos,
        nil,
        self.width,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    
    for _, enemy in pairs(enemies) do
        if not self.damaged_units[enemy:GetEntityIndex()] then
            self.damaged_units[enemy:GetEntityIndex()] = enemy
            enemy:EmitSound("Hero_Invoker.SunStrike.Ignite")
        end
    end
end

function modifier_invoker_plasma_thrust_dash:OnHorizontalMotionInterrupted()
    self:Destroy()
end

--------------------------------------------------------------------------------
-- МОДИФИКАТОР БЕССИЛИЯ (ДИЗАРМ)
--------------------------------------------------------------------------------
modifier_invoker_plasma_thrust_disarm = class({})

function modifier_invoker_plasma_thrust_disarm:IsHidden() return false end
function modifier_invoker_plasma_thrust_disarm:IsDebuff() return true end
function modifier_invoker_plasma_thrust_disarm:IsPurgable() return true end

function modifier_invoker_plasma_thrust_disarm:CheckState()
    return { [MODIFIER_STATE_DISARMED] = true }
end

function modifier_invoker_plasma_thrust_disarm:GetEffectName()
    return "particles/units/heroes/hero_invoker/invoker_deafening_blast_disarm.vpcf"
end

function modifier_invoker_plasma_thrust_disarm:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end