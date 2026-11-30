LinkLuaModifier( "modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_birzha_bashed", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_birzha_stunned_purge", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )

LinkLuaModifier( "modifier_monika_omniper_save", "abilities/heroes/monika.lua", LUA_MODIFIER_MOTION_NONE  )

monika_omniper = class({})

function monika_omniper:Precache(context)
    PrecacheResource("model", "models/update_heroes/monika/monika.vmdl", context)
    local particle_list = 
    {
        "particles/monika/monika_blink.vpcf",
        "particles/econ/items/faceless_void/faceless_void_jewel_of_aeons/fv_time_walk_jewel.vpcf",
        "particles/monika/monika_blink_flame.vpcf",
        "particles/units/heroes/hero_morphling/morphling_morph_agi.vpcf",
        "particles/units/heroes/hero_morphling/morphling_morph_str.vpcf",
        "particles/units/heroes/hero_queenofpain/queen_blink_shard_end.vpcf",
        "particles/monika/monika_ultimate_target.vpcf",
        "particles/econ/items/invoker/invoker_ti6/invoker_deafening_blast_disarm_ti6_debuff.vpcf",
		"particles/monika/monika_r_chain.vpcf",
    }
    for _, particle_name in pairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function monika_omniper:GetCooldown(level)
    return self.BaseClass.GetCooldown( self, level )
end

function monika_omniper:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function monika_omniper:GetIntrinsicModifierName()
	if not self:GetCaster():IsIllusion() then
		return "modifier_monika_omniper_save"
	end
end

function monika_omniper:GetCastRange(location, target)
	if IsClient() then
    	return self:GetSpecialValueFor("range")
    end
end

function monika_omniper:OnSpellStart()
	if not IsServer() then return end

	local damage = self:GetSpecialValueFor("damage")

	local point = self:GetCursorPosition()

	local origin = self:GetCaster():GetAbsOrigin()

	local stun_duration = self:GetSpecialValueFor("stun_duration")

	local range = self:GetSpecialValueFor("range")

    local distance = (point - origin)
    local direction = (point - origin)
    direction.z = 0
    direction = direction:Normalized()

    if distance:Length2D() > range then
        point = origin + direction * range
    end

	self:GetCaster():AddNoDraw()

	self:GetCaster():EmitSound("Hero_FacelessVoid.TimeWalk.Aeons")
	self:GetCaster():EmitSound("monika_laugh")

	local blinkIndex = ParticleManager:CreateParticle("particles/monika/monika_blink.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
	Timers:CreateTimer( 1, function()
		if blinkIndex then
			ParticleManager:DestroyParticle( blinkIndex, false )
		end
	end)

	local blinkIndex3 = ParticleManager:CreateParticle("particles/econ/items/faceless_void/faceless_void_jewel_of_aeons/fv_time_walk_jewel.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
	Timers:CreateTimer( 0.15, function()
		if blinkIndex3 then
			ParticleManager:DestroyParticle( blinkIndex3, false )
		end
	end)

	local caster = self:GetCaster()

	Timers:CreateTimer(0.15,function()
		caster:RemoveNoDraw()
		ProjectileManager:ProjectileDodge(caster)
		FindClearSpaceForUnit(caster, point, true)
		if self:GetCaster():HasTalent("special_bonus_birzha_monika_7") then
			if caster.time_walk_damage_taken then
				caster:Heal(caster.time_walk_damage_taken, self)
			end
		end
	end)

	local heroes = FindUnitsInLine(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), point, self:GetCaster(), 150, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, 0)

	for k,enemy in pairs(heroes) do

		if self:GetCaster():HasScepter() then
			local modifier = self:GetCaster():FindModifierByName("modifier_monica_concept")
			if modifier then
				modifier:CreateIllusion(enemy)
			end
		end

		ApplyDamage({victim = enemy, attacker = self:GetCaster(), damage = damage, damage_type = DAMAGE_TYPE_MAGICAL, ability = self})
		enemy:AddNewModifier(self:GetCaster(), self, "modifier_birzha_stunned_purge", {duration = stun_duration * (1-enemy:GetStatusResistance()) })
		enemy:EmitSound("Hero_FacelessVoid.TimeLockImpact")
		local blinkIndex2 = ParticleManager:CreateParticle("particles/monika/monika_blink_flame.vpcf", PATTACH_ABSORIGIN, enemy)
		Timers:CreateTimer( 1, function()
			if blinkIndex2 then
				ParticleManager:DestroyParticle( blinkIndex2, false )
			end
		end)
	end
end

modifier_monika_omniper_save = class({})

function modifier_monika_omniper_save:IsPurgable()	return false end
function modifier_monika_omniper_save:IsDebuff()	return false end
function modifier_monika_omniper_save:IsHidden()	return true end

function modifier_monika_omniper_save:DeclareFunctions()
	return {MODIFIER_EVENT_ON_TAKEDAMAGE}
end

function modifier_monika_omniper_save:OnCreated()
	self.caster = self:GetCaster()
	self.ability = self:GetAbility()
	self.damage_time = self.ability:GetSpecialValueFor("backtrack_duration")
	if IsServer() then
		if not self.caster.time_walk_damage_taken then
			self.caster.time_walk_damage_taken = 0
		end
	end
end

function modifier_monika_omniper_save:OnTakeDamage( keys )
	if IsServer() then
		local unit = keys.unit
		local damage_taken = keys.damage
		if unit == self.caster then
			self.caster.time_walk_damage_taken = self.caster.time_walk_damage_taken + damage_taken
			Timers:CreateTimer(self.damage_time, function()
				if self.caster.time_walk_damage_taken then
					self.caster.time_walk_damage_taken = self.caster.time_walk_damage_taken - damage_taken
				end
			end)
		end
	end
end

LinkLuaModifier( "modifier_monica_concept", "abilities/heroes/monika.lua", LUA_MODIFIER_MOTION_NONE  )
LinkLuaModifier( "modifier_monika_concept_ill", "abilities/heroes/monika.lua", LUA_MODIFIER_MOTION_NONE  )

monika_concept = class({})

function monika_concept:GetIntrinsicModifierName()
	return "modifier_monica_concept"
end

function monika_concept:GetCooldown(level)
	return self.BaseClass.GetCooldown( self, level )  / ( self:GetCaster():GetCooldownReduction())
end

modifier_monica_concept = class({})

function modifier_monica_concept:IsPurgable() return false end
function modifier_monica_concept:IsHidden() return true end

function modifier_monica_concept:DeclareFunctions()
	return {MODIFIER_EVENT_ON_ATTACK, MODIFIER_EVENT_ON_ATTACK_LANDED}
end

function modifier_monica_concept:OnCreated(params)
	if not IsServer() then return end
	self.proc = false
end

function modifier_monica_concept:OnAttack(params)
	if not IsServer() then return end
	if self:GetParent() ~= params.attacker then return end
	if params.target:IsWard() then return end
	if self:GetParent():PassivesDisabled() then return end
    if not self:GetAbility():IsFullyCastable() then return end

	local chance = self:GetAbility():GetSpecialValueFor("chance")

	if self:GetParent():HasModifier("modifier_monika_concept_ill") then return end
	if self:GetParent():IsIllusion() then return end

	if RollPseudoRandomPercentage(chance, 5, self:GetParent()) then
		self.proc = true
		self.record = params.record
	end
end

function modifier_monica_concept:OnAttackLanded(params)
	if not IsServer() then return end
	if params.attacker ~= self:GetParent() then return end
	if self.proc == false then return end
	if self.record ~= params.record then return end
	self.proc = false
	self:CreateIllusion(params.target)
	self:GetAbility():UseResources(false, false, false, true)
end

function modifier_monica_concept:CreateIllusion(target)
	if not IsServer() then return end

	local count = 1

	if self:GetCaster():HasShard() then
		count = 2
	end

	local monika_illusions = BirzhaCreateIllusion( self:GetCaster(), self:GetCaster(), {duration=1.5,outgoing_damage=0,incoming_damage=0}, count, 100, false, false )
	for k, illusion in pairs(monika_illusions) do
		illusion:RemoveDonate()
		illusion:SetAbsOrigin(target:GetAbsOrigin() + RandomVector(400))
		FindClearSpaceForUnit(illusion, target:GetAbsOrigin(), true)
		illusion:SetRenderColor(255,20,147)
		illusion:AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_monika_concept_ill", {count = k, enemy_entindex = target:entindex()})
	end
end

modifier_monika_concept_ill = class({})

function modifier_monika_concept_ill:IsPurgable() return false end
function modifier_monika_concept_ill:IsHidden() return true end

function modifier_monika_concept_ill:OnCreated(keys)
	if not IsServer() then return end
	self.ill_count = keys.count
	self.aggro_target = EntIndexToHScript(keys.enemy_entindex)	

	if self.aggro_target and self.aggro_target:IsAlive() then
		self:GetParent():SetForceAttackTarget( self.aggro_target )
		self:GetParent():MoveToTargetToAttack( self.aggro_target )
	else
		self:GetParent():ForceKill(false)
		return
	end   

	self:StartIntervalThink(FrameTime())
end

function modifier_monika_concept_ill:OnIntervalThink()
	if not IsServer() then return end
	if self.aggro_target and not self.aggro_target:IsAlive() then
		self:GetParent():ForceKill(false)
	end
end

function modifier_monika_concept_ill:DeclareFunctions()
    local decFuncs = 
    {
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE, 
		MODIFIER_EVENT_ON_ATTACK_LANDED,
    }
    return decFuncs
end

function modifier_monika_concept_ill:OnDestroy()
	if not IsServer() then return end
	self:GetParent():ForceKill(false)
end

function modifier_monika_concept_ill:CheckState()
	local state = 
	{
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_OUT_OF_GAME] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true,
		[MODIFIER_STATE_COMMAND_RESTRICTED] = true,
	}
	return state
end

function modifier_monika_concept_ill:OnAttackLanded(params)
	if not IsServer() then return end
	if params.attacker ~= self:GetParent() then return end
	local damage_base = self:GetAbility():GetSpecialValueFor("damage_base")
	local damage_min = self:GetAbility():GetSpecialValueFor("damage_min")
	local damage_max = self:GetAbility():GetSpecialValueFor("damage_max")
	local caster_agi = self:GetCaster():GetAgility()
	local caster_str = self:GetCaster():GetStrength()
	local ratio = caster_agi / caster_str
	local t = math.min(math.max((ratio - 1) / 0.5, 0), 1)
	local agi_multiplier = damage_min + (damage_max - damage_min) * t
	local bonus_damage = caster_agi * agi_multiplier
	local total_damage = damage_base + bonus_damage
	local damage_type = DAMAGE_TYPE_PHYSICAL
	if self.ill_count == 2 then
		damage_type = DAMAGE_TYPE_MAGICAL
	end
	ApplyDamage({
		victim = params.target,
		attacker = self:GetCaster(),
		damage = total_damage,
		damage_type = damage_type,
		ability = self:GetAbility(),
	})
	self:Destroy()
end

function modifier_monika_concept_ill:GetModifierDamageOutgoing_Percentage()
	return -100
end

LinkLuaModifier( "modifier_fourtwall_agility_boost", "abilities/heroes/monika.lua", LUA_MODIFIER_MOTION_NONE  )
LinkLuaModifier( "modifier_fourthwall_boost_ag_interval", "abilities/heroes/monika.lua", LUA_MODIFIER_MOTION_NONE  )
LinkLuaModifier( "modifier_fourtwall_str_boost", "abilities/heroes/monika.lua", LUA_MODIFIER_MOTION_NONE  )
LinkLuaModifier( "modifier_fourthwall_boost_str_interval", "abilities/heroes/monika.lua", LUA_MODIFIER_MOTION_NONE  )

monika_fourthwall = class({})

function monika_fourthwall:GetIntrinsicModifierName()
	return "modifier_fourtwall_agility_boost"
end

function monika_fourthwall:GetBehavior()
	if self:GetCaster():HasTalent("special_bonus_birzha_monika_4") then
		return DOTA_ABILITY_BEHAVIOR_TOGGLE + DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE
	end
	return DOTA_ABILITY_BEHAVIOR_TOGGLE
end

function monika_fourthwall:OnUpgrade()
	local str_ability = self:GetCaster():FindAbilityByName("monika_fourthwall_two")
	if str_ability then
		str_ability:SetLevel(self:GetLevel())	
	end
end

function monika_fourthwall:OnToggle()
	if not IsServer() then return end
	local ability_two = self:GetCaster():FindAbilityByName("monika_fourthwall_two")
	local agi_modifier = self:GetCaster():FindModifierByName("modifier_fourthwall_boost_ag_interval")
	local str_modifier = self:GetCaster():FindModifierByName("modifier_fourthwall_boost_str_interval")

	if self:GetToggleState() and ability_two:GetToggleState() then
		ability_two:ToggleAbility()
		if str_modifier and not str_modifier:IsNull() then
			str_modifier:Destroy()
		end
	end

	if self:GetToggleState() then
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_fourthwall_boost_ag_interval", {})
	else
		if agi_modifier and not agi_modifier:IsNull() then
			agi_modifier:Destroy()
		end
	end
end

modifier_fourtwall_agility_boost = class({})

function modifier_fourtwall_agility_boost:IsPurgable() return false end
function modifier_fourtwall_agility_boost:IsHidden() return true end

function modifier_fourtwall_agility_boost:RemoveOnDeath()
	return false
end

function modifier_fourtwall_agility_boost:OnCreated()
	if not IsServer() then return end
	self:SetStackCount(self:GetCaster():GetBaseAgility()+1)
	self:StartIntervalThink(FrameTime())
end

function modifier_fourtwall_agility_boost:OnIntervalThink()
	if not IsServer() then return end
	self:SetStackCount(self:GetCaster():GetBaseAgility()+1)
end

modifier_fourthwall_boost_ag_interval = class({})

function modifier_fourthwall_boost_ag_interval:IsPurgable() return false end
function modifier_fourthwall_boost_ag_interval:IsHidden() return true end

function modifier_fourthwall_boost_ag_interval:OnCreated()
	if not IsServer() then return end
	self:GetParent():EmitSound("monika_fourthwall1")
	local interval = 1 / self:GetAbility():GetSpecialValueFor("agi_per_sec")
	self:StartIntervalThink(interval)
end

function modifier_fourthwall_boost_ag_interval:OnDestroy()
	if not IsServer() then return end
	self:GetParent():StopSound("monika_fourthwall1")
end

function modifier_fourthwall_boost_ag_interval:OnIntervalThink()
	if not IsServer() then return end
	local str_stacks = self:GetCaster():FindModifierByName("modifier_fourtwall_str_boost")
	local ag_stacks = self:GetCaster():FindModifierByName("modifier_fourtwall_agility_boost")

	if self:GetCaster():GetBaseStrength() > 1 then
		self:GetParent():ModifyStrength(-1)
		self:GetParent():ModifyAgility(1)
	end
end

function modifier_fourthwall_boost_ag_interval:GetEffectName()
	return "particles/units/heroes/hero_morphling/morphling_morph_agi.vpcf"
end

monika_fourthwall_two = class({})

function monika_fourthwall_two:GetBehavior()
	if self:GetCaster():HasTalent("special_bonus_birzha_monika_4") then
		return DOTA_ABILITY_BEHAVIOR_TOGGLE + DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE + DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE
	end
	return DOTA_ABILITY_BEHAVIOR_TOGGLE + DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE
end

function monika_fourthwall_two:GetIntrinsicModifierName()
	return "modifier_fourtwall_str_boost"
end

function monika_fourthwall_two:OnToggle()
	if not IsServer() then return end
	local ability_one = self:GetCaster():FindAbilityByName("monika_fourthwall")
	local agi_modifier = self:GetCaster():FindModifierByName("modifier_fourthwall_boost_ag_interval")
	local str_modifier = self:GetCaster():FindModifierByName("modifier_fourthwall_boost_str_interval")

	if self:GetToggleState() and ability_one:GetToggleState() then
		ability_one:ToggleAbility()
		if agi_modifier and not agi_modifier:IsNull() then
			agi_modifier:Destroy()
		end
	end

	if self:GetToggleState() then
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_fourthwall_boost_str_interval", {})
	else
		if str_modifier and not str_modifier:IsNull() then
			str_modifier:Destroy()
		end
	end
end

modifier_fourtwall_str_boost = class({})

function modifier_fourtwall_str_boost:IsPurgable() return false end
function modifier_fourtwall_str_boost:IsHidden() return true end

function modifier_fourtwall_str_boost:RemoveOnDeath()
	return false
end

function modifier_fourtwall_str_boost:OnCreated()
	if not IsServer() then return end
	self:SetStackCount(self:GetCaster():GetBaseStrength() + 1)
	self:StartIntervalThink(FrameTime())
end

function modifier_fourtwall_str_boost:OnIntervalThink()
	if not IsServer() then return end
	self:SetStackCount(self:GetCaster():GetBaseStrength() + 1)
end

modifier_fourthwall_boost_str_interval = class({})

function modifier_fourthwall_boost_str_interval:IsPurgable() return false end
function modifier_fourthwall_boost_str_interval:IsHidden() return true end

function modifier_fourthwall_boost_str_interval:OnCreated()
	if not IsServer() then return end
	self:GetParent():EmitSound("monika_fourthwall2")
	local interval = 1 / self:GetAbility():GetSpecialValueFor("str_per_sec")
	self:StartIntervalThink(interval)
end

function modifier_fourthwall_boost_str_interval:OnDestroy()
	if not IsServer() then return end
	self:GetParent():StopSound("monika_fourthwall2")
end

function modifier_fourthwall_boost_str_interval:OnIntervalThink()
	if not IsServer() then return end
	local str_stacks = self:GetCaster():FindModifierByName("modifier_fourtwall_str_boost")
	local ag_stacks = self:GetCaster():FindModifierByName("modifier_fourtwall_agility_boost")
	if self:GetCaster():GetBaseAgility() > 1 then
		local morph_check = self:GetParent():GetHealth()
		self:GetParent():ModifyAgility(-1)
		self:GetParent():ModifyStrength(1)
		morph_check = self:GetParent():GetHealth() - morph_check
		self:GetParent():SetHealth(self:GetParent():GetHealth() + (22 - morph_check))
	end
end

function modifier_fourthwall_boost_str_interval:GetEffectName()
	return "particles/units/heroes/hero_morphling/morphling_morph_str.vpcf"
end


LinkLuaModifier( "modifier_monika_r_leash", "abilities/heroes/monika.lua", LUA_MODIFIER_MOTION_NONE  )
LinkLuaModifier( "modifier_monika_r_illusion", "abilities/heroes/monika.lua", LUA_MODIFIER_MOTION_NONE  )

monika_r = class({})

function monika_r:GetCooldown(level)
	return self.BaseClass.GetCooldown( self, level )
end

function monika_r:GetManaCost(level)
	return self.BaseClass.GetManaCost(self, level)
end

function monika_r:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function monika_r:OnSpellStart()
	if not IsServer() then return end
	local target = self:GetCursorTarget()
	if target:TriggerSpellAbsorb(self) then return end
	local duration = self:GetSpecialValueFor("duration")
	local illusion_offset = self:GetSpecialValueFor("radius")
	local illusion_incoming = self:GetSpecialValueFor("illusion_incoming")
	local illusion_outgoing = self:GetSpecialValueFor("illusion_outgoing")
	local leash_radius = self:GetSpecialValueFor("leash_radius")
	local spawn_point = target:GetAbsOrigin() + RandomVector(illusion_offset)
	self.illusions = BirzhaCreateIllusion(self:GetCaster(), target, {duration = duration, outgoing_damage = illusion_outgoing, incoming_damage = illusion_incoming, bounty_growth = 0}, 1, 100, false, true)
	for k, illusion in pairs(self.illusions) do
		FindClearSpaceForUnit(illusion, spawn_point, true)
		illusion:AddNewModifier(self:GetCaster(), self, "modifier_monika_r_illusion", {duration = duration, target_entindex = target:entindex()})
		local invul_dur = self:GetSpecialValueFor("illusion_invul_duration")
		if invul_dur > 0 then
			illusion:AddNewModifier(self:GetCaster(), self, "modifier_invulnerable", {duration = invul_dur})
		end
		target:AddNewModifier(self:GetCaster(), self, "modifier_monika_r_leash", {duration = duration, illusion_entindex = illusion:entindex(), leash_radius = leash_radius})
	end
end

modifier_monika_r_illusion = class({})
function modifier_monika_r_illusion:IsPurgable() return false end
function modifier_monika_r_illusion:IsHidden() return true end

function modifier_monika_r_illusion:OnCreated(params)
	if not IsServer() then return end
	self.target = EntIndexToHScript(params.target_entindex)
	if self.target and self.target:IsAlive() then
		self:GetParent():SetForceAttackTarget( self.target )
		self:GetParent():MoveToTargetToAttack( self.target )
	else
		self:GetParent():ForceKill(false)
		return
	end
	self.attack_rate = self:GetAbility():GetSpecialValueFor("illusion_attack_rate")
	self:GetParent():SetHealth(self.target:GetMaxHealth())
	self:GetParent():EmitSound("monikaultimate")
	self:GetCaster():SwapAbilities("monika_r", "monika_r_two", false, true )
	self:OnIntervalThink()
	self:StartIntervalThink(self.attack_rate)
    self:PlayEffects1(true)
end

function modifier_monika_r_illusion:OnDestroy(params)
	if not IsServer() then return end
	self:GetCaster():SwapAbilities("monika_r_two", "monika_r", false, true )
	self:PlayEffects1(false)
end

function modifier_monika_r_illusion:OnIntervalThink()
	if not IsServer() then return end
	self:GetParent():StartGestureWithPlaybackRate(ACT_DOTA_ATTACK, 1.7)
	self:GetParent():PerformAttack(self.target, true, true, true, false, true, false, false)
end

function modifier_monika_r_illusion:CheckState()
	return {
		[MODIFIER_STATE_ROOTED] = true,
		[MODIFIER_STATE_DISARMED] = true,
		[MODIFIER_STATE_COMMAND_RESTRICTED] = true,
		[MODIFIER_STATE_TETHERED] = true,
		[MODIFIER_STATE_DEBUFF_IMMUNE] = true,
	}
end

function modifier_monika_r_illusion:PlayEffects1( connect )
    if connect then
        self.effect_cast = ParticleManager:CreateParticle( "particles/monika/monika_r_chain.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent() )
        ParticleManager:SetParticleControlEnt(self.effect_cast, 0, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
        ParticleManager:SetParticleControlEnt(self.effect_cast, 1, self.target, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true)
        EmitSoundOn("Hero_Grimstroke.SoulChain.Partner", self.target )
		self.parent_effect = ParticleManager:CreateParticle("particles/monika/monika_ultimate_target.vpcf", PATTACH_OVERHEAD_FOLLOW, self:GetParent())
		ParticleManager:SetParticleControl(self.effect_cast, 0, self:GetParent():GetAbsOrigin())
        ParticleManager:SetParticleControl(self.effect_cast, 6, self:GetParent():GetAbsOrigin())
    else
        ParticleManager:DestroyParticle( self.effect_cast, false )
        ParticleManager:ReleaseParticleIndex( self.effect_cast )
		StopSoundOn("Hero_Grimstroke.SoulChain.Partner", self.target )
    end
end

modifier_monika_r_leash = class({})
function modifier_monika_r_leash:IsPurgable() return false end

function modifier_monika_r_leash:OnCreated(params)
    if not IsServer() then return end
	self.illusion = EntIndexToHScript(params.illusion_entindex)
    self.leash_radius   = params.leash_radius
    self.begin_slow_radius  = params.leash_radius * 80 * 0.01
    self:StartIntervalThink(FrameTime())
end

function modifier_monika_r_leash:OnIntervalThink()
	if not IsServer() then return end
	if not self.illusion or self.illusion:IsNull() or not self.illusion:IsAlive() then
		self:Destroy()
		return
	end
	self.leash_position     = self.illusion:GetAbsOrigin()
    self.limit      = 0
    self.move_speed = self:GetParent():GetMoveSpeedModifier(self:GetParent():GetBaseMoveSpeed(), false)
    self.limit      = ((self.leash_radius - (self:GetParent():GetAbsOrigin() - self.leash_position):Length2D()) / self.leash_radius) * self.move_speed
    if self.limit == 0 then
        self.limit = -0.01
    end
end

function modifier_monika_r_leash:OnDestroy()
    if not IsServer() then return end
	if self.illusion and not self.illusion:IsNull() and self.illusion:IsAlive() then
		self.illusion:ForceKill(false)
	end
    self:GetParent():InterruptMotionControllers(true)
end

function modifier_monika_r_leash:CheckState()
    return {[MODIFIER_STATE_TETHERED] = true,}
end

function modifier_monika_r_leash:DeclareFunctions()
    return {MODIFIER_PROPERTY_MOVESPEED_LIMIT}
end

function modifier_monika_r_leash:GetModifierMoveSpeed_Limit()
    if not IsServer() then return end

    if (self:GetParent():GetAbsOrigin() - self.leash_position):Length2D() >= self.begin_slow_radius and math.abs(AngleDiff(VectorToAngles(self:GetParent():GetAbsOrigin() - self.leash_position).y, VectorToAngles(self:GetParent():GetForwardVector() ).y)) <= 85 then
        return self.limit
    end
end

function modifier_monika_r_leash:GetStatusEffectName()
    return "particles/status_fx/status_effect_huskar_lifebreak.vpcf"
end

monika_r_two = class({})

if IsServer() then
    function monika_r_two:OnOwnerSpawned()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
    
    function monika_r_two:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
end

function monika_r_two:OnSpellStart()
	if not IsServer() then return end
	local monika_r = self:GetCaster():FindAbilityByName("monika_r")
	local illusions = monika_r.illusions
	self:GetCaster():EmitSound("monika_r")
	if illusions then
		for k, illusion in pairs(illusions) do
			if illusion and not illusion:IsNull() and illusion:IsAlive() then
				local illusion_origin = illusion:GetAbsOrigin()
				illusion:ForceKill(false)
				FindClearSpaceForUnit(self:GetCaster(), illusion_origin, true)
				self:Explode(monika_r, illusion_origin)
				illusion:StopSound("monikaultimate")
			end
		end
	end
end

function monika_r_two:Explode(ability, location)
	local stun_duration_min = ability:GetSpecialValueFor("stun_duration_min")
	local stun_duration_max = ability:GetSpecialValueFor("stun_duration_max")
	local base_damage = ability:GetSpecialValueFor("base_damage")
	local damage_min = ability:GetSpecialValueFor("damage_min")
	local damage_max = ability:GetSpecialValueFor("damage_max")
	local radius = ability:GetSpecialValueFor("radius")
	local caster_agi = self:GetCaster():GetAgility()
	local caster_str = self:GetCaster():GetStrength()
	local ratio_damage = caster_agi / caster_str
	local t_damage = math.min(math.max((ratio_damage - 1) / 0.5, 0), 1)
	local damage_agi_pct = damage_min + (damage_max - damage_min) * t_damage
	local damage = base_damage + caster_agi * damage_agi_pct
	local ratio_stun = caster_str / caster_agi
	local t_stun = math.min(math.max((ratio_stun - 1) / 0.5, 0), 1)
	local stun_duration = stun_duration_min + (stun_duration_max - stun_duration_min) * t_stun
	local enemies = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), location, nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
	for _, enemy in pairs(enemies) do
		local damage_table = {
		victim = enemy,
		attacker = self:GetCaster(),
		damage = damage,
		damage_type = ability:GetAbilityDamageType(),
		ability = ability,
		}
		ApplyDamage(damage_table)
		local enemy_direction = (enemy:GetOrigin() - location):Normalized()
		enemy:AddNewModifier(self:GetCaster(), ability, "modifier_birzha_stunned", {duration = stun_duration * (1-enemy:GetStatusResistance())})
	end
	local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_queenofpain/queen_blink_shard_end.vpcf", PATTACH_WORLDORIGIN, nil)
	ParticleManager:SetParticleControl(particle, 0, location)
	ParticleManager:SetParticleControl(particle, 2, Vector(radius, radius, radius))
	ParticleManager:ReleaseParticleIndex(particle)
end