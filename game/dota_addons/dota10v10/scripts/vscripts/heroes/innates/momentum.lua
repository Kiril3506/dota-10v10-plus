pcall(require, "heroes/innates/innates_support")
innate_momentum = class({})
function innate_momentum:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_momentum:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_momentum:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_momentum", "heroes/innates/momentum", LUA_MODIFIER_MOTION_NONE)

function innate_momentum:GetIntrinsicModifierName()
	return "modifier_innate_momentum"
end

--------------------------------------------------------------------------------

modifier_innate_momentum = class({})

function modifier_innate_momentum:IsHidden() return false end
function modifier_innate_momentum:IsDebuff() return false end
function modifier_innate_momentum:IsPurgable() return false end
function modifier_innate_momentum:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_momentum:GetTexture() return "innates/innate_momentum" end

function modifier_innate_momentum:OnCreated(keys)
	self.parent = self:GetParent()
	self.main_attribute = (self.parent.GetPrimaryAttribute and self.parent:GetPrimaryAttribute()) or DOTA_ATTRIBUTE_ALL
	self.consecutive_wins = 0
	self:OnRefresh(keys)
end

function modifier_innate_momentum:OnRefresh(keys)
	self.parent = self:GetParent()
	local ability = self:GetAbility()
	if not ability then return end

	local main_stat = ability:GetSpecialValueFor("main_stat_bonus") or 3.0
	local other_stat = ability:GetSpecialValueFor("other_stat_bonus") or 2.0
	if not main_stat or main_stat == 0 then main_stat = 3.0 end
	if not other_stat or other_stat == 0 then other_stat = 2.0 end

	self.main_stat_bonus = main_stat
	self.other_stat_bonus = other_stat

	if ability:HasInnateUpgrade("momentum_increased_effect") then
		self.main_stat_bonus = 3.75
		self.other_stat_bonus = 2.5
	end

	self.loss_immunity = ability:HasInnateUpgrade("momentum_loss_immunity")

	if ability:HasInnateUpgrade("momentum_all_or_nothing") then
		self.main_stat_bonus = 6.0
		self.other_stat_bonus = 4.0
		self.lose_all_stacks = true
	end

	self.str_bonus = (self.main_attribute == DOTA_ATTRIBUTE_STRENGTH and self.main_stat_bonus) or self.other_stat_bonus
	self.agi_bonus = (self.main_attribute == DOTA_ATTRIBUTE_AGILITY and self.main_stat_bonus) or self.other_stat_bonus
	self.int_bonus = (self.main_attribute == DOTA_ATTRIBUTE_INTELLECT and self.main_stat_bonus) or self.other_stat_bonus
end

function modifier_innate_momentum:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_EVENT_ON_HERO_KILLED,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_innate_momentum:OnTooltip()
	return self.main_stat_bonus * self:GetStackCount()
end

function modifier_innate_momentum:GetModifierBonusStats_Strength()
	return (self.str_bonus or 2.0) * self:GetStackCount()
end

function modifier_innate_momentum:GetModifierBonusStats_Agility()
	return (self.agi_bonus or 2.0) * self:GetStackCount()
end

function modifier_innate_momentum:GetModifierBonusStats_Intellect()
	return (self.int_bonus or 2.0) * self:GetStackCount()
end

function modifier_innate_momentum:OnHeroKilled(keys)
	if not IsServer() then return end
	if keys.attacker == self.parent and keys.target and keys.target:IsRealHero() and keys.target:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		self.consecutive_wins = (self.consecutive_wins or 0) + 1
		self:SetStackCount(self:GetStackCount() + self.consecutive_wins)
		local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_legion_commander/legion_commander_duel_victory.vpcf", PATTACH_OVERHEAD_FOLLOW, self.parent)
		ParticleManager:ReleaseParticleIndex(pfx)
	end
end

function modifier_innate_momentum:OnDeath(keys)
	if not IsServer() then return end
	if keys.unit == self.parent and not self.loss_immunity then
		self.consecutive_wins = 0
		if self.lose_all_stacks then
			self:SetStackCount(0)
		else
			self:SetStackCount(math.max(0, self:GetStackCount() - 2))
		end
	end
end
