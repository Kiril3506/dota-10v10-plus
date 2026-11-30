LinkLuaModifier("modifier_oracle_the_prophecy_fair_wind_aura", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_the_prophecy_fair_wind_buff", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_oracle_the_prophecy_gold_fever_aura", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_the_prophecy_gold_fever_buff", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_oracle_the_prophecy_oracle_protection_aura", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_the_prophecy_oracle_protection_buff", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_oracle_the_prophecy_weakening_aura", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_the_prophecy_weakening_debuff", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)

LinkLuaModifier("modifier_oracle_the_prophecy_lethal_focus_aura", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_the_prophecy_lethal_focus_buff", "heroes/hero_oracle/the_prophecy", LUA_MODIFIER_MOTION_NONE)

oracle_the_prophecy = class({})

function oracle_the_prophecy:OnSpellStart()
	if not IsServer() then return end
	
	local caster = self:GetCaster()
	
	-- Сообщение при касте - напрямую текст
	self:SendCustomMessage("Oracle предвещает изменения...")
	
	local buffs = {
		[1] = {
			buff_name = "modifier_oracle_the_prophecy_fair_wind_aura",
			notification = "Попутный ветер: Союзники ускорены!",
		},
		[2] = {
			buff_name = "modifier_oracle_the_prophecy_gold_fever_aura",
			notification = "Золотая лихорадка: Золото и опыт увеличены!"
		},
		[3] = {
			buff_name = "modifier_oracle_the_prophecy_lethal_focus_aura",
			notification = "Концентрация: Союзники наносят критический урон!"
		},
		[4] = {
			buff_name = "modifier_oracle_the_prophecy_weakening_aura",
			notification = "Ослабление: Враги на карте ослаблены!"
		},
	}

	-- Создаем невидимый юнит для ауры сразу
	local aura_unit = CreateUnitByName("npc_dota_companion", caster:GetAbsOrigin(), false, caster, caster, caster:GetTeamNumber())
	aura_unit:AddNewModifier(caster, nil, "modifier_kill", {duration = self:GetSpecialValueFor("duration") + self:GetSpecialValueFor("delay") + 1})
	aura_unit:MakeIllusion()
	
	
	-- Используем SetContextThink вместо Timers
	local delay = self:GetSpecialValueFor("delay")
	GameRules:GetGameModeEntity():SetContextThink(DoUniqueString("prophecy_delay"), function()
		if not caster or caster:IsNull() or not aura_unit or aura_unit:IsNull() then return nil end
		
		local buff_number = math.random(1, #buffs)
		local buff_name = buffs[buff_number].buff_name
		
		-- Сообщение о выбранном эффекте - напрямую текст
		self:SendCustomMessage(buffs[buff_number].notification)
		
		local duration = self:GetSpecialValueFor("duration")

		-- Применяем ауру на невидимый юнит
		aura_unit:AddNewModifier(caster, self, buff_name, {duration = duration})
		
		-- Также применяем на самого кастера для визуального эффекта
		caster:AddNewModifier(caster, self, buff_name, {duration = duration})

		EmitSoundOn("Hero_Omniknight.GuardianAngel.Cast", caster)
		
		return nil
	end, delay)
end

-- Вспомогательная функция для сообщений
function oracle_the_prophecy:SendCustomMessage(message_text)
	local caster = self:GetCaster()
	if caster then
		-- Просто говорим от имени кастера
		print("Prophecy Message: " .. message_text) -- Для дебага в консоль
		Say(caster, message_text, false)
	end
end

-- Fair Wind Aura
modifier_oracle_the_prophecy_fair_wind_aura = class({})

function modifier_oracle_the_prophecy_fair_wind_aura:IsHidden() return true end
function modifier_oracle_the_prophecy_fair_wind_aura:IsPurgable() return false end

function modifier_oracle_the_prophecy_fair_wind_aura:IsAura()
	return true
end

function modifier_oracle_the_prophecy_fair_wind_aura:GetModifierAura()
	return "modifier_oracle_the_prophecy_fair_wind_buff"
end

function modifier_oracle_the_prophecy_fair_wind_aura:GetAuraRadius()
	return -1 -- Глобальная аура
end

function modifier_oracle_the_prophecy_fair_wind_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_oracle_the_prophecy_fair_wind_aura:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

-- Fair Wind Buff
modifier_oracle_the_prophecy_fair_wind_buff = class({})

function modifier_oracle_the_prophecy_fair_wind_buff:IsHidden() return false end
function modifier_oracle_the_prophecy_fair_wind_buff:IsPurgable() return false end

function modifier_oracle_the_prophecy_fair_wind_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
		MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE
	}
end

function modifier_oracle_the_prophecy_fair_wind_buff:GetModifierMoveSpeedBonus_Percentage()
	return self:GetAbility():GetSpecialValueFor("ms_bonus_pct")
end

function modifier_oracle_the_prophecy_fair_wind_buff:GetModifierAttackSpeedPercentage()
	return self:GetAbility():GetSpecialValueFor("as_bonus_pct")
end

function modifier_oracle_the_prophecy_fair_wind_buff:GetModifierPercentageCasttime()
	return self:GetAbility():GetSpecialValueFor("casttime_bonus_pct")
end

function modifier_oracle_the_prophecy_fair_wind_buff:GetModifierPercentageCooldown()
	return self:GetAbility():GetSpecialValueFor("cd_red_pct")
end

-- Gold Fever Aura
modifier_oracle_the_prophecy_gold_fever_aura = class({})

function modifier_oracle_the_prophecy_gold_fever_aura:IsHidden() return true end
function modifier_oracle_the_prophecy_gold_fever_aura:IsPurgable() return false end

function modifier_oracle_the_prophecy_gold_fever_aura:IsAura()
	return true
end

function modifier_oracle_the_prophecy_gold_fever_aura:GetModifierAura()
	return "modifier_oracle_the_prophecy_gold_fever_buff"
end

function modifier_oracle_the_prophecy_gold_fever_aura:GetAuraRadius()
	return -1 -- Глобальная аура
end

function modifier_oracle_the_prophecy_gold_fever_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_oracle_the_prophecy_gold_fever_aura:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

-- Gold Fever Buff
modifier_oracle_the_prophecy_gold_fever_buff = class({})

function modifier_oracle_the_prophecy_gold_fever_buff:IsHidden() return false end
function modifier_oracle_the_prophecy_gold_fever_buff:IsPurgable() return false end

function modifier_oracle_the_prophecy_gold_fever_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_GOLD_RATE_BOOST,
		MODIFIER_PROPERTY_EXP_RATE_BOOST
	}
end

function modifier_oracle_the_prophecy_gold_fever_buff:GetModifierPercentageGoldRateBoost()
	return self:GetAbility():GetSpecialValueFor("gold_bonus_pct")
end

function modifier_oracle_the_prophecy_gold_fever_buff:GetModifierPercentageExpRateBoost()
	return self:GetAbility():GetSpecialValueFor("exp_bonus_pct")
end

-- Oracle Protection Aura
modifier_oracle_the_prophecy_oracle_protection_aura = class({})

function modifier_oracle_the_prophecy_oracle_protection_aura:IsHidden() return true end
function modifier_oracle_the_prophecy_oracle_protection_aura:IsPurgable() return false end

function modifier_oracle_the_prophecy_oracle_protection_aura:IsAura()
	return true
end

function modifier_oracle_the_prophecy_oracle_protection_aura:GetModifierAura()
	return "modifier_oracle_the_prophecy_oracle_protection_buff"
end

function modifier_oracle_the_prophecy_oracle_protection_aura:GetAuraRadius()
	return -1 -- Глобальная аура
end

function modifier_oracle_the_prophecy_oracle_protection_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_oracle_the_prophecy_oracle_protection_aura:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

-- Oracle Protection Buff
modifier_oracle_the_prophecy_oracle_protection_buff = class({})

function modifier_oracle_the_prophecy_oracle_protection_buff:IsHidden() return false end
function modifier_oracle_the_prophecy_oracle_protection_buff:IsPurgable() return false end

function modifier_oracle_the_prophecy_oracle_protection_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_oracle_the_prophecy_oracle_protection_buff:GetModifierIncomingDamage_Percentage()
	return -self:GetAbility():GetSpecialValueFor("total_resist_bonus_pct")
end

function modifier_oracle_the_prophecy_oracle_protection_buff:OnTakeDamage(keys)
	if not IsServer() then return end
	local unit = keys.unit
	local attacker = keys.attacker
	if not unit or unit:IsNull() or not attacker or attacker:IsNull() then return end
	if not unit:IsRealHero() then return end
	
	if unit == self:GetParent() and not attacker:IsBuilding() then
		local damage = keys.damage
		local damage_return = damage * self:GetAbility():GetSpecialValueFor("damage_return_pct") / 100
		
		ApplyDamage({
			victim = attacker,
			attacker = unit,
			ability = self:GetAbility(),
			damage = damage_return,
			damage_type = DAMAGE_TYPE_PURE,
			damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION
		})
	end
end

-- Weakening Aura
modifier_oracle_the_prophecy_weakening_aura = class({})

function modifier_oracle_the_prophecy_weakening_aura:IsHidden() return true end
function modifier_oracle_the_prophecy_weakening_aura:IsPurgable() return false end

function modifier_oracle_the_prophecy_weakening_aura:IsAura()
	return true
end

function modifier_oracle_the_prophecy_weakening_aura:GetModifierAura()
	return "modifier_oracle_the_prophecy_weakening_debuff"
end

function modifier_oracle_the_prophecy_weakening_aura:GetAuraRadius()
	return -1 -- Глобальная аура
end

function modifier_oracle_the_prophecy_weakening_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_oracle_the_prophecy_weakening_aura:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

-- Weakening Debuff
modifier_oracle_the_prophecy_weakening_debuff = class({})

function modifier_oracle_the_prophecy_weakening_debuff:IsHidden() return false end
function modifier_oracle_the_prophecy_weakening_debuff:IsPurgable() return false end
function modifier_oracle_the_prophecy_weakening_debuff:IsDebuff() return true end

function modifier_oracle_the_prophecy_weakening_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE
	}
