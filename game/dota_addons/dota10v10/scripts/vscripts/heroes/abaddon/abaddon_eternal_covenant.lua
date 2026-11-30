abaddon_eternal_covenant = class({})
LinkLuaModifier("modifier_abaddon_covenant_ally", "heroes/abaddon/abaddon_eternal_covenant", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_abaddon_covenant_caster", "heroes/abaddon/abaddon_eternal_covenant", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_abaddon_covenant_stun", "heroes/abaddon/abaddon_eternal_covenant", LUA_MODIFIER_MOTION_NONE)

function abaddon_eternal_covenant:CastFilterResultTarget(target)
    if target == self:GetCaster() then
        return UF_FAIL_CUSTOM
    end
    
    local nResult = UnitFilter(
        target,
        DOTA_UNIT_TARGET_TEAM_FRIENDLY,
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_NONE,
        self:GetCaster():GetTeamNumber()
    )
    
    return nResult
end

function abaddon_eternal_covenant:GetCustomCastErrorTarget(target)
    if target == self:GetCaster() then
        return "#dota_hud_error_cant_cast_on_self"
    end
    return ""
end

function abaddon_eternal_covenant:OnSpellStart()
    local caster = self:GetCaster()
    local target = self:GetCursorTarget()
    local duration = self:GetSpecialValueFor("duration")

    target:EmitSound("Hero_Abaddon.BorrowedTime")
    
    target:AddNewModifier(caster, self, "modifier_abaddon_covenant_ally", {duration = duration})
    caster:AddNewModifier(caster, self, "modifier_abaddon_covenant_caster", {duration = duration, target_ent_index = target:entindex()})
end

modifier_abaddon_covenant_ally = class({})

function modifier_abaddon_covenant_ally:IsHidden() return false end
function modifier_abaddon_covenant_ally:IsPurgable() return false end

function modifier_abaddon_covenant_ally:GetEffectName()
    return "particles/units/heroes/hero_abaddon/abaddon_aphotic_shield.vpcf"
end

function modifier_abaddon_covenant_ally:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_abaddon_covenant_ally:OnCreated(kv)
    if not IsServer() then return end
    
    local caster = self:GetCaster()
    local parent = self:GetParent()
    
    local particle_name = "particles/units/heroes/hero_razor/razor_static_link_beam.vpcf"
    
    self.particle_index = ParticleManager:CreateParticle(particle_name, PATTACH_ABSORIGIN_FOLLOW, parent)
    
    ParticleManager:SetParticleControlEnt(self.particle_index, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
    ParticleManager:SetParticleControlEnt(self.particle_index, 1, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
end

function modifier_abaddon_covenant_ally:OnDestroy()
    if not IsServer() then return end
    
    if self.particle_index then
        ParticleManager:DestroyParticle(self.particle_index, false)
        ParticleManager:ReleaseParticleIndex(self.particle_index)
    end
end

function modifier_abaddon_covenant_ally:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK
    }
end

function modifier_abaddon_covenant_ally:GetModifierTotal_ConstantBlock(params)
    if not IsServer() then return 0 end
    
    local parent = self:GetParent()
    local caster = self:GetCaster()
    local damage = params.damage

    if parent == caster then return 0 end

    if parent:GetHealth() - damage <= 0 then
        parent:SetHealth(1)
        
        if caster and not caster:IsNull() and caster:IsAlive() then
            local stun_duration = self:GetAbility():GetSpecialValueFor("stun_duration")
            caster:AddNewModifier(caster, self:GetAbility(), "modifier_abaddon_covenant_stun", {duration = stun_duration})
        end
        
        return damage
    end

    if caster and not caster:IsNull() and caster:IsAlive() then
        local damage_table = {
            victim = caster,
            attacker = params.attacker,
            damage = damage,
            damage_type = params.damage_type,
            damage_flags = DOTA_DAMAGE_FLAG_NON_LETHAL,
            ability = self:GetAbility()
        }
        ApplyDamage(damage_table)
    end

    return damage
end

modifier_abaddon_covenant_caster = class({})

function modifier_abaddon_covenant_caster:IsHidden() return true end
function modifier_abaddon_covenant_caster:IsPurgable() return false end

function modifier_abaddon_covenant_caster:OnCreated(kv)
    if IsServer() then
        self.target = EntIndexToHScript(kv.target_ent_index)
    end
end

function modifier_abaddon_covenant_caster:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_HEAL_RECEIVED
    }
end

function modifier_abaddon_covenant_caster:OnHealReceived(params)
    if not IsServer() then return end
    
    local parent = self:GetParent() 

    if params.unit == parent and not self.internal_heal then
        self.internal_heal = true
        
        local heal_multiplier = self:GetAbility():GetSpecialValueFor("heal_multiplier")
        local extra_heal = params.gain * (heal_multiplier - 1)
        
        if extra_heal > 0 then
            parent:Heal(extra_heal, self:GetAbility())
        end
        
        if self.target and not self.target:IsNull() and self.target:IsAlive() then
            local total_heal = params.gain * heal_multiplier
            self.target:Heal(total_heal, self:GetAbility())
        end

        self.internal_heal = false
    end
end

modifier_abaddon_covenant_stun = class({})

function modifier_abaddon_covenant_stun:IsHidden() return false end
function modifier_abaddon_covenant_stun:IsPurgable() return false end
function modifier_abaddon_covenant_stun:IsStunDebuff() return true end

function modifier_abaddon_covenant_stun:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true
    }
end

function modifier_abaddon_covenant_stun:GetEffectName()
    return "particles/generic_gameplay/generic_stunned.vpcf"
end

function modifier_abaddon_covenant_stun:GetEffectAttachType()
    return PATTACH_OVERHEAD_FOLLOW
end