pcall(require, "heroes/innates/innates_support")
innate_parry = class({})
function innate_parry:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_parry:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_parry:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_parry", "heroes/innates/parry", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_parry_disarm", "heroes/innates/parry", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_parry_taunt", "heroes/innates/parry", LUA_MODIFIER_MOTION_NONE)

function innate_parry:GetIntrinsicModifierName()
	return "modifier_innate_parry"
end





modifier_innate_parry = class({})

function modifier_innate_parry:IsHidden() return true end
function modifier_innate_parry:IsDebuff() return false end
function modifier_innate_parry:IsPurgable() return false end
function modifier_innate_parry:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_parry:OnCreated(keys)
	self.parent = self:GetParent()
	self.parry_attack_records = {}

	self:OnRefresh(keys)
end

function modifier_innate_parry:OnRefresh(keys)
	if IsClient() then return end

	local ability = self:GetAbility()
	if (not ability) or ability:IsNull() then return end

	self.proc_chance = ability:GetSpecialValueFor("extra_attack_chance")
	self.proc_delay = ability:GetSpecialValueFor("attack_delay")

	if ability:HasInnateUpgrade("parry_spells") then
		self.parry_spells = true
		self.proc_chance = self.proc_chance + ability:GetLevelSpecialValueFor("bonus_chance_spells", 1)
	end

	if ability:HasInnateUpgrade("parry_blocks_damage") then
		self.parry_blocks = true
		self.proc_chance = self.proc_chance - ability:GetLevelSpecialValueFor("chance_reduction_block", 1)
	end

	if ability:HasInnateUpgrade("parry_disarms") then
		self.proc_chance = ability:GetLevelSpecialValueFor("chance_disarmed", 1)
		self.disarmed_parry_damage_bonus = ability:GetLevelSpecialValueFor("damage_bonus_disarmed", 1)
		self.parent:AddNewModifier(self.parent, ability, "modifier_innate_parry_disarm", {duration = -1})
		self.allow_disarmed = true

		self.taunt_interval = ability:GetLevelSpecialValueFor("taunt_interval", 1)
		self.taunt_duration = ability:GetLevelSpecialValueFor("taunt_duration", 1)
		self.taunt_radius = ability:GetLevelSpecialValueFor("taunt_radius", 1)

		if IsServer() and not self.parent:IsIllusion() then
			self:StartIntervalThink(self.taunt_interval)
			self:OnIntervalThink()
		end
	end

	self.ability = ability
end

function modifier_innate_parry:OnIntervalThink()
	if not IsValidAlive(self.parent) then return end

	local enemies = FindUnitsInRadius(
		self.parent:GetTeam(), 
		self.parent:GetAbsOrigin(), nil, self.taunt_radius, 
		DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false
	)

	for _, enemy in pairs(enemies) do
		if IsValidAlive(enemy) then
			enemy:AddNewModifierSR(self.parent, self.ability, "modifier_innate_parry_taunt", {duration = self.taunt_duration})
		end
	end

	local particle = ParticleManager:CreateParticle("particles/econ/items/axe/axe_ti9_immortal/axe_ti9_call.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
	ParticleManager:SetParticleControlEnt(particle, 1, self.parent, PATTACH_POINT_FOLLOW, "attach_mouth", Vector(0,0,0), true)
	ParticleManager:SetParticleControl(particle, 2, Vector(self.taunt_radius, self.taunt_radius, self.taunt_radius))
	ParticleManager:ReleaseParticleIndex(particle)
end

function modifier_innate_parry:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_AVOID_DAMAGE,
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE, -- GetModifierDamageOutgoing_Percentage

		MODIFIER_PROPERTY_ON_ATTACK_RECORD_CUSTOM,
		MODIFIER_PROPERTY_ON_ATTACK_RECORD_DESTROY_CUSTOM,
	}
end

