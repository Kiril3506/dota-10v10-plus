invoker_chaos_meteor_lua = class({})
LinkLuaModifier( "modifier_invoker_chaos_meteor_lua_thinker", "abilities/invoker/invoker_chaos_meteor_lua/modifier_invoker_chaos_meteor_lua_thinker", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_invoker_chaos_meteor_lua_burn", "abilities/invoker/invoker_chaos_meteor_lua/modifier_invoker_chaos_meteor_lua_burn", LUA_MODIFIER_MOTION_NONE )

--------------------------------------------------------------------------------
-- Ability Start
function invoker_chaos_meteor_lua:OnSpellStart()
	-- unit identifier
	local caster = self:GetCaster()
	local point = self:GetCursorPosition()

	-- Получаем количество метеоров из KV (с учетом таланта)
	local meteor_count = self:GetSpecialValueFor("meteor_count")
	
	-- Если метеор всего 1, спавним классически по центру
	if meteor_count <= 1 then
		CreateModifierThinker(
			caster,
			self,
			"modifier_invoker_chaos_meteor_lua_thinker",
			{},
			point,
			caster:GetTeamNumber(),
			false
		)
	else
		-- Логика для 3-х метеоров (веер слева и справа)
		local caster_pos = caster:GetAbsOrigin()
		
		-- Направление от Кастера к точке каста
		local direction = (point - caster_pos)
		direction.z = 0
		direction = direction:Normalized()
		
		-- Угол смещения боковых метеоров (например, 45 градусов влево и вправо)
		local angle_offset = 45 
		
		-- Расстояние от кастера до точки, чтобы боковые метеоры летели параллельно/веером
		local distance = (point - caster_pos):Length2D()

		-- Массив с углами для трех метеоров: -45 (влево), 0 (прямо), 45 (вправо)
		local angles = { -angle_offset, 0, angle_offset }

		for i = 1, meteor_count do
			-- Если вдруг в KV прописано больше 3, на всякий случай берем углы из массива, пока они есть
			local current_angle = angles[i] or 0 
			
			-- Поворачиваем вектор направления на нужный угол
			local rotation = RotatePosition(Vector(0,0,0), QAngle(0, current_angle, 0), direction)
			
			-- Вычисляем финальную точку приземления для конкретного метеора
			local spawn_point = caster_pos + rotation * distance

			-- Создаем thinker для каждого метеора
			CreateModifierThinker(
				caster,
				self,
				"modifier_invoker_chaos_meteor_lua_thinker",
				{},
				spawn_point,
				caster:GetTeamNumber(),
				false
			)
		end
	end
end
--------------------------------------------------------------------------------
-- Projectile
function invoker_chaos_meteor_lua:OnStolen( hAbility )
	self.orbs = hAbility.orbs
end

function invoker_chaos_meteor_lua:GetOrbSpecialValueFor( key_name, orb_name )
	if not IsServer() then return 0 end
	if not self.orbs[orb_name] then return 0 end
	return self:GetLevelSpecialValueFor( key_name, self.orbs[orb_name] )
end