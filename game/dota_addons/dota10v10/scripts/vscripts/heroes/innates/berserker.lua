pcall(require, "heroes/innates/innates_support")

innate_berserker = class({})

function innate_berserker:HasInnateUpgrade(upgrade_name)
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

function innate_berserker:AddInnateUpgrade(upgrade_name)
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

function innate_berserker:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_berserker", "heroes/innates/berserker", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_berserker_transition", "heroes/innates/berserker", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_berserker_active", "heroes/innates/berserker", LUA_MODIFIER_MOTION_NONE)

function innate_berserker:GetIntrinsicModifierName()
	return "modifier_innate_berserker"
end

--------------------------------------------------------------------------------

modifier_innate_berserker = class({})

function modifier_innate_berserker:IsHidden() return true end
function modifier_innate_berserker:IsDebuff() return false end
function modifier_innate_berserker:IsPurgable() return false end
function modifier_innate_berserker:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_berserker:OnCreated(keys)
	self.procs = 0
	self.last_proc_time = -999
	self:OnRefresh(keys)
end

function modifier_innate_berserker:HasUpgradeSecondProc()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("berserker_second_proc") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["berserker_second_proc"] or ab._chosen_upgrade_index == 3) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_berserker")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("berserker_second_proc") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["berserker_second_proc"] or hero_ab._chosen_upgrade_index == 3) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_berserker:OnRefresh(keys)
	local ability = self:GetAbility()
	self.hp_pct_activation_threshold = 0.35
	self.damage_immunity_duration = 0.75

	if ability and ability.GetSpecialValueFor then
		local v_thresh = ability:GetSpecialValueFor("hp_pct_activation_threshold")
		if v_thresh and v_thresh > 0 then self.hp_pct_activation_threshold = v_thresh / 100.0 end
		local v_dur = ability:GetSpecialValueFor("damage_immunity_duration")
		if v_dur and v_dur > 0 then self.damage_immunity_duration = v_dur end
	end

	if self:HasUpgradeSecondProc() then
		self.second_proc_threshold = 0.15
	else
		self.second_proc_threshold = nil
	end
end

function modifier_innate_berserker:DeclareFunctions()
	return { 
		MODIFIER_PROPERTY_AVOID_DAMAGE_AFTER_REDUCTIONS,
		MODIFIER_EVENT_ON_RESPAWN
	}
end

function modifier_innate_berserker:OnRespawn(keys)
	if keys.unit == self:GetParent() then
		self.procs = 0
		self.last_proc_time = -999
	end
end

function modifier_innate_berserker:GetModifierAvoidDamageAfterReductions(keys)
	if keys.damage ~= keys.damage or keys.damage <= 0 then return 0 end

	local parent = self:GetParent()
	if not parent or parent:IsNull() or parent:IsIllusion() or not parent:IsAlive() then return 0 end

	-- Кулдаун 75 сек
	if GameRules:GetGameTime() - (self.last_proc_time or -999) >= 75 then
		self.procs = 0
	end

	if parent:HasModifier("modifier_innate_berserker_transition") then return 0 end
	if parent:HasModifier("modifier_abaddon_borrowed_time") then return 0 end
	if parent:HasModifier("modifier_oracle_false_promise") then return 0 end
	if parent:HasModifier("modifier_item_aeon_disk_lua_buff") then return 0 end

	local has_second = self:HasUpgradeSecondProc()
	if parent:HasModifier("modifier_innate_berserker_active") and not has_second then return 0 end
	if self.procs >= 2 then return 0 end

	local max_hp = parent:GetMaxHealth()
	local activation_threshold = max_hp * (self.hp_pct_activation_threshold or 0.35)
	if self.procs == 1 and has_second then
		activation_threshold = max_hp * (self.second_proc_threshold or 0.15)
	end

	if (parent:GetHealth() - keys.damage) >= activation_threshold then return 0 end

	self.procs = self.procs + 1
	self.last_proc_time = GameRules:GetGameTime()

	parent:Purge(false, true, false, true, true)
	parent:SetHealth(math.max(1, math.floor(activation_threshold)))

	local modifier = parent:AddNewModifier(parent, self:GetAbility(), "modifier_innate_berserker_transition", {
		duration = self.damage_immunity_duration or 0.75,
		activation_threshold = activation_threshold
	})

	if modifier then modifier:SetStackCount(self.procs) end
	return 1 -- Поглощаем смертельный / триггерящий урон
end

--------------------------------------------------------------------------------

modifier_innate_berserker_transition = class({})

function modifier_innate_berserker_transition:IsHidden() return true end
function modifier_innate_berserker_transition:IsDebuff() return false end
function modifier_innate_berserker_transition:IsPurgable() return false end
function modifier_innate_berserker_transition:GetAttributes() return MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_berserker_transition:GetEffectName()
	return "particles/units/heroes/hero_ursa/ursa_enrage_buff.vpcf"
end

function modifier_innate_berserker_transition:OnCreated(keys)
	if IsClient() then return end

	local parent = self:GetParent()
	self.min_health = math.min(keys.activation_threshold or 1, parent:GetHealth())

	parent:EmitSound("DOTA_Item.Satanic.Activate")
	parent:EmitSound("Hero_Ursa.Enrage")
	parent:SetRenderColor(255, 60, 60)

	self.berserker_prepare_pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_ursa/ursa_enrage.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
end

