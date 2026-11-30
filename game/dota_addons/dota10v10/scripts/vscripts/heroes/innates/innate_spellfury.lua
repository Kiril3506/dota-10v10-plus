pcall(require, "heroes/innates/innates_support")

innate_spellfury = class({})

function innate_spellfury:HasInnateUpgrade(upgrade_name)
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

function innate_spellfury:AddInnateUpgrade(upgrade_name)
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

function innate_spellfury:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_spellfury", "heroes/innates/innate_spellfury", LUA_MODIFIER_MOTION_NONE)

function innate_spellfury:GetIntrinsicModifierName()
	return "modifier_innate_spellfury"
end

--------------------------------------------------------------------------------

modifier_innate_spellfury = class({})

function modifier_innate_spellfury:IsHidden() return self:GetStackCount() <= 0 end
function modifier_innate_spellfury:IsPurgable() return false end
function modifier_innate_spellfury:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_spellfury:GetTexture() return "innates/innate_spellfury" end

function modifier_innate_spellfury:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_ABILITY_EXECUTED,
		MODIFIER_EVENT_ON_HERO_KILLED,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
	}
end

function modifier_innate_spellfury:OnCreated()
	self:SetHasCustomTransmitterData(true)

	self.caster = self:GetCaster()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()

	self.permanent_stacks = 0
	self.temp_stacks = 0

	self.barrier_hp = 0
	self.max_barrier_hp = 0

	self:OnRefresh()

	if IsServer() then
		pcall(function()
			self.fx = ParticleManager:CreateParticle("particles/custom/innates/spellfury_buff.vpcf", PATTACH_POINT_FOLLOW, self.caster)
			ParticleManager:SetParticleControlEnt(self.fx, 4, self.caster, PATTACH_POINT_FOLLOW, "attach_attack1", Vector(0,0,0), false)
			ParticleManager:SetParticleControlEnt(self.fx, 5, self.caster, PATTACH_POINT_FOLLOW, "attach_attack2", Vector(0,0,0), false)
		end)
	end
end

function modifier_innate_spellfury:HasUpgrade(upgrade_name)
	local ab = self:GetAbility()
	if ab and ab.HasInnateUpgrade and ab:HasInnateUpgrade(upgrade_name) then
		return true
	end
	if ab and ab._innate_upgrades and ab._innate_upgrades[upgrade_name] then
		return true
	end
	return false
end

function modifier_innate_spellfury:OnRefresh()
	self.victorious_flag = self:HasUpgrade("spf_victorious")
	self.protective_flag = self:HasUpgrade("spf_protective")
	self.temporal_flag   = self:HasUpgrade("spf_temporal")

	if self.temporal_flag then
		self.movespeed = 40
		self.cast_speed = 0.20
		self.spell_amp = 20
		self.lifesteal = 10
		self.stack_duration = 12
	else
		self.movespeed = 10
		self.cast_speed = 0.05
		self.spell_amp = 5
		self.lifesteal = 2.5
		self.stack_duration = 15
	end

	self.lifesteal_creep_reduction = 60
	self.stacks_per_win = self.victorious_flag and 4 or 2
	self.barrier_hp_pct = 0.08
end

function modifier_innate_spellfury:UpdateTotalStacks()
	if not IsServer() then return end
	local total = (self.permanent_stacks or 0) + (self.temp_stacks or 0)
	self:SetStackCount(total)

	if self.fx then
		pcall(function()
			ParticleManager:SetParticleControl(self.fx, 1, Vector(total, 0, 0))
		end)
	end

	self:SendBuffRefreshToClients()
end

function modifier_innate_spellfury:AddFuryStack(duration)
	if not IsServer() then return end
	duration = duration or self.stack_duration or 15

	self.temp_stacks = (self.temp_stacks or 0) + 1
	self:UpdateTotalStacks()

	if self.protective_flag and self.caster and not self.caster:IsNull() then
		local barrier = self.caster:GetMaxHealth() * (self.barrier_hp_pct or 0.08)
		self.barrier_hp = (self.barrier_hp or 0) + barrier
		self.max_barrier_hp = (self.max_barrier_hp or 0) + barrier
		self:SendBuffRefreshToClients()
	end

	if Timers and Timers.CreateTimer then
		Timers:CreateTimer(duration, function()
			if not self or self:IsNull() then return end
			if self.temp_stacks and self.temp_stacks > 0 then
				self.temp_stacks = self.temp_stacks - 1
				self:UpdateTotalStacks()
			end
		end)
	end
end

-- Compatibility method so any call to AddIndependentStack works flawlessly
function modifier_innate_spellfury:AddIndependentStack(duration, max_stacks, refresh, data)
	self:AddFuryStack(duration)
end

function modifier_innate_spellfury:IsAbilityException(ability_name)
	if not ability_name then return true end
	if ability_name == "obsidian_destroyer_arcane_orb" then return true end
	if ability_name == "centaur_hoof_stomp" then return true end
	return false
