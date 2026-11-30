pcall(require, "heroes/innates/innates_support")
innate_duelist = class({})
function innate_duelist:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_duelist:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_duelist:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_duelist", "heroes/innates/duelist", LUA_MODIFIER_MOTION_NONE)

function innate_duelist:GetIntrinsicModifierName()
	return "modifier_innate_duelist"
end

modifier_innate_duelist = class({})

function modifier_innate_duelist:IsHidden() return false end
function modifier_innate_duelist:IsDebuff() return false end
function modifier_innate_duelist:IsPurgable() return false end
function modifier_innate_duelist:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_duelist:OnCreated(keys)
	self.parent = self:GetParent()
	self:OnRefresh(keys)
end

function modifier_innate_duelist:OnRefresh(keys)
	local ability = self:GetAbility()
	if (not ability) or ability:IsNull() then return end

	self.duel_bonus_outgoing_damage = ability:GetSpecialValueFor("duel_bonus_outgoing_damage") or 15
	self.duel_damage_resistance = (-1) * (ability:GetSpecialValueFor("duel_damage_resistance") or 10)
	self.bonus_gold = ability:GetSpecialValueFor("bonus_gold") or 100

	if ability:HasInnateUpgrade("duelist_increased_effect") then
		self.duel_bonus_outgoing_damage = self.duel_bonus_outgoing_damage + (ability:GetSpecialValueFor("duel_bonus_outgoing_damage_upgrade") or 15)
	end

	if ability:HasInnateUpgrade("duelist_gold") then
		self.bonus_gold = self.bonus_gold + (ability:GetSpecialValueFor("bonus_gold_upgrade") or 150)
	end

	if ability:HasInnateUpgrade("duelist_curse_removal") then
		self.redemption_upgrade = true
	end
end

function modifier_innate_duelist:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_REINCARNATION,
		MODIFIER_EVENT_ON_DEATH,
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

function modifier_innate_duelist:ReincarnateTime()
	if self.redemption_upgrade and not self.parent:IsIllusion() then
		local now = GameRules:GetGameTime()
		if now - (self.last_redemption_time or -999) >= 180 then
			self.last_redemption_time = now
			self.parent:EmitSound("Hero_SkeletonKing.Reincarnation")
			local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_skeletonking/wraith_king_reincarnate.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
			ParticleManager:ReleaseParticleIndex(pfx)
			return 3.0
		end
	end
	return nil
end

function modifier_innate_duelist:GetModifierTotalDamageOutgoing_Percentage(keys)
	if keys.target and keys.target:IsHero() and not keys.target:IsIllusion() then
		return self.duel_bonus_outgoing_damage or 0
	end
	return 0
end

function modifier_innate_duelist:GetModifierIncomingDamage_Percentage(keys)
	if keys.attacker and keys.attacker:IsHero() and not keys.attacker:IsIllusion() then
		return self.duel_damage_resistance or 0
	end
	return 0
end



function modifier_innate_duelist:OnDeath(event)
	if not IsServer() then return end
	if not event.unit or not event.attacker then return end

	-- Bonus gold when killing an enemy hero
	if event.unit:IsRealHero() and event.unit:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		if event.attacker == self.parent then
			local bonus = math.floor(self.bonus_gold or 100)
			self.parent:ModifyGold(bonus, true, DOTA_ModifyGold_HeroKill)
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_GOLD, self.parent, bonus, nil)
		end
	end
end

function modifier_innate_duelist:OnTooltip()
	return self.duel_bonus_outgoing_damage or 0
end
