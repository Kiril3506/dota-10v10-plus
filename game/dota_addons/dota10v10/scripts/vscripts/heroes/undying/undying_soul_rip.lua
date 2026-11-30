undying_soul_rip_custom = undying_soul_rip_custom or class({})

LinkLuaModifier("modifier_undying_soul_rip_active_lua", "heroes/undying/undying_soul_rip", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undying_soul_rip_super_buff", "heroes/undying/undying_soul_rip", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_undying_soul_rip_super_debuff", "heroes/undying/undying_soul_rip", LUA_MODIFIER_MOTION_NONE)

-- Вспомогательная проверка на Super Scepter
function undying_soul_rip_custom:HasSuperScepter()
	local caster = self:GetCaster()
	if not IsValidEntity(caster) then return false end
	return caster:HasModifier("modifier_super_scepter") or caster:HasModifier("modifier_super_scepter_consumed")
end

function undying_soul_rip_custom:Precache(context)
	PrecacheResource("particle", "particles/units/heroes/hero_undying/soul_rip_buff.vpcf", context)
end

function undying_soul_rip_custom:IsTargetTombstone(target)
	return target and target.GetClassname and target:GetClassname() == "npc_dota_unit_undying_tombstone"
end

function undying_soul_rip_custom:IsTargetZombie(target)
	return target and target.GetClassname and target:GetClassname() == "npc_dota_unit_undying_zombie"
end

function undying_soul_rip_custom:CastFilterResultTarget(target)
	if self:IsTargetTombstone(target) and target:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
		return UF_SUCCESS
	elseif self:IsTargetZombie(target) then
		return UF_FAIL_CUSTOM
	else
		return UnitFilter(target, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, self:GetCaster():GetTeamNumber())
	end
end

function undying_soul_rip_custom:GetCustomCastErrorTarget(target)
	if self:IsTargetZombie(target) then
		return "#hud_error_undying_soul_rip_cannot_be_cast_on_zombies"
	end
end

