LinkLuaModifier( "modifier_ability_npc_dota_building_healer", "abilities/ability_npc_dota_building_healer.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_building_healer_aura_effect", "abilities/ability_npc_dota_building_healer.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_building_healer = class({})

function ability_npc_dota_building_healer:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_building_healer:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_building_healer"
end

modifier_ability_npc_dota_building_healer = class({})
function modifier_ability_npc_dota_building_healer:IsHidden() return true end
function modifier_ability_npc_dota_building_healer:IsDebuff() return false end
function modifier_ability_npc_dota_building_healer:IsPurgable() return false end
function modifier_ability_npc_dota_building_healer:IsPurgeException() return false end
function modifier_ability_npc_dota_building_healer:IsStunDebuff() return false end
function modifier_ability_npc_dota_building_healer:RemoveOnDeath() return true end
function modifier_ability_npc_dota_building_healer:DestroyOnExpire() return true end

function modifier_ability_npc_dota_building_healer:IsAura() return true end
function modifier_ability_npc_dota_building_healer:GetModifierAura() return "modifier_ability_npc_dota_building_healer_aura_effect" end
function modifier_ability_npc_dota_building_healer:GetAuraRadius() return -1 end
function modifier_ability_npc_dota_building_healer:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_building_healer:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_building_healer:GetAuraSearchType() return DOTA_UNIT_TARGET_BUILDING end
function modifier_ability_npc_dota_building_healer:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_INVULNERABLE end

modifier_ability_npc_dota_building_healer_aura_effect = class({})
function modifier_ability_npc_dota_building_healer_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_building_healer_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_building_healer_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_building_healer_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_building_healer_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_building_healer_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_building_healer_aura_effect:DestroyOnExpire() return true end

function modifier_ability_npc_dota_building_healer_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
    }
end

function modifier_ability_npc_dota_building_healer_aura_effect:GetModifierConstantHealthRegen()
    return self:GetAbility():GetLevel() * 3 + 2
end