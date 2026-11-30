LinkLuaModifier("modifier_perfect_rhythmic_play_aura", "heroes/akashi/perfect_rhythmic_play", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_perfect_rhythmic_play_speed", "heroes/akashi/perfect_rhythmic_play", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_perfect_rhythmic_play_buff", "heroes/akashi/perfect_rhythmic_play", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_perfect_rhythmic_play_slow_resist", "heroes/akashi/perfect_rhythmic_play", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_perfect_rhythmic_play_zone_damage", "heroes/akashi/perfect_rhythmic_play", LUA_MODIFIER_MOTION_NONE)

perfect_rhythmic_play = class({})

function perfect_rhythmic_play:GetAbilityValue(key)
    return self:GetLevelSpecialValueNoOverride(key, self:GetLevel() - 1)
end

function perfect_rhythmic_play:GetIntrinsicModifierName()
    return "modifier_perfect_rhythmic_play_aura"
end

function perfect_rhythmic_play:OnSpellStart()
    local caster = self:GetCaster()
    
    caster:Purge(false, true, false, true, false)
    
    local slow_resist_duration = self:GetAbilityValue("slow_resist_duration") or 3
    caster:AddNewModifier(caster, self, "modifier_perfect_rhythmic_play_slow_resist", {duration = slow_resist_duration})
    
    local allies = FindUnitsInRadius(
        caster:GetTeamNumber(),
        caster:GetAbsOrigin(),
        nil,
        self:GetAbilityValue("aura_radius"),
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
        DOTA_UNIT_TARGET_FLAG_NONE,
        FIND_ANY_ORDER,
        false
    )
    
    local bonus_damage = self:GetAbilityValue("bonus_damage")
    local buff_duration = self:GetAbilityValue("buff_duration")
    
    local is_zone = caster:HasModifier("modifier_akashi_zone_flow_active") or caster:HasModifier("modifier_kise_zone")
    
    for _, ally in pairs(allies) do
        if ally and not ally:IsNull() and ally:IsAlive() then
            ally:AddNewModifier(caster, self, "modifier_perfect_rhythmic_play_buff", {
                duration = buff_duration,
                bonus_damage = bonus_damage,
                is_zone = is_zone and 1 or 0
            })
            
            if is_zone and ally ~= caster then
                ally:AddNewModifier(caster, self, "modifier_perfect_rhythmic_play_zone_damage", { duration = buff_duration })
            end
            
            local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_purification.vpcf", PATTACH_ABSORIGIN_FOLLOW, ally)
            ParticleManager:SetParticleControl(particle, 0, ally:GetAbsOrigin())
            ParticleManager:SetParticleControl(particle, 1, Vector(150, 150, 150))
            ParticleManager:ReleaseParticleIndex(particle)
        end
    end
    
    local caster_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_purification.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
    ParticleManager:SetParticleControl(caster_particle, 0, caster:GetAbsOrigin())
    ParticleManager:SetParticleControl(caster_particle, 1, Vector(200, 200, 200))
    ParticleManager:ReleaseParticleIndex(caster_particle)
    
    EmitSoundOn("Hero_Omniknight.Purification", caster)
end

function perfect_rhythmic_play:GetCooldown(level)
    return self:GetAbilityValue("AbilityCooldown")
end

function perfect_rhythmic_play:GetManaCost(level)
    return self:GetAbilityValue("AbilityManaCost")
end

