pcall(require, "heroes/innates/innates_support")

innate_rend = class({})

function innate_rend:HasInnateUpgrade(upgrade_name)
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

function innate_rend:AddInnateUpgrade(upgrade_name)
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

function innate_rend:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_rend", "heroes/innates/rend", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_rend_rip_and_tear", "heroes/innates/rend", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_rend_laceration", "heroes/innates/rend", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_rend_tear", "heroes/innates/rend", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_rend_stolen", "heroes/innates/rend", LUA_MODIFIER_MOTION_NONE)

function innate_rend:GetIntrinsicModifierName()
	return "modifier_innate_rend"
end

function innate_rend:GetCritChance(target)
	if not target or target:IsNull() then return 0 end
	local armor = -target:GetPhysicalArmorValue(false)
	local per_armor = self:GetSpecialValueFor("crit_chance_per_negative_armor")
	if not per_armor or per_armor == 0 then per_armor = 2 end
	return math.max(0, math.min(100, armor * per_armor))
end

--------------------------------------------------------------------------------
-- Вспомогательные маркеры улучшений на герое (реплицируются на всех клиентов)
--------------------------------------------------------------------------------

modifier_innate_rend_rip_and_tear = class({})
function modifier_innate_rend_rip_and_tear:IsHidden() return true end
function modifier_innate_rend_rip_and_tear:IsPurgable() return false end
function modifier_innate_rend_rip_and_tear:RemoveOnDeath() return false end
function modifier_innate_rend_rip_and_tear:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

modifier_innate_rend_laceration = class({})
function modifier_innate_rend_laceration:IsHidden() return true end
function modifier_innate_rend_laceration:IsPurgable() return false end
function modifier_innate_rend_laceration:RemoveOnDeath() return false end
function modifier_innate_rend_laceration:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

--------------------------------------------------------------------------------
-- Базовый модификатор Rend на герое
--------------------------------------------------------------------------------

modifier_innate_rend = class({})

function modifier_innate_rend:IsHidden() return true end
function modifier_innate_rend:IsDebuff() return false end
function modifier_innate_rend:IsPurgable() return false end
function modifier_innate_rend:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_rend:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
	}
end

function modifier_innate_rend:OnCreated()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	if not self.ability then return end
	self.crit_damage = self.ability:GetSpecialValueFor("crit_damage")
	if not self.crit_damage or self.crit_damage == 0 then self.crit_damage = 300 end

	self:OnRefresh()
	if IsServer() then
		self:StartIntervalThink(1.0)
	end
end

function modifier_innate_rend:OnRefresh()
	if not IsServer() then return end
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	if not self.parent or self.parent:IsNull() or not self.ability or self.ability:IsNull() then return end

	-- Синхронизируем маркер Улучшения 1 («Рвать и метать»):
	local has_up1 = false
	if self.ability.HasInnateUpgrade and self.ability:HasInnateUpgrade("rend_increased_effect") then
		has_up1 = true
	elseif self.ability._innate_upgrades and (self.ability._innate_upgrades["rend_increased_effect"] or self.ability._chosen_upgrade_index == 1) then
		has_up1 = true
	end

	if has_up1 then
		if not self.parent:HasModifier("modifier_innate_rend_rip_and_tear") then
			self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_rend_rip_and_tear", {})
		end
	else
		self.parent:RemoveModifierByName("modifier_innate_rend_rip_and_tear")
	end

	-- Синхронизируем маркер Улучшения 3 («Растерзание»):
	local has_up3 = false
	if self.ability.HasInnateUpgrade and self.ability:HasInnateUpgrade("rend_bleed") then
		has_up3 = true
	elseif self.ability._innate_upgrades and (self.ability._innate_upgrades["rend_bleed"] or self.ability._chosen_upgrade_index == 3) then
		has_up3 = true
	end

	if has_up3 then
		if not self.parent:HasModifier("modifier_innate_rend_laceration") then
			self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_rend_laceration", {})
		end
	else
		self.parent:RemoveModifierByName("modifier_innate_rend_laceration")
	end
end

function modifier_innate_rend:OnIntervalThink()
	self:OnRefresh()
end

function modifier_innate_rend:GetModifierProcAttack_Feedback(keys)
	if not IsServer() then return end
	if not keys.target or keys.target:IsNull() or not keys.attacker or keys.attacker:IsNull() then return end
	if keys.target:GetTeamNumber() == keys.attacker:GetTeamNumber() then return end
	if keys.damage_type == DAMAGE_TYPE_PURE then return end

	keys.target:EmitSound("Item_Desolator.Target")
	if keys.attacker:IsIllusion() then return end

	local modifier_rend = keys.target:AddNewModifier(keys.attacker, self.ability, "modifier_innate_rend_tear", { duration = 15.0 })
	if modifier_rend and not modifier_rend:IsNull() then
		if modifier_rend:GetStackCount() < 20 then
			modifier_rend:IncrementStackCount()
		end
		modifier_rend:SetDuration(15.0, true)
	end
