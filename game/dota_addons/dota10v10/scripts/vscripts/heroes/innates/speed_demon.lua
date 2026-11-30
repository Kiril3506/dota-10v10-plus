pcall(require, "heroes/innates/innates_support")
innate_speed_demon = class({})
function innate_speed_demon:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_speed_demon:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_speed_demon:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_speed_demon", "heroes/innates/speed_demon", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_speed_demon_cooldown", "heroes/innates/speed_demon", LUA_MODIFIER_MOTION_NONE)

function innate_speed_demon:GetIntrinsicModifierName()
	return "modifier_innate_speed_demon"
end

function innate_speed_demon:CreateSpeedDemonSummon()
	local caster = self:GetCaster()
	if not caster or caster:IsNull() or not caster:IsAlive() then return end

	local position = caster:GetAbsOrigin() + RandomVector(200)
	local movespeed = caster:GetIdealSpeed()

	local unit = CreateUnitByName("npc_chc_speed_demon_summon", position, true, caster, caster, caster:GetTeamNumber())
	if not unit then return end

	local damage = math.max(30, 0.5 * movespeed)

	unit:SetBaseMaxHealth(600 + caster:GetLevel() * 30)
	unit:SetMaxHealth(600 + caster:GetLevel() * 30)
	unit:SetHealth(unit:GetMaxHealth())
	unit:SetBaseDamageMin(damage)
	unit:SetBaseDamageMax(damage)
	unit:SetBaseMoveSpeed(movespeed)

	self.summoned_demons = self.summoned_demons or {}
	-- keep at most 2 demons alive
	while #self.summoned_demons >= 2 do
		local old = table.remove(self.summoned_demons, 1)
		if IsValidEntity(old) and old:IsAlive() then old:ForceKill(false) end
	end
	table.insert(self.summoned_demons, unit)

	local blink_pfx = ParticleManager:CreateParticle("particles/econ/events/ti10/blink_dagger_start_ti10_lvl2.vpcf", PATTACH_ABSORIGIN, caster)
	ParticleManager:ReleaseParticleIndex(blink_pfx)
end

function innate_speed_demon:DestroyAllDemons()
	for _, unit in pairs(self.summoned_demons or {}) do
		if IsValidEntity(unit) and unit:IsAlive() then unit:ForceKill(false) end
	end
	self.summoned_demons = {}
end

--------------------------------------------------------------------------------

modifier_innate_speed_demon = class({})

function modifier_innate_speed_demon:IsHidden() return false end
function modifier_innate_speed_demon:IsDebuff() return false end
function modifier_innate_speed_demon:IsPurgable() return false end
function modifier_innate_speed_demon:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_speed_demon:GetTexture() return "innates/innate_speed_demon" end

function modifier_innate_speed_demon:OnCreated(keys)
	self.parent = self:GetParent()
	self:OnRefresh(keys)

	if IsServer() then
		local dota_time = math.max(0, GameRules:GetDOTATime(false, false))
		local initial_stacks = math.floor(dota_time / 60) + 3
		self:SetStackCount(math.max(1, initial_stacks))

		self.units_traveled = 0
		self.travel_timer = 0
		self.demon_timer = 0
		self.previous_position = self.parent:GetAbsOrigin()
		self:StartIntervalThink(0.1)
	end
end

function modifier_innate_speed_demon:OnRefresh(keys)
	self.parent = self:GetParent()
	local ability = self:GetAbility()
	if not ability then return end

	local stat_bonus = ability:GetSpecialValueFor("bonus_stats") or 1.5
	if not stat_bonus or stat_bonus == 0 then stat_bonus = 1.5 end
	self.bonus_stats_per_stack = stat_bonus

	local spd_bonus = ability:GetSpecialValueFor("bonus_speed") or 1.5
	if not spd_bonus or spd_bonus == 0 then spd_bonus = 1.5 end
	self.bonus_speed_per_stack = spd_bonus

	if ability:HasInnateUpgrade("sd_increased_effect") then
		self.bonus_stats_per_stack = 2.1
		self.bonus_speed_per_stack = 2.1
	end

	self.do_sonic_boom = ability:HasInnateUpgrade("sd_sonic_boom")
	self.demonic_summoning = ability:HasInnateUpgrade("sd_demonic_summoning")
