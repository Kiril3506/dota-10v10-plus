pcall(require, "heroes/innates/innates_support")
---@class innate_trapper:CDOTA_Ability_Lua
innate_trapper = class({})
function innate_trapper:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_trapper:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_trapper:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_trapper", "heroes/innates/innate_trapper", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_trapper_trap", "heroes/innates/innate_trapper", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_trapper_trap_debuff", "heroes/innates/innate_trapper", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_trapper_trap_wounds", "heroes/innates/innate_trapper", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_trapper_puddle", "heroes/innates/innate_trapper", LUA_MODIFIER_MOTION_NONE)

-- TODO: puddle FX

function innate_trapper:GetIntrinsicModifierName()
	return "modifier_innate_trapper"
end


function innate_trapper:Spawn()
	if not IsServer() then return end
	PrecacheResourceListAsync({
		["particles/custom/innates/trapper/puddle.vpcf"] = "particle",
		["particles/custom/innates/trapper/templar_assassin_trap.vpcf"] = "particle",
		["particles/custom/innates/trapper/templar_assassin_trap_explode.vpcf"] = "particle",
		["particles/custom/innates/trapper/templar_assassin_trap_activate.vpcf"] = "particle",
	}, function() print("trapper precache done") end)
end


---@class modifier_innate_trapper:CDOTA_Modifier_Lua
modifier_innate_trapper = class({})

function modifier_innate_trapper:IsHidden() return self:GetStackCount() == 0 end
function modifier_innate_trapper:IsPurgable() return false end
function modifier_innate_trapper:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_trapper:OnCreated()
	self.caster = self:GetCaster()
	self.ability = self:GetAbility()

	self.traps = {}

	self:OnRefresh()

	if IsServer() then
		Timers:CreateTimer(1.0, function()
			if self and not self:IsNull() and self.caster and not self.caster:IsNull() then
				for i = 1, 3 do
					local pos = self:FindTrapSpawnPosition(self.caster:GetAbsOrigin(), self.spawn_radius or 600, self.min_spawn_distance or 150)
					if pos then self:SpawnTrap(pos) end
				end
			end
		end)
		self:StartIntervalThink(12.0)
	end
end

function modifier_innate_trapper:OnRefresh()
	self.is_6v6 = GetMapName() == "6v6"
	self.trap_count = self.ability:GetSpecialValueFor("trap_count")
	self.spawn_radius = self.ability:GetSpecialValueFor("spawn_radius")
	self.min_spawn_distance = self.ability:GetSpecialValueFor("min_spawn_distance")

	if self.ability:HasInnateUpgrade("trapper_sneaky_traps") and not self.sneaky_upgrade then
		self.sneaky_upgrade = true
		self.spawn_cooldown = self.ability:GetSpecialValueFor("spawn_cooldown")
	end
end

function modifier_innate_trapper:OnIntervalThink()
	local position = self:FindTrapSpawnPosition(self.caster:GetAbsOrigin(), self.spawn_radius, self.min_spawn_distance)
	if position then self:SpawnTrap(position) end
end

function modifier_innate_trapper:SpawnTrap(position)
	local trap = CreateUnitByName("npc_innate_trapper", position, false, self.caster, self.caster, self.caster:GetTeam())

	trap.fx = ParticleManager:CreateParticle("particles/custom/innates/trapper/templar_assassin_trap.vpcf", PATTACH_ABSORIGIN, trap)

	trap:AddAbility("summon_buff")
	trap:AddNewModifier(self.caster, self.ability, "modifier_innate_trapper_trap", nil)

	EmitSoundOn("Hero_TemplarAssassin.Trap", trap)

	table.insert(self.traps, trap)
end

local function GetRandomPosInCircle(origin, radius)
	local r = radius * math.sqrt(RandomFloat(0,1))
	local theta = RandomFloat(0, 2 * math.pi)

	local x = origin.x + r * math.cos(theta)
	local y = origin.y + r * math.sin(theta)

	return Vector(x, y, origin.z)
end

local function GetRandomPosInRect(origin, side)
	side = side / 2

	local x = origin.x + RandomFloat(-side, side)
	local y = origin.y + RandomFloat(-side, side)

	return Vector(x, y, origin.z)
end