end

function modifier_innate_spellfury:IsAbilityCooldownException(ability_name, cooldown)
	if ability_name == "beastmaster_wild_axes" and cooldown == 0 then return true end
	return false
end

function modifier_innate_spellfury:OnAbilityExecuted(event)
	if not IsServer() then return end
	local cast_ability = event.ability
	if not cast_ability or event.unit ~= self.caster or cast_ability:IsItem() then return end

	local cast_ability_name = cast_ability:GetAbilityName()
	if self:IsAbilityException(cast_ability_name) then return end

	local level = cast_ability:GetLevel()
	local cooldown = cast_ability:GetCooldown(level)
	local manacost = cast_ability:GetManaCost(level)

	if not cast_ability.charges and not self:IsAbilityCooldownException(cast_ability_name, cooldown) then
		if (cooldown == 0 or (cooldown < 2 and manacost == 0) or cast_ability:IsToggle()) then
			return
		end
	end

	self:AddFuryStack(self.stack_duration)
end

function modifier_innate_spellfury:OnHeroKilled(keys)
	if not IsServer() then return end
	if keys.attacker == self.caster and keys.target and keys.target:IsRealHero() and keys.target:GetTeamNumber() ~= self.caster:GetTeamNumber() then
		local gain = self.victorious_flag and 4 or 2
		self.permanent_stacks = (self.permanent_stacks or 0) + gain
		self:UpdateTotalStacks()
	end
end

function modifier_innate_spellfury:OnTakeDamage(keys)
	if not IsServer() then return end
	if keys.attacker ~= self.caster or keys.unit == self.caster then return end
	if keys.damage_category ~= DOTA_DAMAGE_CATEGORY_SPELL then return end
	if not keys.unit or keys.unit:IsNull() or not keys.unit:IsAlive() then return end

	if bit and bit.band and bit.band(keys.damage_flags or 0, DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL) ~= 0 then
		return
	end

	local lifesteal_pct = (self:GetStackCount() * (self.lifesteal or 2.5)) * 0.01
	if lifesteal_pct <= 0 then return end

	local heal = keys.damage * lifesteal_pct
	if keys.unit:IsCreep() then
		heal = heal * (1 - (self.lifesteal_creep_reduction or 60) * 0.01)
	end

	if heal > 0 and self.caster:IsAlive() then
		self.caster:Heal(heal, self.ability)
		pcall(function()
			local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.caster)
			ParticleManager:ReleaseParticleIndex(pfx)
		end)
	end
end

function modifier_innate_spellfury:OnRoundEndForTeam()
	self.temp_stacks = 0
	self.barrier_hp = 0
	self.max_barrier_hp = 0
	self:UpdateTotalStacks()
end

function modifier_innate_spellfury:OnRoundStart()
	self:OnRoundEndForTeam()
end

function modifier_innate_spellfury:GetModifierMoveSpeedBonus_Constant()
	return self:GetStackCount() * (self.movespeed or 10)
end

function modifier_innate_spellfury:GetModifierPercentageCasttime()
	local cs = self.cast_speed or 0.05
	return (1 - ((1 - cs) ^ self:GetStackCount())) * 100
end

function modifier_innate_spellfury:GetModifierSpellAmplify_Percentage()
	return self:GetStackCount() * (self.spell_amp or 5)
end

function modifier_innate_spellfury:GetModifierSpellLifestealPercentage()
	return self:GetStackCount() * (self.lifesteal or 2.5)
end

function modifier_innate_spellfury:OnTooltip(event)
	return self:GetStackCount() * (self.lifesteal or 2.5)
end

function modifier_innate_spellfury:GetModifierIncomingDamageConstant(event)
	if not self.protective_flag then return 0 end

	if IsClient() then
		if event.report_max and self.barrier_hp > 0 then return self.max_barrier_hp end
		return self.barrier_hp
	end

	if event.damage <= 0 then return 0 end
	if not self.caster or self.caster:IsNull() or not self.caster:IsAlive() then return 0 end

	if (self.barrier_hp or 0) > event.damage then
		self.barrier_hp = self.barrier_hp - event.damage
		self:SendBuffRefreshToClients()
		return -event.damage
	elseif (self.barrier_hp or 0) > 0 then
		local absorbed = self.barrier_hp
		self.barrier_hp = 0
		self:SendBuffRefreshToClients()
		return -absorbed
	end
	return 0
end

function modifier_innate_spellfury:AddCustomTransmitterData()
	return {
		barrier_hp = self.barrier_hp or 0,
		max_barrier_hp = self.max_barrier_hp or 0,
	}
end

function modifier_innate_spellfury:HandleCustomTransmitterData(data)
	self.barrier_hp = data.barrier_hp or 0
	self.max_barrier_hp = data.max_barrier_hp or 0
end
