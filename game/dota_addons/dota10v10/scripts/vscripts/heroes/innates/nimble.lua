pcall(require, "heroes/innates/innates_support")

innate_nimble = class({})
function innate_nimble:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_nimble:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_nimble:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_nimble", "heroes/innates/nimble", LUA_MODIFIER_MOTION_NONE)

function innate_nimble:GetIntrinsicModifierName()
	return "modifier_innate_nimble"
end

modifier_innate_nimble = class({})

function modifier_innate_nimble:IsHidden() return true end
function modifier_innate_nimble:IsDebuff() return false end
function modifier_innate_nimble:IsPurgable() return false end
function modifier_innate_nimble:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_nimble:OnCreated(keys)
	self.parent = self:GetParent()
	self:OnRefresh(keys)
end

function modifier_innate_nimble:OnRefresh(keys)
	self.ability = self:GetAbility()
	if not self.ability or self.ability:IsNull() then return end

	self.base_agi = self.ability:GetSpecialValueFor("base_agi") or 0
	self.level_agi = self.ability:GetSpecialValueFor("level_agi") or 1.5

	-- Улучшение 1: Ветрокрылый (nimble_agi_bonus)
	if self.ability:HasInnateUpgrade("nimble_agi_bonus") then
		self.level_agi = self.level_agi + 2.0
	end

	-- Улучшение 2: Неуловимость (nimble_evasion)
	self.has_evasion_up = self.ability:HasInnateUpgrade("nimble_evasion")

	-- Улучшение 3: Шквал клинков (nimble_multi_slash)
	self.has_flurry = self.ability:HasInnateUpgrade("nimble_multi_slash")

	if IsClient() then return end
	self.parent:SetPrimaryAttribute(DOTA_ATTRIBUTE_AGILITY)
end

function modifier_innate_nimble:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_PROCATTACK_FEEDBACK,
		MODIFIER_PROPERTY_IGNORE_MOVESPEED_LIMIT,
	}
end

function modifier_innate_nimble:GetModifierIgnoreMovespeedLimit()
	return 1
end

function modifier_innate_nimble:GetModifierBonusStats_Agility()
	return self.base_agi + self.level_agi * self.parent:GetLevel()
end

function modifier_innate_nimble:GetModifierEvasion_Constant()
	local base_evasion = math.floor(self.parent:GetAgility() / 10)
	if self.has_evasion_up then
		base_evasion = base_evasion + math.floor(self.parent:GetAgility() / 8)
	end
	return base_evasion
end

function modifier_innate_nimble:GetModifierProcAttack_Feedback(keys)
	if not IsServer() or not self.has_flurry then return end
	if keys.attacker ~= self.parent or not keys.target or keys.target:IsNull() or not keys.target:IsAlive() then return end
	if self.is_flurrying then return end

	-- 2 extra rapid strikes
	self.is_flurrying = true
	Timers:CreateTimer(0.06, function()
		if IsValidAlive(self.parent) and IsValidAlive(keys.target) then
			self.parent:PerformAttack(keys.target, false, true, true, false, false, false, false)
		end
	end)
	Timers:CreateTimer(0.12, function()
		if IsValidAlive(self.parent) and IsValidAlive(keys.target) then
			self.parent:PerformAttack(keys.target, false, true, true, false, false, false, false)
		end
		self.is_flurrying = false
	end)
end