-- Just bruteforce position, lol
function modifier_innate_trapper:FindTrapSpawnPosition(origin, radius, min_distance)
	local units = FindUnitsInRadius(
		DOTA_TEAM_GOODGUYS, 
		origin, 
		nil, 
		radius, 
		DOTA_UNIT_TARGET_TEAM_BOTH, 
		DOTA_UNIT_TARGET_HERO, 
		DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD,
		FIND_ANY_ORDER,
		false
	)

	for i = 1, 100 do
		local position = self.is_6v6 and GetRandomPosInRect(origin, radius) or GetRandomPosInCircle(origin, radius)
		local valid_position = true

		for _, trap in pairs(self.traps) do
			if IsValidEntity(trap) and trap:IsAlive() then
				if (trap:GetAbsOrigin() - position):Length2D() < min_distance then
					valid_position = false
					break
				end
			end
		end

		for _, unit in pairs(units) do
			if (unit:GetAbsOrigin() - position):Length2D() < min_distance then
				valid_position = false
				break
			end
		end

		if valid_position and GridNav:IsTraversable(position) and not GridNav:IsBlocked(position) then
			--print("FOUND TRAP POSITION IN", i, "ATTEMPTS")
			return position
		end
	end

	--print("CAN'T FIND POSITION FOR NEW TRAP")
end

function modifier_innate_trapper:OnRoundStart()
	self.is_6v6_duel = self.is_6v6 and self.caster:IsDueling()
	local origin = self.is_6v6_duel and GameMode.pvp_center or self.caster:GetAbsOrigin()
	self.spawn_radius = self.is_6v6_duel and self.ability:GetSpecialValueFor("spawn_radius_6v6_duel") or self.ability:GetSpecialValueFor("spawn_radius")

	for i = 1, self.trap_count do
		local position = self:FindTrapSpawnPosition(origin, self.spawn_radius, self.min_spawn_distance)
		if position then self:SpawnTrap(position) end
	end

	if self.sneaky_upgrade then
		self:StartIntervalThink(self.spawn_cooldown)
	end
end

function modifier_innate_trapper:OnRoundEndForTeam()
	for _, trap in pairs(self.traps) do
		if IsValidEntity(trap) and trap:IsAlive() then
			trap:RemoveSelf()
		end
	end

	self:StartIntervalThink(-1)
end

function modifier_innate_trapper:OnPvpEndedForDuelists()
	self:OnRoundEndForTeam()
end

---@class modifier_innate_trapper_trap:CDOTA_Modifier_Lua
modifier_innate_trapper_trap = class({})

function modifier_innate_trapper_trap:IsHidden() return self:GetStackCount() == 0 end
function modifier_innate_trapper_trap:IsPurgable() return false end
function modifier_innate_trapper_trap:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_trapper_trap:CheckState()
	return {
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_NO_TEAM_MOVE_TO] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_INVISIBLE] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true,
	}
end

function modifier_innate_trapper_trap:OnCreated()
	self.ability = self:GetAbility()
	self.parent = self:GetParent()
	self.caster = self:GetCaster()

	self.activation_range = self.ability:GetSpecialValueFor("activation_range")
	self.radius = self.ability:GetSpecialValueFor("radius")
	self.duration = self.ability:GetSpecialValueFor("duration")
	
	if IsClient() then return end

	self.parent:SetUnitCanRespawn(true)
	self:StartIntervalThink(0.33)
end

function modifier_innate_trapper_trap:OnIntervalThink()
	local targets = FindUnitsInRadius(
		self.parent:GetTeam(),
		self.parent:GetAbsOrigin(),
		nil,
		self.activation_range,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HEROES_AND_CREEPS,
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		FIND_ANY_ORDER,
		false
	)

	if #targets > 0 then
		if self.ability:HasInnateUpgrade("trapper_explosive_traps") then
			self:ExplodeTrap()
		else
			self:ActivateTrap()
		end

		ParticleManager:DestroyParticle(self.parent.fx, false)
		self.parent:ForceKill(false)
		self:Destroy()
	end
end