function perfect_rhythmic_play:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(3, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
modifier_perfect_rhythmic_play_aura = class({})

function modifier_perfect_rhythmic_play_aura:IsAura() return true end
function modifier_perfect_rhythmic_play_aura:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_perfect_rhythmic_play_aura:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_perfect_rhythmic_play_aura:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_NONE end
function modifier_perfect_rhythmic_play_aura:GetModifierAura() return "modifier_perfect_rhythmic_play_speed" end
function modifier_perfect_rhythmic_play_aura:IsHidden() return true end
function modifier_perfect_rhythmic_play_aura:IsPurgable() return false end

function modifier_perfect_rhythmic_play_aura:GetAuraRadius()
    local ability = self:GetAbility()
    if ability and ability.GetAbilityValue then
        return ability:GetAbilityValue("aura_radius") or 900
    end
    return 900
end

--------------------------------------------------------------------------------
modifier_perfect_rhythmic_play_speed = class({})

function modifier_perfect_rhythmic_play_speed:IsHidden() return false end
function modifier_perfect_rhythmic_play_speed:IsPurgable() return false end

function modifier_perfect_rhythmic_play_speed:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_perfect_rhythmic_play_speed:GetModifierMoveSpeedBonus_Percentage()
    local ability = self:GetAbility()
    if ability and ability.GetAbilityValue then
        return ability:GetAbilityValue("aura_move_speed") or 0
    end
    return 0
end

function modifier_perfect_rhythmic_play_speed:OnCreated()
    if not IsServer() then return end
    if not self.particle then
        self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_guardian_angel_ally.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
        ParticleManager:SetParticleControl(self.particle, 0, self:GetParent():GetAbsOrigin())
        self:AddParticle(self.particle, false, false, -1, false, false)
    end
end

--------------------------------------------------------------------------------
modifier_perfect_rhythmic_play_slow_resist = class({})

function modifier_perfect_rhythmic_play_slow_resist:IsHidden() return false end
function modifier_perfect_rhythmic_play_slow_resist:IsPurgable() return true end
function modifier_perfect_rhythmic_play_slow_resist:GetTexture() return "omniknight_purification" end

function modifier_perfect_rhythmic_play_slow_resist:DeclareFunctions()
    return { MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING }
end

function modifier_perfect_rhythmic_play_slow_resist:GetModifierStatusResistanceStacking()
    return 200
end

function modifier_perfect_rhythmic_play_slow_resist:OnCreated()
    if not IsServer() then return end
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_purification_cast.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
    ParticleManager:ReleaseParticleIndex(particle)
end

--------------------------------------------------------------------------------
modifier_perfect_rhythmic_play_buff = class({})

function modifier_perfect_rhythmic_play_buff:IsHidden() return false end
function modifier_perfect_rhythmic_play_buff:IsPurgable() return true end

function modifier_perfect_rhythmic_play_buff:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_ATTACK_LANDED,
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE
    }
end

function modifier_perfect_rhythmic_play_buff:GetModifierPreAttack_BonusDamage()
    return self.bonus_damage or 0
end

function modifier_perfect_rhythmic_play_buff:OnCreated(params)
    if not IsServer() then return end
    
    self.bonus_damage = params and params.bonus_damage or 0
    self.is_zone = params and params.is_zone or 0 
    
    self.has_attacked = false
    
    self.particle = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_guardian_angel_wings_buff.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(self.particle, 0, self:GetParent():GetAbsOrigin())
    self:AddParticle(self.particle, false, false, -1, false, false)
end

function modifier_perfect_rhythmic_play_buff:OnAttackLanded(params)
    if not IsServer() then return end
    if params.attacker ~= self:GetParent() then return end
    
    if self.is_zone == 0 and self.has_attacked then return end
    
    if self.is_zone == 0 then
        self.has_attacked = true
    end
    
    local damage_table = {
        victim = params.target,
        attacker = self:GetParent(),
        damage = self.bonus_damage or 0,
        damage_type = DAMAGE_TYPE_PURE,
        ability = self:GetAbility()
    }
    ApplyDamage(damage_table)
    
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_omniknight/omniknight_purification_hit.vpcf", PATTACH_ABSORIGIN_FOLLOW, params.target)
    ParticleManager:SetParticleControl(particle, 0, params.target:GetAbsOrigin())
    ParticleManager:ReleaseParticleIndex(particle)
    
    if self.is_zone == 0 then
        self:Destroy()
    end
end

--------------------------------------------------------------------------------
modifier_perfect_rhythmic_play_zone_damage = class({})

function modifier_perfect_rhythmic_play_zone_damage:DeclareFunctions() 
    return { MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE } 
end

function modifier_perfect_rhythmic_play_zone_damage:GetModifierTotalDamageOutgoing_Percentage() 
    return -50 
end