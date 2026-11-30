pcall(require, "heroes/innates/innates_support")
innate_toppler_of_mountains = class({})
function innate_toppler_of_mountains:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_toppler_of_mountains:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_toppler_of_mountains:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_toppler_of_mountains", "heroes/innates/toppler_of_mountains", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_toppler_of_mountains_cooldown", "heroes/innates/toppler_of_mountains", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_toppler_of_mountains_truesight_aura", "heroes/innates/toppler_of_mountains", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_toppler_of_mountains_truesight_aura_effect", "heroes/innates/toppler_of_mountains", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_big_game_hunter_target", "heroes/innates/toppler_of_mountains", LUA_MODIFIER_MOTION_NONE)

function innate_toppler_of_mountains:GetIntrinsicModifierName()
	return "modifier_innate_toppler_of_mountains"
end

--------------------------------------------------------------------------------

modifier_innate_toppler_of_mountains = class({})

function modifier_innate_toppler_of_mountains:IsHidden() return true end
function modifier_innate_toppler_of_mountains:IsDebuff() return false end
function modifier_innate_toppler_of_mountains:IsPurgable() return false end
function modifier_innate_toppler_of_mountains:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_toppler_of_mountains:OnCreated(keys)
	self.parent = self:GetParent()
	self:OnRefresh(keys)
	if IsServer() then
		self:StartIntervalThink(1.5)
		self:SeekTarget()
	end
end

function modifier_innate_toppler_of_mountains:OnRefresh(keys)
	self.parent = self:GetParent()
	local ability = self:GetAbility()
	if not ability then return end

	local val = ability:GetSpecialValueFor("max_health_as_damage") or 4
	if not val or val == 0 then val = 4 end
	self.max_health_as_damage = 0.01 * val
	self.damage_cooldown = ability:GetSpecialValueFor("damage_cooldown") or 1.0
	if self.damage_cooldown <= 0 then self.damage_cooldown = 1.0 end

	self.target_all = false
	self.heal_pct = nil

	if ability:HasInnateUpgrade("tom_increased_effect") then
		local bonus = ability:GetSpecialValueFor("bonus_max_health_as_damage") or 1.25
		self.max_health_as_damage = self.max_health_as_damage + (0.01 * bonus)
	end

	if ability:HasInnateUpgrade("tom_target_all") then
		self.target_all = true
	end

	if ability:HasInnateUpgrade("tom_true_sight") then
		if IsServer() and not self.parent:HasModifier("modifier_innate_toppler_of_mountains_truesight_aura") then
			self.parent:AddNewModifier(self.parent, ability, "modifier_innate_toppler_of_mountains_truesight_aura", {})
		end
		self.heal_pct = 0.25
	end
end

function modifier_innate_toppler_of_mountains:OnIntervalThink()
	if not IsServer() then return end
	self:SeekTarget()
end

function modifier_innate_toppler_of_mountains:SeekTarget()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end

	local enemies = FindUnitsInRadius(
		self.parent:GetTeamNumber(),
		self.parent:GetAbsOrigin(),
		nil,
		1400,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		FIND_ANY_ORDER,
		false
	)

	if #enemies == 0 then return end

	if self.target_all then
		for _, enemy in ipairs(enemies) do
			if IsValidEntity(enemy) and enemy:IsAlive() then
				enemy:AddNewModifier(self.parent, self:GetAbility(), "modifier_big_game_hunter_target", { duration = 2.5 })
			end
		end
		return
	end

	local max_hp = -1
	local best_target = nil
	for _, enemy in ipairs(enemies) do
		if IsValidEntity(enemy) and enemy:IsAlive() then
			local hp = enemy:GetMaxHealth()
			if hp > max_hp then
				max_hp = hp
				best_target = enemy
			end
		end
	end

	if best_target then
		best_target:AddNewModifier(self.parent, self:GetAbility(), "modifier_big_game_hunter_target", { duration = 2.5 })
	end
end

function modifier_innate_toppler_of_mountains:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_innate_toppler_of_mountains:GetModifierTotalDamageOutgoing_Percentage()
	return 0
end

function modifier_innate_toppler_of_mountains:GetModifierTotalDamageOutgoing_PercentageMastery()
	return 0
end