function modifier_innate_parry:GetModifierAvoidDamage(keys)
	local parent = keys.target
	local attacker = keys.attacker
	local is_spell = keys.damage_category == DOTA_DAMAGE_CATEGORY_SPELL

	if attacker:GetTeam() == parent:GetTeam() then return end
	if attacker.IsRealHero and attacker:IsRealHero() and attacker.IsSplittingAttacksNow and attacker:IsSplittingAttacksNow() then return end
	if not RollPercentage(self.proc_chance) then return end

	-- if self.parry_spells and self.parry_blocks then return end -- if there's funky behavior add this

	-- 1
	if self.parry_spells and not self.parry_blocks and is_spell then
		if not IsValidEntity(keys.inflictor) then return end
		if not keys.inflictor:HasBehavior(DOTA_ABILITY_BEHAVIOR_UNIT_TARGET) then return end
		self:PerformParry(keys)
		return
	end

	-- 2
	if self.parry_spells and not self.parry_blocks and not is_spell then
		self:PerformParry(keys)
		return
	end

	-- 3
	if not self.parry_spells and self.parry_blocks and is_spell then
		return
	end
	
	-- 4
	if not self.parry_spells and self.parry_blocks and not is_spell then
		self:PerformParry(keys)
		return 1 -- block damage
	end

	-- 5
	if not self.parry_spells and not self.parry_blocks and is_spell then
		return
	end

	-- 6
	if not self.parry_spells and not self.parry_blocks and not is_spell then
		self:PerformParry(keys)
		return
	end
end

function modifier_innate_parry:PerformParry(keys)
	local parent = keys.target
	local attacker = keys.attacker
	Timers:CreateTimer(self.proc_delay, function()
		if not IsValidEntity(parent) or not IsValidEntity(attacker) or not attacker:IsAlive() or not parent:IsAlive() then return end
		if attacker:IsUntargetableFrom(parent) or attacker:IsAttackImmune() or not parent:CanEntityBeSeenByMyTeam(attacker) then return end
		if parent:IsStunned() or (parent:IsDisarmed() and not self.allow_disarmed) or parent:IsHexed() then return end

		self._parry_attack_active = true
		parent:PerformAttack(attacker, true, true, true, false, true, false, false)
		self._parry_attack_active = false
	end)
end


function modifier_innate_parry:GetModifierDamageOutgoing_Percentage(params)
	if self.allow_disarmed and self.parry_attack_records[params.record] then 
		return self.disarmed_parry_damage_bonus
	end
end


function modifier_innate_parry:OnAttackRecord(params)
	if self.allow_disarmed and self._parry_attack_active then
		self.parry_attack_records[params.record] = true
	end
end


function modifier_innate_parry:OnAttackRecordDestroy(params)
	self.parry_attack_records[params.record] = true
end


modifier_innate_parry_disarm = modifier_innate_parry_disarm or class({})


function modifier_innate_parry_disarm:CheckState()
	return {
		[MODIFIER_STATE_DISARMED] = true,
	}
end


function modifier_innate_parry_disarm:IsHidden() return false end
function modifier_innate_parry_disarm:IsPurgable() return false end
function modifier_innate_parry_disarm:IsDebuff() return IsClient() end
function modifier_innate_parry_disarm:RemoveOnDeath() return false end
function modifier_innate_parry_disarm:GetPriority() return 9999 end
function modifier_innate_parry_disarm:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_IGNORE_DODGE end



modifier_innate_parry_taunt = modifier_innate_parry_taunt or class({})


function modifier_innate_parry_taunt:IsDebuff() return true end
function modifier_innate_parry_taunt:IsPurgable() return false end

function modifier_innate_parry_taunt:OnCreated()
	if not IsServer() then return end

	local parent = self:GetParent()
	local caster = self:GetCaster()

	parent:Interrupt()
	parent:SetForceAttackTarget(caster)
	parent:MoveToTargetToAttack(caster)
end

function modifier_innate_parry_taunt:OnRemoved()
	if not IsServer() then return end
	local parent = self:GetParent()

	if IsValidEntity(parent) then parent:SetForceAttackTarget(nil) end
end


function modifier_innate_parry_taunt:CheckState()
	return {
		[MODIFIER_STATE_TAUNTED] = true,
	}
end


function modifier_innate_parry_taunt:GetStatusEffectName()
	return "particles/status_fx/status_effect_beserkers_call.vpcf"
end
