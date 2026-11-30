pcall(require, "heroes/innates/innates_support")

innate_magician = class({})

function innate_magician:HasInnateUpgrade(upgrade_name)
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

function innate_magician:AddInnateUpgrade(upgrade_name)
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

function innate_magician:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_magician", "heroes/innates/magician", LUA_MODIFIER_MOTION_NONE)

function innate_magician:GetIntrinsicModifierName()
	return "modifier_innate_magician"
end

--------------------------------------------------------------------------------

local AOE_SPECIAL_CACHE = {}

local function IsAoESpecialName(k)
	if not k then return false end
	local low = string.lower(k)

	-- Direct engine special exclusions
	if low == "abilitybehavior" or low == "abilitycastrange" or low == "abilitycastpoint"
		or low == "abilitycooldown" or low == "abilitymanacost"
		or low == "abilitymodifiersupportvalue" or low == "abilitymodifiersupportbonus" then
		return false
	end

	-- Exclude cast range
	if string.find(low, "cast_range", 1, true) then
		return false
	end

	local ends_with_aoe = string.find(low, "_radius$") or string.find(low, "_aoe$") or string.find(low, "_width$") or string.find(low, "_distance$")

	local negatives = {
		"duration", "cooldown", "mana", "speed", "chance", "pct", "percent",
		"damage", "armor", "regen", "multiplier", "count", "charges", "interval",
		"delay", "cost", "vision", "bonus_damage", "hero_damage", "creep_damage"
	}

	for _, neg in ipairs(negatives) do
		if string.find(low, neg, 1, true) and not ends_with_aoe then
			return false
		end
	end

	if low == "radius" or low == "aoe" or low == "area_of_effect" or low == "width"
		or low == "cleave_distance" or low == "splash_distance" or low == "splash_range" then
		return true
	end

	if string.find(low, "radius", 1, true) or string.find(low, "aoe", 1, true)
		or string.find(low, "area_of_effect", 1, true) or string.find(low, "width", 1, true) then
		return true
	end

	return false
end

local function IsAbilityOwnedByParent(ability, parent)
	if not ability or not parent or parent:IsNull() then return false end
	local caster = ability.GetCaster and ability:GetCaster()
	if caster then
		return caster == parent
	end
	local owner = ability.GetOwner and ability:GetOwner()
	if owner then
		return owner == parent
	end
	local purchaser = ability.GetPurchaser and ability:GetPurchaser()
	if purchaser then
		return purchaser == parent
	end
	return false
end

--------------------------------------------------------------------------------

modifier_innate_magician = class({})

function modifier_innate_magician:IsHidden() return false end
function modifier_innate_magician:IsDebuff() return false end
function modifier_innate_magician:IsPurgable() return false end
function modifier_innate_magician:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_magician:GetTexture() return "innates/innate_magician" end

function modifier_innate_magician:OnCreated(keys)
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self:SetHasCustomTransmitterData(true)
	self:OnRefresh(keys)

	if IsServer() then
		self:StartIntervalThink(0.5)
	end
end

function modifier_innate_magician:AddCustomTransmitterData()
	return {
		has_int = self._cached_has_int and 1 or 0,
		has_aoe = self._cached_has_aoe and 1 or 0,
		has_dmg = self._cached_has_dmg and 1 or 0,
		act_cnt = self._active_ability_count or 0,
	}
end

function modifier_innate_magician:HandleCustomTransmitterData(data)
	self._cached_has_int = (data.has_int == 1)
	self._cached_has_aoe = (data.has_aoe == 1)
	self._cached_has_dmg = (data.has_dmg == 1)
	self._active_ability_count = data.act_cnt or 0
end

