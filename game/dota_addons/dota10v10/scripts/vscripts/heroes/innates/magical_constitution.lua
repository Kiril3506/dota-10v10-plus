pcall(require, "heroes/innates/innates_support")
innate_magical_constitution = class({})
function innate_magical_constitution:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_magical_constitution:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_magical_constitution:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_magical_constitution", "heroes/innates/magical_constitution", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_magical_constitution_health_bonus", "heroes/innates/magical_constitution", LUA_MODIFIER_MOTION_NONE)

function innate_magical_constitution:GetIntrinsicModifierName()
	return "modifier_innate_magical_constitution"
end

function innate_magical_constitution:OnInventoryContentsChanged()
	local caster = self:GetCaster()
	if not caster or caster:IsNull() then return end
	if not IsServer() then return end
	caster:CalculateStatBonus(true)
end

modifier_innate_magical_constitution = class({})

function modifier_innate_magical_constitution:IsHidden() return true end
function modifier_innate_magical_constitution:IsDebuff() return false end
function modifier_innate_magical_constitution:IsPurgable() return false end
function modifier_innate_magical_constitution:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_magical_constitution:OnCreated()
	self:OnRefresh()
end

function modifier_innate_magical_constitution:OnRefresh()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()

	self.mana_health_ratio = self.ability:GetSpecialValueFor("mana_health_ratio") / 100.0
	self.mana_regen_to_hp_regen_pct = self.ability:GetSpecialValueFor("mana_regen_to_hp_regen_pct") / 100.0
	self.mana_spent_as_health = self.ability:GetSpecialValueFor("mana_spent_as_health") / 100.0
	self.max_health_bonus_pct = self.ability:GetSpecialValueFor("max_health_bonus_pct") / 100.0
	self.max_health_bonus = self.max_health_bonus_pct * self.parent:GetMaxHealth()

	if self.ability:HasInnateUpgrade("mc_increased_effect") then
		self.mana_health_ratio = self.mana_health_ratio + self.ability:GetSpecialValueFor("mana_ratio_bonus") / 100.0
	end

	self.has_hp_upgrade = self.ability:HasInnateUpgrade("mc_hp_from_spent_mana")
	self.bonus_hp_regen = 0

	self:StartIntervalThink(0.5)
end


function modifier_innate_magical_constitution:OnIntervalThink()
	local previous_bouns_health = self.bonus_health
	self.bonus_health = self.parent:GetMaxMana() * (self.mana_health_ratio or 0)

	if self.ability:HasInnateUpgrade("mc_health_regen") and not self.parent:HasModifier("modifier_hero_refreshing") then
		self.bonus_hp_regen = self.parent:GetManaRegen() * self.mana_regen_to_hp_regen_pct
	end

	if IsServer() and previous_bouns_health ~= self.bonus_health then
		self.parent:CalculateStatBonus(false)
	end
end


function modifier_innate_magical_constitution:DeclareFunctions()
	return { 
		MODIFIER_PROPERTY_HEALTH_BONUS,
		MODIFIER_EVENT_ON_SPENT_MANA, -- OnSpentMana
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT, -- GetModifierConstantHealthRegen
	}
end


function modifier_innate_magical_constitution:GetModifierHealthBonus()
	return self.bonus_health
end


function modifier_innate_magical_constitution:GetModifierConstantHealthRegen()
	return self.bonus_hp_regen
end


function modifier_innate_magical_constitution:OnRoundStart()
	self.max_health_bonus = self.max_health_bonus_pct * self.parent:GetMaxHealth()
end


function modifier_innate_magical_constitution:OnSpentMana(event)
	if not event.unit or event.unit ~= self.parent then return end
	if not event.ability then return end
	if not self.has_hp_upgrade then return end
	if self.parent:HasModifier("modifier_hero_refreshing") then return end

	local health_gained = event.cost * self.mana_spent_as_health

	local modifier = self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_magical_constitution_health_bonus", {})
	if not modifier then return end
	
	modifier:SetStackCount(math.min(modifier:GetStackCount() + health_gained, self.max_health_bonus))
	self.parent:Heal(health_gained, self.ability)

	self.parent:CalculateStatBonus(true)
end


modifier_innate_magical_constitution_health_bonus = modifier_innate_magical_constitution_health_bonus or class({})


function modifier_innate_magical_constitution_health_bonus:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_EXTRA_HEALTH_BONUS, -- GetModifierExtraHealthBonus
	}
end


function modifier_innate_magical_constitution_health_bonus:IsDebuff() return false end
function modifier_innate_magical_constitution_health_bonus:IsPurgable() return false end
function modifier_innate_magical_constitution_health_bonus:RemoveOnDeath() return true end

function modifier_innate_magical_constitution_health_bonus:GetModifierExtraHealthBonus() return self:GetStackCount() end


function modifier_innate_magical_constitution_health_bonus:OnRoundEndForTeam(event)
	self:OnPvpEndedForDuelists(event)
end

function modifier_innate_magical_constitution_health_bonus:OnPvpEndedForDuelists(event)
	if IsClient() then return end

	self:Destroy()
end
