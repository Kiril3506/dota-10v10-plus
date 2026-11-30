LinkLuaModifier( "modifier_ability_npc_dota_healer_custom", "abilities/ability_npc_dota_healer_custom.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_healer_custom_aura_effect", "abilities/ability_npc_dota_healer_custom.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_healer_custom = class({})

function ability_npc_dota_healer_custom:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_healer_custom"
end

modifier_ability_npc_dota_healer_custom = class({})
function modifier_ability_npc_dota_healer_custom:IsHidden() return true end
function modifier_ability_npc_dota_healer_custom:IsDebuff() return false end
function modifier_ability_npc_dota_healer_custom:IsPurgable() return false end
function modifier_ability_npc_dota_healer_custom:IsPurgeException() return false end
function modifier_ability_npc_dota_healer_custom:IsStunDebuff() return false end
function modifier_ability_npc_dota_healer_custom:RemoveOnDeath() return true end
function modifier_ability_npc_dota_healer_custom:DestroyOnExpire() return false end

function modifier_ability_npc_dota_healer_custom:OnCreated() 
    if not IsServer() then return end
    local pcf = ParticleManager:CreateParticle("particles/items_fx/seeds_of_serenity.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControl(pcf, 1, Vector(700,0,0))
    self:AddParticle(pcf,false,false,-1,false,false)
    local pcf = ParticleManager:CreateParticle("particles/units/heroes/hero_treant/treant_livingarmor.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
    ParticleManager:SetParticleControlEnt(pcf, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", self:GetParent():GetAbsOrigin(), true)
    self:AddParticle(pcf,false,false,-1,false,false)
end

function modifier_ability_npc_dota_healer_custom:IsAura() return true end
function modifier_ability_npc_dota_healer_custom:GetModifierAura() return "modifier_ability_npc_dota_healer_custom_aura_effect" end
function modifier_ability_npc_dota_healer_custom:GetAuraRadius() return 700 end
function modifier_ability_npc_dota_healer_custom:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_healer_custom:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_healer_custom:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_ability_npc_dota_healer_custom:GetAuraSearchFlags() return 0 end

modifier_ability_npc_dota_healer_custom_aura_effect = class({})
function modifier_ability_npc_dota_healer_custom_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_healer_custom_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_healer_custom_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_healer_custom_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_healer_custom_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_healer_custom_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_healer_custom_aura_effect:DestroyOnExpire() return true end

function modifier_ability_npc_dota_healer_custom_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
    }
end

function modifier_ability_npc_dota_healer_custom_aura_effect:GetModifierHealthRegenPercentage()
    return 1 + self:GetAbility():GetLevel() * 1.5
end