function modifier_innate_magician:HasUpgradeInt()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("magician_increased_int") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["magician_increased_int"] or ab._chosen_upgrade_index == 1) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_magician")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("magician_increased_int") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["magician_increased_int"] or hero_ab._chosen_upgrade_index == 1) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_magician:HasUpgradeAoe()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("magician_increased_aoe") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["magician_increased_aoe"] or ab._chosen_upgrade_index == 2) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_magician")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("magician_increased_aoe") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["magician_increased_aoe"] or hero_ab._chosen_upgrade_index == 2) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_magician:HasUpgradeDamage()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("magician_damage_bonus") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["magician_damage_bonus"] or ab._chosen_upgrade_index == 3) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_magician")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("magician_damage_bonus") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["magician_damage_bonus"] or hero_ab._chosen_upgrade_index == 3) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_magician:GetAoEPct()
	if IsServer() then
		if self:HasUpgradeAoe() then
			return 45
		end
		return 25
	end
	if self._cached_has_aoe then
		return 45
	end
	return 25
end

function modifier_innate_magician:OnRefresh(keys)
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	if not self.parent or self.parent:IsNull() then return end

	if IsServer() then
		self.parent:SetPrimaryAttribute(DOTA_ATTRIBUTE_INTELLECT)
		if self.parent.CalculateStatBonus then
			self.parent:CalculateStatBonus(true)
		end
		self._cached_has_int = self:HasUpgradeInt()
		self._cached_has_aoe = self:HasUpgradeAoe()
		self._cached_has_dmg = self:HasUpgradeDamage()
		self:SendBuffRefreshToClients()
	end
end

function modifier_innate_magician:OnIntervalThink()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end

	-- Гарантируем, что основной атрибут героя — Интеллект
	if self.parent:GetPrimaryAttribute() ~= DOTA_ATTRIBUTE_INTELLECT then
		self.parent:SetPrimaryAttribute(DOTA_ATTRIBUTE_INTELLECT)
		if self.parent.CalculateStatBonus then
			self.parent:CalculateStatBonus(true)
		end
	end

	local had_int = self._cached_has_int
	local had_aoe = self._cached_has_aoe
	local had_dmg = self._cached_has_dmg
	local old_cnt = self._active_ability_count

	self._cached_has_int = self:HasUpgradeInt()
	self._cached_has_aoe = self:HasUpgradeAoe()
	self._cached_has_dmg = self:HasUpgradeDamage()

	-- Подсчет активных способностей для улучшения 3 («Архимаг»)
	if self._cached_has_dmg then
		local count = 0
		local max_index = self.parent:GetAbilityCount() - 1
		for i = 0, max_index do
			local ab = self.parent:GetAbilityByIndex(i)
			if ab and not ab:IsNull() and not ab:IsHidden() and not ab:IsPassive() and ab:IsActivated() then
				count = count + 1
			end
		end
		self._active_ability_count = count
		self:SetStackCount(count * 5)
	else
		self._active_ability_count = 0
		self:SetStackCount(0)
	end

	if had_int ~= self._cached_has_int or had_aoe ~= self._cached_has_aoe or had_dmg ~= self._cached_has_dmg or old_cnt ~= self._active_ability_count then
		self:SendBuffRefreshToClients()
	end
end

function modifier_innate_magician:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL,
		MODIFIER_PROPERTY_OVERRIDE_ABILITY_SPECIAL_VALUE,
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

function modifier_innate_magician:OnTooltip()
	return (self._active_ability_count or 0) * 5
end

-- Бонусный интеллект:
-- Базово: 1.0x от суммы других характеристик (Сила + Ловкость) + 1.0 за уровень героя
-- Улучшение 1 («Волшебник»): 1.6x от суммы других характеристик + 1.6 за уровень героя
function modifier_innate_magician:GetModifierBonusStats_Intellect()
	local parent = self:GetParent()
	if not parent or parent:IsNull() then return 0 end

	local level = (parent.GetLevel and parent:GetLevel()) or 1
	local str = (parent.GetStrength and parent:GetStrength()) or 0
	local agi = (parent.GetAgility and parent:GetAgility()) or 0
	local other_stats = str + agi

	local ratio = 1.0
	local level_bonus = 1.0
	local has_int = false
	if IsServer() then
		has_int = self:HasUpgradeInt()
	else
		has_int = self._cached_has_int
	end

	if has_int then
		ratio = 1.6
		level_bonus = 1.6
	end

	return math.floor(other_stats * ratio + level * level_bonus)
