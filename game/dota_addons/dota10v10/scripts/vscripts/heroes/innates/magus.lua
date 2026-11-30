pcall(require, "heroes/innates/innates_support")
innate_magus = class({})
function innate_magus:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_magus:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_magus:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_magus", "heroes/innates/magus", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_magus_cooldown", "heroes/innates/magus", LUA_MODIFIER_MOTION_NONE)

function innate_magus:GetIntrinsicModifierName()
	return "modifier_innate_magus"
end

---@class modifier_innate_magus:CDOTA_Modifier_Lua
modifier_innate_magus = class({})

function modifier_innate_magus:IsHidden() return not self.silent_caster or self:GetStackCount() <= 0 end
function modifier_innate_magus:IsDebuff() return IsClient() and self:GetStackCount() > 0 end
function modifier_innate_magus:IsPurgable() return false end
function modifier_innate_magus:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_magus:RemoveOnDeath() return false end

function modifier_innate_magus:OnCreated(keys)
	self.ability_unit_map = {}
	self._cooldowns = {}
	self:OnRefresh(keys)
end

function modifier_innate_magus:OnRefresh(keys)
	self.ability = self:GetAbility()
	self.parent = self:GetParent()

	if (not self.ability) or self.ability:IsNull() then return end

	self.proc_chance = self.ability:GetSpecialValueFor("ability_proc_chance") or 0
	self.proc_cooldown = self.ability:GetSpecialValueFor("proc_cooldown") or 0
	self.proc_cooldown_hero = self.ability:GetSpecialValueFor("proc_cooldown_hero") or 0

	if self.ability:HasInnateUpgrade("magus_proc_chance") then
		self.proc_chance = self.ability:GetSpecialValueFor("ability_proc_chance_upgrade")
	end

	if self.ability:HasInnateUpgrade("magus_silence") then
		self.silent_caster = true
		self.proc_chance = self.ability:GetSpecialValueFor("proc_chance_silence")

		-- this should only be invoked once, if innate upgrade is selected mid-round
		if IsServer() and not self._initial_silence and true then
			self:OnRoundStart()
		end
	end

	if self.ability:HasInnateUpgrade("magus_individual") then
		self.proc_chance = self.ability:GetSpecialValueFor("proc_chance_individual")
		self.independent_cooldown = true
	end

	if IsClient() then return end

	if not self.wisp_particle and not self.parent:HasModifier("modifier_innate_magus_cooldown") then self:CreateWisp() end
end

function modifier_innate_magus:CreateWisp()
	local parent = self:GetParent()
	self.wisp_particle = ParticleManager:CreateParticle("particles/custom/innates/magus_wisp_rotate.vpcf", PATTACH_POINT_FOLLOW, parent)
	ParticleManager:SetParticleControlEnt(self.wisp_particle, 4, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), false)
end

function modifier_innate_magus:DeclareFunctions()
	if IsServer() then return {	MODIFIER_PROPERTY_PROCATTACK_FEEDBACK } end
end

function modifier_innate_magus:CheckState()
	if self.silent_caster then 
		return {
			[MODIFIER_STATE_SILENCED] = self:GetStackCount() > 0,
		}
	end
end

