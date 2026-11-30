invoker_invoke_lua = class({})
invoker_empty_1_lua = class({})
invoker_empty_2_lua = class({})

orb_manager = {}
ability_manager = {}

--------------------------------------------------------------------------------
-- Invoke List and Constants
orb_manager.orb_order = "qwe"
orb_manager.invoke_list = {
    ["qqq"] = "invoker_cold_snap_lua",
    ["qqw"] = "invoker_ghost_walk_lua",
    ["qqe"] = "invoker_ice_wall_lua",
    ["qwq"] = "invoker_betrayal_lua",
    ["qww"] = "invoker_tornado_blast_lua",
    ["qeq"] = "invoker_power_word_lua",
    ["qew"] = "invoker_refresher_lua",
    ["qee"] = "invoker_shroud_of_flames_lua",
    ["wqq"] = "invoker_mana_burn_lua",
    ["wqw"] = "invoker_mana_burn_aoe_lua",
    ["wqe"] = "invoker_soul_blast_lua",
    ["www"] = "invoker_emp_lua",
    ["wwq"] = "invoker_tornado_lua",
    ["weq"] = "invoker_scout_lua",
    ["wwe"] = "invoker_alacrity_lua",
    ["wew"] = "invoker_death_lua",
    ["wee"] = "invoker_lightning_shield_lua",
    ["eee"] = "invoker_sun_strike_lua",
    ["eeq"] = "invoker_forge_spirit_lua",
    ["eew"] = "invoker_chaos_meteor_lua",
    ["eqq"] = "invoker_boiling_vapor",
	["eww"] = "invoker_plasma_thrust",
	["ewq"] = "invoker_magnetic_flare",
	["ewe"] = "invoker_thermal_beam",
	["eqe"] = "invoker_magma_fracture",
	["eqw"] = "invoker_magnetic_singularity_custom",
    ["qwe"] = "invoker_deafening_blast_lua",
} 
orb_manager.modifier_list = {
    ["q"] = "modifier_invoker_quas_lua",
    ["w"] = "modifier_invoker_wex_lua",
    ["e"] = "modifier_invoker_exort_lua",

    ["modifier_invoker_quas_lua"] = "q",
    ["modifier_invoker_wex_lua"] = "w",
    ["modifier_invoker_exort_lua"] = "e",
}

-------------------------------------------------------------------------------- 	
-- Ability Start
function invoker_invoke_lua:OnSpellStart()
	-- unit identifier
	local caster = self:GetCaster()

	-- get invoked ability name
	local ability_name = self.orb_manager:GetInvokedAbility()

	-- invoke
	self.ability_manager:Invoke( ability_name )

	-- Effects
	self:PlayEffects()
end

--------------------------------------------------------------------------------
-- Hero Events
-- Initializations (OnOwnerSpawned does not work)
function invoker_invoke_lua:OnUpgrade()
	-- add orb manager
	self.orb_manager = orb_manager:init()

	-- add ability manager
	self.ability_manager = ability_manager:init()
	self.ability_manager.caster = self:GetCaster()
	self.ability_manager.ability = self

	-- add empty ability
	local empty1 = self:GetCaster():FindAbilityByName( "invoker_empty_1_lua" )
	local empty2 = self:GetCaster():FindAbilityByName( "invoker_empty_2_lua" )
	table.insert(self.ability_manager.ability_slot,empty1)
	table.insert(self.ability_manager.ability_slot,empty2)
end

--------------------------------------------------------------------------------
-- Helper functions
function invoker_invoke_lua:AddOrb( modifier )
	self.orb_manager:Add( modifier )
end

function invoker_invoke_lua:UpdateOrb( modifer_name, level )
	updates = self.orb_manager:UpdateOrb( modifer_name, level )
	self.ability_manager:UpgradeAbilities()
end

function invoker_invoke_lua:GetOrbLevel( orb_name )
	if not self.orb_manager.status[orb_name] then return 0 end
	return self.orb_manager.status[orb_name].level
end

function invoker_invoke_lua:GetOrbInstances( orb_name )
	if not self.orb_manager.status[orb_name] then return 0 end
	return self.orb_manager.status[orb_name].instances
end

function invoker_invoke_lua:GetOrbs()
	local ret = {}
	for k,v in pairs(self.orb_manager.status) do
		ret[k] = v.level
	end
	return ret
end

--------------------------------------------------------------------------------
-- Effects
function invoker_invoke_lua:PlayEffects()
	-- Get Resources
	local particle_cast = "particles/units/heroes/hero_invoker/invoker_invoke.vpcf"
	local sound_cast = "Hero_Invoker.Invoke"

	-- Create Particle
	local effect_cast = ParticleManager:CreateParticle( particle_cast, PATTACH_POINT_FOLLOW, self:GetCaster() )
	ParticleManager:SetParticleControlEnt(
		effect_cast,
		0,
		self:GetCaster(),
		PATTACH_POINT_FOLLOW,
		"attach_hitloc",
		Vector(0,0,0), -- unknown
		true -- unknown, true
	)
	ParticleManager:ReleaseParticleIndex( effect_cast )

	-- Create Sound
	EmitSoundOn( sound_cast, self:GetCaster() )
