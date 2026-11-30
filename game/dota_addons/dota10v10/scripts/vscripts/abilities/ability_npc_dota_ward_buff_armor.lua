LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_armor", "abilities/ability_npc_dota_ward_buff_armor.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_armor_aura_effect", "abilities/ability_npc_dota_ward_buff_armor.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_ward_buff_armor = class({})

function ability_npc_dota_ward_buff_armor:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_ward_buff_armor:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_ward_buff_armor"
end

modifier_ability_npc_dota_ward_buff_armor = class({})
function modifier_ability_npc_dota_ward_buff_armor:IsHidden() return true end
function modifier_ability_npc_dota_ward_buff_armor:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_armor:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_armor:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_armor:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_armor:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_armor:DestroyOnExpire() return false end

function modifier_ability_npc_dota_ward_buff_armor:IsAura() return true end
function modifier_ability_npc_dota_ward_buff_armor:GetModifierAura() return "modifier_ability_npc_dota_ward_buff_armor_aura_effect" end
function modifier_ability_npc_dota_ward_buff_armor:GetAuraRadius() return -1 end
function modifier_ability_npc_dota_ward_buff_armor:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_ward_buff_armor:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_ward_buff_armor:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_ability_npc_dota_ward_buff_armor:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED end

modifier_ability_npc_dota_ward_buff_armor_aura_effect = class({})
function modifier_ability_npc_dota_ward_buff_armor_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_ward_buff_armor_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_armor_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_armor_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_armor_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_armor_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_armor_aura_effect:DestroyOnExpire() return true end
function modifier_ability_npc_dota_ward_buff_armor_aura_effect:GetTexture() return "npc_dota_ward_buff_armor" end
function modifier_ability_npc_dota_ward_buff_armor_aura_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_ability_npc_dota_ward_buff_armor_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_ability_npc_dota_ward_buff_armor_aura_effect:GetModifierPhysicalArmorBonus()
    return 6 + 9 * self:GetAbility():GetLevel()
end