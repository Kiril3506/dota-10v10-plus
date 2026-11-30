pcall(require, "heroes/innates/innates_support")
innate_winner = class({})
function innate_winner:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_winner:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_winner:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_winner", "heroes/innates/winner", LUA_MODIFIER_MOTION_NONE)

function innate_winner:GetIntrinsicModifierName()
	return "modifier_innate_winner"
end

modifier_innate_winner = class({})

function modifier_innate_winner:IsHidden() return false end
function modifier_innate_winner:IsDebuff() return false end
function modifier_innate_winner:IsPurgable() return false end
function modifier_innate_winner:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_winner:OnCreated(keys)
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.creep_counter = 0
	self:OnRefresh(keys)
end

function modifier_innate_winner:OnRefresh(keys)
	self.bonus_damage = self.ability:GetSpecialValueFor("bonus_damage") or 5
	self.creep_bonus = self.ability:HasInnateUpgrade("winner_creep_bonus")

	if self.ability:HasInnateUpgrade("winner_effect") or self.ability:HasInnateUpgrade("winner_increased_bonus") then
		self.bonus_damage = self.bonus_damage + (self.ability:GetSpecialValueFor("bonus_damage_upgrade") or 3)
	end

	if self.ability:HasInnateUpgrade("winner_loses_stacks") or self.ability:HasInnateUpgrade("winner_risky_play") then
		self.loses_stacks = true
	end
end

function modifier_innate_winner:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

function modifier_innate_winner:GetModifierTotalDamageOutgoing_Percentage()
	return self:GetStackCount() * (self.bonus_damage or 5)
end

function modifier_innate_winner:OnDeath(event)
	if not IsServer() then return end
	if not event.unit or not event.attacker then return end

	-- When self dies
	if event.unit == self.parent then
		if self.loses_stacks then
			self:SetStackCount(math.max(0, self:GetStackCount() - 1))
		end
		return
	end

	-- When parent kills an enemy
	if event.attacker == self.parent and event.unit:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		if event.unit:IsRealHero() then
			local add = self.loses_stacks and 2 or 1
			self:SetStackCount(self:GetStackCount() + add)
			self.parent:EmitSound("Hero_LegionCommander.Duel.Victory")
		elseif self.creep_bonus and (event.unit:IsCreep() or event.unit:IsAncient()) then
			self.creep_counter = (self.creep_counter or 0) + 1
			if self.creep_counter >= 15 then
				self.creep_counter = 0
				self:IncrementStackCount()
			end
		end
	end
end

function modifier_innate_winner:OnTooltip()
	return self:GetModifierTotalDamageOutgoing_Percentage()
end