function modifier_innate_magus:GetModifierProcAttack_Feedback(keys)
	if self.parent:GetTeam() == keys.target:GetTeam() then return end
	if keys.damage_type == DAMAGE_TYPE_PURE then return end

	if not self.parent:IsAlive() then return end
	if self.parent:IsSilenced() and not self.silent_caster then return end
	
	if self.independent_cooldown then
		local ability_list = self:SelectSpells(self.parent, keys.target, keys.inflictor)
		if #ability_list <= 0 then return end

		for _, ability in pairs(ability_list) do
			local ability_name = ability:GetAbilityName()
			local roll_result = RollPercentage(self.proc_chance)
			local is_on_cd = self:IsOnCooldown(ability_name) 
			
			if roll_result and not is_on_cd then
				self:UseCastableSpell(self.parent, keys.target, ability)
			end
		end

		return
	end

	if self.parent:HasModifier("modifier_innate_magus_cooldown") then return end

	if RollPercentage(self.proc_chance) then
		local spell_list = self:SelectSpells(self.parent, keys.target, keys.inflictor)
		if #spell_list <= 0 then return end
		spell = spell_list[math.random(#spell_list)]

		self:UseCastableSpell(self.parent, keys.target, spell)
	end
end


function modifier_innate_magus:IsOnCooldown(ability_name)
	if not ability_name then return false end

	local cd_entry = self._cooldowns[ability_name]

	if not cd_entry or cd_entry:IsNull() then return false end

	return true
end


function modifier_innate_magus:PutOnCooldown(ability_name, cooldown_duration)
	local m = self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_magus_cooldown", {duration = cooldown_duration})
	if self.independent_cooldown then
		self._cooldowns[ability_name] = m
	end
end


function modifier_innate_magus:UseCastableSpell(caster, victim, spell)
	if not spell then return end

	local proc_pfx = ParticleManager:CreateParticle("particles/custom/innates/magus_activate.vpcf", PATTACH_ABSORIGIN, caster)
	ParticleManager:SetParticleControl(proc_pfx, 3, caster:GetAbsOrigin())
	ParticleManager:ReleaseParticleIndex(proc_pfx)
	
	if self.wisp_particle then
		ParticleManager:DestroyParticle(self.wisp_particle, false)
		ParticleManager:ReleaseParticleIndex(self.wisp_particle)

		self.wisp_particle = nil
	end

	local cooldown = (self.proc_cooldown or 1.5)
	local ability_name = spell:GetAbilityName()
	self:PutOnCooldown(ability_name, cooldown)

	if self.hero_ability[ability_name] then
		self.ability_unit_map[ability_name] = self.ability_unit_map[ability_name] or {}

		self.ability_unit_map[ability_name][victim] = true
	end

	caster:SetCursorCastTarget(victim)
	spell:OnSpellStart()
end

function modifier_innate_magus:SelectSpells(caster, victim, attack_inflictor)
	local parent = self:GetParent()
	local spell_list = {}

	for i = 0, parent:GetAbilityCount() - 1 do
		local ability = parent:GetAbilityByIndex(i)
		if ability and self:SpellFilter(ability, caster, victim) and ability ~= attack_inflictor then
			table.insert(spell_list, ability)
			--print(ability, ability:GetAbilityName())
		end
	end

	return spell_list
end

---@param ability CDOTABaseAbility
function modifier_innate_magus:SpellFilter(ability, caster, victim)
	-- Filter
	if ability:GetLevel() == 0 then return false end
	if not ability:IsActivated() then return false end

	local ability_name = ability:GetAbilityName()

	if self.forced_abilities[ability_name] then return true end

	-- Filter by Behavior
	if not ability:HasBehavior(DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) then return false end
	if ability:HasBehavior(DOTA_ABILITY_BEHAVIOR_AUTOCAST) and not self.autocast_exceptions[ability_name] then return false end
	if ability:HasBehavior(DOTA_ABILITY_BEHAVIOR_CHANNELLED) then return false end

	-- Filter by charge type
	if ability:GetChargeType() == ABILITY_CHARGE_ROUND_BASED then return false end

	-- Filter by Ability
	if self.filter_ability[ability_name] then return false end

	-- Filter by team target
	local filter_team = ability:GetAbilityTargetTeam()
	if bit.band(filter_team, DOTA_UNIT_TARGET_TEAM_ENEMY) ~= DOTA_UNIT_TARGET_TEAM_ENEMY then return false end

	local filter_type = ability:GetAbilityTargetType()
	local filter_flags = ability:GetAbilityTargetFlags()

	-- Filter out once per round abilities
	if self.hero_ability[ability_name] and self.ability_unit_map[ability_name] and self.ability_unit_map[ability_name][victim] then return end
	
	local res = UnitFilter(victim, filter_team, filter_type, filter_flags, caster:GetTeam())
	if res ~= UF_SUCCESS then return false end

	return true
end

-- Abilities that should work with Magus but have wrong DOTA_UNIT_TARGET_TEAM or DOTA_UNIT_TARGET_TYPE
modifier_innate_magus.forced_abilities = {
	phantom_assassin_phantom_strike = true,
	hoodwink_acorn_shot = true,
	spectre_spectral_dagger = true,
}

modifier_innate_magus.autocast_exceptions = {
	sven_storm_bolt = true
}

modifier_innate_magus.filter_ability = {
	tiny_tree_throw_lua = true,
	clinkz_death_pact_lua = true,
	enigma_demonic_conversion_lua = true,
	terrorblade_sunder_lua = true,
	spirit_breaker_charge_of_darkness = true,
	tusk_walrus_kick = true,
	razor_static_link = true,
	luna_eclipse = true,
	doom_bringer_doom = true,
	alchemist_unstable_concoction_throw = true,
	kez_kazurai_katana = true,
	--ability_name = true
}

-- Abilities that can only be cast once per unit per round
modifier_innate_magus.hero_ability = {
	juggernaut_omni_slash = true,
	juggernaut_swift_slash = true,
	broodmother_spawn_spiderlings_lua = true,
	--ability_name = true
}


function modifier_innate_magus:OnRoundStart()
	self:SetStackCount(1)
	self._initial_silence = true
end


function modifier_innate_magus:OnPvpStart()
	self:SetStackCount(1)
	self._initial_silence = true
end


function modifier_innate_magus:OnRoundEndForTeam(keys)
	self.ability_unit_map = {}
	self:SetStackCount(0)
end

function modifier_innate_magus:OnPvpEndedForDuelists(keys)
	self.ability_unit_map = {}
	self:SetStackCount(0)
end



modifier_innate_magus_cooldown = class({})

function modifier_innate_magus_cooldown:IsHidden() return false end
function modifier_innate_magus_cooldown:IsDebuff() return IsClient() end
function modifier_innate_magus_cooldown:IsPurgable() return false end
function modifier_innate_magus_cooldown:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_innate_magus_cooldown:GetTexture()
	return "innates/innate_magus"
end

function modifier_innate_magus_cooldown:OnDestroy()
	if IsClient() then return end

	local parent = self:GetParent()
	if parent and parent:HasModifier("modifier_innate_magus") then
		local modifier = parent:FindModifierByName("modifier_innate_magus")
		
		if (not modifier.wisp_particle) then modifier:CreateWisp() end
	end
end
