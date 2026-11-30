invoker_forge_spirit_lua = class({})
LinkLuaModifier("modifier_invoker_forge_spirit_lua", "abilities/invoker/invoker_forge_spirit_lua/modifier_invoker_forge_spirit_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_forge_spirit_armor_reduction_lua", "abilities/invoker/invoker_forge_spirit_lua/modifier_invoker_forge_spirit_armor_reduction_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_forged_spirit_stats_lua", "abilities/invoker/invoker_forge_spirit_lua/modifier_forged_spirit_stats_lua", LUA_MODIFIER_MOTION_NONE)	
LinkLuaModifier("modifier_forged_spirit_attack_range_lua", "abilities/invoker/invoker_forge_spirit_lua/modifier_forged_spirit_attack_range_lua", LUA_MODIFIER_MOTION_NONE)
function invoker_forge_spirit_lua:OnSpellStart()
	local caster = self:GetCaster()
	local origin = caster:GetAbsOrigin()

	-- Получаем значения через GetOrbSpecialValueFor
	local spirit_damage = self:GetOrbSpecialValueFor("spirit_damage", "e")
	local spirit_mana = self:GetOrbSpecialValueFor("spirit_mana", "e")
	local spirit_armor = self:GetOrbSpecialValueFor("spirit_armor", "e")
	local spirit_attack_range = self:GetOrbSpecialValueFor("spirit_attack_range", "q")
	local spirit_hp = self:GetOrbSpecialValueFor("spirit_hp", "q")
	local spirit_duration = self:GetOrbSpecialValueFor("spirit_duration", "q")
	local armor_per_attack = self:GetOrbSpecialValueFor("armor_per_attack", "e")
	local extra_spirit_count_quas = self:GetOrbSpecialValueFor("extra_spirit_count_quas", "q")
	local extra_spirit_count_exort = self:GetOrbSpecialValueFor("extra_spirit_count_exort", "e")


	-- Убиваем старых духов без золота и опыта
	if caster._forge_spirits and type(caster._forge_spirits) == "table" then
		for _, old_unit in pairs(caster._forge_spirits) do
			if old_unit and not old_unit:IsNull() and old_unit:IsAlive() then
				old_unit:SetDeathXP(0)
				old_unit:SetMinimumGoldBounty(0)
				old_unit:SetMaximumGoldBounty(0)
				old_unit:ForceKill(false)
			end
		end
	end
	caster._forge_spirits = {}

	-- Количество духов = min(extra_spirit_count_quas, extra_spirit_count_exort)
	local spirit_count = math.min(extra_spirit_count_quas, extra_spirit_count_exort)
	local spawn_radius = 120 + 30 * spirit_count
	local angle_step = 360 / spirit_count
	for i = 1, spirit_count do
		local angle = (i - 1) * angle_step
		local radians = math.rad(angle)
		local spawn_pos = origin + Vector(math.cos(radians), math.sin(radians), 0) * spawn_radius
		spawn_pos = GetGroundPosition(spawn_pos, nil)
		local unit = CreateUnitByName("npc_dota_invoker_forge_spirit", spawn_pos, true, caster, caster, caster:GetTeamNumber())
		if unit then
			table.insert(caster._forge_spirits, unit)
			unit:SetControllableByPlayer(caster:GetPlayerOwnerID(), true)
			unit:SetOwner(caster)
			-- Добавляем скрытую абилку для динамических статов
			local stats_ability = unit:FindAbilityByName("forged_spirit_stats_lua")
			if not stats_ability then
				stats_ability = unit:AddAbility("forged_spirit_stats_lua")
				stats_ability:SetLevel(1)
			end
			unit:SetBaseDamageMin(spirit_damage)
			unit:SetBaseDamageMax(spirit_damage)
			unit:SetBaseMaxHealth(spirit_hp)
			unit:SetHealth(spirit_hp)
			unit:SetMana(spirit_mana)
			unit:SetPhysicalArmorBaseValue(spirit_armor)
			unit:SetAttackCapability(DOTA_UNIT_CAP_RANGED_ATTACK)

			-- Выдаём модификатор дальности атаки сразу от скрытой абилки
			local base_attack_range = unit:GetBaseAttackRange() or 0
			local bonus = tonumber(spirit_attack_range) - tonumber(base_attack_range)
			print("[Forge Spirit] base_attack_range:", base_attack_range, "spirit_attack_range:", spirit_attack_range, "bonus:", bonus)
			if bonus > 0 then
				unit:AddNewModifier(unit, stats_ability, "modifier_forged_spirit_attack_range_lua", {attack_range_bonus = bonus})
			end

			-- Все остальные модификаторы также от скрытой абилки
			unit:AddNewModifier(unit, stats_ability, "modifier_invoker_forge_spirit_lua", {
				duration = spirit_duration,
				armor_per_attack = armor_per_attack
			})
			unit:AddNewModifier(unit, stats_ability, "modifier_kill", {duration = spirit_duration})

			-- Добавляем и автолевелим пассивку burn, а также синхронизируем armor_removed
			local burn_ability = unit:FindAbilityByName("forged_spirit_burn_lua")
			if not burn_ability then
				burn_ability = unit:AddAbility("forged_spirit_burn_lua")
			end
			if burn_ability then
				-- Получаем уровень Exort у кастера
				local exort = caster:FindAbilityByName("invoker_exort_lua")
				local exort_level = 1
				if exort then
					exort_level = math.max(1, exort:GetLevel())
				end
				burn_ability:SetLevel(exort_level)
				-- Синхронизируем armor_removed с armor_per_attack (если используется напрямую)
				burn_ability.armor_removed = armor_per_attack
			end
		else
			print("[Forge Spirit] Не удалось создать юнита 'npc_dota_invoker_forge_spirit'. Проверьте npc_units_custom.txt и имя юнита.")
		end
	end

	caster:EmitSound("Hero_Invoker.ForgeSpirit")
end

function invoker_forge_spirit_lua:GetOrbSpecialValueFor(key_name, orb_name)
	if not IsServer() then return 0 end
	if not self.orbs or not self.orbs[orb_name] then return 0 end
	return self:GetLevelSpecialValueFor(key_name, self.orbs[orb_name])
end
