emperors_authority = class({})
LinkLuaModifier("modifier_emperors_authority", "heroes/akashi/emperors_authority.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_emperors_authority_debuff", "heroes/akashi/emperors_authority.lua", LUA_MODIFIER_MOTION_NONE)

function emperors_authority:GetIntrinsicModifierName()
    return "modifier_emperors_authority"
end

function emperors_authority:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(3, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
modifier_emperors_authority = class({})

function modifier_emperors_authority:IsHidden() return true end

function modifier_emperors_authority:IsAura() 
    if self:GetParent():HasModifier("modifier_akashi_second_personality") then
        return true 
    end
    return false
end

function modifier_emperors_authority:GetModifierAura() return "modifier_emperors_authority_debuff" end
function modifier_emperors_authority:GetAuraRadius() return 900 end
function modifier_emperors_authority:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_emperors_authority:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end

function modifier_emperors_authority:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
        MODIFIER_PROPERTY_CHECK_ACCESS,
        MODIFIER_STATE_CANNOT_MISS = true,
    }
end

function modifier_emperors_authority:GetModifierProcAttack_Feedback(params)
    if not IsServer() then return end
    
    local caster = self:GetParent()
    if not caster:HasModifier("modifier_akashi_second_personality") then return end

    local target = params.target
    local ability = self:GetAbility()

    local passive_foresight = caster:FindModifierByName("modifier_eye_of_foresight_passive")
    if not passive_foresight or not passive_foresight.recorded_spells then return end

    local is_predicted = false
    for i = 0, target:GetAbilityCount() - 1 do
        local enemy_ability = target:GetAbilityByIndex(i)
        if enemy_ability then
            local name = enemy_ability:GetAbilityName()
            if passive_foresight.recorded_spells[name] and passive_foresight.recorded_spells[name] >= 10 then
                is_predicted = true
                break
            end
        end
    end

    if is_predicted then
        local intellect = caster:GetIntellect(false)
        local damage_pct = ability:GetSpecialValueFor("intellect_damage_pct")
        local pure_damage = intellect * (damage_pct / 100)

        ApplyDamage({
            victim = target,
            attacker = caster,
            damage = pure_damage,
            damage_type = DAMAGE_TYPE_PURE,
            ability = ability
        })

        local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_manaburn.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
        ParticleManager:ReleaseParticleIndex(pfx)
        
        return pure_damage
    end
end

--------------------------------------------------------------------------------
modifier_emperors_authority_debuff = class({})

function modifier_emperors_authority_debuff:IsHidden() return false end
function modifier_emperors_authority_debuff:IsDebuff() return true end

function modifier_emperors_authority_debuff:OnCreated()
    if not IsServer() then return end
    self:OnRefresh()
end

function modifier_emperors_authority_debuff:OnRefresh()
    if not IsServer() then return end
    
    local ability = self:GetAbility()
    if ability and not ability:IsNull() then
        self.armor_red = ability:GetSpecialValueFor("armor_reduction")
        self.as_slow = ability:GetSpecialValueFor("attack_speed_slow")
        
        if self.armor_red > 0 then self.armor_red = -self.armor_red end
        if self.as_slow > 0 then self.as_slow = -self.as_slow end
    end
    
    self:SendBuffRefreshToClients()
end

function modifier_emperors_authority_debuff:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS, 
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
        MODIFIER_PROPERTY_CAN_BE_EVADED,
        MODIFIER_STATE_CANNOT_MISS,
        MODIFIER_PROPERTY_PROVIDES_FOW_POSITION,
    }
end

function modifier_emperors_authority_debuff:GetModifierProvidesFOWVision()
    local caster = self:GetCaster()
    if caster:HasModifier("modifier_akashi_zone_flow_active") or caster:HasModifier("modifier_kise_zone") then 
        return 1 
    end
    return 0
end

function modifier_emperors_authority_debuff:GetModifierPhysicalArmorBonus()
    return self.armor_red or 0
end

function modifier_emperors_authority_debuff:GetModifierConstantPhysicalArmorBonus()
    return self.armor_red or 0
end

function modifier_emperors_authority_debuff:GetModifierArmorBonus()
    return self.armor_red or 0
end

function modifier_emperors_authority_debuff:GetMODIFIER_STATE_CANNOT_MISS()
    return 0
end