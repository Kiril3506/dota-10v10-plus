migi_speed = class({})

LinkLuaModifier("modifier_migi_control_push", "heroes/migi/migi_speed.lua", LUA_MODIFIER_MOTION_HORIZONTAL)

--================================================================================
-- migi_speed: Активация режима "толкания"
--================================================================================
function migi_speed:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    
    if caster:GetHeroFacetID() == 2 then
        local caster_mod = caster:FindModifierByName("modifier_migi_inside_caster")
        if caster_mod and caster_mod.target then
            local target = caster_mod.target
            local duration = self:GetSpecialValueFor("push_duration")
            
            -- Накладываем эффект постоянного толчка
            target:AddNewModifier(caster, self, "modifier_migi_control_push", {duration = duration})
            target:EmitSound("Hero_EarthSpirit.GeomagneticGrip.Target")
        end
    end
end

--================================================================================
-- Модификатор постоянного перемещения
--================================================================================
modifier_migi_control_push = class({})

function modifier_migi_control_push:IsPurgable() return false end
function modifier_migi_control_push:IsHidden() return false end

function modifier_migi_control_push:CheckState()
    return {
        [MODIFIER_STATE_ROOTED] = true, -- Оцепенение, чтобы союзник не перебивал движение
        [MODIFIER_STATE_DISARMED] = true,
    }
end

function modifier_migi_control_push:OnCreated()
    if not IsServer() then return end
    self.ability = self:GetAbility()
    self.parent = self:GetParent()
    self.caster = self:GetCaster()
    self.speed = self.ability:GetSpecialValueFor("push_speed")
    
    if self:ApplyHorizontalMotionController() == false then
        self:Destroy()
    end
end

function modifier_migi_control_push:UpdateHorizontalMotion(me, dt)
    if not IsServer() then return end

    -- Каждый кадр берем НОВОЕ направление взгляда Миги
    local direction = self.caster:GetForwardVector()
    direction.z = 0
    direction = direction:Normalized()

    local pos = self.parent:GetAbsOrigin()
    -- Смещаем на маленькое расстояние (20 ренжи за шаг — это примерно при скорости 500 и 30 FPS)
    local next_pos = pos + direction * self.speed * dt
    
    self.parent:SetAbsOrigin(next_pos)
    self.parent:FaceTowards(pos + direction) -- Поворачиваем союзника по направлению движения
end

function modifier_migi_control_push:OnDestroy()
    if not IsServer() then return end
    self.parent:InterruptMotionControllers(true)
    FindClearSpaceForUnit(self.parent, self.parent:GetAbsOrigin(), true)
end

function modifier_migi_control_push:GetEffectName()
    return "particles/units/heroes/hero_earth_spirit/espirit_geomagnetic_target_dot.vpcf"
end