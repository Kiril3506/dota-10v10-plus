LinkLuaModifier("modifier_ankle_breaker_damage_debuff", "heroes/akashi/ankle_breaker", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ankle_breaker_slow", "heroes/akashi/ankle_breaker", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ankle_breaker_stun_fall", "heroes/akashi/ankle_breaker", LUA_MODIFIER_MOTION_NONE)

ankle_breaker = class({})

function ankle_breaker:GetAbilityValue(key)
    return self:GetLevelSpecialValueNoOverride(key, self:GetLevel() - 1)
end

function ankle_breaker:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    
    local base_damage = self:GetAbilityValue("base_damage")
    local stun_duration = self:GetAbilityValue("stun_duration")
    local debuff_duration = self:GetAbilityValue("steal_duration")
    local damage_reduce_pct = self:GetAbilityValue("agility_steal")
    local damage_type = caster:HasModifier("modifier_true_zone_buff") and DAMAGE_TYPE_PURE or DAMAGE_TYPE_MAGICAL
    
    caster:StartGesture(ACT_DOTA_CAST_ABILITY_1)
    
    local is_zone = caster:HasModifier("modifier_akashi_zone_flow_active") or caster:HasModifier("modifier_kise_zone")

    if is_zone then
        local enemies = FindUnitsInRadius(caster:GetTeamNumber(), target:GetAbsOrigin(), nil, 350, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
        for _, enemy in pairs(enemies) do
            if not enemy:TriggerSpellAbsorb(self) then
                ApplyDamage({ victim = enemy, attacker = caster, damage = base_damage, damage_type = damage_type, ability = self })
                enemy:AddNewModifier(caster, self, "modifier_ankle_breaker_stun_fall", {duration = stun_duration})
                enemy:AddNewModifier(caster, self, "modifier_ankle_breaker_damage_debuff", {duration = debuff_duration, damage_reduce = damage_reduce_pct})
                
                local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_fissure_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, enemy)
                ParticleManager:ReleaseParticleIndex(pfx)
            end
        end
        target:EmitSound("akashi_3")
    else
        if not target or target:TriggerSpellAbsorb(self) then return end
        ApplyDamage({ victim = target, attacker = caster, damage = base_damage, damage_type = damage_type, ability = self })
        target:AddNewModifier(caster, self, "modifier_ankle_breaker_stun_fall", {duration = stun_duration})
        target:AddNewModifier(caster, self, "modifier_ankle_breaker_damage_debuff", {duration = debuff_duration, damage_reduce = damage_reduce_pct})
        
        target:EmitSound("akashi_3")
        local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_earthshaker/earthshaker_fissure_impact.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
        ParticleManager:ReleaseParticleIndex(pfx)
    end
end

function ankle_breaker:OnUpgrade()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local mod = caster:FindModifierByName("modifier_generation_of_miracles")

    if mod then
        mod:SyncUpgrade(1, self:GetLevel()) 
    end
end

--------------------------------------------------------------------------------
modifier_ankle_breaker_stun_fall = class({})

function modifier_ankle_breaker_stun_fall:CheckState() return { [MODIFIER_STATE_STUNNED] = true } end
function modifier_ankle_breaker_stun_fall:DeclareFunctions() return { MODIFIER_PROPERTY_OVERRIDE_ANIMATION } end
function modifier_ankle_breaker_stun_fall:GetOverrideAnimation() return ACT_DOTA_DIE end

function modifier_ankle_breaker_stun_fall:OnCreated()
    if not IsServer() then return end
    self:GetParent():StartGesture(ACT_DOTA_DIE)
end

function modifier_ankle_breaker_stun_fall:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:RemoveGesture(ACT_DOTA_DIE)
    parent:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_ankle_breaker_slow", { duration = 2.0 })
end

--------------------------------------------------------------------------------
modifier_ankle_breaker_damage_debuff = class({})

function modifier_ankle_breaker_damage_debuff:OnCreated(params)
    if not IsServer() then return end
    self.reduction = params.damage_reduce or 20
    self:SetStackCount(self.reduction)
end

function modifier_ankle_breaker_damage_debuff:DeclareFunctions()
    return { MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE }
end

function modifier_ankle_breaker_damage_debuff:GetModifierDamageOutgoing_Percentage()
    return -self:GetStackCount()
end

--------------------------------------------------------------------------------
modifier_ankle_breaker_slow = class({})

function modifier_ankle_breaker_slow:DeclareFunctions()
    return { MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE }
end

function modifier_ankle_breaker_slow:GetModifierMoveSpeedBonus_Percentage()
    return -50
end