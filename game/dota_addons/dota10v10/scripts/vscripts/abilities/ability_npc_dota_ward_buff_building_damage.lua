LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_building_damage", "abilities/ability_npc_dota_ward_buff_building_damage.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_building_damage_aura_effect", "abilities/ability_npc_dota_ward_buff_building_damage.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_ward_buff_building_damage = class({})

function ability_npc_dota_ward_buff_building_damage:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_ward_buff_building_damage:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_ward_buff_building_damage"
end

modifier_ability_npc_dota_ward_buff_building_damage = class({})
function modifier_ability_npc_dota_ward_buff_building_damage:IsHidden() return true end
function modifier_ability_npc_dota_ward_buff_building_damage:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_building_damage:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_building_damage:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_building_damage:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_building_damage:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_building_damage:DestroyOnExpire() return false end

function modifier_ability_npc_dota_ward_buff_building_damage:IsAura() return true end
function modifier_ability_npc_dota_ward_buff_building_damage:GetModifierAura() return "modifier_ability_npc_dota_ward_buff_building_damage_aura_effect" end
function modifier_ability_npc_dota_ward_buff_building_damage:GetAuraRadius() return -1 end
function modifier_ability_npc_dota_ward_buff_building_damage:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_ward_buff_building_damage:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_ward_buff_building_damage:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_ability_npc_dota_ward_buff_building_damage:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED end

modifier_ability_npc_dota_ward_buff_building_damage_aura_effect = class({})
function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:DestroyOnExpire() return true end
function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:GetTexture() return "npc_dota_ward_buff_building_damage" end
function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE
    }
end

function modifier_ability_npc_dota_ward_buff_building_damage_aura_effect:GetModifierDamageOutgoing_Percentage(data)
    if data and data.target and data.target:IsBuilding() then
        return 8 * self:GetAbility():GetLevel()
    end
end