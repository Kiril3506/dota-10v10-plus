pcall(require, "heroes/innates/innates_support")

innate_master_of_wealth = class({})
function innate_master_of_wealth:HasInnateUpgrade(upgrade_name)
    if not self._innate_upgrades then return false end
    if self._innate_upgrades[upgrade_name] == true then return true end
    local aliases = {
        ["mow_efficiency"] = "mow_increased_effect",
        ["mow_increased_effect"] = "mow_efficiency",
        ["mow_armor_per_gold"] = "mow_affects_neutrals",
        ["mow_affects_neutrals"] = "mow_armor_per_gold",
        ["mow_golden_strike"] = "mow_silence",
        ["mow_silence"] = "mow_golden_strike",
    }
    local a = aliases[upgrade_name]
    return a and self._innate_upgrades[a] == true or false
end

function innate_master_of_wealth:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_master_of_wealth:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_master_of_wealth", "heroes/innates/master_of_wealth", LUA_MODIFIER_MOTION_NONE)

function innate_master_of_wealth:GetIntrinsicModifierName()
	return "modifier_innate_master_of_wealth"
end

modifier_innate_master_of_wealth = class({})

function modifier_innate_master_of_wealth:IsHidden() return false end
function modifier_innate_master_of_wealth:IsDebuff() return false end
function modifier_innate_master_of_wealth:IsPurgable() return false end
function modifier_innate_master_of_wealth:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_master_of_wealth:OnCreated(keys)
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	self:OnRefresh(keys)

	if IsServer() then
		self:StartIntervalThink(0.5)
	end
end

function modifier_innate_master_of_wealth:OnRefresh(keys)
	if not self.ability or self.ability:IsNull() then return end

	-- Базовый порог: каждые 200 золота дают +1% урона и +0.5% силы заклинаний
	-- Улучшение 1: Золотая лихорадка (mow_efficiency) -> порог 120 золота
	if self.ability:HasInnateUpgrade("mow_efficiency") or self.ability:HasInnateUpgrade("mow_increased_effect") then
		self.gold_threshold = 120
	else
		self.gold_threshold = 200
	end

	-- Улучшение 2: Золотые доспехи (mow_armor_per_gold) -> +1 брони за 500 золота
	self.has_armor_up = self.ability:HasInnateUpgrade("mow_armor_per_gold") or self.ability:HasInnateUpgrade("mow_affects_neutrals")

	-- Улучшение 3: Золотой грабеж (mow_golden_strike) -> 20% шанс украсть 30 золота и нанести 60 урона
	self.has_strike_up = self.ability:HasInnateUpgrade("mow_golden_strike") or self.ability:HasInnateUpgrade("mow_silence")
end

function modifier_innate_master_of_wealth:OnIntervalThink()
	if not IsServer() or not self.parent or self.parent:IsNull() or not self.parent:IsAlive() then return end
	local gold = self.parent:GetGold()
	local units = math.floor(gold / (self.gold_threshold or 200))
	self:SetStackCount(units)
end

function modifier_innate_master_of_wealth:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

function modifier_innate_master_of_wealth:GetModifierDamageOutgoing_Percentage()
	return self:GetStackCount() * 1.0
end

function modifier_innate_master_of_wealth:GetModifierSpellAmplify_Percentage()
	return self:GetStackCount() * 0.5
end

function modifier_innate_master_of_wealth:GetModifierPhysicalArmorBonus()
	if not self.has_armor_up or not self.parent or self.parent:IsNull() then return 0 end
	local gold = self.parent:GetGold()
	return math.floor(gold / 500)
end

function modifier_innate_master_of_wealth:GetModifierProcAttack_Feedback(keys)
	if not IsServer() or not self.has_strike_up then return end
	if keys.attacker ~= self.parent or not keys.target or keys.target:IsNull() or not keys.target:IsAlive() then return end
	if keys.target:GetTeamNumber() == self.parent:GetTeamNumber() then return end

	if RollPercentage(20) then
		local steal = 30
		local bonus_dmg = steal * 2 -- 60 bonus damage

		keys.target:EmitSound("General.Coins")
		self.parent:ModifyGold(steal, true, DOTA_ModifyGold_HeroKill)
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, self.parent, steal, nil)

		ApplyDamage({
			victim = keys.target,
			attacker = self.parent,
			damage = bonus_dmg,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			ability = self.ability
		})
	end
end

function modifier_innate_master_of_wealth:OnTooltip()
	return self:GetModifierDamageOutgoing_Percentage()
end
