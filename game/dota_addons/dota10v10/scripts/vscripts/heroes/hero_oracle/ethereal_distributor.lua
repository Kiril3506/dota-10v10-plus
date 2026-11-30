LinkLuaModifier("modifier_oracle_ethereal_distributor", "heroes/hero_oracle/ethereal_distributor", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_ethereal_distributor_buff", "heroes/hero_oracle/ethereal_distributor", LUA_MODIFIER_MOTION_NONE)

oracle_ethereal_distributor = class({
	GetIntrinsicModifierName = function() return "modifier_oracle_ethereal_distributor" end
})

-- Талант на сопротивление магии
function oracle_ethereal_distributor:GetBonusMagicResist()
    local magic_resist_talent = self:GetCaster():FindAbilityByName("special_bonus_unique_oracle_3")
    return magic_resist_talent and magic_resist_talent:GetLevel() > 0 and 15 or 0
end

-- Автоматическая прокачка с ультой
function oracle_ethereal_distributor:OnInventoryContentsChanged()
	if not IsServer() then return end
	
	local caster = self:GetCaster()
	local ultimate = caster:FindAbilityByName("oracle_wheel_of_fortune")
	
	if ultimate then
		local ultimate_level = ultimate:GetLevel()
		if self:GetLevel() ~= ultimate_level then
			self:SetLevel(ultimate_level)
		end
	end
end

function oracle_ethereal_distributor:OnUpgrade()
	if not IsServer() then return end
	
	local caster = self:GetCaster()
	local ultimate = caster:FindAbilityByName("oracle_astral_help")
	
	if ultimate and self:GetLevel() > ultimate:GetLevel() then
		ultimate:SetLevel(self:GetLevel())
	end
end

modifier_oracle_ethereal_distributor = class({
	IsHidden = function() return true end,
	IsPurgable = function() return false end,
	IsAura = function() return true end,
	GetAuraRadius = function(self) return self.ability:GetSpecialValueFor("radius") end,
	GetAuraSearchFlags = function(self) return self.ability:GetAbilityTargetFlags() end,
	GetAuraSearchTeam = function(self) return self.ability:GetAbilityTargetTeam() end,
	GetAuraSearchType = function(self) return self.ability:GetAbilityTargetType() end,
	GetModifierAura = function() return "modifier_oracle_ethereal_distributor_buff" end,
	GetAuraDuration = function() return 0 end
})

function modifier_oracle_ethereal_distributor:OnCreated()
	self.ability = self:GetAbility()
	self.parent = self:GetParent()

	self:OnRefresh()
end

function modifier_oracle_ethereal_distributor:OnRefresh()
	self.radius = self.ability:GetSpecialValueFor("radius")
end

function modifier_oracle_ethereal_distributor:GetAuraEntityReject(hEntity)
	return hEntity == self.parent or (not hEntity:IsRealHero())
end

modifier_oracle_ethereal_distributor_buff = class({
	IsHidden = function() return false end,
	IsPurgable = function() return false end,
	DeclareFunctions = function() return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_TOOLTIP
	} end
})

function modifier_oracle_ethereal_distributor_buff:OnCreated()
	self.ability = self:GetAbility()
	self.tooltip = 0

	self:OnRefresh()
end

function modifier_oracle_ethereal_distributor_buff:OnRefresh()
	self.stats_to_allies_pct = self.ability:GetSpecialValueFor("stats_to_allies_pct")
	self.bonus_magic_resist = self.ability:GetBonusMagicResist()
end

function modifier_oracle_ethereal_distributor_buff:OnTooltip()
	local result = 0
	if (self.tooltip == 0) then
		result = self:GetModifierBonusStats_Strength()
	end
	if (self.tooltip == 1) then
		result = self:GetModifierBonusStats_Agility()
	end
	if (self.tooltip == 2) then
		result = self:GetModifierBonusStats_Intellect()
	end
	self.tooltip = self.tooltip + 1
	if (self.tooltip > 2) then
		self.tooltip = 0
	end
	return result
end

function modifier_oracle_ethereal_distributor_buff:GetModifierBonusStats_Strength()
	local bonus = self:GetCaster():GetStrength() / 100 * self.stats_to_allies_pct
	bonus = math.floor(bonus)
	return bonus
end

function modifier_oracle_ethereal_distributor_buff:GetModifierBonusStats_Agility()
	local bonus = self:GetCaster():GetAgility() / 100 * self.stats_to_allies_pct
	bonus = math.floor(bonus)
	return bonus
end

function modifier_oracle_ethereal_distributor_buff:GetModifierBonusStats_Intellect()
	local bonus = self:GetCaster():GetIntellect(false) / 100 * self.stats_to_allies_pct
	bonus = math.floor(bonus)
	return bonus
end

function modifier_oracle_ethereal_distributor_buff:GetModifierMagicalResistanceBonus()
	return self.bonus_magic_resist
end