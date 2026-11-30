innate_assassin = class({})

LinkLuaModifier("modifier_innate_assassin", "heroes/innates/assassin", LUA_MODIFIER_MOTION_NONE)

function innate_assassin:GetIntrinsicModifierName()
	return "modifier_innate_assassin"
end


modifier_innate_assassin = class({})

function modifier_innate_assassin:IsHidden() return true end
function modifier_innate_assassin:IsDebuff() return false end
function modifier_innate_assassin:IsPurgable() return false end
function modifier_innate_assassin:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_assassin:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
	}
end

function modifier_innate_assassin:OnCreated()
	local ability = self:GetAbility()

	self.crit_chance = ability:GetSpecialValueFor("crit_chance")
	self.crit_dmg = ability:GetSpecialValueFor("crit_dmg")
end

function modifier_innate_assassin:GetModifierTotalDamageOutgoing_Percentage(event)
	if RollPercentage(self.crit_chance) then
		SendOverheadEventMessage(nil, OVERHEAD_ALERT_CRITICAL, event.target, event.damage * self.crit_dmg * 0.01, nil)
		return self.crit_dmg
	end
end