end

function modifier_innate_rend:GetModifierPreAttack_CriticalStrike(keys)
	if not keys.target or keys.target:IsNull() then return end
	if keys.damage_type == DAMAGE_TYPE_PURE then return end

	local chance = self.ability:GetCritChance(keys.target)
	if chance > 0 and RollPercentage(chance) then
		return self.crit_damage or 300
	end
end

--------------------------------------------------------------------------------
-- Дебафф на враге: Снижение брони и кровотечение
--------------------------------------------------------------------------------

modifier_innate_rend_tear = class({})

function modifier_innate_rend_tear:IsHidden() return false end
function modifier_innate_rend_tear:IsDebuff() return true end
function modifier_innate_rend_tear:IsPurgable() return false end
function modifier_innate_rend_tear:GetTexture() return "innates/innate_rend" end

function modifier_innate_rend_tear:OnCreated(kv)
	self.ability = self:GetAbility()
	self.parent = self:GetParent()
	self.caster = self:GetCaster()
	self:RecomputeValues()

	if IsServer() then
		self:SetHasCustomTransmitterData(true)
		self.armor_tear_val = self:HasUpgradeIncreasedEffect() and 1.5 or 1.0
		self:SendBuffRefreshToClients()

		self.rend_pfx = ParticleManager:CreateParticle("particles/items_fx/desolator_projectile.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetParent())
		self:AddParticle(self.rend_pfx, false, false, 1, false, false)

		self:SetupBleedThinker()
	end
end

function modifier_innate_rend_tear:OnRefresh(kv)
	self.ability = self:GetAbility()
	self.parent = self:GetParent()
	self.caster = self:GetCaster()
	self:RecomputeValues()

	if IsServer() then
		self.armor_tear_val = self:HasUpgradeIncreasedEffect() and 1.5 or 1.0
		self:SendBuffRefreshToClients()
		self:SetupBleedThinker()
	end
end

function modifier_innate_rend_tear:AddCustomTransmitterData()
	return {
		tear = self.armor_tear_val or (self:HasUpgradeIncreasedEffect() and 1.5 or 1.0),
		has_bleed = self:HasUpgradeBleed() and 1 or 0,
	}
end

function modifier_innate_rend_tear:HandleCustomTransmitterData(data)
	self.armor_tear_val = data.tear
	self._client_has_bleed = (data.has_bleed == 1)
end

function modifier_innate_rend_tear:RecomputeValues()
	self.ability = self:GetAbility()
	self.parent = self:GetParent()
	self.caster = self:GetCaster()
end

function modifier_innate_rend_tear:HasUpgradeIncreasedEffect()
	local c = self.caster or self:GetCaster()
	if c and not c:IsNull() then
		if c.HasModifier and c:HasModifier("modifier_innate_rend_rip_and_tear") then
			return true
		end
		local hero_ab = c.FindAbilityByName and c:FindAbilityByName("innate_rend")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("rend_increased_effect") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["rend_increased_effect"] or hero_ab._chosen_upgrade_index == 1) then
				return true
			end
		end
		local pID = c.GetPlayerOwnerID and c:GetPlayerOwnerID()
		if pID and pID >= 0 and CustomNetTables then
			local net = CustomNetTables:GetTableValue("blessings", "player_" .. tostring(pID))
			if net and net.upgrade_id == "rend_increased_effect" then
				return true
			end
		end
	end

	local ab = self.ability or self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("rend_increased_effect") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["rend_increased_effect"] or ab._chosen_upgrade_index == 1) then
			return true
		end
	end

	return false
end

function modifier_innate_rend_tear:HasUpgradeBleed()
	if self._client_has_bleed then return true end

	local c = self.caster or self:GetCaster()
	if c and not c:IsNull() then
		if c.HasModifier and c:HasModifier("modifier_innate_rend_laceration") then
			return true
		end
		local hero_ab = c.FindAbilityByName and c:FindAbilityByName("innate_rend")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("rend_bleed") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["rend_bleed"] or hero_ab._chosen_upgrade_index == 3) then
				return true
			end
		end
		local pID = c.GetPlayerOwnerID and c:GetPlayerOwnerID()
		if pID and pID >= 0 and CustomNetTables then
			local net = CustomNetTables:GetTableValue("blessings", "player_" .. tostring(pID))
			if net and net.upgrade_id == "rend_bleed" then
				return true
			end
		end
	end

	local ab = self.ability or self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("rend_bleed") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["rend_bleed"] or ab._chosen_upgrade_index == 3) then
			return true
		end
	end

	return false
