pcall(require, "heroes/innates/innates_support")
innate_sunk_cost = class({})
function innate_sunk_cost:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_sunk_cost:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_sunk_cost:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_sunk_cost", "heroes/innates/sunk_cost", LUA_MODIFIER_MOTION_NONE)

function innate_sunk_cost:GetIntrinsicModifierName()
	return "modifier_innate_sunk_cost"
end

--------------------------------------------------------------------------------

modifier_innate_sunk_cost = class({})

function modifier_innate_sunk_cost:IsHidden() return false end
function modifier_innate_sunk_cost:IsDebuff() return false end
function modifier_innate_sunk_cost:IsPurgable() return false end
function modifier_innate_sunk_cost:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_sunk_cost:GetTexture() return "innates/innate_sunk_cost" end

function modifier_innate_sunk_cost:OnCreated(keys)
	self.parent = self:GetParent()
	self.main_attribute = self.parent:GetPrimaryAttribute()
	self.accumulated_gold = 0
	self:OnRefresh(keys)

	if IsServer() then
		local dota_time = math.max(0, GameRules:GetDOTATime(false, false))
		self:SetStackCount(math.max(2, math.floor(dota_time / 45)))
	end
end

function modifier_innate_sunk_cost:OnRefresh(keys)
	self.parent = self:GetParent()
	local ability = self:GetAbility()
	if not ability then return end

	local main_stat = ability:GetSpecialValueFor("main_stat_bonus") or 0.9
	local other_stat = ability:GetSpecialValueFor("other_stat_bonus") or 0.6
	if not main_stat or main_stat == 0 then main_stat = 0.9 end
	if not other_stat or other_stat == 0 then other_stat = 0.6 end

	self.main_stat_bonus = main_stat
	self.other_stat_bonus = other_stat

	if ability:HasInnateUpgrade("sc_increased_effect") then
		self.main_stat_bonus = 1.35
		self.other_stat_bonus = 0.9
	end

	self.high_roller = ability:HasInnateUpgrade("sc_high_bet")
	self.all_in = ability:HasInnateUpgrade("sc_all_in")

	self.str_bonus = (self.main_attribute == DOTA_ATTRIBUTE_STRENGTH and self.main_stat_bonus) or self.other_stat_bonus
	self.agi_bonus = (self.main_attribute == DOTA_ATTRIBUTE_AGILITY and self.main_stat_bonus) or self.other_stat_bonus
	self.int_bonus = (self.main_attribute == DOTA_ATTRIBUTE_INTELLECT and self.main_stat_bonus) or self.other_stat_bonus
end

function modifier_innate_sunk_cost:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_EVENT_ON_HERO_KILLED,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_innate_sunk_cost:OnTooltip()
	return self.main_stat_bonus * self:GetStackCount()
end

function modifier_innate_sunk_cost:GetModifierBonusStats_Strength()
	return (self.str_bonus or 0.6) * self:GetStackCount()
end

function modifier_innate_sunk_cost:GetModifierBonusStats_Agility()
	return (self.agi_bonus or 0.6) * self:GetStackCount()
end

function modifier_innate_sunk_cost:GetModifierBonusStats_Intellect()
	return (self.int_bonus or 0.6) * self:GetStackCount()
end

function modifier_innate_sunk_cost:OnHeroKilled(keys)
	if not IsServer() then return end
	if keys.attacker == self.parent and keys.target and keys.target:IsRealHero() and keys.target:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		local gain = self.high_roller and 6 or 3
		self:SetStackCount(self:GetStackCount() + gain)

		if self.all_in then
			local bonus_gold = 150
			self.parent:ModifyGold(bonus_gold, false, DOTA_ModifyGold_HeroKill)
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, self.parent, bonus_gold, nil)
		end
	end
end
