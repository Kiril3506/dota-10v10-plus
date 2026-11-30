LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_cd", "abilities/ability_npc_dota_ward_buff_cd.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_cd_aura_effect", "abilities/ability_npc_dota_ward_buff_cd.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_ward_buff_cd = class({})

function ability_npc_dota_ward_buff_cd:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_ward_buff_cd:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_ward_buff_cd"
end

modifier_ability_npc_dota_ward_buff_cd = class({})
function modifier_ability_npc_dota_ward_buff_cd:IsHidden() return true end
function modifier_ability_npc_dota_ward_buff_cd:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_cd:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_cd:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_cd:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_cd:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_cd:DestroyOnExpire() return false end

function modifier_ability_npc_dota_ward_buff_cd:IsAura() return true end
function modifier_ability_npc_dota_ward_buff_cd:GetModifierAura() return "modifier_ability_npc_dota_ward_buff_cd_aura_effect" end
function modifier_ability_npc_dota_ward_buff_cd:GetAuraRadius() return -1 end
function modifier_ability_npc_dota_ward_buff_cd:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_ward_buff_cd:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_ward_buff_cd:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_ability_npc_dota_ward_buff_cd:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED end

modifier_ability_npc_dota_ward_buff_cd_aura_effect = class({})
function modifier_ability_npc_dota_ward_buff_cd_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_ward_buff_cd_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_cd_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_cd_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_cd_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_cd_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_cd_aura_effect:DestroyOnExpire() return true end
function modifier_ability_npc_dota_ward_buff_cd_aura_effect:GetTexture() return "npc_dota_ward_buff_cd" end
function modifier_ability_npc_dota_ward_buff_cd_aura_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_ability_npc_dota_ward_buff_cd_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
    }
end

function modifier_ability_npc_dota_ward_buff_cd_aura_effect:GetModifierPercentageCooldown()
    return 8 * self:GetAbility():GetLevel()
end