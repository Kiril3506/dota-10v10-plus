pcall(require, "heroes/innates/innates_support")

innate_healer = class({})

function innate_healer:HasInnateUpgrade(upgrade_name)
    if not self or not self._innate_upgrades then return false end
    if self._innate_upgrades[upgrade_name] == true then return true end
    if _G.INNATE_UPGRADE_ALIASES then
        local a = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if a and self._innate_upgrades[a] == true then return true end
    end
    if _G.REVERSE_INNATE_UPGRADE_ALIASES then
        local r = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r and self._innate_upgrades[r] == true then return true end
    end
    return false
end

function innate_healer:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
    if _G.INNATE_UPGRADE_ALIASES then
        local a = _G.INNATE_UPGRADE_ALIASES[upgrade_name]
        if a then self._innate_upgrades[a] = true end
    end
    if _G.REVERSE_INNATE_UPGRADE_ALIASES then
        local r = _G.REVERSE_INNATE_UPGRADE_ALIASES[upgrade_name]
        if r then self._innate_upgrades[r] = true end
    end
end

function innate_healer:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_healer", "heroes/innates/healer", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_healer_spell_amp", "heroes/innates/healer", LUA_MODIFIER_MOTION_NONE)

function innate_healer:GetIntrinsicModifierName()
	return "modifier_innate_healer"
end

--------------------------------------------------------------------------------

modifier_innate_healer = class({})

function modifier_innate_healer:IsHidden() return true end
function modifier_innate_healer:IsDebuff() return false end
function modifier_innate_healer:IsPurgable() return false end
function modifier_innate_healer:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_healer:OnCreated()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self:OnRefresh()
end

function modifier_innate_healer:HasUpgradeIncreasedEffect()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("healer_increased_effect") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["healer_increased_effect"] or ab._chosen_upgrade_index == 1) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_healer")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("healer_increased_effect") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["healer_increased_effect"] or hero_ab._chosen_upgrade_index == 1) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_healer:HasUpgradeSpellAmp()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("healer_spell_amp") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["healer_spell_amp"] or ab._chosen_upgrade_index == 2) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_healer")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("healer_spell_amp") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["healer_spell_amp"] or hero_ab._chosen_upgrade_index == 2) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_healer:HasUpgradeAoeDamage()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("healer_aoe_damage") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["healer_aoe_damage"] or ab._chosen_upgrade_index == 3) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_healer")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("healer_aoe_damage") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["healer_aoe_damage"] or hero_ab._chosen_upgrade_index == 3) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_healer:OnRefresh()
	self.ability = self:GetAbility()
	self.parent = self:GetParent()
	if not self.ability or self.ability:IsNull() then return end

	local is_upgraded = self:HasUpgradeIncreasedEffect()
	if is_upgraded then
		self.bonus_heal = 35
		self.percent_heal = 1.5
	else
		self.bonus_heal = 25
		self.percent_heal = 1.0
	end

	self.spell_amp_rate = (self.ability.GetSpecialValueFor and self.ability:GetSpecialValueFor("spell_amp_duel")) or 0.2
	if not self.spell_amp_rate or self.spell_amp_rate == 0 then self.spell_amp_rate = 0.2 end

	self.hp_regen_as_damage_pct = ((self.ability.GetSpecialValueFor and self.ability:GetSpecialValueFor("hp_regen_as_damage_pct")) or 20) / 100.0
	self.damage_radius = (self.ability.GetSpecialValueFor and self.ability:GetSpecialValueFor("damage_radius")) or 500

	self.add_spell_amp = self:HasUpgradeSpellAmp()
	self.add_aoe_damage = self:HasUpgradeAoeDamage()
	
	if IsServer() then
		-- Стек 15 = 1.5% реген / 35% лечение; Стек 10 = 1.0% реген / 25% лечение
		if is_upgraded then
			self:SetStackCount(15)
		else
			self:SetStackCount(10)
		end
		self:StartIntervalThink(0.5)
		if self.parent and self.parent.CalculateStatBonus then
			self.parent:CalculateStatBonus(true)
		end
	end
end

function modifier_innate_healer:OnIntervalThink()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end

	-- Синхронизируем стек улучшения
	local is_upgraded = self:HasUpgradeIncreasedEffect()
	local target_stack = is_upgraded and 15 or 10
	if self:GetStackCount() ~= target_stack then
		self:SetStackCount(target_stack)
		if is_upgraded then
			self.bonus_heal = 35
			self.percent_heal = 1.5
		else
			self.bonus_heal = 25
			self.percent_heal = 1.0
		end
		if self.parent.CalculateStatBonus then
			self.parent:CalculateStatBonus(true)
		end
	end

	self.add_spell_amp = self:HasUpgradeSpellAmp()
	self.add_aoe_damage = self:HasUpgradeAoeDamage()

	if self.parent:HasModifier("modifier_fountain_aura_buff") then return end

	local health_regen = self.parent:GetHealthRegen()

	-- Улучшение 2: Усиление способностей от регенерации
	if self.add_spell_amp then
		local bonus_amp = math.floor(health_regen * (self.spell_amp_rate or 0.2))
		local m = self.parent:FindModifierByName("modifier_innate_healer_spell_amp")
		if not m then
			m = self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_healer_spell_amp", {})
		end
		if m and not m:IsNull() then
			m:SetStackCount(bonus_amp)
		end
	else
		if self.parent:HasModifier("modifier_innate_healer_spell_amp") then
			self.parent:RemoveModifierByName("modifier_innate_healer_spell_amp")
		end
	end

	-- Улучшение 3: Урон по области от регенерации
	if self.add_aoe_damage then
		local entities = FindUnitsInRadius(
			self.parent:GetTeamNumber(), 
			self.parent:GetAbsOrigin(), 
			nil, 
			self.damage_radius or 500, 
			DOTA_UNIT_TARGET_TEAM_ENEMY, 
			DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, 
			DOTA_UNIT_TARGET_FLAG_NONE, 
			FIND_ANY_ORDER, 
			false
		)
		local dmg = (self.hp_regen_as_damage_pct or 0.2) * health_regen
		if dmg > 0 then
			local damage_table = {
				attacker = self.parent,
				ability = self.ability,
				damage = dmg,
				damage_type = DAMAGE_TYPE_MAGICAL,
			}
			for _, entity in pairs(entities or {}) do
				if entity and not entity:IsNull() and entity:IsAlive() and not entity:IsMagicImmune() then
					damage_table.victim = entity
					ApplyDamage(damage_table)
				end
			end
		end
	end
end

function modifier_innate_healer:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE,
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_SOURCE,
	}
end

function modifier_innate_healer:GetModifierHealthRegenPercentage()
	if self:GetStackCount() == 15 or self:HasUpgradeIncreasedEffect() then
		return 1.5
	end
	return 1.0
end

function modifier_innate_healer:GetModifierHealAmplify_PercentageSource()
	if self:GetStackCount() == 15 or self:HasUpgradeIncreasedEffect() then
		return 35
	end
	return 25
end

--------------------------------------------------------------------------------

modifier_innate_healer_spell_amp = class({})

function modifier_innate_healer_spell_amp:IsHidden() return false end
function modifier_innate_healer_spell_amp:IsDebuff() return false end
function modifier_innate_healer_spell_amp:IsPurgable() return false end
function modifier_innate_healer_spell_amp:GetTexture() return "innates/innate_healer" end

function modifier_innate_healer_spell_amp:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
	}
end

function modifier_innate_healer_spell_amp:GetModifierSpellAmplify_Percentage()
	return self:GetStackCount()
end
