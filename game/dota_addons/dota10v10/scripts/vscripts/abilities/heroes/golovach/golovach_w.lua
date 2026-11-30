LinkLuaModifier("modifier_golovach_w", "abilities/heroes/golovach/golovach_w.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_golovach_w_barrier", "abilities/heroes/golovach/golovach_w.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_golovach_w_unit", "abilities/heroes/golovach/golovach_w.lua", LUA_MODIFIER_MOTION_NONE)

golovach_w = class({})

function golovach_w:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function golovach_w:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function golovach_w:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local duration = self:GetSpecialValueFor("duration")
    caster:AddNewModifier(caster, self, "modifier_golovach_w", {duration = duration})
end

modifier_golovach_w = class({})
function modifier_golovach_w:IsHidden() return false end 
function modifier_golovach_w:IsPurgable() return false end 
function modifier_golovach_w:IsPurgeException() return false end

function modifier_golovach_w:OnCreated()
    if not IsServer() then return end
    self.bustaki = {}
    local caster = self:GetCaster()
    local caster_pos = caster:GetAbsOrigin()
    local units_count = self:GetAbility():GetSpecialValueFor("units_count")
    local units_offset = self:GetAbility():GetSpecialValueFor("units_offset")
    for i = 1, units_count do
        local angle = (360 / units_count) * i + 45
        local bustak = CreateUnitByName("golovach_bustak", caster_pos, false, caster, caster, caster:GetTeamNumber())
        bustak:AddNewModifier(caster, self:GetAbility(), "modifier_golovach_w_unit", {angle = angle, units_offset = units_offset})
        self.bustaki[i] = bustak
    end
    EmitSoundOn("golovach_w", caster)
end

function modifier_golovach_w:OnDestroy()
    if not IsServer() then return end
    if self.bustaki then
        for _, unit in ipairs(self.bustaki) do 
            unit:ForceKill(false)
        end
    end
end

modifier_golovach_w_unit = class({})
function modifier_golovach_w_unit:IsHidden() return true end
function modifier_golovach_w_unit:IsPurgable() return false end 
function modifier_golovach_w_unit:IsPurgeException() return false end

function modifier_golovach_w_unit:OnCreated(kv)
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.base_angle = kv.angle
    self.units_offset = kv.units_offset
    self.target = nil
    self:StartIntervalThink(FrameTime())
end

function modifier_golovach_w_unit:OnIntervalThink()
    if not IsServer() then return end
    local caster_pos = self.caster:GetAbsOrigin()
    local attack_range = self.parent:Script_GetAttackRange() + self.parent:GetAcquisitionRange()
    if self.target then
        if not self.target:IsAlive() then
            self.target = nil
        else
            local distance = (self.target:GetAbsOrigin() - self.parent:GetAbsOrigin()):Length2D()
            if distance > attack_range then
                self.target = nil
                self.parent:Interrupt()
                self.parent:SetForceAttackTarget(nil)
                self.parent:SetForceAttackTargetAlly(nil)
                self.parent:Stop()
            end
        end
    else
        local enemies = FindUnitsInRadius( self.caster:GetTeamNumber(), self.parent:GetAbsOrigin(), nil, attack_range, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS, FIND_CLOSEST, false)
        if #enemies > 0 then
            self.target = enemies[1]
            self.parent:MoveToTargetToAttack(self.target)
        end
    end
    local forward = self.caster:GetForwardVector()
    local hero_angle = math.atan2(forward.y, forward.x)
    local final_angle = hero_angle + math.rad(self.base_angle)
    local pos = caster_pos + Vector( math.cos(final_angle), math.sin(final_angle), 0) * self.units_offset
    self.parent:SetAbsOrigin(pos)
    if not self.target then
        local face = (pos - caster_pos):Normalized()
        self.parent:SetForwardVector(face)
    end
end

function modifier_golovach_w_unit:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_BASEATTACK_BONUSDAMAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
end

function modifier_golovach_w_unit:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self.parent then return end
    if params.target == self.caster then return end
    local barrier_duration = self:GetAbility():GetSpecialValueFor("barrier_duration")
    local barrier_per_attack = self:GetAbility():GetSpecialValueFor("barrier_per_attack")
    local modifier_golovach_w_barrier = self.caster:FindModifierByName("modifier_golovach_w_barrier")
    if modifier_golovach_w_barrier then 
        modifier_golovach_w_barrier:SetStackCount(modifier_golovach_w_barrier:GetStackCount() + barrier_per_attack)
        modifier_golovach_w_barrier:ForceRefresh()
    else
        modifier_golovach_w_barrier = self.caster:AddNewModifier(self.caster, self:GetAbility(), "modifier_golovach_w_barrier", {duration = barrier_duration})
        modifier_golovach_w_barrier:SetStackCount(modifier_golovach_w_barrier:GetStackCount() + barrier_per_attack)
        modifier_golovach_w_barrier:ForceRefresh()
    end
end

function modifier_golovach_w_unit:GetModifierBaseAttack_BonusDamage()
    return self:GetAbility():GetSpecialValueFor("base_damage") + self:GetAbility():GetSpecialValueFor("caster_damage") * self.caster:GetAverageTrueAttackDamage(nil) / 100
end

function modifier_golovach_w_unit:GetModifierAttackSpeedBonus_Constant()
    return self.caster:GetAttackSpeed(true) * 100 - 80
end

function modifier_golovach_w_unit:CheckState()
    return
    {
        [MODIFIER_STATE_NO_HEALTH_BAR] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_NOT_ON_MINIMAP] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
        [MODIFIER_STATE_ROOTED] = true,
    }
end

modifier_golovach_w_barrier = class({})
function modifier_golovach_w_barrier:IsHidden() return self:GetStackCount()==0 end
function modifier_golovach_w_barrier:IsPurgable() return false end
function modifier_golovach_w_barrier:IsPurgeException() return false end

function modifier_golovach_w_barrier:OnCreated( kv )
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.max_shield = self:GetStackCount()
    self.current_shield = self:GetStackCount()
    self:SetHasCustomTransmitterData( true )
    EmitSoundOn("golovach_w_attack", self.caster)
end

function modifier_golovach_w_barrier:OnRefresh( kv )
    if not IsServer() then return end
    self.caster = self:GetCaster()
    self.parent = self:GetParent()
    self.max_shield = self:GetStackCount()
    self.current_shield = self:GetStackCount()
    self:SendBuffRefreshToClients()
end

function modifier_golovach_w_barrier:AddCustomTransmitterData()
    local data = 
    {
        max_shield = self.max_shield,
        current_shield = self.current_shield
    }
    return data
end

function modifier_golovach_w_barrier:HandleCustomTransmitterData( data )
    self.max_shield = data.max_shield
    self.current_shield = data.current_shield
end

function modifier_golovach_w_barrier:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_INCOMING_PHYSICAL_DAMAGE_CONSTANT,
    }
    return funcs
end

function modifier_golovach_w_barrier:GetModifierIncomingPhysicalDamageConstant( params )
    if not IsServer() then
        if params.report_max then
            return self.max_shield
        end
        return self.current_shield
    end
    if params.damage >= self.current_shield then
        self:Destroy()
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_BLOCK, self.parent, params.damage, nil)
        return -self.current_shield
    else
        self.current_shield = self:GetStackCount()-params.damage
        self:SetStackCount(self.current_shield)
        SendOverheadEventMessage(nil, OVERHEAD_ALERT_BLOCK, self.parent, params.damage, nil)
        self:SendBuffRefreshToClients()
        return -params.damage
    end
end