end

function modifier_innate_speed_demon:OnIntervalThink()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end

	local current_pos = self.parent:GetAbsOrigin()
	local dist = (current_pos - self.previous_position):Length2D()
	self.previous_position = current_pos

	-- Sonic boom tracking
	if self.do_sonic_boom and not self.parent:HasModifier("modifier_innate_speed_demon_cooldown") then
		self.units_traveled = (self.units_traveled or 0) + dist
		self.travel_timer = (self.travel_timer or 0) + 0.1

		if self.units_traveled >= 750 and self.travel_timer <= 1.2 then
			self:DoSonicBoom()
			self.units_traveled = 0
			self.travel_timer = 0
		elseif self.travel_timer > 1.2 then
			self.units_traveled = 0
			self.travel_timer = 0
		end
	end

	-- Demonic summoning tracking (every 15s)
	if self.demonic_summoning then
		self.demon_timer = (self.demon_timer or 0) + 0.1
		if self.demon_timer >= 15.0 then
			self.demon_timer = 0
			local ability = self:GetAbility()
			if ability and ability.CreateSpeedDemonSummon then
				ability:CreateSpeedDemonSummon()
			end
		end
	end
end

function modifier_innate_speed_demon:DoSonicBoom()
	local ability = self:GetAbility()
	if not ability then return end

	self.parent:AddNewModifier(self.parent, ability, "modifier_innate_speed_demon_cooldown", { duration = 5.0 })

	local total_stats = self.parent:GetStrength() + self.parent:GetAgility() + self.parent:GetIntellect(false)
	local damage = total_stats * 3

	local enemies = FindUnitsInRadius(
		self.parent:GetTeamNumber(),
		self.parent:GetAbsOrigin(),
		nil,
		750,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		0,
		0,
		false
	)

	for _, enemy in ipairs(enemies) do
		ApplyDamage({
			victim = enemy,
			attacker = self.parent,
			damage = damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = ability
		})
	end

	EmitSoundOn("Hero_Earthshaker.EchoSlam", self.parent)
	local pfx = ParticleManager:CreateParticle("particles/econ/items/spirit_breaker/spirit_breaker_iron_surge/spirit_breaker_charge_iron.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
	ParticleManager:ReleaseParticleIndex(pfx)
end

function modifier_innate_speed_demon:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_EVENT_ON_HERO_KILLED
	}
end

function modifier_innate_speed_demon:GetModifierIgnoreMovespeedLimit() return 1 end

function modifier_innate_speed_demon:GetModifierMoveSpeedBonus_Constant()
	return (self.bonus_speed_per_stack or 1.5) * self:GetStackCount()
end

function modifier_innate_speed_demon:GetModifierBonusStats_Strength()
	return (self.bonus_stats_per_stack or 1.5) * self:GetStackCount()
end

function modifier_innate_speed_demon:GetModifierBonusStats_Agility()
	return (self.bonus_stats_per_stack or 1.5) * self:GetStackCount()
end

function modifier_innate_speed_demon:GetModifierBonusStats_Intellect()
	return (self.bonus_stats_per_stack or 1.5) * self:GetStackCount()
end

function modifier_innate_speed_demon:OnHeroKilled(keys)
	if not IsServer() then return end
	if keys.attacker == self.parent and keys.target and keys.target:IsRealHero() and keys.target:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		self:IncrementStackCount()
	end
end

function modifier_innate_speed_demon:OnDestroy()
	if not IsServer() then return end
	local ability = self:GetAbility()
	if ability and ability.DestroyAllDemons then
		ability:DestroyAllDemons()
	end
end

--------------------------------------------------------------------------------

modifier_innate_speed_demon_cooldown = class({})
function modifier_innate_speed_demon_cooldown:IsHidden() return true end
function modifier_innate_speed_demon_cooldown:IsDebuff() return true end
function modifier_innate_speed_demon_cooldown:IsPurgable() return false end
