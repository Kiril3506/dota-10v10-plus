innate_unstoppable_force = class({})

LinkLuaModifier("modifier_innate_unstoppable_force", "heroes/innates/unstoppable_force", LUA_MODIFIER_MOTION_NONE)

function innate_unstoppable_force:GetIntrinsicModifierName()
	return "modifier_innate_unstoppable_force"
end



modifier_innate_unstoppable_force = class({})

function modifier_innate_unstoppable_force:IsHidden() return self:GetStackCount() == 0 end
function modifier_innate_unstoppable_force:IsDebuff() return false end
function modifier_innate_unstoppable_force:IsPurgable() return false end
function modifier_innate_unstoppable_force:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_unstoppable_force:OnCreated(keys)
	self.distance_moved = 0
	self:OnRefresh(keys)

	if IsClient() then return end

	self.particle = ParticleManager:CreateParticle("particles/custom/innates/unstoppable_force_buff.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	self:AddParticle(self.particle, false, false, 0, false, false)
end

function modifier_innate_unstoppable_force:OnRefresh(keys)
	local ability = self:GetAbility()
	self.unit_distance_stack_interval = ability:GetSpecialValueFor("unit_distance_stack_interval")
	self.pct_damage_boost_per_stack = ability:GetSpecialValueFor("pct_damage_boost_per_stack")
	self.pct_damage_boost_per_stack_max_hp_based = ability:GetSpecialValueFor("pct_damage_boost_per_stack_max_hp_based")
	self.pct_considered_massive_damage = ability:GetSpecialValueFor("pct_considered_massive_damage")
	self.duration = ability:GetSpecialValueFor("duration")

	if IsClient() then return end
	self:StartIntervalThink(0.1)
end

function modifier_innate_unstoppable_force:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

function modifier_innate_unstoppable_force:GetModifierTotalDamageOutgoing_Percentage(kv)
	if IsClient() then return 0 end
	if not kv.attacker:IsAlive() then return end
	
	if not self.activated then
		if self:GetStackCount() == 0 then return 0 end

		self.activated = math.min(self:GetStackCount(), 10)
		self:SetStackCount(self:GetStackCount() - self.activated)

		local mod = kv.attacker:AddNewModifier(kv.attacker, self:GetAbility(), "modifier_innate_unstoppable_force_visual_indicator", {duration = self.duration})

		mod:SetStackCount(self.activated * self.pct_damage_boost_per_stack)
		
		Timers:CreateTimer(self.duration, function()
			if self:IsNull() then return end

			self.activated = false
			ParticleManager:SetParticleControl(self.particle, 1, Vector(0,0,0))
		end)
	end

	local outgoing_percentage = self.activated * self.pct_damage_boost_per_stack

	-- Damage based on target`s max health or reflected damage have reduced damage bonus
	if not IsBitOff(kv.damage_flags, DOTA_DAMAGE_FLAG_MAX_HP_BASED, DOTA_DAMAGE_FLAG_REFLECTION) then
		outgoing_percentage = self.activated * self.pct_damage_boost_per_stack_max_hp_based
	elseif kv.inflictor then
		local ability_name = kv.inflictor:GetAbilityName()
		if HeroBuilder.disable_spell_amp[ability_name] and (ability_name ~= "enigma_black_hole" or self:GetParent():HasScepter()) then
			outgoing_percentage = self.activated * self.pct_damage_boost_per_stack_max_hp_based
		end
	end

	local target = kv.target
	if outgoing_percentage >= self.pct_considered_massive_damage then
		local explosion_pfx = ParticleManager:CreateParticle("particles/econ/items/meepo/meepo_diggers_divining_rod/meepo_divining_rod_poof_end.vpcf", PATTACH_ABSORIGIN, self:GetParent())
		ParticleManager:SetParticleControl(explosion_pfx, 0, target:GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(explosion_pfx)
		EmitSoundOnLocationWithCaster(target:GetAbsOrigin(), "Unstoppable_Force.Overkill", self:GetParent())
	end

	if not self.activated then
		self.activated = math.min(self:GetStackCount(), 10)
		self:SetStackCount(self:GetStackCount() - self.activated)

		Timers:CreateTimer(self.duration, function()
			if self:IsNull() then return end

			self.activated = false
			ParticleManager:SetParticleControl(self.particle, 1, Vector(0,0,0))
		end)
	end

	return outgoing_percentage
end

function modifier_innate_unstoppable_force:Reset(stop)
	self.previous_location = nil
	self:SetStackCount(0)
	ParticleManager:SetParticleControl(self.particle, 1, Vector(0,0,0))
	self:StartIntervalThink(stop and -1 or 0.1)
	self.activated = false
end

function modifier_innate_unstoppable_force:OnIntervalThink()
	if not self.previous_location then
		self.previous_location = self:GetParent():GetAbsOrigin()
		return
	end

	local current_location = self:GetParent():GetAbsOrigin()
	self.distance_moved = self.distance_moved + (self.previous_location - current_location):Length2D()
	self.previous_location = current_location

	if self.distance_moved >= self.unit_distance_stack_interval then
		self:SetStackCount(self:GetStackCount() + math.floor(self.distance_moved / self.unit_distance_stack_interval))
		ParticleManager:SetParticleControl(self.particle, 1, Vector(self:GetStackCount(), 0, 0))
		self.distance_moved = self.distance_moved % self.unit_distance_stack_interval
	end
end

function modifier_innate_unstoppable_force:OnRoundStart(keys)
	if IsClient() then return end
	self:Reset(false)
end

function modifier_innate_unstoppable_force:OnPvpStart(keys)
	self:Reset(false)
end

function modifier_innate_unstoppable_force:OnRoundEndForTeam(keys)
	self:OnPvpEndedForDuelists(keys)
end

function modifier_innate_unstoppable_force:OnPvpEndedForDuelists(keys)
	if IsClient() then return end

	self:Reset(true)
end

function modifier_innate_unstoppable_force:OnTooltip()
	return math.min(self:GetStackCount(), 10) * self.pct_damage_boost_per_stack
end

LinkLuaModifier("modifier_innate_unstoppable_force_visual_indicator", "heroes/innates/unstoppable_force", LUA_MODIFIER_MOTION_NONE)

modifier_innate_unstoppable_force_visual_indicator = modifier_innate_unstoppable_force_visual_indicator or class({})

function modifier_innate_unstoppable_force_visual_indicator:IsHidden() return false end
function modifier_innate_unstoppable_force_visual_indicator:IsDebuff() return false end
function modifier_innate_unstoppable_force_visual_indicator:IsPermanent() return true end
function modifier_innate_unstoppable_force_visual_indicator:GetTexture() return self.texture or "" end

function modifier_innate_unstoppable_force_visual_indicator:OnCreated(keys)
	self.texture = GetAbilityTextureNameForAbility(self:GetAbility():GetAbilityName())
end

function modifier_innate_unstoppable_force_visual_indicator:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_innate_unstoppable_force_visual_indicator:OnTooltip()
	return self:GetStackCount()
end
