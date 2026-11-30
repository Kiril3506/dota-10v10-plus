LinkLuaModifier("modifier_rem_r", "abilities/heroes/rem/rem_r.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_rem_r_debuff", "abilities/heroes/rem/rem_r.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_rem_r_active", "abilities/heroes/rem/rem_r.lua", LUA_MODIFIER_MOTION_NONE)

rem_r = class({})

function rem_r:Precache(context)
    particle_list = {
        "particles/units/heroes/hero_rattletrap/clock_overclock_buff_stun.vpcf",
        "particles/units/heroes/rem/rem_r_effectdebuff.vpcf",
        "particles/units/heroes/hero_bloodseeker/bloodseeker_bloodbath.vpcf",
        "particles/rem/rem_horn_b.vpcf"
    }
    for _, particle in ipairs(particle_list) do 
        PrecacheResource("particle", particle, context)
    end
end

function rem_r:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function rem_r:GetIntrinsicModifierName()
    return "modifier_rem_r_active"
end

function rem_r:OnAbilityPhaseStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    EmitSoundOn("rem_r", caster)
    return true
end

function rem_r:OnAbilityPhaseInterrupted()
    if not IsServer() then return end
    local caster = self:GetCaster()
    StopSoundOn("rem_r", caster)
end

function rem_r:OnSpellStart()
    if not IsServer() then return end
    local caster = self:GetCaster()
    caster:AddNewModifier( caster, self, "modifier_rem_r", {} )
    EmitSoundOn("Hero_Nevermore.Raze_Flames", caster)
    self.isWork = true
    self:EndCooldown()
    self:SetActivated(false)
    self.particle = ParticleManager:CreateParticle("particles/units/heroes/rem/rem_r_effectdebuff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    self.horn_particle = ParticleManager:CreateParticle("particles/rem/rem_horn_b.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
end

modifier_rem_r = class({})
function modifier_rem_r:IsHidden() return false end
function modifier_rem_r:IsPurgable() return false end 

function modifier_rem_r:OnCreated(table)
    if not IsServer() then return end
    self.max_mana = self:GetParent():GetMaxMana()
    self.current_mana = self:GetParent():GetMana()
    self:StartIntervalThink(0.01)
end

function modifier_rem_r:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    local mana_loss = ability:GetSpecialValueFor("mana_loss") * self.max_mana / 100 * 0.01
    self.current_mana = self.current_mana - mana_loss
    parent:SetMana(self.current_mana)
    if parent:GetMana() <= self.max_mana * ability:GetSpecialValueFor("mana_limit") / 100 then 
        local debuff_duration = ability:GetSpecialValueFor("debuff_duration")
        parent:AddNewModifier(parent, ability, "modifier_rem_r_debuff", {duration = debuff_duration})
        self:Destroy()
    end
end

function modifier_rem_r:OnDestroy()
    if not IsServer() then return end
    local ability = self:GetAbility()
    ability:SetActivated(true)
    ability:StartCooldown((ability:GetCooldown(ability:GetLevel()-1) * (self:GetCaster():GetCooldownReduction())))
    ability.isWork = false
    StopSoundOn("rem_r", self:GetCaster())
    EmitSoundOn("Hero_Zuus.Righteous.Layer", self:GetCaster())
    ParticleManager:DestroyParticle(ability.particle, false)
    ParticleManager:DestroyParticle(ability.horn_particle, false)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_rattletrap/clock_overclock_buff_stun.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster())
    ParticleManager:ReleaseParticleIndex(particle)
end

function modifier_rem_r:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_BONUS,
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
        MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING,
        MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
        MODIFIER_PROPERTY_MANA_REGEN_TOTAL_PERCENTAGE,
        MODIFIER_PROPERTY_MANA_DRAIN_AMPLIFY_PERCENTAGE,
        MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE,
        MODIFIER_EVENT_ON_TAKEDAMAGE,
    }
end

function modifier_rem_r:GetModifierPercentageCasttime()
    return self:GetAbility():GetSpecialValueFor("bonus_casttime")
end

function modifier_rem_r:GetModifierHealthBonus()
    return self:GetAbility():GetSpecialValueFor("bonus_health")
end

function modifier_rem_r:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("bonus_movespeed")
end

function modifier_rem_r:GetModifierAttackSpeedPercentage()
    return self:GetAbility():GetSpecialValueFor("bonus_attackspeed")
end

function modifier_rem_r:GetModifierSpellAmplify_Percentage()
    return self:GetAbility():GetSpecialValueFor("spell_amplify")
end

function modifier_rem_r:GetModifierPercentageManacostStacking()
	return 100
end

function modifier_rem_r:GetModifierMPRegenAmplify_Percentage()
    return -100
end

function modifier_rem_r:OnTakeDamage(params)
    if not IsServer() then return end
    if not self:GetParent():HasTalent("special_bonus_unique_rem_8") then return end
    if self:GetParent() ~= params.attacker then return end
    if self:GetParent() == params.unit then return end
    if params.unit:IsBuilding() then return end
    if params.unit:IsWard() then return end
    if bit.band(params.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= DOTA_DAMAGE_FLAG_REFLECTION then 
        local heal = self:GetAbility():GetSpecialValueFor("lifesteal") / 100 * params.damage
        self:GetParent():Heal(heal, self:GetAbility())
        local effect_cast = ParticleManager:CreateParticle( "particles/units/heroes/hero_bloodseeker/bloodseeker_bloodbath.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
        ParticleManager:ReleaseParticleIndex( effect_cast )
    end
end

modifier_rem_r_debuff = class({})
function modifier_rem_r_debuff:IsDebuff() return true end
function modifier_rem_r_debuff:IsHidden() return false end
function modifier_rem_r_debuff:IsPurgable() return false end

function modifier_rem_r_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
    }
end

function modifier_rem_r_debuff:GetModifierAttackSpeedBonus_Constant()
    return self:GetAbility():GetSpecialValueFor("attackspeed_slow")
end

function modifier_rem_r_debuff:GetModifierMoveSpeedBonus_Percentage()
    return self:GetAbility():GetSpecialValueFor("movespeed_slow")
end

modifier_rem_r_active = class({})
function modifier_rem_r_active:IsHidden() return true end
function modifier_rem_r_active:IsPurgable() return false end
function modifier_rem_r_active:RemoveOnDeath() return false end

function modifier_rem_r_active:OnCreated(table)
    if not IsServer() then return end
    self:StartIntervalThink(FrameTime())
end

function modifier_rem_r_active:OnIntervalThink()
    if not IsServer() then return end
    local parent = self:GetParent()
    local ability = self:GetAbility()
    if parent:GetMana() <= self:GetParent():GetMaxMana() * ability:GetSpecialValueFor("mana_limit") / 100 then
        ability:SetActivated(false)
    else
        if not ability.isWork then
            ability:SetActivated(true)
        end
    end
end