function modifier_innate_trapper_trap:ActivateTrap()
	local targets = FindUnitsInRadius(
		self.parent:GetTeam(),
		self.parent:GetAbsOrigin(),
		nil,
		self.radius,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HEROES_AND_CREEPS,
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		FIND_ANY_ORDER,
		false
	)

	for _, target in pairs(targets) do
		target:AddNewModifier(self.parent, self.ability, "modifier_innate_trapper_trap_debuff", {duration = self.duration})
	end

	local fx = ParticleManager:CreateParticle("particles/custom/innates/trapper/templar_assassin_trap_activate.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(fx, 0, self.parent:GetAbsOrigin())

	EmitSoundOnLocationWithCaster(self.parent:GetAbsOrigin(), "Hero_TemplarAssassin.Trap.Trigger", self.parent)
end

function modifier_innate_trapper_trap:ExplodeTrap()
	local radius = self.ability:GetSpecialValueFor("explosive_radius")
	local damage = self.ability:GetSpecialValueFor("explosive_damage")
	local damage_hp_pct = self.ability:GetSpecialValueFor("explosive_damage_hp_pct") * 0.01

	local origin = self.parent:GetAbsOrigin()

	local targets = FindUnitsInRadius(
		self.parent:GetTeam(),
		origin,
		nil,
		radius,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HEROES_AND_CREEPS,
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		FIND_ANY_ORDER,
		false
	)

	local damage_physical = {
		attacker = self.parent,
		ability = self.ability,
		damage = damage,
		damage_type = DAMAGE_TYPE_PHYSICAL,
	}

	local damage_pure = {
		attacker = self.parent,
		ability = self.ability,
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_MAX_HP_BASED,
	}

	for _, target in pairs(targets) do
		damage_physical.victim = target
		ApplyDamage(damage_physical)

		damage_pure.victim = target
		damage_pure.damage = damage_hp_pct * target:GetMaxHealth()
		ApplyDamage(damage_pure)
	end

	local fx = ParticleManager:CreateParticle("particles/custom/innates/trapper/templar_assassin_trap_explode.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(fx, 0, origin)

	EmitSoundOnLocationWithCaster(origin, "Hero_TemplarAssassin.Trap.Explode", self.parent)

	local puddle = CreateModifierThinker(self.caster, self.ability, "modifier_innate_trapper_puddle", nil, origin, self.caster:GetTeam(), false)
	puddle.trap = self.parent
end


---@class modifier_innate_trapper_trap_debuff:CDOTA_Modifier_Lua
modifier_innate_trapper_trap_debuff = class({})

function modifier_innate_trapper_trap_debuff:IsDebuff() return true end
function modifier_innate_trapper_trap_debuff:IsPurgable() return false end
function modifier_innate_trapper_trap_debuff:GetEffectName() return "particles/units/heroes/hero_templar_assassin/templar_assassin_trap_slow.vpcf" end
function modifier_innate_trapper_trap_debuff:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end

function modifier_innate_trapper_trap_debuff:CheckState()
	return {
		[MODIFIER_STATE_ROOTED] = true,
	}
end

function modifier_innate_trapper_trap_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
	}
end

function modifier_innate_trapper_trap_debuff:OnCreated()
	self.ability = self:GetAbility()
	self.trap = self:GetCaster()
	self.caster = self.ability:GetCaster()
	self.parent = self:GetParent()

	self.dps = self.ability:GetSpecialValueFor("dps")
	self.dps_hp_pct = self.ability:GetSpecialValueFor("dps_hp_pct") * 0.01
	self.healing_reduction_pct = -self.ability:GetSpecialValueFor("healing_reduction_pct")

	if IsClient() then return end

	self:StartIntervalThink(1)
	self:OnIntervalThink()
end

function modifier_innate_trapper_trap_debuff:OnDestroy()
	if IsClient() then return end
	
	if self.ability:HasInnateUpgrade("trappper_deep_wounds") then
		local wounds_duration = self.ability:GetSpecialValueFor("wounds_duration")
		self.parent:AddNewModifier(self.caster, self.ability, "modifier_innate_trapper_trap_wounds", {duration = wounds_duration})
	end
end

function modifier_innate_trapper_trap_debuff:OnIntervalThink()
	ApplyDamage({
		victim = self.parent,
		attacker = self.trap,
		ability = self.ability,
		damage = self.dps,
		damage_type = DAMAGE_TYPE_PHYSICAL,
	})

	ApplyDamage({
		victim = self.parent,
		attacker = self.trap,
		ability = self.ability,
		damage = self.dps_hp_pct * self.parent:GetMaxHealth(),
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_MAX_HP_BASED,
	})
end

function modifier_innate_trapper_trap_debuff:GetModifierHealAmplify_PercentageTarget()
	return self.healing_reduction_pct
end




---@class modifier_innate_trapper_trap_wounds:CDOTA_Modifier_Lua
modifier_innate_trapper_trap_wounds = class({})

function modifier_innate_trapper_trap_wounds:IsDebuff() return true end
function modifier_innate_trapper_trap_wounds:IsPurgable() return false end
function modifier_innate_trapper_trap_wounds:GetEffectName() return "particles/units/heroes/hero_templar_assassin/templar_assassin_trap_slow.vpcf" end
function modifier_innate_trapper_trap_wounds:GetEffectAttachType() return PATTACH_ABSORIGIN_FOLLOW end


function modifier_innate_trapper_trap_wounds:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
	}
