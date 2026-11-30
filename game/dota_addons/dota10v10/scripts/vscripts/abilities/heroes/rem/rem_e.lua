LinkLuaModifier("modifier_rem_e", "abilities/heroes/rem/rem_e.lua", LUA_MODIFIER_MOTION_NONE)

rem_e = class({})

function rem_e:Precache(context)
    local particle_list = {
        "particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_explode.vpcf",
        "particles/units/heroes/hero_crystalmaiden/maiden_crystal_clone_movement_glow.vpcf"
    }
    for _, particle_name in ipairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function rem_e:OnToggle()
    if not IsServer() then return end
    local caster = self:GetCaster()
    local toggle = self:GetToggleState()
    if toggle then
        self.modifier = caster:AddNewModifier( caster, self, "modifier_rem_e", {} )
    else
        if self.modifier and not self.modifier:IsNull() then
            self.modifier:Destroy()
        end
        self.modifier = nil
    end
end

modifier_rem_e = class({})
function modifier_rem_e:IsHidden() return true end
function modifier_rem_e:IsPurgable() return false end

function modifier_rem_e:OnCreated()
    local parent = self:GetParent()
    local ability = self:GetAbility()
    self.attack_range_base = parent:Script_GetAttackRange()
    if not IsServer() then return end
    parent:SwapAbilities("rem_q", "rem_q_alt", false, true)
    parent:SwapAbilities("rem_w", "rem_w_alt", false, true)
    parent:SetAttackCapability(DOTA_UNIT_CAP_MELEE_ATTACK)
    StopSoundOn("rem_e2", parent)
    EmitSoundOn("rem_e1", parent)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_crystalmaiden/maiden_crystal_clone_movement_glow.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
    ParticleManager:SetParticleControl(particle, 0, parent:GetAbsOrigin())
end

function modifier_rem_e:OnDestroy()
    if not IsServer() then return end
    local parent = self:GetParent()
    parent:SwapAbilities("rem_q_alt", "rem_q", false, true)
    parent:SwapAbilities("rem_w_alt", "rem_w", false, true)
    parent:SetAttackCapability(DOTA_UNIT_CAP_RANGED_ATTACK)
    StopSoundOn("rem_e1", parent)
    EmitSoundOn("rem_e2", parent)
    local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_ancient_apparition/ancient_apparition_ice_blast_explode.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(particle, 3, parent:GetAbsOrigin())
end

function modifier_rem_e:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_ATTACK_RANGE_BASE_OVERRIDE,
        MODIFIER_PROPERTY_TRANSLATE_ACTIVITY_MODIFIERS
    }
end

function modifier_rem_e:GetActivityTranslationModifiers()
    return "morgenshtern_modifier"
end

function modifier_rem_e:GetModifierDamageOutgoing_Percentage(params)
	return self:GetAbility():GetSpecialValueFor("bonus_damage")
end

function modifier_rem_e:GetModifierAttackRangeOverride()
    return self:GetAbility():GetSpecialValueFor("attack_range")
end