end

function modifier_oracle_the_prophecy_weakening_debuff:GetModifierIncomingDamage_Percentage()
	return self:GetAbility():GetSpecialValueFor("incoming_dmg_inc_pct")
end

function modifier_oracle_the_prophecy_weakening_debuff:GetModifierTotalDamageOutgoing_Percentage()
	return -self:GetAbility():GetSpecialValueFor("outgoing_dmg_red_pct")
end

-- Lethal Focus Aura
modifier_oracle_the_prophecy_lethal_focus_aura = class({})

function modifier_oracle_the_prophecy_lethal_focus_aura:IsHidden() return true end
function modifier_oracle_the_prophecy_lethal_focus_aura:IsPurgable() return false end

function modifier_oracle_the_prophecy_lethal_focus_aura:IsAura()
	return true
end

function modifier_oracle_the_prophecy_lethal_focus_aura:GetModifierAura()
	return "modifier_oracle_the_prophecy_lethal_focus_buff"
end

function modifier_oracle_the_prophecy_lethal_focus_aura:GetAuraRadius()
	return -1 -- Глобальная аура
end

function modifier_oracle_the_prophecy_lethal_focus_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_oracle_the_prophecy_lethal_focus_aura:GetAuraSearchType()
	return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

-- Lethal Focus Buff
modifier_oracle_the_prophecy_lethal_focus_buff = class({})

function modifier_oracle_the_prophecy_lethal_focus_buff:IsHidden() return false end
function modifier_oracle_the_prophecy_lethal_focus_buff:IsPurgable() return false end

function modifier_oracle_the_prophecy_lethal_focus_buff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE
	}
end

function modifier_oracle_the_prophecy_lethal_focus_buff:GetModifierPreAttack_CriticalStrike()
	return self:GetAbility():GetSpecialValueFor("crit_dmg")
end