function undying_soul_rip_custom:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()

	if not IsValidEntity(caster) then return end
	if not IsValidEntity(target) then return end

	if target:TriggerSpellAbsorb(self) then return end -- Cancel if linken

	-- =========================================================================
	-- ЛОГИКА SUPER SCEPTER: Кража 10% макс. ХП у врага
	-- =========================================================================
	if self:HasSuperScepter() and target:IsRealHero() and target:GetTeamNumber() ~= caster:GetTeamNumber() then
		local stolen_hp = math.floor(target:GetMaxHealth() * 0.10)

		if stolen_hp > 0 then
			-- Накладываем дебафф на врага
			target:AddNewModifier(caster, self, "modifier_undying_soul_rip_super_debuff", {
				duration = 20,
				stolen_hp = stolen_hp
			})

			-- Накладываем бафф на Андаинга
			caster:AddNewModifier(caster, self, "modifier_undying_soul_rip_super_buff", {
				duration = 20,
				stolen_hp = stolen_hp
			})

			-- Эффект перекачки
			local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_undying/undying_soul_rip_damage.vpcf", PATTACH_POINT_FOLLOW, target)
			ParticleManager:SetParticleControlEnt(particle, 1, caster, PATTACH_POINT_FOLLOW, "attach_hitloc", caster:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(particle, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
			ParticleManager:ReleaseParticleIndex(particle)
		end
	end

	local units = self:PerformSoulRip(caster, target)

	if not self:IsTargetTombstone(target) then return end
	
	-- Проверка на Шард
	if not caster:HasModifier("modifier_item_aghanims_shard") then return end
	
	self:BounceSoulRip(caster, target, units)
end

function undying_soul_rip_custom:PerformSoulRip(caster, target)
	local damage_per_unit = self:GetSpecialValueFor("damage_per_unit")
	local max_units = self:GetSpecialValueFor("max_units")
	local radius = self:GetSpecialValueFor("radius")
	local tombstone_heal = self:GetSpecialValueFor("tombstone_heal")
	local strength_share_duration = self:GetSpecialValueFor("strength_share_duration") or 0
	local is_super_scepter = self:HasSuperScepter()

	caster:EmitSound("Hero_Undying.SoulRip.Cast")

	local hp_removal_damage_table = {
		damage			= damage_per_unit,
		damage_type		= DAMAGE_TYPE_PURE,
		damage_flags	= DOTA_DAMAGE_FLAG_HPLOSS + DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_DAMAGE_MULTIPLIERS + DOTA_DAMAGE_FLAG_NON_LETHAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION,
		attacker		= caster,
		ability			= self
	}

	local soul_rip_damage_table = {
		damage_type		= DAMAGE_TYPE_MAGICAL,
		damage_flags	= DOTA_DAMAGE_FLAG_NONE,
		attacker		= caster,
		ability			= self
	}

	local units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NO_INVIS + DOTA_UNIT_TARGET_FLAG_FOW_VISIBLE, FIND_ANY_ORDER, false)
	local unit_counter = 0

	for _, unit in pairs(units) do
		if unit ~= caster and unit ~= target then
			local particle
			if target:GetTeamNumber() ~= caster:GetTeamNumber() then
				particle = ParticleManager:CreateParticle("particles/units/heroes/hero_undying/undying_soul_rip_damage.vpcf", PATTACH_POINT_FOLLOW, target)
			else
				particle = ParticleManager:CreateParticle("particles/units/heroes/hero_undying/undying_soul_rip_heal.vpcf", PATTACH_POINT_FOLLOW, target)
			end

			ParticleManager:SetParticleControlEnt(particle, 1, unit, PATTACH_POINT_FOLLOW, "attach_hitloc", unit:GetAbsOrigin(), true)
			ParticleManager:SetParticleControlEnt(particle, 0, target, PATTACH_POINT_FOLLOW, "attach_hitloc", target:GetAbsOrigin(), true)
			ParticleManager:ReleaseParticleIndex(particle)

			if self:IsTargetZombie(unit) then
				local modifier = unit:FindModifierByName("modifier_undying_tombstone_zombie")
				if modifier then
					local stacks = modifier:GetUpgradeStacks()
					if stacks then
						unit_counter = unit_counter + stacks
					end
				end
			else
				hp_removal_damage_table.victim = unit
				ApplyDamage(hp_removal_damage_table)
			end

			unit_counter = unit_counter + 1

			-- Если НЕТ Super Scepter — упираемся в max_units. Если Есть — считаем ВСЕХ!
			if not is_super_scepter and unit_counter >= max_units then
				break
			end
		end
	end

	if unit_counter < 1 then return end

	local is_ally = target:GetTeamNumber() == caster:GetTeamNumber()

	if is_ally and strength_share_duration > 0 and target ~= caster and not self:IsTargetTombstone(target) then
		target:AddNewModifier(caster, self, "modifier_undying_soul_rip_active_lua", {duration = strength_share_duration})
	end

	if is_ally then
		local heal = damage_per_unit * unit_counter
		if self:IsTargetTombstone(target) then
			heal = tombstone_heal
		end
		target:HealWithParams(heal, self, false, true, caster, false)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, target, heal, nil)
		target:EmitSound("Hero_Undying.SoulRip.Ally")
	else
		soul_rip_damage_table.victim = target
		soul_rip_damage_table.damage = damage_per_unit * unit_counter
		ApplyDamage(soul_rip_damage_table)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_DAMAGE, target, damage_per_unit * unit_counter, nil)
		target:EmitSound("Hero_Undying.SoulRip.Enemy")
	end

	return units
end

function undying_soul_rip_custom:BounceSoulRip(caster, tombstone, units)
	if not IsValidEntity(caster) then return end
	if #units == 0 then return end

	local bounce_radius = self:GetSpecialValueFor("bounce_radius")
	local origin = tombstone:GetAbsOrigin()

	local filtered = {}
	for _, unit in ipairs(units) do
		if (unit:GetAbsOrigin() - origin):Length2D() <= bounce_radius then
			table.insert(filtered, unit)
		end
	end

	if #filtered == 0 then return end

	local function GetPriority(unit)
		local is_ally = unit:GetTeamNumber() == caster:GetTeamNumber()
		if is_ally and unit:GetHealth() >= unit:GetMaxHealth() * 0.95 then
			return 6
		end
		if unit == caster then
			return 2
		end
		if is_ally then
			if unit:IsHero() then return 1 end
			return 4
		else
			if unit:IsHero() then return 3 end
			return 5
		end
	end

	table.sort(filtered, function(a, b)
		local pa = GetPriority(a)
		local pb = GetPriority(b)

		if pa ~= pb then
			return pa < pb
		end

		if a:GetHealthPercent() ~= b:GetHealthPercent() then
			return a:GetHealthPercent() < b:GetHealthPercent()
		end

		local distA = (a:GetAbsOrigin() - origin):Length2D()
		local distB = (b:GetAbsOrigin() - origin):Length2D()
		return distA < distB
	end)

	local target = filtered[1]
	if not IsValidEntity(target) then return end
	self:PerformSoulRip(caster, target)
