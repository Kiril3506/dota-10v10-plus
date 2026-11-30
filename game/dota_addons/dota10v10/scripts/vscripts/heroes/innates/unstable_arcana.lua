pcall(require, "heroes/innates/innates_support")
innate_unstable_arcana = class({})
function innate_unstable_arcana:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_unstable_arcana:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_unstable_arcana:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_unstable_arcana", "heroes/innates/unstable_arcana", LUA_MODIFIER_MOTION_NONE)

function innate_unstable_arcana:GetIntrinsicModifierName()
	return "modifier_innate_unstable_arcana"
end





modifier_innate_unstable_arcana = class({})

modifier_innate_unstable_arcana.disallowed_abilities = {
	-- shadow_shaman_mass_serpent_ward = true,
	ember_spirit_sleight_of_fist = true,
	legion_commander_duel_lua = true,
	bounty_hunter_track = true,
	spirit_breaker_charge_of_darkness = true,
	doom_bringer_devour = true,
	item_refresher = true,
	item_ex_machina = true,
	dazzle_good_juju = true,
}

modifier_innate_unstable_arcana.disallowed_illusion_modifiers = {
	"modifier_bane_fiends_grip_illusion",
}

function modifier_innate_unstable_arcana:IsHidden() return true end
function modifier_innate_unstable_arcana:IsDebuff() return false end
function modifier_innate_unstable_arcana:IsPurgable() return false end
function modifier_innate_unstable_arcana:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_unstable_arcana:OnCreated(keys)
	self.ability_tracker = {}
	self.locked_abilities = {}

	self:OnRefresh(keys)
end

function modifier_innate_unstable_arcana:OnRefresh(keys)
	if IsClient() then return end

	self.ability = self:GetAbility()

	self.proc_chance = self.ability:GetSpecialValueFor("refresh_chance")
	self.proc_cooldown_value = self.ability:GetSpecialValueFor("proc_cooldown_value")

	if self.ability:HasInnateUpgrade("ua_proc_chance") then
		self.proc_chance = self.proc_chance + self.ability:GetLevelSpecialValueFor("bonus_refresh_chance", 1)
	end

	if self.ability:HasInnateUpgrade("ua_unlimited_procs") then
		self.proc_chance = self.proc_chance + self.ability:GetLevelSpecialValueFor("bonus_refresh_chance_unlimited", 1)
		self.unlimited_procs = true
	end

	if self.ability:HasInnateUpgrade("ua_one_proc") then
		self.proc_chance = self.proc_chance + self.ability:GetLevelSpecialValueFor("bonus_refresh_chance_single", 1)
		self.block_if_not_proced = true
	end

	-- print("unstable arcana refresh", self.proc_chance, self.unlimited_procs, self.block_if_not_proced)
end

function modifier_innate_unstable_arcana:DeclareFunctions()
	if IsServer() then return { MODIFIER_EVENT_ON_ABILITY_FULLY_CAST } end
end

function modifier_innate_unstable_arcana:OnAbilityFullyCast(keys)
	if keys.unit ~= self:GetParent() or (not keys.ability) or keys.ability:IsNull() then return end
	
	local ability_name = keys.ability:GetAbilityName()

	if self.disallowed_abilities[ability_name] then return end
	if keys.unit:IsIllusion() then
		for _, modifier_name in pairs(self.disallowed_illusion_modifiers) do
			if keys.unit:HasModifier(modifier_name) then
				return
			end
		end
	end

	if keys.ability.IsRefreshableByUnstableArcana and not keys.ability:IsRefreshableByUnstableArcana() then return end
	if keys.ability:GetCooldown(-1) <= 0 and not keys.ability:GetChargeType() then return end
	if self:IsAbilityDisabled(keys.ability) and not self.unlimited_procs then return end

	if not RollPercentage(self.proc_chance) then
		if self.block_if_not_proced then
			self.locked_abilities[ability_name] = keys.ability
			keys.ability:SetActivated(false)
			Timers:CreateTimer(15.0, function()
				if keys.ability and not keys.ability:IsNull() then
					keys.ability:SetActivated(true)
				end
			end)
		end
		return
	end

	keys.unit:EmitSound("DOTA_Item.Refresher.Activate")

	local refresh_pfx = ParticleManager:CreateParticle("particles/custom/innates/unstable_arcana_proc.vpcf", PATTACH_POINT_FOLLOW, keys.unit)
	ParticleManager:SetParticleControlEnt(refresh_pfx, 0, keys.unit, PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0, 0, 0), true)
	ParticleManager:ReleaseParticleIndex(refresh_pfx)

	if keys.ability.IncrementCharges then
		Timers:CreateTimer(0.03, function()
			if not IsValidEntity(keys.ability) then return end
			keys.ability:IncrementCharges(1)
		end)
	end
	keys.ability:EndCooldown()
	keys.ability:StartCooldown(self.proc_cooldown_value)

	local cooldown = keys.ability:GetChargeType() and keys.ability:GetEffectiveChargeRestoreTime(-1) or keys.ability:GetCooldown(-1)

	keys.unit:AddNewModifier(keys.unit, keys.ability, "modifier_innate_unstable_arcana_visual_indicator", {duration = cooldown})

	self.ability_tracker[ability_name] = GameRules:GetGameTime() + cooldown
end

function modifier_innate_unstable_arcana:IsAbilityDisabled(ability)
	local name = ability:GetAbilityName()

	return self.ability_tracker[name] and self.ability_tracker[name] > GameRules:GetGameTime()
end


function modifier_innate_unstable_arcana:OnRoundStart(keys)
	self:OnRoundEndForTeam()
end


function modifier_innate_unstable_arcana:OnPvpStart(keys)
	self:OnRoundEndForTeam()
end

-- Reset ability tracker on end of round and clear all visual indicators
function modifier_innate_unstable_arcana:OnRoundEndForTeam(keys)
	self.ability_tracker = {}

	for _, ability in pairs(self.locked_abilities or {}) do
		if IsValidEntity(ability) then
			ability:SetActivated(true)
		end
	end

	self.locked_abilities = {}

	self:GetParent():RemoveAllModifiersOfName("modifier_innate_unstable_arcana_visual_indicator")
end

function modifier_innate_unstable_arcana:OnPvpEndedForDuelists(keys)
	self:OnRoundEndForTeam()
end


LinkLuaModifier("modifier_innate_unstable_arcana_visual_indicator", "heroes/innates/unstable_arcana", LUA_MODIFIER_MOTION_NONE)

modifier_innate_unstable_arcana_visual_indicator = modifier_innate_unstable_arcana_visual_indicator or class({})

function modifier_innate_unstable_arcana_visual_indicator:IsHidden() return false end
function modifier_innate_unstable_arcana_visual_indicator:IsDebuff() return true end
function modifier_innate_unstable_arcana_visual_indicator:IsPermanent() return true end
function modifier_innate_unstable_arcana_visual_indicator:GetTexture() return self.texture or "" end
function modifier_innate_unstable_arcana_visual_indicator:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE + MODIFIER_ATTRIBUTE_MULTIPLE end

function modifier_innate_unstable_arcana_visual_indicator:OnCreated()
	self.texture = GetAbilityTextureNameForAbility(self:GetAbility():GetAbilityName())
end
