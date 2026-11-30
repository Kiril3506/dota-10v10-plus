LinkLuaModifier("modifier_murasakibara_vice_claw_slow", "heroes/murasakibara/murasakibara_vice_claw", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_murasakibara_vice_claw_pull", "heroes/murasakibara/murasakibara_vice_claw", LUA_MODIFIER_MOTION_HORIZONTAL)

murasakibara_vice_claw = class({})

function murasakibara_vice_claw:OnSpellStart()
    local caster = self:GetCaster()
    local target_pos = self:GetCursorPosition()
    
    local direction = (target_pos - caster:GetAbsOrigin()):Normalized()
    direction.z = 0

    local length = self:GetSpecialValueFor("length")
    local base_damage = self:GetSpecialValueFor("base_damage")
    local str_mult = self:GetSpecialValueFor("str_multiplier")
    local pull_duration = self:GetSpecialValueFor("pull_duration")

    -- Проверка как родного Потока, так и Зоны Кисе
    local in_zone = caster:HasModifier("modifier_zone_flow") or caster:HasModifier("modifier_kise_zone")

    local damage_type = in_zone and DAMAGE_TYPE_PURE or DAMAGE_TYPE_PHYSICAL
    local pull_dist = in_zone and self:GetSpecialValueFor("zone_pull_dist") or self:GetSpecialValueFor("pull_distance")

    local pfx_name = "particles/units/heroes/hero_mars/mars_shield_bash.vpcf"
    local pfx = ParticleManager:CreateParticle(pfx_name, PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pfx, 0, caster:GetAbsOrigin())
    ParticleManager:SetParticleControlForward(pfx, 0, direction)
    ParticleManager:ReleaseParticleIndex(pfx)

    caster:EmitSound("Hero_Mars.Shield.Cast")

    local enemies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        length,
        DOTA_UNIT_TARGET_TEAM_ENEMY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )

    for _, enemy in pairs(enemies) do
        local enemy_dir = (enemy:GetAbsOrigin() - caster:GetAbsOrigin()):Normalized()
        local angle = math.deg(math.acos(direction:Dot(enemy_dir)))

        if angle <= 60 then
            local damage = base_damage + (caster:GetStrength() * str_mult)
            
            ApplyDamage({
                victim = enemy,
                attacker = caster,
                damage = damage,
                damage_type = damage_type,
                ability = self
            })

            if in_zone then
                enemy:AddNewModifier(caster, self, "modifier_stunned", { duration = self:GetSpecialValueFor("zone_stun") })
            else
                enemy:AddNewModifier(caster, self, "modifier_murasakibara_vice_claw_slow", { duration = self:GetSpecialValueFor("slow_duration") })
            end

            enemy:AddNewModifier(caster, self, "modifier_murasakibara_vice_claw_pull", {
                duration = pull_duration,
                distance = pull_dist
            })
            
            enemy:EmitSound("Hero_Mars.Shield.Bash")
        end
    end
end

function murasakibara_vice_claw:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(1, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
modifier_murasakibara_vice_claw_pull = class({})

function modifier_murasakibara_vice_claw_pull:IsHidden() return true end
function modifier_murasakibara_vice_claw_pull:IsStunDebuff() return true end

function modifier_murasakibara_vice_claw_pull:OnCreated(kv)
    if not IsServer() then return end
    self.distance = kv.distance
    self.duration = kv.duration
    self.speed = self.distance / self.duration
    self.caster = self:GetCaster()
    
    self.direction = (self.caster:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Normalized()
    self.direction.z = 0

    if not self:ApplyHorizontalMotionController() then
        self:Destroy()
    end
end

function modifier_murasakibara_vice_claw_pull:OnDestroy()
    if not IsServer() then return end
    self:GetParent():RemoveHorizontalMotionController(self)
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), false)
end

function modifier_murasakibara_vice_claw_pull:UpdateHorizontalMotion(me, dt)
    if not self.caster or self.caster:IsNull() then return end
    local next_pos = me:GetAbsOrigin() + self.direction * self.speed * dt
    me:SetAbsOrigin(next_pos)
end

function modifier_murasakibara_vice_claw_pull:CheckState()
    return { [MODIFIER_STATE_STUNNED] = true }
end

--------------------------------------------------------------------------------
modifier_murasakibara_vice_claw_slow = class({})

function modifier_murasakibara_vice_claw_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_murasakibara_vice_claw_slow:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("slow_pct")
end