end

-- ============================================================================
-- ВСПОМОГАТЕЛЬНЫЕ МОДИФИКАТОРЫ (Обычный бафф силы + Кража ХП от Super Scepter)
-- ============================================================================

modifier_undying_soul_rip_active_lua = modifier_undying_soul_rip_active_lua or class({})

function modifier_undying_soul_rip_active_lua:IsPurgable() return false end
function modifier_undying_soul_rip_active_lua:IsHidden() return false end
function modifier_undying_soul_rip_active_lua:GetTexture() return "undying_soul_rip" end
function modifier_undying_soul_rip_active_lua:GetEffectName() return "particles/units/heroes/hero_undying/soul_rip_buff.vpcf" end

function modifier_undying_soul_rip_active_lua:OnCreated()
	self.ability = self:GetAbility()
	self.caster = self:GetCaster()

	self:OnRefresh()
end

function modifier_undying_soul_rip_active_lua:OnRefresh()
	self.strength_share_model_scale = self.ability:GetSpecialValueFor("strength_share_model_scale")
	self.strength_share_percent = self.ability:GetSpecialValueFor("strength_share_percent") / 100
	self.strength_bonus = self.caster:GetStrength() * self.strength_share_percent
end

function modifier_undying_soul_rip_active_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_MODEL_SCALE,
	}
end

function modifier_undying_soul_rip_active_lua:GetModifierBonusStats_Strength() return self.strength_bonus end
function modifier_undying_soul_rip_active_lua:GetModifierModelScale() return self.strength_share_model_scale end

-- ----------------------------------------------------------------------------
-- Модификаторы Super Scepter (Бафф для Андаинга и Дебафф на Врага)
-- ----------------------------------------------------------------------------

modifier_undying_soul_rip_super_buff = class({})

function modifier_undying_soul_rip_super_buff:IsHidden() return false end
function modifier_undying_soul_rip_super_buff:IsDebuff() return false end
function modifier_undying_soul_rip_super_buff:IsPurgable() return false end
function modifier_undying_soul_rip_super_buff:GetTexture() return "undying_soul_rip" end

function modifier_undying_soul_rip_super_buff:OnCreated(kv)
	if not IsServer() then return end
	self.stolen_hp = kv.stolen_hp or 0
	self:SetStackCount(self:GetStackCount() + self.stolen_hp)
	self:GetParent():CalculateStatBonus(true)
end

function modifier_undying_soul_rip_super_buff:OnRefresh(kv)
	self:OnCreated(kv)
end

function modifier_undying_soul_rip_super_buff:DeclareFunctions()
	return { MODIFIER_PROPERTY_HEALTH_BONUS }
end

function modifier_undying_soul_rip_super_buff:GetModifierHealthBonus()
	return self:GetStackCount()
end


modifier_undying_soul_rip_super_debuff = class({})

function modifier_undying_soul_rip_super_debuff:IsHidden() return false end
function modifier_undying_soul_rip_super_debuff:IsDebuff() return true end
function modifier_undying_soul_rip_super_debuff:IsPurgable() return true end
function modifier_undying_soul_rip_super_debuff:GetTexture() return "undying_soul_rip" end

function modifier_undying_soul_rip_super_debuff:OnCreated(kv)
	if not IsServer() then return end
	self.stolen_hp = kv.stolen_hp or 0
	self:SetStackCount(self:GetStackCount() + self.stolen_hp)
	self:GetParent():CalculateStatBonus(true)
end

function modifier_undying_soul_rip_super_debuff:OnRefresh(kv)
	self:OnCreated(kv)
end

function modifier_undying_soul_rip_super_debuff:DeclareFunctions()
	return { MODIFIER_PROPERTY_HEALTH_BONUS }
end

function modifier_undying_soul_rip_super_debuff:GetModifierHealthBonus()
	return -self:GetStackCount()
end
