LinkLuaModifier("modifier_aomine_streetball_freestyle", "heroes/aomine/aomine_streetball_freestyle.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_aomine_streetball_freestyle_slow", "heroes/aomine/aomine_streetball_freestyle.lua", LUA_MODIFIER_MOTION_NONE)

aomine_streetball_freestyle = class({})

function aomine_streetball_freestyle:GetIntrinsicModifierName()
    return "modifier_aomine_streetball_freestyle"
end

--------------------------------------------------------------------------------
modifier_aomine_streetball_freestyle = class({})

function modifier_aomine_streetball_freestyle:IsHidden() return true end

function modifier_aomine_streetball_freestyle:OnCreated()
    if not IsServer() then return end
    self.count = 0
    self.max_count = self:GetAbility():GetSpecialValueFor("attack_count")
end

function modifier_aomine_streetball_freestyle:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE
    }
end

function modifier_aomine_streetball_freestyle:GetModifierPreAttack_CriticalStrike(params)
    if not IsServer() then return end
    
    if self.count >= (self.max_count - 1) then
        return self:GetAbility():GetSpecialValueFor("crit_multiplier")
    end
    return 0
end

function modifier_aomine_streetball_freestyle:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() or params.target:IsBuilding() then return end

    self.count = self.count + 1

    if self.count >= self.max_count then
        self.count = 0

        local target = params.target
        local ability = self:GetAbility()
        local duration = ability:GetSpecialValueFor("slow_duration")

        target:AddNewModifier(self:GetParent(), ability, "modifier_aomine_streetball_freestyle_slow", { duration = duration })

        target:EmitSound("Hero_PhantomAssassin.Crit")
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_phantom_assassin/phantom_assassin_crit_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
        ParticleManager:SetParticleControl(pfx, 1, target:GetAbsOrigin())
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end

--------------------------------------------------------------------------------
modifier_aomine_streetball_freestyle_slow = class({})

function modifier_aomine_streetball_freestyle_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_aomine_streetball_freestyle_slow:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("slow_pct")
end