function modifier_innate_berserker_transition:OnDestroy()
	if IsClient() then return end

	local parent = self:GetParent()
	if self.berserker_prepare_pfx then
		ParticleManager:DestroyParticle(self.berserker_prepare_pfx, false)
		ParticleManager:ReleaseParticleIndex(self.berserker_prepare_pfx)
	end

	if not parent:IsAlive() then return end

	local active_mod = parent:AddNewModifier(parent, self:GetAbility(), "modifier_innate_berserker_active", {
		duration = 12.0
	})
	if active_mod then
		active_mod:SetStackCount(self:GetStackCount())
	end
end

function modifier_innate_berserker_transition:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PHYSICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_MAGICAL,
		MODIFIER_PROPERTY_ABSOLUTE_NO_DAMAGE_PURE,
		MODIFIER_PROPERTY_MIN_HEALTH
	}
end

function modifier_innate_berserker_transition:GetAbsoluteNoDamagePhysical() return 1 end
function modifier_innate_berserker_transition:GetAbsoluteNoDamageMagical() return 1 end
function modifier_innate_berserker_transition:GetAbsoluteNoDamagePure() return 1 end
function modifier_innate_berserker_transition:GetMinHealth() return self.min_health or 1 end

--------------------------------------------------------------------------------

modifier_innate_berserker_active = class({})

function modifier_innate_berserker_active:IsHidden() return false end
function modifier_innate_berserker_active:IsDebuff() return false end
function modifier_innate_berserker_active:IsPurgable() return false end

function modifier_innate_berserker_active:GetEffectName()
	return "particles/units/heroes/hero_sven/sven_gods_strength.vpcf"
end

function modifier_innate_berserker_active:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_innate_berserker_active:GetStatusEffectName()
	return "particles/status_fx/status_effect_overpower.vpcf"
end

function modifier_innate_berserker_active:OnCreated(keys)
	self.parent = self:GetParent()
	self:OnRefresh()
end

function modifier_innate_berserker_active:HasUpgradeBatReduction()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("berserker_bat_reduction") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["berserker_bat_reduction"] or ab._chosen_upgrade_index == 1) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_berserker")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("berserker_bat_reduction") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["berserker_bat_reduction"] or hero_ab._chosen_upgrade_index == 1) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_berserker_active:HasUpgradeDamageReduction()
	local ab = self:GetAbility()
	if ab then
		if ab.HasInnateUpgrade and ab:HasInnateUpgrade("berserker_damage_reduction") then
			return true
		end
		if ab._innate_upgrades and (ab._innate_upgrades["berserker_damage_reduction"] or ab._chosen_upgrade_index == 2) then
			return true
		end
	end
	local p = self:GetParent()
	if p and not p:IsNull() then
		local hero_ab = p:FindAbilityByName("innate_berserker")
		if hero_ab then
			if hero_ab.HasInnateUpgrade and hero_ab:HasInnateUpgrade("berserker_damage_reduction") then
				return true
			end
			if hero_ab._innate_upgrades and (hero_ab._innate_upgrades["berserker_damage_reduction"] or hero_ab._chosen_upgrade_index == 2) then
				return true
			end
		end
	end
	return false
end

function modifier_innate_berserker_active:OnRefresh()
	local ability = self:GetAbility()
	self.berserk_outgoing_damage = 25
	self.lifesteal = 25

	if ability and ability.GetSpecialValueFor then
		local d = ability:GetSpecialValueFor("berserk_damage_increase")
		if d and d > 0 then self.berserk_outgoing_damage = d end
		local l = ability:GetSpecialValueFor("berserk_lifesteal")
		if l and l > 0 then self.lifesteal = l end
	end

	if IsServer() and self.parent and self.parent.CalculateStatBonus then
		self.parent:CalculateStatBonus(true)
	end
end

function modifier_innate_berserker_active:OnDestroy()
	if IsClient() then return end
	local parent = self:GetParent()
	if parent and not parent:IsNull() then
		parent:SetRenderColor(255, 255, 255)
		if parent.CalculateStatBonus then
			parent:CalculateStatBonus(true)
		end
	end
end

function modifier_innate_berserker_active:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_BASE_ATTACK_TIME_CONSTANT,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_innate_berserker_active:OnTooltip()
	return self.lifesteal or 25
end

function modifier_innate_berserker_active:GetModifierTotalDamageOutgoing_Percentage()
	return self.berserk_outgoing_damage or 25
end

function modifier_innate_berserker_active:GetModifierTotalDamageOutgoing_PercentageMastery()
	return self.berserk_outgoing_damage or 25
end

function modifier_innate_berserker_active:GetModifierIncomingDamage_Percentage()
	if self:HasUpgradeDamageReduction() then
		return -45
	end
	return -20
end

-- Неистовая ярость (berserker_bat_reduction): +100 к скорости атаки и базовый интервал атаки 1.1
function modifier_innate_berserker_active:GetModifierAttackSpeedBonus_Constant()
	if self:HasUpgradeBatReduction() then
		return 100
	end
	return 0
end

function modifier_innate_berserker_active:GetModifierBaseAttackTimeConstant()
	if self:HasUpgradeBatReduction() then
		return 1.1
	end
end

function modifier_innate_berserker_active:OnTakeDamage(keys)
	if not IsServer() then return end
	if keys.attacker == self.parent and keys.unit ~= self.parent and not keys.unit:IsBuilding() then
		if keys.damage > 0 and self.lifesteal and self.lifesteal > 0 then
			local heal = keys.damage * (self.lifesteal / 100)
			self.parent:Heal(heal, self:GetAbility())
			local pfx = ParticleManager:CreateParticle("particles/generic_gameplay/generic_lifesteal.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
			ParticleManager:ReleaseParticleIndex(pfx)
		end
	end
end
