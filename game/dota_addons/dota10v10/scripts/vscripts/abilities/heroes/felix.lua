LinkLuaModifier( "modifier_birzha_stunned", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_birzha_stunned_purge", "modifiers/modifier_birzha_dota_modifiers.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier( "modifier_Felix_WaterStream_scepter", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)

Felix_WaterStream = class({})

function Felix_WaterStream:Precache(context)
    PrecacheResource("model", "models/update_heroes/felix/felix.vmdl", context)
    local particle_list = 
    {
        "particles/units/heroes/hero_morphling/morphling_adaptive_strike_agi_proj.vpcf",
        "particles/units/heroes/hero_morphling/morphling_adaptive_strike_str_proj.vpcf",
        "particles/felix_itstrap.vpcf",
        "particles/status_fx/status_effect_gush.vpcf",
        "particles/units/heroes/hero_tidehunter/tidehunter_anchor_hero.vpcf",
        "particles/units/heroes/hero_tidehunter/tidehunter_gush_slow.vpcf",
        "particles/act_2/siltbreaker_channel.vpcf",
        "particles/act_2/ice_boss_channel.vpcf",
        "particles/status_fx/status_effect_morphling_morph_target.vpcf",
        "particles/units/heroes/hero_tidehunter/tidehunter_gush.vpcf",
        "particles/felix_shield.vpcf",
    }
    for _, particle_name in pairs(particle_list) do
        PrecacheResource("particle", particle_name, context)
    end
end

function Felix_WaterStream:GetCastRange()
	return self:GetSpecialValueFor( "radius" )
end

function Felix_WaterStream:GetCooldown(level)
	return self.BaseClass.GetCooldown( self, level )
end

function Felix_WaterStream:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function Felix_WaterStream:GetIntrinsicModifierName()
	return "modifier_Felix_WaterStream_scepter"
end

function Felix_WaterStream:OnInventoryContentsChanged()
	if self:GetIntrinsicModifierName() and self:GetCaster():HasModifier(self:GetIntrinsicModifierName()) then
		if self:GetCaster():HasScepter() then
			self:GetCaster():FindModifierByName(self:GetIntrinsicModifierName()):StartIntervalThink(self:GetSpecialValueFor("scepter_cooldown"))
		else
			self:GetCaster():FindModifierByName(self:GetIntrinsicModifierName()):StartIntervalThink(-1)
		end
	end
end

function Felix_WaterStream:OnHeroCalculateStatBonus()
	self:OnInventoryContentsChanged()
end

function Felix_WaterStream:OnSpellStart()
	if not IsServer() then return end
	local radius = self:GetSpecialValueFor( "radius" )
	local targets = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, radius, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)
	self:GetCaster():EmitSound("FelixOne")    
	if #targets == 0 then return end
	self:GetCaster():EmitSound("Hero_Morphling.AdaptiveStrikeAgi.Cast")
	for _,unit in pairs(targets) do
		local WaterProj
		if self:GetCaster():GetTeamNumber() == unit:GetTeamNumber() then
			WaterProj = 
			{
				Target = unit,
				Source = self:GetCaster(),
				Ability = self,
				EffectName = "particles/units/heroes/hero_morphling/morphling_adaptive_strike_agi_proj.vpcf",
				iMoveSpeed = 800,
				bDodgeable = false, 
				bVisibleToEnemies = true,
				bReplaceExisting = false,
				bProvidesVision = false,  
				iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_2,                        
			}
		else
			WaterProj = 
			{
				Target = unit,
				Source = self:GetCaster(),
				Ability = self,
				EffectName = "particles/units/heroes/hero_morphling/morphling_adaptive_strike_str_proj.vpcf",
				iMoveSpeed = 800,
				bDodgeable = true, 
				bVisibleToEnemies = true,
				bReplaceExisting = false,
				bProvidesVision = false,  
				iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_2,                          
			}
		end
		ProjectileManager:CreateTrackingProjectile(WaterProj)
	end
end

function Felix_WaterStream:ScepterTarget(target)
	if not IsServer() then return end
	self:GetCaster():EmitSound("FelixOne")
	self:GetCaster():EmitSound("Hero_Morphling.AdaptiveStrikeAgi.Cast")
	local WaterProj
	if self:GetCaster():GetTeamNumber() == target:GetTeamNumber() then
		WaterProj = 
		{
			Target = target,
		  	Source = self:GetCaster(),
		  	Ability = self,
		  	EffectName = "particles/units/heroes/hero_morphling/morphling_adaptive_strike_agi_proj.vpcf",
		  	iMoveSpeed = 800,
		  	bDodgeable = false, 
		  	bVisibleToEnemies = true,
		  	bReplaceExisting = false,
		  	bProvidesVision = false,  
		  	iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,                        
		}
	else
		WaterProj = 
		{
			Target = target,
			Source = self:GetCaster(),
			Ability = self,
			EffectName = "particles/units/heroes/hero_morphling/morphling_adaptive_strike_str_proj.vpcf",
			iMoveSpeed = 800,
			bDodgeable = true, 
			bVisibleToEnemies = true,
			bReplaceExisting = false,
			bProvidesVision = false,  
			iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_1,                          
		}
	end
	ProjectileManager:CreateTrackingProjectile(WaterProj)
