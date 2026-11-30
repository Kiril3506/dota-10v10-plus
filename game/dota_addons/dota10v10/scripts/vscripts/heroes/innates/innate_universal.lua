pcall(require, "heroes/innates/innates_support")
innate_universal = innate_universal or class({})
function innate_universal:HasInnateUpgrade(upgrade_name)
    if not self._innate_upgrades then return false end
    if self._innate_upgrades[upgrade_name] == true then return true end
    local aliases = {
        ["un_increased_stats"] = "universal_stat_bonus",
        ["universal_stat_bonus"] = "un_increased_stats",
        ["un_increased_damage"] = "universal_damage_ratio",
        ["universal_damage_ratio"] = "un_increased_damage",
        ["un_iron_branches_bonus"] = "universal_balance",
        ["universal_balance"] = "un_iron_branches_bonus",
    }
    local a = aliases[upgrade_name]
    return a and self._innate_upgrades[a] == true or false
end

function innate_universal:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_universal:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end

LinkLuaModifier("modifier_innate_universal", "heroes/innates/innate_universal", LUA_MODIFIER_MOTION_NONE)

function innate_universal:GetIntrinsicModifierName()
	return "modifier_innate_universal"
end



modifier_innate_universal = modifier_innate_universal or class({})


function modifier_innate_universal:IsHidden() return true end
function modifier_innate_universal:IsPurgable() return true end
function modifier_innate_universal:AllowIllusionDuplicate() return true end
function modifier_innate_universal:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end


function modifier_innate_universal:OnCreated()
	RegisterSpecialValuesModifier(self)

	self.parent = self:GetParent()
	self.ability = self:GetAbility()

	self:OnRefresh()
end


function modifier_innate_universal:OnRefresh()
	if not IsValidEntity(self.ability) then return end
	if not IsValidEntity(self.parent) then return end

	self.all_stats_per_level = self.ability:GetSpecialValueFor("all_stats_per_level")
	self.bonus_damage_from_stats = self.ability:GetSpecialValueFor("bonus_damage_from_stats")

	if self.ability:HasInnateUpgrade("un_increased_stats") then
		self.all_stats_per_level = self.all_stats_per_level + self.ability:GetSpecialValueFor("all_stats_per_level_bonus")
	end

	if self.ability:HasInnateUpgrade("un_increased_damage") then
		self.bonus_damage_from_stats = self.bonus_damage_from_stats + self.ability:GetSpecialValueFor("bonus_damage_from_stats_bonus")
	end

	if self.ability:HasInnateUpgrade("un_iron_branches_bonus") then
		self.iron_branches_stat_override = self.ability:GetSpecialValueFor("iron_branches_stat_override")

		if IsServer() then
			for slot = DOTA_ITEM_SLOT_1, DOTA_ITEM_SLOT_6 do
				local item = self.parent:GetItemInSlot(slot)

				if item and item:GetAbilityName() == "item_branches" and item:GetItemState() == 1 then
					item:OnUnequip()
					item:OnEquip()
				end
			end
		end
	end

	if IsServer() then
		self.parent:SetPrimaryAttribute(DOTA_ATTRIBUTE_ALL)
		self.parent:CalculateStatBonus(true)
	end
end


function modifier_innate_universal:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS, -- GetModifierBonusStats_Strength
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS, -- GetModifierBonusStats_Agility
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS, -- GetModifierBonusStats_Intellect

		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE, -- GetModifierPreAttack_BonusDamage
	}
end


function modifier_innate_universal:GetModifierBonusStats_Strength()
	if not IsValidEntity(self.parent) then return 0 end
	return self.parent:GetLevel() * self.all_stats_per_level
end


function modifier_innate_universal:GetModifierBonusStats_Agility()
	if not IsValidEntity(self.parent) then return 0 end
	return self.parent:GetLevel() * self.all_stats_per_level
end


function modifier_innate_universal:GetModifierBonusStats_Intellect()
	if not IsValidEntity(self.parent) then return 0 end
	return self.parent:GetLevel() * self.all_stats_per_level
end


function modifier_innate_universal:GetModifierPreAttack_BonusDamage()
	if not IsValidEntity(self.parent) then return 0 end
	return self.bonus_damage_from_stats * (
		(self.parent.str_last_frame or 0)
		+ (self.parent.int_last_frame or 0)
		+ self.parent:GetAgility()
	)
end


function modifier_innate_universal:GetAbilitySpecialValueMultiplier(event)
	if not self.iron_branches_stat_override then return end
	if event.ability:GetAbilityName() ~= "item_branches" or event.ability_special_value ~= "bonus_all_stats" then return end

	return self.iron_branches_stat_override
end