end

--------------------------------------------------------------------------------
-- Orb management
function orb_manager:init()
	local ret = {}

	-- initialize fields
	ret.MAX_ORB = 3
	ret.status = {}
	ret.modifiers = {}
	ret.names = {}

	-- initialize methods and constants
	for k,v in pairs(self) do
		ret[k] = v
	end
	return ret
end

function orb_manager:Add( modifier )
	-- register new orb type if not exist
	local orb_name = self.modifier_list[modifier:GetName()]
	if not self.status[orb_name] then
		self.status[orb_name] = {
			["instances"] = 0,
			["level"] = modifier:GetAbility():GetLevel(),
		}
	end

	-- add new orb instance
	table.insert(self.modifiers,modifier)
	table.insert(self.names,orb_name)
	self.status[orb_name].instances = self.status[orb_name].instances + 1

	-- remove last orb
	if #self.modifiers>self.MAX_ORB then
		self.status[self.names[1]].instances = self.status[self.names[1]].instances - 1
		self.modifiers[1]:Destroy()

		table.remove(self.modifiers,1)
		table.remove(self.names,1)
	end
end

function orb_manager:GetInvokedAbility()
	-- Собираем ключ в порядке нажатия орбов
	if #self.names < 3 then return nil end
	local key = self.names[1] .. self.names[2] .. self.names[3]
	return self.invoke_list[key]
end

function orb_manager:UpdateOrb( modifer_name, level )
	-- refresh orb instances
	for _,modifier in pairs(self.modifiers) do
		if modifier:GetName()==modifer_name then
			modifier:ForceRefresh()
		end
	end

	-- update its level
	local orb_name = self.modifier_list[modifer_name]
	if not self.status[orb_name] then
		self.status[orb_name] = {
			["instances"] = 0,
			["level"] = level,
		}
	else
		self.status[orb_name].level = level
	end
end

--------------------------------------------------------------------------------
-- Ability Management
function ability_manager:init()
	local ret = {}

	-- initialize fields
	ret.abilities = {}
	ret.ability_slot = {}
	ret.MAX_ABILITY = 2

	-- initialize methods and constants
	for k,v in pairs(self) do
		ret[k] = v
	end
	return ret
end

function ability_manager:Invoke( ability_name )
	if not ability_name then return end

	local ability = self:GetAbilityHandle( ability_name )
	ability.orbs = self.ability:GetOrbs()

	-- nothing to invoke
	if self.ability_slot[1] and self.ability_slot[1]==ability then
		self.ability:RefundManaCost()
		self.ability:EndCooldown()
		return
	end

	-- swap already existing
	local exist = 0
	for i=1,#self.ability_slot do
		if self.ability_slot[i]==ability then
			exist = i
		end
	end
	if exist>0 then
		self:InvokeExist( exist )
		self.ability:RefundManaCost()
		self.ability:EndCooldown()
		return
	end

	-- summon new ability
	self:InvokeNew( ability )
end

function ability_manager:InvokeExist( slot )
	for i=slot,2,-1 do
		-- swap abilities
		self.caster:SwapAbilities( 
			self.ability_slot[slot-1]:GetAbilityName(),
			self.ability_slot[slot]:GetAbilityName(),
			true,
			true
		)

		-- sync slot
		self.ability_slot[slot], self.ability_slot[slot-1] = self.ability_slot[slot-1], self.ability_slot[slot]
	end
end

function ability_manager:InvokeNew( ability )
	if #self.ability_slot<self.MAX_ABILITY then
		-- add ability at tail
		table.insert(self.ability_slot,ability)
	else
		-- swap the last ability with the summoned
		self.caster:SwapAbilities( 
			ability:GetAbilityName(),
			self.ability_slot[#self.ability_slot]:GetAbilityName(),
			true,
			false
		)

		-- sync slot
		self.ability_slot[#self.ability_slot] = ability
	end

	-- move to the front
	self:InvokeExist( #self.ability_slot )
end

function ability_manager:GetAbilityHandle( ability_name )
	-- get ability handle
	local ability = self.abilities[ability_name]

	-- if handle not exist, get one existing
	if not ability then
		ability = self.caster:FindAbilityByName( ability_name )
		self.abilities[ability_name] = ability
		
		-- if not exist, create one
		if not ability then
			ability = self.caster:AddAbility( ability_name )
			self.abilities[ability_name] = ability
		end

		-- ability:SetLevel(1)
		self:InitAbility( ability )
	end

	return ability
end

function ability_manager:InitAbility( ability )
	ability:SetLevel(1)
	ability.GetOrbSpecialValueFor = function( self, key_name, orb_name )
		if not IsServer() then return 0 end
		if not self.orbs[orb_name] then return 0 end
		return self:GetLevelSpecialValueFor( key_name, self.orbs[orb_name] )
	end
end 

function ability_manager:UpgradeAbilities()
	for _,ability in pairs(self.abilities) do
		ability.orbs = self.ability:GetOrbs()
	end
end