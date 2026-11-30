LinkLuaModifier("modifier_kirito_falcon_rush", "abilities/heroes/kirito/kirito_falcon_rush.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_falcon_rush_speed", "abilities/heroes/kirito/kirito_falcon_rush.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_kirito_falcon_rush_clone", "abilities/heroes/kirito/kirito_falcon_rush.lua", LUA_MODIFIER_MOTION_NONE)

kirito_falcon_rush = class({})

function kirito_falcon_rush:Precache(context)
    if self:GetCaster() and self:GetCaster():IsIllusion() then return end
    PrecacheResource( "particle", "particles/units/heroes/hero_kez/status_effect_kez_afterimage_buff.vpcf", context )
    PrecacheResource( "particle", "particles/kirito/kirito_falcon_rush_buffbuff.vpcf", context )
    PrecacheResource( "particle", "particles/units/heroes/hero_kez/kez_sai_afterimage_tracking.vpcf", context )
end

function kirito_falcon_rush:GetAOERadius()
    return self:GetSpecialValueFor("rush_range")
end

function kirito_falcon_rush:GetCooldown(iLevel)
    return self.BaseClass.GetCooldown(self, iLevel)
end

function kirito_falcon_rush:OnSpellStart()
    if not IsServer() then return end
    local duration = self:GetSpecialValueFor("duration")
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_kirito_falcon_rush", {duration = duration})
    EmitSoundOn("Hero_Kez.FalconRush.Sai.Cast", self:GetCaster())
end

modifier_kirito_falcon_rush = class({})

function modifier_kirito_falcon_rush:IsPurgable() return false end