end

function modifier_innate_magician:IsAoEAbilitySpecial(ability, special_value)
	if not ability or not special_value then return false end
	local ab_name = ability:GetAbilityName()
	if not ab_name or ab_name == "" or ab_name == "innate_magician" then return false end

	local cached = AOE_SPECIAL_CACHE[ab_name]
	if cached and cached[special_value] ~= nil then
		return cached[special_value]
	end

	if not cached then
		cached = {}
		AOE_SPECIAL_CACHE[ab_name] = cached
		local kv = nil
		if GetAbilityKeyValuesByName then
			pcall(function() kv = GetAbilityKeyValuesByName(ab_name) end)
		end
		if kv and type(kv) == "table" then
			if type(kv.AbilityValues) == "table" then
				for k, v in pairs(kv.AbilityValues) do
					if type(v) == "table" and (v.affected_by_aoe_increase == 1 or v.affected_by_aoe_increase == "1" or v.affected_by_aoe_increase == true) then
						cached[k] = true
					end
				end
			end
			if type(kv.AbilitySpecial) == "table" then
				for _, spec in pairs(kv.AbilitySpecial) do
					if type(spec) == "table" and (spec.affected_by_aoe_increase == 1 or spec.affected_by_aoe_increase == "1" or spec.affected_by_aoe_increase == true) then
						for k, _ in pairs(spec) do
							if k ~= "var_type" and k ~= "affected_by_aoe_increase" then
								cached[k] = true
							end
						end
					end
				end
			end
		end
	end

	if cached[special_value] == nil then
		cached[special_value] = IsAoESpecialName(special_value)
	end

	return cached[special_value]
end

-- Переопределение области действия способностей и предметов:
-- Базово: +25% радиуса / AoE
-- Улучшение 2 («Магия хаоса»): +45% радиуса / AoE
function modifier_innate_magician:GetModifierOverrideAbilitySpecial(keys)
	if not keys or not keys.ability or not keys.ability_special_value then return 0 end

	local parent = self:GetParent()
	if not parent or parent:IsNull() then return 0 end

	if not IsAbilityOwnedByParent(keys.ability, parent) then
		return 0
	end

	if self:IsAoEAbilitySpecial(keys.ability, keys.ability_special_value) then
		return 1
	end
	return 0
end

function modifier_innate_magician:GetModifierOverrideAbilitySpecialValue(keys)
	if not keys or not keys.ability or not keys.ability_special_value then return end
	if keys.ability_special_value == "AbilityBehavior" then
		return keys.ability:GetLevelSpecialValueNoOverride(keys.ability_special_value, keys.ability_special_level)
	end

	local parent = self:GetParent()
	if not parent or parent:IsNull() then return end

	if not IsAbilityOwnedByParent(keys.ability, parent) then
		return
	end

	local level = keys.ability_special_level
	if not level or level < 0 then
		level = (keys.ability.GetLevel and keys.ability:GetLevel()) or 1
	end

	local base_val = 0
	if keys.ability.GetLevelSpecialValueNoOverride then
		base_val = keys.ability:GetLevelSpecialValueNoOverride(keys.ability_special_value, level)
	end
	if not base_val or base_val <= 0 then return base_val end

	local bonus_pct = self:GetAoEPct()
	return base_val * (1 + bonus_pct * 0.01)
end

-- Улучшение 3 («Архимаг»): +5% исходящего урона за каждую активную способность
function modifier_innate_magician:GetModifierTotalDamageOutgoing_Percentage()
	local has_dmg = false
	if IsServer() then
		has_dmg = self:HasUpgradeDamage()
	else
		has_dmg = self._cached_has_dmg
	end
	if has_dmg then
		return (self._active_ability_count or 0) * 5
	end
	return 0
end
