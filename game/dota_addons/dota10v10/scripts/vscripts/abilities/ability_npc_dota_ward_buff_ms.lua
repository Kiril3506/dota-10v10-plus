LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_ms", "abilities/ability_npc_dota_ward_buff_ms.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_ms_aura_effect", "abilities/ability_npc_dota_ward_buff_ms.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_ward_buff_ms = class({})

function ability_npc_dota_ward_buff_ms:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_ward_buff_ms:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_ward_buff_ms"
end

modifier_ability_npc_dota_ward_buff_ms = class({})
function modifier_ability_npc_dota_ward_buff_ms:IsHidden() return true end
function modifier_ability_npc_dota_ward_buff_ms:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_ms:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_ms:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_ms:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_ms:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_ms:DestroyOnExpire() return false end

function modifier_ability_npc_dota_ward_buff_ms:IsAura() return true end
function modifier_ability_npc_dota_ward_buff_ms:GetModifierAura() return "modifier_ability_npc_dota_ward_buff_ms_aura_effect" end
function modifier_ability_npc_dota_ward_buff_ms:GetAuraRadius() return -1 end
function modifier_ability_npc_dota_ward_buff_ms:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_ward_buff_ms:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_ward_buff_ms:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_ability_npc_dota_ward_buff_ms:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED end

modifier_ability_npc_dota_ward_buff_ms_aura_effect = class({})
function modifier_ability_npc_dota_ward_buff_ms_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_ward_buff_ms_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_ms_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_ms_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_ms_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_ms_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_ms_aura_effect:DestroyOnExpire() return true end
function modifier_ability_npc_dota_ward_buff_ms_aura_effect:GetTexture() return "npc_dota_ward_buff_ms" end
function modifier_ability_npc_dota_ward_buff_ms_aura_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_ability_npc_dota_ward_buff_ms_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_ability_npc_dota_ward_buff_ms_aura_effect:GetModifierMoveSpeedBonus_Percentage()
    return 8 * self:GetAbility():GetLevel()
end