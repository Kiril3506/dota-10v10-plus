LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_m_res", "abilities/ability_npc_dota_ward_buff_m_res.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_m_res_aura_effect", "abilities/ability_npc_dota_ward_buff_m_res.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_ward_buff_m_res = class({})

function ability_npc_dota_ward_buff_m_res:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_ward_buff_m_res:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_ward_buff_m_res"
end

modifier_ability_npc_dota_ward_buff_m_res = class({})
function modifier_ability_npc_dota_ward_buff_m_res:IsHidden() return true end
function modifier_ability_npc_dota_ward_buff_m_res:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_m_res:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_m_res:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_m_res:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_m_res:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_m_res:DestroyOnExpire() return false end

function modifier_ability_npc_dota_ward_buff_m_res:IsAura() return true end
function modifier_ability_npc_dota_ward_buff_m_res:GetModifierAura() return "modifier_ability_npc_dota_ward_buff_m_res_aura_effect" end
function modifier_ability_npc_dota_ward_buff_m_res:GetAuraRadius() return -1 end
function modifier_ability_npc_dota_ward_buff_m_res:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_ward_buff_m_res:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_ward_buff_m_res:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_ability_npc_dota_ward_buff_m_res:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED end

modifier_ability_npc_dota_ward_buff_m_res_aura_effect = class({})
function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:DestroyOnExpire() return true end
function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:GetTexture() return "npc_dota_ward_buff_m_res" end
function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
    }
end

function modifier_ability_npc_dota_ward_buff_m_res_aura_effect:GetModifierMagicalResistanceBonus()
    return 10 + 10 * self:GetAbility():GetLevel()
end