LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_cast_aoe", "abilities/ability_npc_dota_ward_buff_cast_aoe.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect", "abilities/ability_npc_dota_ward_buff_cast_aoe.lua", LUA_MODIFIER_MOTION_NONE )

ability_npc_dota_ward_buff_cast_aoe = class({})

function ability_npc_dota_ward_buff_cast_aoe:OnUpgrade()
    self:RefreshIntrinsicModifier()
    if self:GetLevel() == 0 then
        self:GetCaster():RemoveModifierByName(self:GetIntrinsicModifierName())
    end
end

function ability_npc_dota_ward_buff_cast_aoe:GetIntrinsicModifierName()
	return "modifier_ability_npc_dota_ward_buff_cast_aoe"
end

modifier_ability_npc_dota_ward_buff_cast_aoe = class({})
function modifier_ability_npc_dota_ward_buff_cast_aoe:IsHidden() return true end
function modifier_ability_npc_dota_ward_buff_cast_aoe:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_cast_aoe:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_cast_aoe:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_cast_aoe:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_cast_aoe:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_cast_aoe:DestroyOnExpire() return false end

function modifier_ability_npc_dota_ward_buff_cast_aoe:IsAura() return true end
function modifier_ability_npc_dota_ward_buff_cast_aoe:GetModifierAura() return "modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect" end
function modifier_ability_npc_dota_ward_buff_cast_aoe:GetAuraRadius() return -1 end
function modifier_ability_npc_dota_ward_buff_cast_aoe:GetAuraDuration() return 0.5 end
function modifier_ability_npc_dota_ward_buff_cast_aoe:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_FRIENDLY end
function modifier_ability_npc_dota_ward_buff_cast_aoe:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO end
function modifier_ability_npc_dota_ward_buff_cast_aoe:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED end

modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect = class({})
function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:IsHidden() return false end
function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:IsDebuff() return false end
function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:IsPurgable() return false end
function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:IsPurgeException() return false end
function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:IsStunDebuff() return false end
function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:RemoveOnDeath() return true end
function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:DestroyOnExpire() return true end
function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:GetTexture() return "npc_dota_ward_buff_cast_aoe" end
function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:OnCreated()
    self.abi_special_value_aoe_increase = {}
    self.aoe = {75,100,125}
    self.cast = {225,350,475}
end

function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:IsAOEIncrease(ability, ability_special_value)
    local ability_name = ability:GetAbilityName()
    if not self.abi_special_value_aoe_increase[ability_name] then
        self.abi_special_value_aoe_increase[ability_name] = {}
        ability_key_values = GetAbilityKeyValuesByName(ability_name)
        local ability_values = ability_key_values.AbilityValues or {}
        for name, value in pairs(ability_values) do
            if value.affected_by_aoe_increase then
                self.abi_special_value_aoe_increase[ability_name][name] = true
            else 
                self.abi_special_value_aoe_increase[ability_name][name] = false
            end
        end
    end
    if value ~= 0 then
        return self.abi_special_value_aoe_increase[ability_name][ability_special_value]
    end
    return false
end

function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
        MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
        MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING
    }
end

function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:GetModifierOverrideAbilitySpecial(data)
	if data.ability and data.ability_special_value and self:IsAOEIncrease(data.ability, data.ability_special_value) then
		return 1
	end
end

function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:GetModifierOverrideAbilitySpecialValue(data)
    if not data.ability:GetCaster() == self:GetParent() then return end
    if data.ability_special_value == "AbilityBehavior" then
        return data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
    end
    if data.ability and data.ability:GetCaster() == self:GetParent() then
        local value = data.ability:GetLevelSpecialValueNoOverride(data.ability_special_value, data.ability_special_level)
        value = value + self.aoe[self:GetAbility():GetLevel()]
        return value
    end
end

function modifier_ability_npc_dota_ward_buff_cast_aoe_aura_effect:GetModifierCastRangeBonusStacking()
    return self.cast[self:GetAbility():GetLevel()]
end