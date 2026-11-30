pcall(require, "heroes/innates/innates_support")
innate_brawler = class({})
function innate_brawler:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_brawler:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_brawler:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_brawler", "heroes/innates/brawler", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_brawler_taunt", "heroes/innates/brawler", LUA_MODIFIER_MOTION_NONE)

function innate_brawler:GetIntrinsicModifierName()
	return "modifier_innate_brawler"
end

modifier_innate_brawler = class({})

function modifier_innate_brawler:IsHidden() return self:GetStackCount() == 0 end
function modifier_innate_brawler:IsDebuff() return false end
function modifier_innate_brawler:IsPurgable() return false end
function modifier_innate_brawler:RemoveOnDeath() return true end
function modifier_innate_brawler:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_brawler:OnCreated(keys)
	self:OnRefresh(keys)
end

function modifier_innate_brawler:OnRefresh(keys)
	local ability = self:GetAbility()
	if (not ability) or ability:IsNull() then return end

	self.stacks_creep = ability:GetSpecialValueFor("stacks_creep")
	self.stacks_hero = ability:GetSpecialValueFor("stacks_hero")
	self.attack_speed_stack = ability:GetSpecialValueFor("attack_speed_stack")
	self.damage_stack = ability:GetSpecialValueFor("damage_stack")
	self.move_speed_stack = ability:GetSpecialValueFor("move_speed_stack")
	self.buff_duration = ability:GetSpecialValueFor("buff_duration")

	if ability:HasInnateUpgrade("brawler_increased_effect") then
		self.attack_speed_stack = self.attack_speed_stack + ability:GetSpecialValueFor("bonus_attack_speed_stack")
		self.damage_stack = self.damage_stack + ability:GetSpecialValueFor("bonus_damage_stack")
		self.move_speed_stack = self.move_speed_stack + ability:GetSpecialValueFor("bonus_move_speed_stack")
	end

	if ability:HasInnateUpgrade("brawler_attack_stacks") then
		self.bully_stack_chance = ability:GetSpecialValueFor("bully_stack_chance")
	end

	if ability:HasInnateUpgrade("brawler_taunt") then
		local multiplier = ability:GetSpecialValueFor("effect_multiplier")
		self.attack_speed_stack = self.attack_speed_stack * multiplier
		self.damage_stack = self.damage_stack * multiplier
		self.move_speed_stack = self.move_speed_stack * multiplier
		self.status_resistance = ability:GetSpecialValueFor("status_resistance")
		self.taunt_duration = ability:GetSpecialValueFor("taunt_duration")
		self.taunt_chance = ability:GetSpecialValueFor("taunt_chance")
	end
end

function modifier_innate_brawler:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_AVOID_DAMAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
	}
end

modifier_innate_brawler.taunt_exceptions = {
	npc_dota_witch_doctor_death_ward = true,
}

function modifier_innate_brawler:GetModifierAvoidDamage(keys)
	if keys.damage_category == DOTA_DAMAGE_CATEGORY_SPELL then return 0 end

	local stacks = keys.attacker:IsHero() and self.stacks_hero or self.stacks_creep
	self:AddIndependentStack(self.buff_duration, nil, false, {stacks = stacks})

	if not self.taunt_chance or not RollPercentage(self.taunt_chance) then return 0 end
	
	if self.taunt_exceptions[keys.attacker:GetUnitName()] then return 0 end

	local caster = self:GetCaster()
	local modifier = caster:AddNewModifier(caster, self:GetAbility(), "modifier_innate_brawler_taunt", {duration = self.taunt_duration})
	if modifier then modifier:SetTarget(keys.attacker) end

	return 0
end

function modifier_innate_brawler:GetModifierProcAttack_Feedback(event)
	if not self.bully_stack_chance or not RollPercentage(self.bully_stack_chance) then return end

	self:AddIndependentStack(self.buff_duration, nil, false, {stacks = self.stacks_creep})
end

function modifier_innate_brawler:GetModifierStatusResistanceStacking()
	return self.status_resistance
end

-- ability exceptions:
-- tombstone
function modifier_innate_brawler:OnAbilityExceptionHit()
	self:AddIndependentStack(self.buff_duration, nil, false, {stacks = self.stacks_creep})
end

function modifier_innate_brawler:GetModifierAttackSpeedBonus_Constant()
	return self:GetStackCount() * self.attack_speed_stack
end

function modifier_innate_brawler:GetModifierDamageOutgoing_Percentage()
	return self:GetStackCount() * self.damage_stack
end

function modifier_innate_brawler:GetModifierMoveSpeedBonus_Percentage()
	return self:GetStackCount() * self.move_speed_stack
end

function modifier_innate_brawler:GetModifierIgnoreMovespeedLimit()
	return 1
end

modifier_innate_brawler_taunt = class({})

function modifier_innate_brawler_taunt:IsHidden() return false end
function modifier_innate_brawler_taunt:IsDebuff() return true end

function modifier_innate_brawler_taunt:CheckState()
	return {
		[MODIFIER_STATE_TAUNTED] = true,
	}
end

function modifier_innate_brawler_taunt:SetTarget(target)
	local parent = self:GetParent()
	parent:Interrupt()
	parent:SetForceAttackTarget(target)
	parent:MoveToTargetToAttack(target)
	self.target = target

	self:StartIntervalThink(0.1)
end

function modifier_innate_brawler_taunt:OnDestroy()
	if IsClient() then return end
	self:GetParent():SetForceAttackTarget(nil)
end

function modifier_innate_brawler_taunt:OnIntervalThink()
	if not IsValidEntity(self.target) or not self.target:IsAlive() then
		self:Destroy()
	end
end