end


modifier_Felix_WaterStream_scepter = class({})

function modifier_Felix_WaterStream_scepter:IsHidden() return true end
function modifier_Felix_WaterStream_scepter:IsPurgable() return false end
function modifier_Felix_WaterStream_scepter:RemoveOnDeath()	return false end

function modifier_Felix_WaterStream_scepter:OnIntervalThink()
	local parent = self:GetParent()
	local caster = self:GetCaster()
	local ability = self:GetAbility()

	-- Проверка состояния владельца (жив, есть аганим, не в инвизе, не отключены пассивки и т.д.)
	if not (parent:HasScepter() and not parent:IsOutOfGame() and not parent:IsInvisible() and not parent:PassivesDisabled() and parent:IsAlive()) then
		return
	end

	local radius = ability:GetSpecialValueFor("radius")
	local team = caster:GetTeamNumber()

	-- Ищем всех героев в радиусе
	-- Включил флаг INVULNERABLE, так как в твоем оригинальном коде для рандома он был (если неуязвимых таргетить не нужно - убери его)
	local units = FindUnitsInRadius(
		team, 
		parent:GetAbsOrigin(), 
		nil, 
		radius, 
		DOTA_UNIT_TARGET_TEAM_BOTH, 
		DOTA_UNIT_TARGET_HERO, 
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 
		FIND_CLOSEST, 
		false
	)

	-- Если в радиусе никого нет, прерываем функцию
	if #units == 0 then return end

	local best_ally = nil
	local lowest_ally_hp_pct = 1.0 -- 1.0 = 100% ХП

	local best_enemy = nil
	local lowest_enemy_hp_pct = 1.0 

	-- Перебираем всех найденных героев
	for _, unit in pairs(units) do
		-- Считаем процент здоровья юнита (от 0.0 до 1.0)
		local hp_pct = unit:GetHealth() / unit:GetMaxHealth()
		
		-- Нас интересуют только те, кто хоть немного ранен (ХП меньше 100%)
		if hp_pct < 1.0 then 
			if unit:GetTeamNumber() == team then
				-- Ищем союзника с самым низким процентом ХП
				if hp_pct < lowest_ally_hp_pct then
					lowest_ally_hp_pct = hp_pct
					best_ally = unit
				end
			else
				-- Ищем врага с самым низким процентом ХП
				if hp_pct < lowest_enemy_hp_pct then
					lowest_enemy_hp_pct = hp_pct
					best_enemy = unit
				end
			end
		end
	end

	local target = nil

	-- Расставляем приоритеты:
	if best_ally ~= nil then
		target = best_ally          -- 1. Самый надамаженный союзник
	elseif best_enemy ~= nil then
		target = best_enemy         -- 2. Самый надамаженный враг (если все союзники фулл ХП)
	else
		-- 3. Если вообще нет раненых (все фулловые), берем случайную цель из радиуса
		target = units[RandomInt(1, #units)]
	end

	-- Если цель найдена, кастуем
	if target ~= nil then
		ability:ScepterTarget(target)
	end
end
function modifier_Felix_WaterStream_scepter:OnIntervalThink()
	local parent = self:GetParent()
	local caster = self:GetCaster()
	local ability = self:GetAbility()

	-- Проверка состояния владельца
	if not (parent:HasScepter() and not parent:IsOutOfGame() and not parent:IsInvisible() and not parent:PassivesDisabled() and parent:IsAlive()) then
		return
	end

	local radius = ability:GetSpecialValueFor("radius")
	local team = caster:GetTeamNumber()

	local units = FindUnitsInRadius(
		team, 
		parent:GetAbsOrigin(), 
		nil, 
		radius, 
		DOTA_UNIT_TARGET_TEAM_BOTH, 
		DOTA_UNIT_TARGET_HERO, 
		DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 
		FIND_CLOSEST, 
		false
	)

	if #units == 0 then return end

	local critical_ally = nil
	local lowest_critical_ally_hp = 0.25 -- Порог приоритетного спасения (25%)

	local lowest_unit = nil
	local lowest_hp_pct = 1.0            -- Для общего сравнения раненых (< 100%)

	for _, unit in pairs(units) do
		local hp_pct = unit:GetHealth() / unit:GetMaxHealth()
		local is_ally = (unit:GetTeamNumber() == team)

		-- 1. Приоритетный отбор: союзники в критическом состоянии (< 25%)
		if is_ally and hp_pct < lowest_critical_ally_hp then
			lowest_critical_ally_hp = hp_pct
			critical_ally = unit
		end

		-- 2. Общий отбор: ищем самую низкую цель в целом
		if hp_pct < lowest_hp_pct then
			lowest_hp_pct = hp_pct
			lowest_unit = unit
		end
	end

	-- Если есть союзник с ХП < 25%, берем его в абсолютный приоритет
	local target = critical_ally

	-- Иначе берем самого раненого юнита (враг или союзник)
	if target == nil then
		target = lowest_unit
	end

	-- Если все вокруг фулловые (100% ХП), берем рандомную цель
	if target == nil then
		target = units[RandomInt(1, #units)]
	end

	ability:ScepterTarget(target)
end


function Felix_WaterStream:OnProjectileHit(target, location, extra_data)
	if not IsServer() then return end
	
	-- Защита от ошибки, если цель исчезла до попадания снаряда
	if target == nil then return end 

	local caster = self:GetCaster()
	local intellect_perc = self:GetSpecialValueFor("intellect_perc")
	
	local damage = self:GetSpecialValueFor("damage") + (caster:GetIntellect(false) / 100 * intellect_perc)
	local heal = self:GetSpecialValueFor("heal") + (caster:GetIntellect(false) / 100 * intellect_perc)

	target:EmitSound("Hero_Morphling.AdaptiveStrike")
	
	if caster:GetTeamNumber() == target:GetTeamNumber() then
		target:Heal(heal, self)
	else
		ApplyDamage({
			victim = target, 
			attacker = caster, 
			damage = damage, 
			damage_type = DAMAGE_TYPE_MAGICAL, 
			ability = self
		})
		
		-- Талант на автоатаку по врагу оставляем
		local talent_attack = caster:FindAbilityByName("special_bonus_birzha_felix_5")
		if talent_attack and talent_attack:GetLevel() > 0 then
			caster:PerformAttack(target, true, true, true, false, true, false, false)
		end
	end
end

LinkLuaModifier("modifier_Felix_ItsATrap", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)

Felix_ItsATrap = class({})

function Felix_ItsATrap:GetCastRange(location, target)
    return self.BaseClass.GetCastRange(self, location, target)
end

function Felix_ItsATrap:GetCooldown(level)
    local caster = self:GetCaster()
    
    -- Проверяем, есть ли у героя бафф от Шарда
    if caster and caster:HasModifier("modifier_item_aghanims_shard") then
        return self:GetSpecialValueFor("scepter_cd")
    end

    return self.BaseClass.GetCooldown(self, level)
end

function Felix_ItsATrap:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function Felix_ItsATrap:GetAOERadius()
    local caster = self:GetCaster()
    
    -- Проверяем наличие шарда через модификатор у самого юнита
    if caster and caster:HasModifier("modifier_item_aghanims_shard") then
        return self:GetSpecialValueFor("radius")
    end

    return 0
end

function Felix_ItsATrap:CastFilterResultTarget( hTarget )
    local caster = self:GetCaster()
    
    -- Проверяем наличие шарда через модификатор у героя
    local has_shard = caster:HasModifier("modifier_item_aghanims_shard")

    -- Если шарда НЕТ, и цель в БКБ — запрещаем применение
    if hTarget:IsMagicImmune() and not has_shard then
        return UF_FAIL_MAGIC_IMMUNE_ENEMY
    end

    -- На клиенте (UI) просто возвращаем успех, если базовая проверка пройдена
    if not IsServer() then return UF_SUCCESS end

    local nResult = UnitFilter(
        hTarget,
        self:GetAbilityTargetTeam(),
        self:GetAbilityTargetType(),
        self:GetAbilityTargetFlags(),
        caster:GetTeamNumber()
    )

    if nResult ~= UF_SUCCESS then
        return nResult
    end

    return UF_SUCCESS
end

function Felix_ItsATrap:GetBehavior()
    local caster = self:GetCaster()
    
    if caster and caster:HasModifier("modifier_item_aghanims_shard") then
        return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE
    end

    return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET
end

function Felix_ItsATrap:OnSpellStart()
    if not IsServer() then return end

    local caster = self:GetCaster()
    local cursor_pos = self:GetCursorPosition()
    local cursor_target = self:GetCursorTarget()
    
    -- 1. Определяем базовую длительность
    local duration = self:GetSpecialValueFor("stun_duration")
    
    -- Проверяем Шард напрямую у КАСТЕРА (героя)
    local has_shard = caster:HasModifier("modifier_item_aghanims_shard")
    
    if has_shard then
        duration = self:GetSpecialValueFor("stun_duration_scepter")
    end

    -- 2. Добавляем бонус от таланта (один раз для любого случая)
    local talent = caster:FindAbilityByName("special_bonus_birzha_felix_3")
    if talent and talent:GetLevel() > 0 then
        duration = duration + talent:GetSpecialValueFor("value")
    end
    
    caster:EmitSound("FelixTwo")
    
    -- 3. Логика применения (АОЕ с шардом или таргет без)
    if has_shard then
        local radius = self:GetSpecialValueFor("radius")
        local targets = FindUnitsInRadius(
            caster:GetTeamNumber(), 
            cursor_pos, 
            nil, 
            radius, 
            DOTA_UNIT_TARGET_TEAM_ENEMY, 
            DOTA_UNIT_TARGET_HERO, 
            DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, 
            0, 
            false
        )

        for _, enemy in pairs(targets) do
            local final_dur = duration * (1 - enemy:GetStatusResistance())
            enemy:AddNewModifier(caster, self, "modifier_birzha_stunned_purge", {duration = final_dur})
            enemy:AddNewModifier(caster, self, "modifier_Felix_ItsATrap", {duration = final_dur})
        end
    else
        -- Обычное поведение (по цели)
        if cursor_target:TriggerSpellAbsorb(self) then return end
        
        local final_dur = duration * (1 - cursor_target:GetStatusResistance())
        cursor_target:AddNewModifier(caster, self, "modifier_birzha_stunned_purge", {duration = final_dur})
        cursor_target:AddNewModifier(caster, self, "modifier_Felix_ItsATrap", {duration = final_dur})
    end
end

modifier_Felix_ItsATrap = class({})

function modifier_Felix_ItsATrap:IsPurgable() return false end
function modifier_Felix_ItsATrap:IsPurgeException() return false end

function modifier_Felix_ItsATrap:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_STATUS_RESISTANCE_STACKING,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS
	}
	return funcs
end

function modifier_Felix_ItsATrap:GetModifierMagicalResistanceBonus()
	local resist = self:GetAbility():GetSpecialValueFor("resist_minus")
	local talent = self:GetCaster():FindAbilityByName("special_bonus_birzha_felix_1")
	if talent and talent:GetLevel() > 0 then
		resist = resist + talent:GetSpecialValueFor("value")
	end
	return resist
end

function modifier_Felix_ItsATrap:GetModifierStatusResistanceStacking()
	local resist = self:GetAbility():GetSpecialValueFor("resist_minus")
	local talent = self:GetCaster():FindAbilityByName("special_bonus_birzha_felix_1")
	if talent and talent:GetLevel() > 0 then
		resist = resist + talent:GetSpecialValueFor("value")
	end
	return resist
end

function modifier_Felix_ItsATrap:GetEffectName()
	return "particles/felix_itstrap.vpcf"
end

LinkLuaModifier("modifier_Felix_NyashaCat_aura", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_Felix_NyashaCat", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_Felix_NyashaCat_debuff", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_Felix_NyashaCat_buff", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)

Felix_NyashaCat = class({})

function Felix_NyashaCat:GetCooldown(level)
	return self.BaseClass.GetCooldown( self, level )
end

function Felix_NyashaCat:GetManaCost(level)
    return self:GetCaster():GetMaxMana() / 100 * self:GetLevelSpecialValueFor("mana", level)
end

function Felix_NyashaCat:OnSpellStart()
	if IsServer() then
		self.targets = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 999999, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE, FIND_ANY_ORDER, false)
		if #self.targets == 0 then return end
		for _,unit in pairs(self.targets) do
			local duration = self:GetSpecialValueFor( "duration" )
			if unit:GetTeamNumber() == self:GetCaster():GetTeamNumber() then
				unit:AddNewModifier(self:GetCaster(), self, "modifier_Felix_NyashaCat_buff", {duration = duration})
			else
				unit:AddNewModifier(self:GetCaster(), self, "modifier_Felix_NyashaCat_debuff", {duration = duration})
			end
		end
	end
end

function Felix_NyashaCat:GetIntrinsicModifierName() 
	return "modifier_Felix_NyashaCat_aura"
end

modifier_Felix_NyashaCat_aura = class({})

function modifier_Felix_NyashaCat_aura:IsAura() return true end
function modifier_Felix_NyashaCat_aura:IsAuraActiveOnDeath() return false end
function modifier_Felix_NyashaCat_aura:IsBuff() return true end
function modifier_Felix_NyashaCat_aura:IsHidden() return true end
function modifier_Felix_NyashaCat_aura:IsPermanent() return true end
function modifier_Felix_NyashaCat_aura:IsPurgable() return false end

function modifier_Felix_NyashaCat_aura:GetAuraRadius()
	return 9999999
end

function modifier_Felix_NyashaCat_aura:GetAuraSearchFlags()
	return self:GetAbility():GetAbilityTargetFlags()
end

function modifier_Felix_NyashaCat_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_Felix_NyashaCat_aura:GetAuraSearchType()
	return self:GetAbility():GetAbilityTargetType()
end

function modifier_Felix_NyashaCat_aura:GetModifierAura()
	return "modifier_Felix_NyashaCat"
end

modifier_Felix_NyashaCat = class({})

function modifier_Felix_NyashaCat:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT
	}

	return funcs
end

function modifier_Felix_NyashaCat:GetModifierConstantHealthRegen()
	return self:GetAbility():GetSpecialValueFor("heal_regeneration")
end

function modifier_Felix_NyashaCat:GetModifierConstantManaRegen()
	return self:GetAbility():GetSpecialValueFor("mana_regeneration")
end

modifier_Felix_NyashaCat_debuff = class({})

function modifier_Felix_NyashaCat_debuff:IsPurgable() 
	return true 
end

function modifier_Felix_NyashaCat_debuff:OnCreated()
	local intellect_math_2 = self:GetAbility():GetSpecialValueFor("intellect_math_2")
	self.heal_lose = self:GetAbility():GetSpecialValueFor("heal_lose") - (self:GetCaster():GetIntellect(false) / intellect_math_2)
	if not IsServer() then return end
	local NyashaCat_debuff_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_tidehunter/tidehunter_anchor_hero.vpcf", PATTACH_ABSORIGIN, self:GetParent())
	ParticleManager:ReleaseParticleIndex(NyashaCat_debuff_particle)
end

function modifier_Felix_NyashaCat_debuff:OnRefresh()
	local intellect_math_2 = self:GetAbility():GetSpecialValueFor("intellect_math_2")
	self.heal_lose = self:GetAbility():GetSpecialValueFor("heal_lose") - (self:GetCaster():GetIntellect(false) / intellect_math_2)
end

function modifier_Felix_NyashaCat_debuff:Custom_HealAmplifyReduce()
	local heal_reduce = self.heal_lose
	local talent = self:GetCaster():FindAbilityByName("special_bonus_birzha_felix_6")
	if talent and talent:GetLevel() > 0 then
		heal_reduce = heal_reduce + talent:GetSpecialValueFor("value")
	end
	return heal_reduce
end

function modifier_Felix_NyashaCat_debuff:DeclareFunctions()
	local funcs = 
	{
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE
	}
	return funcs
end

function modifier_Felix_NyashaCat_debuff:GetModifierHPRegenAmplify_Percentage()
	local heal_reduce = self.heal_lose
	local talent = self:GetCaster():FindAbilityByName("special_bonus_birzha_felix_6")
	if talent and talent:GetLevel() > 0 then
		heal_reduce = heal_reduce + talent:GetSpecialValueFor("value")
	end
    return heal_reduce
end

function modifier_Felix_NyashaCat_debuff:GetEffectName()
	return "particles/units/heroes/hero_tidehunter/tidehunter_gush_slow.vpcf"
end

function modifier_Felix_NyashaCat_debuff:GetStatusEffectName()
	return "particles/status_fx/status_effect_gush.vpcf"
end

modifier_Felix_NyashaCat_buff = class({})

function modifier_Felix_NyashaCat_buff:IsPurgable() 
	return true 
end

function modifier_Felix_NyashaCat_buff:OnCreated()
	local intellect_math = self:GetAbility():GetSpecialValueFor("intellect_math")
	self.percent = self:GetAbility():GetSpecialValueFor( "bonus_attribute" ) + (self:GetCaster():GetIntellect(false) / intellect_math)
	self.base_bonus = self:GetAbility():GetSpecialValueFor( "base_attribute" )
    self.str_bonus = self.base_bonus + (self:GetParent():GetStrength() / 100 * self.percent)
    self.agi_bonus = self.base_bonus + (self:GetParent():GetAgility() / 100 * self.percent)
    self.int_bonus = self.base_bonus + (self:GetParent():GetIntellect(false) / 100 * self.percent)
    if not IsServer() then return end
    local NyashaCat_debuff_particle = ParticleManager:CreateParticle("particles/units/heroes/hero_tidehunter/tidehunter_anchor_hero.vpcf", PATTACH_ABSORIGIN, self:GetParent())
	ParticleManager:ReleaseParticleIndex(NyashaCat_debuff_particle)
end

function modifier_Felix_NyashaCat_buff:OnRefresh()
	local intellect_math = self:GetAbility():GetSpecialValueFor("intellect_math")
	self.percent = self:GetAbility():GetSpecialValueFor( "bonus_attribute" ) + (self:GetCaster():GetIntellect(false) / intellect_math)
	self.base_bonus = self:GetAbility():GetSpecialValueFor( "base_attribute" )
    self.str_bonus = self.base_bonus + (self:GetParent():GetStrength() / 100 * self.percent)
    self.agi_bonus = self.base_bonus + (self:GetParent():GetAgility() / 100 * self.percent)
    self.int_bonus = self.base_bonus + (self:GetParent():GetIntellect(false) / 100 * self.percent)
end

function modifier_Felix_NyashaCat_buff:DeclareFunctions()
    local funcs = 
    {
        MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
        MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
        MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
    }
    return funcs
end

function modifier_Felix_NyashaCat_buff:GetModifierBonusStats_Strength()
	return self.str_bonus
end

function modifier_Felix_NyashaCat_buff:GetModifierBonusStats_Agility()
	return self.agi_bonus
end

function modifier_Felix_NyashaCat_buff:GetModifierBonusStats_Intellect()
	return self.int_bonus
end

function modifier_Felix_NyashaCat_buff:GetEffectName()
	return "particles/units/heroes/hero_tidehunter/tidehunter_gush_slow.vpcf"
end

function modifier_Felix_NyashaCat_buff:GetStatusEffectName()
	return "particles/status_fx/status_effect_gush.vpcf"
end

LinkLuaModifier("modifier_Felix_WaterShield_aura", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_Felix_WaterShield", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)

Felix_WaterShield = class({})


function Felix_WaterShield:GetCastRange()
	return self:GetSpecialValueFor( "radius" )
end

function Felix_WaterShield:GetCooldown(level)
	return self.BaseClass.GetCooldown( self, level )
end

function Felix_WaterShield:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function Felix_WaterShield:OnSpellStart()
	if IsServer() then
		self:GetCaster():EmitSound("FelixUltimate")
		local duration = self:GetSpecialValueFor( "duration" )
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_Felix_WaterShield_aura", {duration = duration})
	end
end

LinkLuaModifier("modifier_Felix_WaterShield_aura", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_Felix_WaterShield", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)

Felix_WaterShield = class({})

function Felix_WaterShield:GetCastRange()
	return self:GetSpecialValueFor( "radius" )
end

function Felix_WaterShield:GetCooldown(level)
	return self.BaseClass.GetCooldown( self, level )
end

function Felix_WaterShield:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function Felix_WaterShield:OnSpellStart()
	if IsServer() then
		self:GetCaster():EmitSound("FelixUltimate")
		local duration = self:GetSpecialValueFor( "duration" )
		self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_Felix_WaterShield_aura", {duration = duration})
	end
end

modifier_Felix_WaterShield_aura = class({})

function modifier_Felix_WaterShield_aura:IsAura() return true end
function modifier_Felix_WaterShield_aura:IsAuraActiveOnDeath() return false end
function modifier_Felix_WaterShield_aura:IsBuff() return true end
function modifier_Felix_WaterShield_aura:IsHidden() return false end
function modifier_Felix_WaterShield_aura:IsPermanent() return true end
function modifier_Felix_WaterShield_aura:IsPurgable() return false end

function modifier_Felix_WaterShield_aura:OnCreated()
	if not IsServer() then return end
	self.particle_1 = ParticleManager:CreateParticle("particles/act_2/siltbreaker_channel.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.particle_1, 0, self:GetParent():GetAbsOrigin())
	self.particle_2 = ParticleManager:CreateParticle("particles/act_2/ice_boss_channel.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
	ParticleManager:SetParticleControl(self.particle_2, 0, self:GetParent():GetAbsOrigin())
end

function modifier_Felix_WaterShield_aura:OnDestroy()
    if not IsServer() then return end
    self:GetCaster():StopSound("FelixUltimate")
    if self.particle_1 then
        ParticleManager:DestroyParticle(self.particle_1, true)
    end
    if self.particle_2 then
        ParticleManager:DestroyParticle(self.particle_2, true)
    end
end

function modifier_Felix_WaterShield_aura:GetAuraRadius()
	return self:GetAbility():GetSpecialValueFor( "radius" )
end

function modifier_Felix_WaterShield_aura:GetAuraSearchFlags()
	return DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD
end

function modifier_Felix_WaterShield_aura:GetAuraSearchTeam()
	return DOTA_UNIT_TARGET_TEAM_FRIENDLY
end

function modifier_Felix_WaterShield_aura:GetAuraSearchType()
	return self:GetAbility():GetAbilityTargetType()
end

function modifier_Felix_WaterShield_aura:GetModifierAura()
	return "modifier_Felix_WaterShield"
end

modifier_Felix_WaterShield = class({})

function modifier_Felix_WaterShield:IsPurgable() return false end

function modifier_Felix_WaterShield:GetStatusEffectName()
	return "particles/status_fx/status_effect_morphling_morph_target.vpcf"
end

function modifier_Felix_WaterShield:CheckState()
	local talent = self:GetCaster():FindAbilityByName("special_bonus_birzha_felix_7")
	if talent and talent:GetLevel() > 0 then return end
	local state = 
	{
		[MODIFIER_STATE_DISARMED] = true
	}
	return state
end

function modifier_Felix_WaterShield:DeclareFunctions()
	return 
	{
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_Felix_WaterShield:GetModifierIncomingDamage_Percentage()
	return -85
end

function modifier_Felix_WaterShield:OnTakeDamage(keys)
	if IsServer() then
		local caster = self:GetCaster()
		local parent = self:GetParent()
		local ability = self:GetAbility()
		local attacker = keys.attacker
		local target = keys.unit
		
		-- Проверяем наличие 25 таланта на возврат урона
		local talent_return = caster:FindAbilityByName("special_bonus_birzha_felix_8")
		if not (talent_return and talent_return:GetLevel() > 0) then
			return
		end
		
		if attacker:GetTeamNumber() ~= parent:GetTeamNumber() and parent == target and not attacker:IsWard() then
			if bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) ~= DOTA_DAMAGE_FLAG_HPLOSS and 
			   bit.band(keys.damage_flags, DOTA_DAMAGE_FLAG_REFLECTION) ~= DOTA_DAMAGE_FLAG_REFLECTION then
				
				-- Возвращаем 100% полученного урона
				local damage_to_return = keys.original_damage
				
				local GushReturn = 
				{
					Target = attacker,
				 	Source = target,
				 	Ability = self:GetAbility(),
				 	EffectName = "particles/units/heroes/hero_tidehunter/tidehunter_gush.vpcf",
				 	iMoveSpeed = 1200,
				 	bDodgeable = true, 
				  	bVisibleToEnemies = true,
				 	bReplaceExisting = false,
				 	bProvidesVision = false,  
				  	iSourceAttachment = DOTA_PROJECTILE_ATTACHMENT_ATTACK_2,
				 	ExtraData = 
					{
						damage = damage_to_return,
						damagefrom = parent,
						damage_type = keys.damage_type
					}                        
				}
                
                if attacker:IsHero() then
				    ProjectileManager:CreateTrackingProjectile(GushReturn)
                else
                    if target:GetUnitName() ~= "dota_fountain" then
                        ApplyDamage({
							victim = attacker, 
							attacker = caster, 
							damage = damage_to_return, 
							damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION, 
							damage_type = keys.damage_type, 
							ability = self:GetAbility()
						})
                    end
                end
			end
		end
	end
end

function Felix_WaterShield:OnProjectileHit_ExtraData(target, location, extra_data)
	local caster = self:GetCaster()
	local ability = self
	target:EmitSound("Ability.GushImpact") 
	ApplyDamage({
		victim = target, 
		attacker = caster, 
		damage = extra_data.damage, 
		damage_flags = DOTA_DAMAGE_FLAG_REFLECTION + DOTA_DAMAGE_FLAG_NO_SPELL_LIFESTEAL + DOTA_DAMAGE_FLAG_NO_SPELL_AMPLIFICATION, 
		damage_type = extra_data.damage_type, 
		ability = self
	})
end

LinkLuaModifier("modifier_Felix_water_block", "abilities/heroes/felix.lua", LUA_MODIFIER_MOTION_NONE)

Felix_water_block = class({})


if IsServer() then
    function Felix_water_block:OnOwnerSpawned()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
    
    function Felix_water_block:OnHeroCalculateStatBonus()
        if self:GetLevel() < 1 then
            self:SetLevel(1)
        end
    end
end

function Felix_water_block:GetCastRange()
	return self:GetSpecialValueFor( "radius" )
end

function Felix_water_block:GetCooldown(level)
	local cooldown = self.BaseClass.GetCooldown( self, level )
	local talent = self:GetCaster():FindAbilityByName("special_bonus_birzha_felix_2")
	if talent and talent:GetLevel() > 0 then
		cooldown = cooldown + talent:GetSpecialValueFor("value")
	end
	return cooldown
end

function Felix_water_block:GetManaCost(level)
    return self.BaseClass.GetManaCost(self, level)
end

function Felix_water_block:OnSpellStart()
	if not IsServer() then return end
	self:GetCaster():EmitSound("Hero_Dark_Seer.Ion_Shield_Start")
	local duration = self:GetSpecialValueFor( "duration" )
	local targets = FindUnitsInRadius( self:GetCaster():GetTeamNumber(), self:GetCaster():GetOrigin(), nil, self:GetSpecialValueFor( "radius" ), DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_HERO, 0, 0, false )
    for _,target in pairs(targets) do
		target:AddNewModifier(self:GetCaster(), self, "modifier_Felix_water_block", {duration = duration})
	end
end

modifier_Felix_water_block = class({})

function modifier_Felix_water_block:OnCreated()
	if not IsServer() then return end
	self.heal_b = 0
	
	-- Формула из описания: (100 + 3.5 множитель интелекта Феликса)
	local base_shield = 100
	local intellect_multiplier = 3.5
	self.damage_absorb = base_shield + (self:GetCaster():GetIntellect(false) * intellect_multiplier)
	
	-- Проверяем наличие значений в спецзначениях, если есть - используем их
	if self:GetAbility():GetSpecialValueFor( "base_dmg" ) > 0 then
		base_shield = self:GetAbility():GetSpecialValueFor( "base_dmg" )
	end
	
	if self:GetAbility():GetSpecialValueFor( "perc_dmg" ) > 0 then
		intellect_multiplier = self:GetAbility():GetSpecialValueFor( "perc_dmg" )
		self.damage_absorb = base_shield + (self:GetCaster():GetIntellect(false) * intellect_multiplier)
	end
	
	self:SetStackCount(self.damage_absorb)
	self.particle = ParticleManager:CreateParticle("particles/felix_shield.vpcf", PATTACH_POINT_FOLLOW, self:GetParent())
	if self:GetParent():ScriptLookupAttachment( "attach_hitloc" ) == 0 then
		ParticleManager:SetParticleControl(self.particle, 1, self:GetParent():GetAbsOrigin() + Vector(0,0,120))
	else
		ParticleManager:SetParticleControlEnt(self.particle, 1, self:GetParent(), PATTACH_POINT_FOLLOW, "attach_hitloc", Vector(0,0,0), true )
	end
	self:AddParticle(self.particle, false, false, -1, false, false)
    self.start_shield = self.damage_absorb
    self:SetHasCustomTransmitterData( true )
	self:StartIntervalThink(FrameTime())
end

function modifier_Felix_water_block:OnIntervalThink()
	if not IsServer() then return end
	if self:GetParent():ScriptLookupAttachment( "attach_hitloc" ) == 0 then
		if self.particle then
			ParticleManager:SetParticleControl(self.particle, 1, self:GetParent():GetAbsOrigin() + Vector(0,0,120))
		end
	end
    self:SendBuffRefreshToClients()
end

function modifier_Felix_water_block:AddCustomTransmitterData()
    local data = 
    {
        start_shield = self.start_shield,
    }
    return data
end

function modifier_Felix_water_block:HandleCustomTransmitterData( data )
    self.start_shield = data.start_shield
end

function modifier_Felix_water_block:OnRefresh()
	if not IsServer() then return end
	self.heal_b = 0
	
	-- Формула из описания: (100 + 3.5 множитель интелекта Феликса)
	local base_shield = 100
	local intellect_multiplier = 3.5
	self.damage_absorb = base_shield + (self:GetCaster():GetIntellect(false) * intellect_multiplier)
	
	-- Проверяем наличие значений в спецзначениях, если есть - используем их
	if self:GetAbility():GetSpecialValueFor( "base_dmg" ) > 0 then
		base_shield = self:GetAbility():GetSpecialValueFor( "base_dmg" )
	end
	
	if self:GetAbility():GetSpecialValueFor( "perc_dmg" ) > 0 then
		intellect_multiplier = self:GetAbility():GetSpecialValueFor( "perc_dmg" )
		self.damage_absorb = base_shield + (self:GetCaster():GetIntellect(false) * intellect_multiplier)
	end
	
    self.start_shield = self.damage_absorb
	self:SetStackCount(self.damage_absorb)
end

function modifier_Felix_water_block:IsPurgable() 
	return true  -- Можно развеять
end

function modifier_Felix_water_block:DeclareFunctions()
	return 
	{
		MODIFIER_PROPERTY_TOTAL_CONSTANT_BLOCK,
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_CONSTANT,
	}
end

function modifier_Felix_water_block:GetModifierTotal_ConstantBlock(kv)
    if IsServer() then
        local target                    = self:GetParent()
        local original_shield_amount    = self.damage_absorb
        if kv.damage > 0 and bit.band(kv.damage_flags, DOTA_DAMAGE_FLAG_HPLOSS) ~= DOTA_DAMAGE_FLAG_HPLOSS then
            if kv.damage < self.damage_absorb then
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_BLOCK, target, kv.damage, nil)
                self.damage_absorb = self.damage_absorb - kv.damage
                self:SetStackCount(self.damage_absorb)
                return kv.damage
            else
                SendOverheadEventMessage(nil, OVERHEAD_ALERT_BLOCK, target, original_shield_amount, nil)
                if not self:IsNull() then
                	self:Destroy()
                end
                return original_shield_amount
            end
        end
    end
end

function modifier_Felix_water_block:GetModifierHealAmplify_PercentageTarget()
	return self.heal_b
end

function modifier_Felix_water_block:GetModifierIncomingDamageConstant(params)
    if (not IsServer()) then
        if params.report_max then
            return self.start_shield
        end
        return self:GetStackCount()
    end
end