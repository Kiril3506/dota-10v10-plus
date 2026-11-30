-- Invoker Scout (Owl) Ability
invoker_scout_lua = class({})
LinkLuaModifier("modifier_invoker_scout_owl_lua", "abilities/invoker/invoker_scout_lua/modifier_invoker_scout_owl_lua", LUA_MODIFIER_MOTION_NONE)

--------------------------------------------------------------------------------
-- Ability Special Values (Wex-based)
local VISION = {200,300,400,500,600,700,800,900}
local SPEED = {200,225,250,300,350,400,450,500}
local DURATION = {25,30,35,40,45,50,55,60}

--------------------------------------------------------------------------------
function invoker_scout_lua:OnSpellStart()
	local caster = self:GetCaster()
	local team = caster:GetTeamNumber()
	local wex_level = caster:FindAbilityByName("invoker_wex_lua"):GetLevel()
	if wex_level < 1 then wex_level = 1 end
	if wex_level > 8 then wex_level = 8 end

	-- Owl parameters
	self.owl_vision = self:GetLevelSpecialValueFor("owl_vision", wex_level)
	self.owl_speed = self:GetLevelSpecialValueFor("owl_speed", wex_level)
	self.owl_duration = self:GetLevelSpecialValueFor("owl_duration", wex_level)
	self.wex_maxed = (wex_level == 8)

	-- Убиваем всех старых сов этого кастера
	local all_owls = FindUnitsInRadius(
		caster:GetTeamNumber(),
		caster:GetAbsOrigin(),
		nil,
		99999,
		DOTA_UNIT_TARGET_TEAM_FRIENDLY,
		DOTA_UNIT_TARGET_ALL,
		DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED,
		FIND_ANY_ORDER,
		false
	)
	for _,unit in pairs(all_owls) do
		if unit:GetUnitName() == "npc_dota_invoker_owl" and unit:GetOwner() == caster then
			unit:RemoveModifierByName("modifier_kill")
			unit:ForceKill(false)
		end
	end

	-- Убиваем предыдущую сову, если она есть
	if caster._invoker_scout_owl and not caster._invoker_scout_owl:IsNull() and caster._invoker_scout_owl:IsAlive() then
		caster._invoker_scout_owl:RemoveModifierByName("modifier_kill")
		caster._invoker_scout_owl:ForceKill(false)
		caster._invoker_scout_owl = nil
	end

	-- Summon owl
	local spawn_pos = caster:GetAbsOrigin() + caster:GetForwardVector() * 100
	local target_pos = self:GetCursorPosition()
	local owl = CreateUnitByName("npc_dota_invoker_owl", spawn_pos, true, caster, caster, team)
	if not owl then
		SendErrorMessage(caster:GetPlayerOwnerID(), "Failed to create owl unit. Check npc_units_custom.txt!")
		return
	end
	owl:AddNewModifier(caster, self, "modifier_invoker_scout_owl_lua", {duration = self.owl_duration})
	owl:AddNewModifier(caster, self, "modifier_kill", {duration = self.owl_duration})
	owl:SetControllableByPlayer(caster:GetPlayerOwnerID(), true)
	owl:SetOwner(caster)
	owl:MoveToPosition(target_pos)

	-- Устанавливаем скорость совы явно
	owl:SetBaseMoveSpeed(self.owl_speed)
	owl:SetMaxMoveSpeed(self.owl_speed)
	owl:SetMoveCapability(DOTA_UNIT_CAP_MOVE_FLY)

	-- Создаём таймер над совой
	if owl.timer_particle then
		ParticleManager:DestroyParticle(owl.timer_particle, true)
	end
	local timer_particle = ParticleManager:CreateParticle("particles/generic_timer_countdown.vpcf", PATTACH_OVERHEAD_FOLLOW, owl)
	ParticleManager:SetParticleControl(timer_particle, 1, Vector(self.owl_duration,0,0))
	owl.timer_particle = timer_particle
	owl.timer_duration = self.owl_duration
	owl.timer_start = GameRules:GetGameTime()
	owl:SetContextThink("OwlScoutTimer", function()
		if not owl or owl:IsNull() or not owl:IsAlive() then return nil end
		local elapsed = GameRules:GetGameTime() - (owl.timer_start or 0)
		local left = math.max(0, (owl.timer_duration or 0) - elapsed)
		ParticleManager:SetParticleControl(timer_particle, 1, Vector(left,0,0))
		if left <= 0.1 then
			ParticleManager:DestroyParticle(timer_particle, true)
			return nil
		end
		return 0.1
	end, 0.1)

	-- Сохраняем ссылку на сову
	caster._invoker_scout_owl = owl
end