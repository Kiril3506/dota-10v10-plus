invoker_deafening_blast_lua = class({})
LinkLuaModifier("modifier_invoker_deafening_blast_lua_knockback", "abilities/invoker/invoker_deafening_blast_lua/modifier_invoker_deafening_blast_lua_knockback", LUA_MODIFIER_MOTION_BOTH)

--------------------------------------------------------------------------------
-- Ability Start

function invoker_deafening_blast_lua:OnSpellStart()
	local caster = self:GetCaster()
	local point = self:GetCursorPosition()

	-- Получаем значения через GetOrbSpecialValueFor
	local travel_distance = self:GetSpecialValueFor("travel_distance")
	local travel_speed = self:GetSpecialValueFor("travel_speed")
	local radius_start = self:GetSpecialValueFor("radius_start")
	local radius_end = self:GetSpecialValueFor("radius_end")
	local radial_count = self:GetSpecialValueFor("radial_count")

	-- Инициализация системы учета уникальных попаданий для данного каста
	self.cast_counter = (self.cast_counter or 0) + 1
	local current_cast_id = self.cast_counter
	self.hit_targets = self.hit_targets or {}
	self.hit_targets[current_cast_id] = {}

	local has_radial_talent = caster:HasAbility("special_bonus_unique_invoker_2") and caster:FindAbilityByName("special_bonus_unique_invoker_2"):GetLevel() > 0
	if has_radial_talent then
		radial_count = radial_count + caster:FindAbilityByName("special_bonus_unique_invoker_2"):GetSpecialValueFor("value")
	end

	-- Если есть талант, выпускаем снаряды по кругу
	if has_radial_talent and radial_count > 1 then
		local angle_step = 360 / radial_count
		for i = 0, radial_count - 1 do
			local angle = math.rad(i * angle_step)
			local direction = Vector(math.cos(angle), math.sin(angle), 0)
			self:CreateBlastProjectile(caster:GetOrigin(), direction, travel_distance, travel_speed, radius_start, radius_end, current_cast_id)
		end
	else
		-- Обычный направленный снаряд
		local direction = (point - caster:GetOrigin()):Normalized()
		self:CreateBlastProjectile(caster:GetOrigin(), direction, travel_distance, travel_speed, radius_start, radius_end, current_cast_id)
	end

	-- Очистка памяти после завершения полета снарядов
	local travel_time = travel_distance / travel_speed
	Timers:CreateTimer(travel_time + 1.0, function()
		if self.hit_targets and self.hit_targets[current_cast_id] then
			self.hit_targets[current_cast_id] = nil
		end
	end)

	-- Sound
	caster:EmitSound("Hero_Invoker.DeafeningBlast")
end

function invoker_deafening_blast_lua:CreateBlastProjectile(origin, direction, travel_distance, travel_speed, radius_start, radius_end, cast_id)
	local info = {
		EffectName = "particles/units/heroes/hero_invoker/invoker_deafening_blast.vpcf",
		Ability = self,
		vSpawnOrigin = origin,
		fDistance = travel_distance,
		fStartRadius = radius_start,
		fEndRadius = radius_end,
		Source = self:GetCaster(),
		bHasFrontalCone = false,
		bReplaceExisting = false,
		iUnitTargetTeam = DOTA_UNIT_TARGET_TEAM_ENEMY,
		iUnitTargetFlags = DOTA_UNIT_TARGET_FLAG_NONE,
		iUnitTargetType = DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		fExpireTime = GameRules:GetGameTime() + 10.0,
		bDeleteOnHit = false,
		vVelocity = direction * travel_speed,
		bProvidesVision = true,
		iVisionRadius = radius_end,
		iVisionTeamNumber = self:GetCaster():GetTeamNumber(),
		ExtraData = {
			cast_id = cast_id
		}
	}
	ProjectileManager:CreateLinearProjectile(info)
end

--------------------------------------------------------------------------------
-- Projectile
function invoker_deafening_blast_lua:OnProjectileHit_ExtraData(target, location, extraData)
	if not target then return end

	local caster = self:GetCaster()
	local cast_id = extraData.cast_id
	local target_index = target:entindex()

	-- Проверяем, получала ли цель урон в рамках этого каста
	local already_hit = false
	if self.hit_targets and self.hit_targets[cast_id] then
		if self.hit_targets[cast_id][target_index] then
			already_hit = true
		else
			self.hit_targets[cast_id][target_index] = true
		end
	end

	-- Наносим урон только в том случае, если бласт попадает по цели впервые за этот каст
	if not already_hit then
		local damage = self:GetOrbSpecialValueFor("damage", "e")
		local damageTable = {
			victim = target,
			attacker = caster,
			damage = damage,
			damage_type = DAMAGE_TYPE_MAGICAL,
			ability = self,
		}
		ApplyDamage(damageTable)
	end

	-- Контроль и отталкивание (продлеваются/обновляются при попадании или также фильтруются)
	local knockback_duration = self:GetOrbSpecialValueFor("knockback_duration", "q")
	local stun_duration = self:GetOrbSpecialValueFor("stun_duration", "w")

	target:AddNewModifier(
		caster,
		self,
		"modifier_invoker_deafening_blast_lua_knockback",
		{ 
			duration = knockback_duration, 
			direction_x = (target:GetOrigin() - caster:GetOrigin()):Normalized().x, 
			direction_y = (target:GetOrigin() - caster:GetOrigin()):Normalized().y 
		}
	)

	target:AddNewModifier(
		caster,
		self,
		"modifier_stunned",
		{ duration = stun_duration }
	)
end
