pcall(require, "heroes/innates/innates_support")
innate_slow_burn = class({})
function innate_slow_burn:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_slow_burn:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_slow_burn:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_slow_burn", "heroes/innates/slow_burn", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_slow_burn_debuff", "heroes/innates/slow_burn", LUA_MODIFIER_MOTION_NONE)

function innate_slow_burn:GetIntrinsicModifierName()
	return "modifier_innate_slow_burn"
end

--------------------------------------------------------------------------------

modifier_innate_slow_burn = class({})

function modifier_innate_slow_burn:IsHidden() return self:GetStackCount() <= 0 end
function modifier_innate_slow_burn:IsDebuff() return false end
function modifier_innate_slow_burn:IsPurgable() return false end
function modifier_innate_slow_burn:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_slow_burn:GetTexture() return "innates/innate_slow_burn" end

function modifier_innate_slow_burn:OnCreated()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.bonus_damage = 0
	self.bonus_aoe = 0
	self.combat_timer = 0
	self:OnRefresh()

	if IsServer() then
		self:StartIntervalThink(1.0)
	end
end

function modifier_innate_slow_burn:OnRefresh()
	local ability = self:GetAbility()
	if not ability then return end

	local gain = ability:GetSpecialValueFor("bonus_damage_gain") or 2.5
	if not gain or gain == 0 then gain = 2.5 end
	self.bonus_damage_gain = gain

	if ability:HasInnateUpgrade("sb_increased_effect") then
		local bonus = ability:GetSpecialValueFor("bonus_damage_gain_upgrade") or 1.25
		self.bonus_damage_gain = self.bonus_damage_gain + bonus
	end

	self.has_debuff = ability:HasInnateUpgrade("sb_debuff")
	self.has_aoe = ability:HasInnateUpgrade("sb_aoe_gain")
end

function modifier_innate_slow_burn:OnIntervalThink()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end

	local now = GameRules:GetGameTime()
	local in_combat = (self.last_combat_time and (now - self.last_combat_time <= 6.0))

	if in_combat then
		self.combat_timer = self.combat_timer + 1
		self.bonus_damage = math.min(150, self.combat_timer * self.bonus_damage_gain)
		if self.has_aoe then
			self.bonus_aoe = math.min(250, self.combat_timer * 4)
		end
	else
		if self.combat_timer > 0 then
			self.combat_timer = math.max(0, self.combat_timer - 2)
			self.bonus_damage = self.combat_timer * self.bonus_damage_gain
			self.bonus_aoe = self.combat_timer * 4
		end
	end

	self:SetStackCount(math.floor(self.bonus_damage))
end

function modifier_innate_slow_burn:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_CAST_RANGE_BONUS,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_innate_slow_burn:OnTooltip()
	return self.bonus_damage or 0
end

function modifier_innate_slow_burn:GetModifierTotalDamageOutgoing_Percentage()
	return self.bonus_damage or 0
end

function modifier_innate_slow_burn:GetModifierTotalDamageOutgoing_PercentageMastery()
	return self.bonus_damage or 0
end

function modifier_innate_slow_burn:GetModifierCastRangeBonus()
	return self.bonus_aoe or 0
end

function modifier_innate_slow_burn:OnAttackLanded(keys)
	if not IsServer() then return end
	if keys.attacker == self.parent and keys.target and keys.target:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		self.last_combat_time = GameRules:GetGameTime()
		if self.has_debuff then
			local debuff = keys.target:AddNewModifier(self.parent, self.ability, "modifier_innate_slow_burn_debuff", { duration = 5.0 })
			if debuff and not debuff:IsNull() and debuff:GetStackCount() < 10 then
				debuff:IncrementStackCount()
			end
		end
	end
end

function modifier_innate_slow_burn:OnTakeDamage(keys)
	if not IsServer() then return end
	if keys.unit == self.parent or (keys.attacker == self.parent and keys.unit:GetTeamNumber() ~= self.parent:GetTeamNumber()) then
		self.last_combat_time = GameRules:GetGameTime()
		if keys.attacker == self.parent and self.has_debuff and keys.inflictor and keys.unit then
			local debuff = keys.unit:AddNewModifier(self.parent, self.ability, "modifier_innate_slow_burn_debuff", { duration = 5.0 })
			if debuff and not debuff:IsNull() and debuff:GetStackCount() < 10 then
				debuff:IncrementStackCount()
			end
		end
	end
end

--------------------------------------------------------------------------------

modifier_innate_slow_burn_debuff = class({})

function modifier_innate_slow_burn_debuff:IsHidden() return false end
function modifier_innate_slow_burn_debuff:IsDebuff() return true end
function modifier_innate_slow_burn_debuff:IsPurgable() return true end
function modifier_innate_slow_burn_debuff:GetTexture() return "innates/innate_slow_burn" end

function modifier_innate_slow_burn_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
	}
end

function modifier_innate_slow_burn_debuff:GetModifierMoveSpeedBonus_Percentage()
	return -10 * self:GetStackCount()
end

function modifier_innate_slow_burn_debuff:GetModifierAttackSpeedBonus_Constant()
	return -50 * self:GetStackCount()
end
