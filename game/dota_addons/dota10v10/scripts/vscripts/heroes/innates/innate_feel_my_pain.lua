pcall(require, "heroes/innates/innates_support")
---@class innate_feel_my_pain:CDOTA_Ability_Lua
innate_feel_my_pain = class({})
function innate_feel_my_pain:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_feel_my_pain:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_feel_my_pain:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_feel_my_pain", "heroes/innates/innate_feel_my_pain", LUA_MODIFIER_MOTION_NONE)

function innate_feel_my_pain:GetIntrinsicModifierName()
	return "modifier_innate_feel_my_pain"
end

---@class modifier_innate_feel_my_pain:CDOTA_Modifier_Lua
modifier_innate_feel_my_pain = class({})

function modifier_innate_feel_my_pain:IsHidden() return true end
function modifier_innate_feel_my_pain:IsPurgable() return false end
function modifier_innate_feel_my_pain:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_feel_my_pain:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_HEALTH_BONUS,
	}
end

function modifier_innate_feel_my_pain:OnCreated()
	self.caster = self:GetCaster()
	self.ability = self:GetAbility()

	self:OnRefresh()

	if IsClient() then return end
	if self.caster:IsIllusion() then return end

	self.caster_damage_table = {
		attacker = self.caster,
		ability = self.ability,
		victim = self.caster,
		damage_type = DAMAGE_TYPE_MAGICAL,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_HPLOSS,
	}

	self.enemy_damage_table = {
		attacker = self.caster,
		ability = self.ability,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
	}

	self:StartIntervalThink(1)
end

function modifier_innate_feel_my_pain:OnRefresh()
	self.damage_pct = (self.ability:GetSpecialValueFor("damage_pct") or 35) * 0.01
	self.radius = self.ability:GetSpecialValueFor("radius") or 450
	self.self_dps_pct = (self.ability:GetSpecialValueFor("self_dps_pct") or 0) * 0.01
	self.damage_resist = 0

	if self.ability:HasInnateUpgrade("fmp_masochist") then
		self.self_dps_pct = (self.ability:GetSpecialValueFor("masochist_self_dps") or 2) * 0.01
	end

	if self.ability:HasInnateUpgrade("fmp_unbreakable") then
		self.damage_resist = (self.ability:GetSpecialValueFor("unbreakable_self_damage_resist") or 15) * 0.01
	end

	if self.ability:HasInnateUpgrade("fmp_deathly") then
		self.deathly_flag = true
		self.deathly_health_reduction = 0
	end
end

function modifier_innate_feel_my_pain:OnIntervalThink()
	if not self.caster:IsAlive() or self.caster:HasModifier("modifier_fountain_aura_buff") then return end
	if not self.self_dps_pct or self.self_dps_pct <= 0 then return end
	
	self.caster_damage_table.damage = self.caster:GetMaxHealth() * self.self_dps_pct
	ApplyDamage(self.caster_damage_table)

	if self.deathly_flag then
		self.deathly_health_reduction = (self.deathly_health_reduction or 0) - self.caster_damage_table.damage
		self.caster:CalculateStatBonus(true)
	end
end

function modifier_innate_feel_my_pain:GetModifierIncomingDamageConstant(event)
	if IsClient() then return end
	if event.attacker ~= self.caster then return end
	if self.caster:IsIllusion() then return end

	local magic_res = self.caster:GetMagicalArmorValue()
	local damage_multiplier = math.max(0, 1.0 - magic_res) * (1 - (self.damage_resist or 0))
	local new_event_damage = event.damage * (damage_multiplier - 1)

	return new_event_damage
end

function modifier_innate_feel_my_pain:OnTakeDamage(event)
	if event.unit ~= self.caster then return end
	if self.caster:IsIllusion() then return end
	if event.attacker == self.caster then return end -- Don't loop reflect self damage
	if not event.original_damage or event.original_damage <= 0 then return end

	local damage = event.original_damage * (self.damage_pct or 0.35)
	
	local targets = FindUnitsInRadius(
		self.caster:GetTeamNumber(),
		self.caster:GetAbsOrigin(),
		nil,
		self.radius or 450,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_ALL,
		DOTA_UNIT_TARGET_FLAG_NONE,
		FIND_ANY_ORDER,
		false
	)
	
	for _, target in pairs(targets) do
		if target and target:IsAlive() and not target:IsMagicImmune() then
			self.enemy_damage_table.victim = target
			local magic_res = target:GetMagicalArmorValue()
			local adjusted_damage = damage * math.max(0, 1.0 - magic_res)
			self.enemy_damage_table.damage = self.deathly_flag and damage or adjusted_damage
			self.enemy_damage_table.damage_type = self.deathly_flag and DAMAGE_TYPE_PURE or DAMAGE_TYPE_MAGICAL
			
			ApplyDamage(self.enemy_damage_table)
		end
	end
end

function modifier_innate_feel_my_pain:OnDeath(event)
	if event.unit == self.caster then
		self.deathly_health_reduction = 0
		self.caster:CalculateStatBonus(true)
	end
end

function modifier_innate_feel_my_pain:GetModifierHealthBonus()
	return self.deathly_health_reduction or 0
end