function modifier_kirito_falcon_rush:OnCreated()
    local base_attack_rate = self:GetAbility():GetSpecialValueFor("base_attack_rate")
    local attack_speed_factor = self:GetAbility():GetSpecialValueFor("attack_speed_factor")

    local bonus_attack_speed = math.floor(self:GetCaster():GetAttackSpeed(true)*100)
    bonus_attack_speed = bonus_attack_speed / 100 * attack_speed_factor
    self.recovery_fixed_attack_rate = base_attack_rate - (bonus_attack_speed / 100)
    if not IsServer() then return end
    self.rush_range = self:GetAbility():GetSpecialValueFor("rush_range")

    local particle = ParticleManager:CreateParticle("particles/kirito/kirito_falcon_rush_buffbuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(particle, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "eye_l", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 2, self:GetParent(), PATTACH_POINT_FOLLOW, "eye_r", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 3, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack1", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControlEnt(particle, 4, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_attack2", self:GetParent():GetAbsOrigin(), true)
    ParticleManager:SetParticleControl(particle, 5, Vector(1, 0, 0))
    self:AddParticle(particle, false, false, -1, false, false)
    self:StartIntervalThink(0.1)
end

function modifier_kirito_falcon_rush:StatusEffectName()
    return "particles/units/heroes/hero_kez/status_effect_kez_afterimage_buff.vpcf"
end

function modifier_kirito_falcon_rush:StatusEffectPriority()
    return 10
end

function modifier_kirito_falcon_rush:DeclareFunctions()
	return 
    {
		MODIFIER_EVENT_ON_ORDER,
        MODIFIER_PROPERTY_FIXED_ATTACK_RATE,
        MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

function modifier_kirito_falcon_rush:GetModifierFixedAttackRate( params )
    return self.recovery_fixed_attack_rate
end

function modifier_kirito_falcon_rush:OnIntervalThink()
    local base_attack_rate = self:GetAbility():GetSpecialValueFor("base_attack_rate")
    local attack_speed_factor = self:GetAbility():GetSpecialValueFor("attack_speed_factor")
    local bonus_attack_speed = math.floor(self:GetCaster():GetAttackSpeed(true)*100)
    bonus_attack_speed = bonus_attack_speed / 100 * attack_speed_factor
    self.recovery_fixed_attack_rate = base_attack_rate - (bonus_attack_speed / 100)
    if not self.bRushChecking then return end
    if self:GetParent():GetAggroTarget() ~= self.target then return end
    local distance = (self.target:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Length2D()
    if distance > self.rush_range then return end
	self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_kirito_falcon_rush_speed", {duration = 5})
	self.bRushChecking = false
end

function modifier_kirito_falcon_rush:OnAttackLanded(params)
    if params.attacker ~= self:GetParent() then return end
    if not self:GetParent().spell_attack then
        if params.no_attack_cooldown then return end
    end
    params.target:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_kirito_falcon_rush_clone", {})
end

function modifier_kirito_falcon_rush:OnOrder(params)
    if params.unit ~= self:GetParent() then return end
    local modifier_kirito_falcon_rush_speed = self:GetParent():FindModifierByName("modifier_kirito_falcon_rush_speed")
    if params.order_type ~= DOTA_UNIT_ORDER_ATTACK_TARGET then
        if modifier_kirito_falcon_rush_speed then
            modifier_kirito_falcon_rush_speed:Destroy()
        end
        self.bRushChecking = false
        return 
    end
    if params.target == nil then
        if modifier_kirito_falcon_rush_speed then
            modifier_kirito_falcon_rush_speed:Destroy()
        end
        self.bRushChecking = false
        return 
    end
    local distance = (params.target:GetAbsOrigin() - self:GetParent():GetAbsOrigin()):Length2D()
    if distance > self.rush_range then
        if modifier_kirito_falcon_rush_speed then
            modifier_kirito_falcon_rush_speed:Destroy()
        end
        self.target = params.target
        self.bRushChecking = true
        return 
    end
    if not self:GetParent():HasModifier("modifier_kirito_mark") and distance > self:GetParent():Script_GetAttackRange() then
	    self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_kirito_falcon_rush_speed", {duration = 5})
        self.target = params.target
        self.bRushChecking = true
    end
end

function modifier_kirito_falcon_rush:CheckState()
    return
    {
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
    }
end

function modifier_kirito_falcon_rush:OnDestroy()
    if not IsServer() then return end
    local modifier_kirito_falcon_rush_speed = self:GetParent():FindModifierByName("modifier_kirito_falcon_rush_speed")
    if modifier_kirito_falcon_rush_speed then
        modifier_kirito_falcon_rush_speed:Destroy()
    end
end

modifier_kirito_falcon_rush_speed = class({})
function modifier_kirito_falcon_rush_speed:IsHidden() return true end
function modifier_kirito_falcon_rush_speed:IsPurgable() return false end

function modifier_kirito_falcon_rush_speed:OnCreated()
    if not IsServer() then return end
    self.rush_speed = self:GetAbility():GetSpecialValueFor("rush_speed")
    EmitSoundOn("Hero_Kez.FalconRush.Sai.Rush", self:GetParent())
end

function modifier_kirito_falcon_rush_speed:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_ABSOLUTE
    }
end

function modifier_kirito_falcon_rush_speed:GetModifierMoveSpeed_Absolute()
    if not IsServer() then return end
    return self.rush_speed
end

modifier_kirito_falcon_rush_clone = class({})
function modifier_kirito_falcon_rush_clone:IsHidden() return true end
function modifier_kirito_falcon_rush_clone:IsPurgable() return false end
function modifier_kirito_falcon_rush_clone:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_kirito_falcon_rush_clone:OnCreated()
    if not IsServer() then return end
    self.attack = false
    self:StartIntervalThink(0.3)
end

function modifier_kirito_falcon_rush_clone:OnIntervalThink()
    if not IsServer() then return end
    if not self.attack then
        local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_kez/kez_sai_afterimage_tracking.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
        ParticleManager:SetParticleControlEnt(particle, 1, self:GetParent(), PATTACH_ABSORIGIN_FOLLOW, nil, Vector(0,0,0), true)
        ParticleManager:SetParticleControlEnt(particle, 4, self:GetCaster(), PATTACH_ABSORIGIN_FOLLOW, nil, self:GetCaster():GetAbsOrigin(), true)
        ParticleManager:SetParticleControlEnt(particle, 7, self:GetCaster(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetCaster():GetAbsOrigin(), true)
        ParticleManager:ReleaseParticleIndex(particle)
        self.attack = true
        return
    end
    self:GetCaster():PerformAttack(self:GetParent(), true, true, true, false, false, false, false)
    self:Destroy()
end