end

function modifier_innate_trapper_trap_wounds:OnCreated()
	self.ability = self:GetAbility()
	self.trap = self:GetCaster()
	self.caster = self.ability:GetCaster()
	self.parent = self:GetParent()

	self.dps = self.ability:GetSpecialValueFor("wounds_dps")
	self.dps_hp_pct = self.ability:GetSpecialValueFor("wounds_dps_hp_pct") * 0.01
	self.slow = -self.ability:GetSpecialValueFor("wounds_slow")

	if IsClient() then return end

	self:StartIntervalThink(1)
	self:OnIntervalThink()
end

function modifier_innate_trapper_trap_wounds:OnIntervalThink()
	ApplyDamage({
		victim = self.parent,
		attacker = self.trap,
		ability = self.ability,
		damage = self.dps,
		damage_type = DAMAGE_TYPE_PHYSICAL,
	})

	ApplyDamage({
		victim = self.parent,
		attacker = self.trap,
		ability = self.ability,
		damage = self.dps_hp_pct * self.parent:GetMaxHealth(),
		damage_type = DAMAGE_TYPE_PURE,
		damage_flags = DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION + DOTA_DAMAGE_FLAG_MAX_HP_BASED,
	})
end

function modifier_innate_trapper_trap_wounds:GetModifierMoveSpeedBonus_Percentage()
	return self.slow
end


---@class modifier_innate_trapper_puddle:CDOTA_Modifier_Lua
modifier_innate_trapper_puddle = class({})


function modifier_innate_trapper_puddle:OnCreated()
	if IsClient() then return end

	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self.caster = self:GetCaster()

	self.radius = self.ability:GetSpecialValueFor("explosive_radius")
	self.puddle_dps = self.ability:GetSpecialValueFor("puddle_dps")

	local fx = ParticleManager:CreateParticle("particles/custom/innates/trapper/puddle.vpcf", PATTACH_ABSORIGIN, self.parent)
	self:AddParticle(fx, false, false, 0, false, false)

	self:StartIntervalThink(1)

	EventDriver:Listen("Spawner:all_creeps_killed", modifier_innate_trapper_puddle.OnAllCreepsKilled, self)
	EventDriver:Listen("PvpManager:pvp_ended",modifier_innate_trapper_puddle.OnPvPEnded, self)
end

function modifier_innate_trapper_puddle:OnIntervalThink()
	local targets = FindUnitsInRadius(
		self.parent:GetTeam(),
		self.parent:GetAbsOrigin(),
		nil,
		self.radius,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HEROES_AND_CREEPS,
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		FIND_ANY_ORDER,
		false
	)

	local damage_table = {
		attacker = self.parent.trap,
		ability = self.ability,
		damage = self.puddle_dps,
		damage_type = DAMAGE_TYPE_MAGICAL,
	}

	for _, target in pairs(targets) do
		damage_table.victim = target
		ApplyDamage(damage_table)
	end
end

function modifier_innate_trapper_puddle:OnAllCreepsKilled(event)
	if self.parent:GetTeam() == event.team then
		self:Destroy()
	end
end

function modifier_innate_trapper_puddle:OnPvPEnded(event)
	local team = self.parent:GetTeam()
	if team == event.winner_team or team == event.loser_team then
		self:Destroy()
	end
end
