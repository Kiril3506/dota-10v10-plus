pcall(require, "heroes/innates/innates_support")
innate_trickster = class({})

function innate_trickster:HasInnateUpgrade(upgrade_name)
    if not self or not self._innate_upgrades then return false end
    if self._innate_upgrades[upgrade_name] == true then return true end
    if _G.INNATE_UPGRADE_ALIASES then
        local a = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if a and self._innate_upgrades[a] == true then return true end
    end
    if _G.REVERSE_INNATE_UPGRADE_ALIASES then
        local r = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r and self._innate_upgrades[r] == true then return true end
    end
    return false
end

function innate_trickster:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
    if _G.INNATE_UPGRADE_ALIASES then
        local a = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if a then self._innate_upgrades[a] = true end
    end
    if _G.REVERSE_INNATE_UPGRADE_ALIASES then
        local r = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r then self._innate_upgrades[r] = true end
    end
end

function innate_trickster:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_trickster", "heroes/innates/trickster", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_trickster_particle", "heroes/innates/trickster", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_trickster_swap_debuff", "heroes/innates/trickster", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_trickster_swap_cooldown", "heroes/innates/trickster", LUA_MODIFIER_MOTION_NONE)

function innate_trickster:GetIntrinsicModifierName()
	return "modifier_innate_trickster"
end

modifier_innate_trickster = class({})

function modifier_innate_trickster:IsHidden() return self:GetStackCount() == 0 end
function modifier_innate_trickster:IsDebuff() return false end
function modifier_innate_trickster:IsPurgable() return false end
function modifier_innate_trickster:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_trickster:OnCreated(keys)
	self.parent = self:GetParent()
	self:OnRefresh(keys)

	if IsServer() then
		self:SetStackCount(0)
		self.in_combat_until = 0
		self:StartIntervalThink(self.stack_time or 1.0)
	end
end

function modifier_innate_trickster:HasUpgradeMaxStacks()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("trickster_max_stacks") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["trickster_max_stacks"] or ab._chosen_upgrade_index == 1) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_trickster")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("trickster_max_stacks") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["trickster_max_stacks"] or hero_ab._chosen_upgrade_index == 1) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_trickster:HasUpgradeEvasion()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("trickster_evasion") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["trickster_evasion"] or ab._chosen_upgrade_index == 2) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_trickster")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("trickster_evasion") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["trickster_evasion"] or hero_ab._chosen_upgrade_index == 2) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_trickster:HasUpgradeSwaps()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("trickster_swaps") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["trickster_swaps"] or ab._chosen_upgrade_index == 3) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_trickster")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("trickster_swaps") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["trickster_swaps"] or hero_ab._chosen_upgrade_index == 3) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_trickster:OnRefresh(keys)
	local ability = self:GetAbility()
	self.ability = ability
	self.parent = self:GetParent()

	self.stack_ms = (ability and ability:GetLevelSpecialValueFor("stack_ms", 1)) or 10
	self.stack_as = (ability and ability:GetLevelSpecialValueFor("stack_as", 1)) or 20
	self.stack_damage = (ability and ability:GetLevelSpecialValueFor("stack_damage", 1)) or 3
	self.stack_accuracy = (ability and ability:GetLevelSpecialValueFor("stack_accuracy", 1)) or 2
	self.stack_evasion = 0
	self.stack_magic_resistance = 0
	self.stack_time = (ability and ability:GetLevelSpecialValueFor("stack_time", 1)) or 1.0

	-- Базовый максимум: 10 стаков (при удвоении в бою: 20).
	-- При первом улучшении ("Сверхконцентрация"): максимум 16 стаков (при удвоении в бою: ровно 32 стака).
	if self:HasUpgradeMaxStacks() then
		self.max_stacks = 16
	else
		self.max_stacks = 10
	end
	self.full_multiplier = 2

	if self:HasUpgradeEvasion() then
		self.stack_evasion = 3
		self.stack_magic_resistance = 3
	end

	self.has_swaps = self:HasUpgradeSwaps()
end

function modifier_innate_trickster:OnIntervalThink()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end

	local now = GameRules:GetGameTime()
	local is_in_combat = (now <= (self.in_combat_until or 0))

	if is_in_combat then
		if self:GetStackCount() < self.max_stacks then
			self:IncrementStackCount()
		end

		if self:GetStackCount() == self.max_stacks and not self.is_maxed then
			self.is_maxed = true
			self:SetStackCount(self.full_multiplier * self.max_stacks)
			self.parent:EmitSound("Trickster.Proc")
			self.parent:AddNewModifier(self.parent, nil, "modifier_innate_trickster_particle", {})
		end
	else
		-- Out of combat: stacks gradually decay
		self.is_maxed = false
		if self:GetStackCount() > 0 then
			self:DecrementStackCount()
			if self:GetStackCount() == 0 then
				self.parent:RemoveModifierByName("modifier_innate_trickster_particle")
			end
		end
	end
