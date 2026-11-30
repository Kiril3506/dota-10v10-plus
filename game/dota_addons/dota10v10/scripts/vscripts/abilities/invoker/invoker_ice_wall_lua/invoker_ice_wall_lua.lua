invoker_ice_wall_lua = class({})
LinkLuaModifier("modifier_invoker_ice_wall_slow_lua", "abilities/invoker/invoker_ice_wall_lua/modifier_invoker_ice_wall_slow_lua", LUA_MODIFIER_MOTION_NONE)

function invoker_ice_wall_lua:OnSpellStart()
	local caster = self:GetCaster()
	-- Заполняем self.orbs для динамических параметров
	local quas = caster:FindAbilityByName("invoker_quas_lua")
	local exort = caster:FindAbilityByName("invoker_exort_lua")
	self.orbs = {
		q = quas and quas:GetLevel() or 0,
		e = exort and exort:GetLevel() or 0
	}
	local origin = caster:GetAbsOrigin()
	local forward = caster:GetForwardVector()

	-- Получаем значения
	local duration = self:GetOrbSpecialValueFor("duration", "q")
	local slow = self:GetOrbSpecialValueFor("slow", "q")
	local slow_duration = self:GetSpecialValueFor("slow_duration")
	local dps = self:GetOrbSpecialValueFor("damage_per_second", "e")
	local tick_interval = self:GetSpecialValueFor("tick_interval")
	local wall_place_distance = self:GetSpecialValueFor("wall_place_distance")
	local wall_total_length = self:GetSpecialValueFor("wall_total_length")
	local wall_width = self:GetSpecialValueFor("wall_width")

	-- Центр стены
	local wall_center = origin + forward * wall_place_distance
	local wall_dir = Vector(-forward.y, forward.x, 0) -- Перпендикуляр

	-- Создаём thinker
	local thinker = CreateModifierThinker(
		caster,
		self,
		"modifier_invoker_ice_wall_slow_lua",
		{
			duration = duration,
			slow = slow,
			dps = dps,
			tick_interval = tick_interval,
			slow_duration = slow_duration,
			wall_total_length = wall_total_length,
			wall_width = wall_width,
			wall_dir_x = wall_dir.x,
			wall_dir_y = wall_dir.y,
			wall_dir_z = wall_dir.z,
			forward_x = forward.x,
			forward_y = forward.y,
			forward_z = forward.z
		},
		wall_center,
		caster:GetTeamNumber(),
		false
	)
	caster:EmitSound("Hero_Invoker.IceWall.Cast")
end

function invoker_ice_wall_lua:GetOrbSpecialValueFor(key_name, orb_name)
	if not IsServer() then return 0 end
	if not self.orbs or not self.orbs[orb_name] then return 0 end
	return self:GetLevelSpecialValueFor(key_name, self.orbs[orb_name] - 1)
end

function invoker_ice_wall_lua:GetSpecialValueFor(key_name)
	return self:GetLevelSpecialValueFor(key_name, self:GetLevel() - 1)
end
