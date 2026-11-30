LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_respawn", "abilities/ability_npc_dota_ward_buff_respawn.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_respawn_aura_effect", "abilities/ability_npc_dota_ward_buff_respawn.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_ward_buff_respawn = class({})

function ability_npc_dota_ward_buff_respawn:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_ward_buff_respawn:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_ward_buff_respawn"
end

modifier_ability_npc_dota_ward_buff_respawn = class({})
function modifier_ability_npc_dota_ward_buff_respawn:IsHidden() return true end
function modifier_ability_npc_dota_ward_buff_respawn:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_respawn:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_respawn:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_respawn:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_respawn:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_respawn:DestroyOnExpire() return false end

function modifier_ability_npc_dota_ward_buff_respawn:IsAura() return true end
function modifier_ability_npc_dota_ward_buff_respawn:GetModifierAura() return "modifier_ability_npc_dota_ward_buff_respawn_aura_effect" end
function modifier_ability_npc_dota_ward_buff_respawn:GetAuraRadius() return -1 end
function modifier_ability_npc_dota_ward_buff_respawn:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_ward_buff_respawn:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_ward_buff_respawn:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_ability_npc_dota_ward_buff_respawn:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED end

modifier_ability_npc_dota_ward_buff_respawn_aura_effect = class({})
function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:DestroyOnExpire() return true end
function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:GetTexture() return "npc_dota_ward_buff_respawn" end
function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_RESPAWNTIME_PERCENTAGE
    }
end

function modifier_ability_npc_dota_ward_buff_respawn_aura_effect:GetModifierPercentageRespawnTime()
    return ((10 + 5 * self:GetAbility():GetLevel()) / 100)
end