end

function modifier_innate_rend_tear:SetupBleedThinker()
	if self:HasUpgradeBleed() and not self._bleed_thinking then
		self._bleed_thinking = true
		self.previous_position = self.parent:GetAbsOrigin()
		self.traveled = 0
		self.bleed_distance_threshold = 100
		self.bleed_damage = 5 -- Урон от растерзания уменьшен до 5 за каждый заряд
		self:StartIntervalThink(0.1)
	end
end

function modifier_innate_rend_tear:OnIntervalThink()
	if not IsValidEntity(self.parent) or not self.parent:IsAlive() then return end
	local new_position = self.parent:GetAbsOrigin()
	local distance = (new_position - self.previous_position):Length2D()
	self.previous_position = new_position

	self.traveled = self.traveled + distance

	local threshold = self.bleed_distance_threshold or 100
	local instances = math.floor(self.traveled / threshold)
	if instances > 0 and self.caster and not self.caster:IsNull() then
		-- Ровно 5 физического урона за заряд за каждые 100 пройденного расстояния
		local dmg_per_stack = 5
		local damage = instances * dmg_per_stack * self:GetStackCount()

		ApplyDamage({
			victim = self.parent,
			attacker = self.caster,
			damage = damage,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			ability = self.ability,
		})

		self.traveled = self.traveled - instances * threshold
	end
end

function modifier_innate_rend_tear:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
	}
end

function modifier_innate_rend_tear:GetArmorTear()
	if self.armor_tear_val then
		return self.armor_tear_val
	end
	if self:HasUpgradeIncreasedEffect() then
		return 1.5
	end
	return 1.0
end

-- Снижение брони: -1.0 (базово) или -1.5 (при улучшении 1 «Рвать и метать») за каждый заряд
function modifier_innate_rend_tear:GetModifierPhysicalArmorBonus()
	return -self:GetArmorTear() * self:GetStackCount()
end

function modifier_innate_rend_tear:OnStackCountChanged(old_stacks)
	if not IsServer() then return end
	if not self.parent or self.parent:IsNull() or not self.parent:IsAlive() or not self.caster or self.caster:IsNull() then return end
	
	local has_steal = false
	if self.ability and self.ability.HasInnateUpgrade and self.ability:HasInnateUpgrade("rend_steals_armor") then
		has_steal = true
	elseif self.ability and self.ability._innate_upgrades and (self.ability._innate_upgrades["rend_steals_armor"] or self.ability._chosen_upgrade_index == 2) then
		has_steal = true
	end
	if not has_steal then
		local hero_ab = self.caster:FindAbilityByName("innate_rend")
		if hero_ab and hero_ab._innate_upgrades and (hero_ab._innate_upgrades["rend_steals_armor"] or hero_ab._chosen_upgrade_index == 2) then
			has_steal = true
		end
	end
	if not has_steal then return end

	local new_stacks = self:GetStackCount()
	local delta = new_stacks - old_stacks
	if delta > 0 then
		local m = self.caster:AddNewModifier(self.caster, self.ability, "modifier_innate_rend_stolen", { duration = 15.0 })
		if m and not m:IsNull() then
			m:SetStackCount(m:GetStackCount() + delta)
			m:SetDuration(15.0, true)
		end
	end
end

function modifier_innate_rend_tear:OnDestroy()
	if not IsServer() then return end
	if not self.caster or self.caster:IsNull() then return end

	local m = self.caster:FindModifierByName("modifier_innate_rend_stolen")
	if m and not m:IsNull() then
		local remaining = math.max(0, m:GetStackCount() - self:GetStackCount())
		if remaining == 0 then
			m:Destroy()
		else
			m:SetStackCount(remaining)
		end
	end
end

--------------------------------------------------------------------------------
-- Украденная броня на герое (Улучшение 2 «Мародерство»)
--------------------------------------------------------------------------------

modifier_innate_rend_stolen = class({})

function modifier_innate_rend_stolen:IsHidden() return false end
function modifier_innate_rend_stolen:IsDebuff() return false end
function modifier_innate_rend_stolen:IsPurgable() return false end
function modifier_innate_rend_stolen:GetTexture() return "innates/innate_rend" end

function modifier_innate_rend_stolen:OnCreated()
	local ability = self:GetAbility()
	local st = ability and ability:GetSpecialValueFor("armor_stolen") or 0.6
	if not st or st == 0 then st = 0.6 end
	self.armor_stolen = st
end

function modifier_innate_rend_stolen:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
	}
end

function modifier_innate_rend_stolen:GetModifierPhysicalArmorBonus()
	return (self.armor_stolen or 0.6) * self:GetStackCount()
end
