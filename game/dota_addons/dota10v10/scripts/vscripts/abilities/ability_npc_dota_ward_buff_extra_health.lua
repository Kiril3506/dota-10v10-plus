LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_extra_health", "abilities/ability_npc_dota_ward_buff_extra_health.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_extra_health_aura_effect", "abilities/ability_npc_dota_ward_buff_extra_health.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_ward_buff_extra_health = class({})

function ability_npc_dota_ward_buff_extra_health:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_ward_buff_extra_health:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_ward_buff_extra_health"
end

modifier_ability_npc_dota_ward_buff_extra_health = class({})
function modifier_ability_npc_dota_ward_buff_extra_health:IsHidden() return true end
function modifier_ability_npc_dota_ward_buff_extra_health:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_extra_health:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_extra_health:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_extra_health:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_extra_health:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_extra_health:DestroyOnExpire() return false end

function modifier_ability_npc_dota_ward_buff_extra_health:IsAura() return true end
function modifier_ability_npc_dota_ward_buff_extra_health:GetModifierAura() return "modifier_ability_npc_dota_ward_buff_extra_health_aura_effect" end
function modifier_ability_npc_dota_ward_buff_extra_health:GetAuraRadius() return -1 end
function modifier_ability_npc_dota_ward_buff_extra_health:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_ward_buff_extra_health:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_ward_buff_extra_health:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_ability_npc_dota_ward_buff_extra_health:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED end

modifier_ability_npc_dota_ward_buff_extra_health_aura_effect = class({})
function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:DestroyOnExpire() return true end
function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:GetTexture() return "npc_dota_ward_buff_extra_health" end
function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_EXTRA_HEALTH_PERCENTAGE 
    }
end

function modifier_ability_npc_dota_ward_buff_extra_health_aura_effect:GetModifierExtraHealthPercentage()
    if self:GetParent():GetUnitName() == "npc_dota_hero_morphling" then
        return 0
    end
    if self:GetParent():GetUnitName() == "npc_dota_hero_rubick" then
        return 0
    end
    return 8 * self:GetAbility():GetLevel()
end