function modifier_innate_toppler_of_mountains:OnTakeDamage(keys)
	if not IsServer() then return end
	if keys.attacker ~= self.parent or not keys.unit or keys.unit:IsNull() or not keys.unit:IsAlive() then return end
	if keys.unit:GetTeamNumber() == self.parent:GetTeamNumber() then return end
	if keys.damage_flags and bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION) ~= 0 then return end

	local is_marked = keys.unit:HasModifier("modifier_big_game_hunter_target") or self.target_all
	if not is_marked then return end
	if keys.unit:HasModifier("modifier_innate_toppler_of_mountains_cooldown") then return end

	keys.unit:AddNewModifier(self.parent, self:GetAbility(), "modifier_innate_toppler_of_mountains_cooldown", { duration = self.damage_cooldown })

	local damage = keys.unit:GetMaxHealth() * (self.max_health_as_damage or 0.04)
	if damage > 0 then
		local actual = ApplyDamage({
			victim = keys.unit,
			attacker = self.parent,
			damage = damage,
			damage_type = DAMAGE_TYPE_PURE,
			damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
			ability = self:GetAbility()
		})

		if self.heal_pct and self.heal_pct > 0 then
			self.parent:Heal(actual * self.heal_pct, self:GetAbility())
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, self.parent, actual * self.heal_pct, nil)
		end

		SendOverheadEventMessage(nil, OVERHEAD_ALERT_BONUS_SPELL_DAMAGE, keys.unit, actual, nil)
		local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_jinada_hit.vpcf", PATTACH_ABSORIGIN_FOLLOW, keys.unit)
		ParticleManager:ReleaseParticleIndex(pfx)
	end
end

--------------------------------------------------------------------------------

modifier_innate_toppler_of_mountains_cooldown = class({})
function modifier_innate_toppler_of_mountains_cooldown:IsHidden() return true end
function modifier_innate_toppler_of_mountains_cooldown:IsDebuff() return true end
function modifier_innate_toppler_of_mountains_cooldown:IsPurgable() return false end

--------------------------------------------------------------------------------

modifier_big_game_hunter_target = class({})
function modifier_big_game_hunter_target:IsHidden() return false end
function modifier_big_game_hunter_target:IsDebuff() return true end
function modifier_big_game_hunter_target:IsPurgable() return false end
function modifier_big_game_hunter_target:GetTexture() return "innates/innate_toppler_of_mountains" end

function modifier_big_game_hunter_target:OnCreated()
	if not IsServer() then return end
	local parent = self:GetParent()
	if not parent or parent:IsNull() then return end
	local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_bounty_hunter/bounty_hunter_track_shield.vpcf", PATTACH_OVERHEAD_FOLLOW, parent)
	self:AddParticle(pfx, false, false, -1, false, true)
end

--------------------------------------------------------------------------------

modifier_innate_toppler_of_mountains_truesight_aura = class({})
function modifier_innate_toppler_of_mountains_truesight_aura:IsHidden() return true end
function modifier_innate_toppler_of_mountains_truesight_aura:IsDebuff() return false end
function modifier_innate_toppler_of_mountains_truesight_aura:IsPurgable() return false end
function modifier_innate_toppler_of_mountains_truesight_aura:IsAura() return true end
function modifier_innate_toppler_of_mountains_truesight_aura:GetAuraRadius() return 1800 end
function modifier_innate_toppler_of_mountains_truesight_aura:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_innate_toppler_of_mountains_truesight_aura:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_innate_toppler_of_mountains_truesight_aura:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end
function modifier_innate_toppler_of_mountains_truesight_aura:GetModifierAura() return "modifier_innate_toppler_of_mountains_truesight_aura_effect" end

--------------------------------------------------------------------------------

modifier_innate_toppler_of_mountains_truesight_aura_effect = class({})
function modifier_innate_toppler_of_mountains_truesight_aura_effect:IsHidden() return true end
function modifier_innate_toppler_of_mountains_truesight_aura_effect:IsDebuff() return true end
function modifier_innate_toppler_of_mountains_truesight_aura_effect:IsPurgable() return false end
function modifier_innate_toppler_of_mountains_truesight_aura_effect:CheckState()
	return { [MODIFIER_STATE_INVISIBLE] = false }
end
