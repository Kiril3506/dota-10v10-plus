LinkLuaModifier("modifier_invoker_lightning_shield_lua", "abilities/invoker/invoker_lightning_shield_lua/invoker_lightning_shield_lua", LUA_MODIFIER_MOTION_NONE)

invoker_lightning_shield_lua = class({})

function invoker_lightning_shield_lua:OnSpellStart()
	local target = self:GetCursorTarget()
	local caster = self:GetCaster()
	local wex_ability = caster:FindAbilityByName("invoker_wex_lua")
	local wexlevel = 1
	if wex_ability then
		wexlevel = wex_ability:GetLevel()
	end
	local duration = self:GetLevelSpecialValueFor("duration", wexlevel - 1)
	target:AddNewModifier(caster, self, "modifier_invoker_lightning_shield_lua", {duration = duration, wexlevel = wexlevel})
end

function invoker_lightning_shield_lua:GetAbilityValue(key, wexlevel)
	-- Получить значение из AbilityValues по уровню Wex (1-8)
	local values = self:GetAbilityKeyValues().AbilityValues[key]
	if type(values) == "string" then
		local t = {}
		for v in string.gmatch(values, "[%d%.]+") do table.insert(t, tonumber(v)) end
		values = t
	end
	return values and values[wexlevel] or 0
end

modifier_invoker_lightning_shield_lua = class({})

function modifier_invoker_lightning_shield_lua:IsPurgable() return true end
function modifier_invoker_lightning_shield_lua:IsHidden() return false end
function modifier_invoker_lightning_shield_lua:GetEffectName() return nil end

function modifier_invoker_lightning_shield_lua:OnCreated(params)
	if not IsServer() then return end
	local parent = self:GetParent()
	self.wexlevel = tonumber(params.wexlevel) or 1
	self.radius = self:GetAbility():GetLevelSpecialValueFor("radius", self.wexlevel - 1)
	self.damage_per_second = self:GetAbility():GetLevelSpecialValueFor("damage_per_second", self.wexlevel - 1)
	self.tick_interval = self:GetAbility():GetLevelSpecialValueFor("tick_interval", 0) -- tick_interval всегда 0-й уровень, стандарт
	self.damage = self.damage_per_second * self.tick_interval

	-- Визуал как у Dark Seer Ion Shell
	local particle = ParticleManager:CreateParticle(
		"particles/units/heroes/hero_dark_seer/dark_seer_ion_shell.vpcf",
		PATTACH_ABSORIGIN_FOLLOW,
		parent
	)
	ParticleManager:SetParticleControlEnt(particle, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
	ParticleManager:SetParticleControlEnt(particle, 1, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
	self:AddParticle(particle, false, false, -1, false, false)
	
	-- Start the think function to deal damage
	self:StartIntervalThink(self.tick_interval)
end

function modifier_invoker_lightning_shield_lua:OnIntervalThink()
	if not IsServer() then return end
	local parent = self:GetParent()
	local ability = self:GetAbility()
	local caster = self:GetCaster()
	local enemies = FindUnitsInRadius(
		caster:GetTeamNumber(),
		parent:GetAbsOrigin(),
		nil,
		self.radius,
		DOTA_UNIT_TARGET_TEAM_ENEMY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_NOT_ANCIENTS,
		FIND_ANY_ORDER,
		false
	)
	for _,unit in pairs(enemies) do
		if not unit:IsBuilding() and not unit:IsOther() then
			ApplyDamage({
				victim = unit,
				attacker = caster,
				damage = self.damage,
				damage_type = DAMAGE_TYPE_MAGICAL,
				ability = ability
			})
			-- Visual effect on damaged unit
			local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_dark_seer/dark_seer_ion_shell_damage.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
			ParticleManager:SetParticleControlEnt(particle, 0, parent, PATTACH_POINT_FOLLOW, "attach_hitloc", parent:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(particle, 1, unit, PATTACH_POINT_FOLLOW, "attach_hitloc", unit:GetAbsOrigin(), true)
			ParticleManager:ReleaseParticleIndex(particle)
		end
	end
end

function modifier_invoker_lightning_shield_lua:DeclareFunctions()
	return {MODIFIER_PROPERTY_TOOLTIP}
end

function modifier_invoker_lightning_shield_lua:OnTooltip()
	return self.damage_per_second or 0
end