end

function modifier_innate_trickster:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_EVENT_ON_RESPAWN,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

function modifier_innate_trickster:OnTakeDamage(event)
	if not IsServer() then return end
	if event.unit == self.parent or event.attacker == self.parent then
		self.in_combat_until = GameRules:GetGameTime() + 6.0
	end
end

function modifier_innate_trickster:OnAttackLanded(event)
	if not IsServer() then return end
	if event.attacker == self.parent or event.target == self.parent then
		self.in_combat_until = GameRules:GetGameTime() + 6.0
	end

	-- Теперь я здесь (trickster_swaps)
	if event.attacker == self.parent and event.target and not event.target:IsNull() and event.target:IsAlive() then
		if self.has_swaps and not self.parent:HasModifier("modifier_innate_trickster_swap_cooldown") then
			if event.target:GetTeamNumber() ~= self.parent:GetTeamNumber() and not event.target:IsMagicImmune() then
				self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_trickster_swap_cooldown", { duration = 12.0 })

				local pos1 = self.parent:GetAbsOrigin()
				local pos2 = event.target:GetAbsOrigin()

				FindClearSpaceForUnit(self.parent, pos2, true)
				FindClearSpaceForUnit(event.target, pos1, true)

				self.parent:EmitSound("Hero_VengefulSpirit.NetherSwap")
				event.target:EmitSound("Hero_VengefulSpirit.NetherSwap")

				local p1 = ParticleManager:CreateParticle("particles/units/heroes/hero_vengeful/vengeful_nether_swap.vpcf", PATTACH_ABSORIGIN, self.parent)
				ParticleManager:SetParticleControl(p1, 0, pos1)
				ParticleManager:SetParticleControl(p1, 1, pos2)
				ParticleManager:ReleaseParticleIndex(p1)

				event.target:AddNewModifier(self.parent, self.ability, "modifier_innate_trickster_swap_debuff", { duration = 2.0 })
			end
		end
	end
end

function modifier_innate_trickster:OnDeath(event)
	if event.unit == self.parent then
		self:SetStackCount(0)
		self.is_maxed = false
		self.parent:RemoveModifierByName("modifier_innate_trickster_particle")
	end
end

function modifier_innate_trickster:OnRespawn(event)
	if event.unit == self.parent then
		self:SetStackCount(0)
		self.is_maxed = false
		self.in_combat_until = 0
	end
end

function modifier_innate_trickster:GetModifierDamageOutgoing_Percentage()
	return (self.stack_damage or 3) * self:GetStackCount()
end

function modifier_innate_trickster:GetModifierMoveSpeedBonus_Constant()
	return (self.stack_ms or 10) * self:GetStackCount()
end

function modifier_innate_trickster:GetModifierAttackSpeedBonus_Constant()
	return (self.stack_as or 20) * self:GetStackCount()
end

function modifier_innate_trickster:GetModifierEvasion_Constant()
	return (self.stack_evasion or 0) * self:GetStackCount()
end

function modifier_innate_trickster:GetModifierMagicalResistanceBonus()
	return (self.stack_magic_resistance or 0) * self:GetStackCount()
end

function modifier_innate_trickster:GetModifierIgnoreMovespeedLimit()
	return 1
end

function modifier_innate_trickster:OnTooltip()
	return self:GetModifierDamageOutgoing_Percentage()
end

modifier_innate_trickster_particle = class({})
function modifier_innate_trickster_particle:IsHidden() return true end
function modifier_innate_trickster_particle:IsPurgable() return false end
function modifier_innate_trickster_particle:GetEffectName()
	return "particles/units/heroes/hero_slark/slark_shadow_dance.vpcf"
end

modifier_innate_trickster_swap_debuff = class({})
function modifier_innate_trickster_swap_debuff:IsHidden() return false end
function modifier_innate_trickster_swap_debuff:IsDebuff() return true end
function modifier_innate_trickster_swap_debuff:IsPurgable() return true end
function modifier_innate_trickster_swap_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DISARMED,
		MODIFIER_PROPERTY_MISS_PERCENTAGE
	}
end
function modifier_innate_trickster_swap_debuff:GetModifierDisarmed() return 1 end
function modifier_innate_trickster_swap_debuff:GetModifierMiss_Percentage() return 100 end

modifier_innate_trickster_swap_cooldown = class({})
function modifier_innate_trickster_swap_cooldown:IsHidden() return false end
function modifier_innate_trickster_swap_cooldown:IsDebuff() return false end
function modifier_innate_trickster_swap_cooldown:IsPurgable() return false end
