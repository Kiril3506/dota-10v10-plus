pcall(require, "heroes/innates/innates_support")
innate_late_bloomer = class({})
function innate_late_bloomer:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_late_bloomer:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_late_bloomer:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_late_bloomer", "heroes/innates/late_bloomer", LUA_MODIFIER_MOTION_NONE)

function innate_late_bloomer:GetIntrinsicModifierName()
	return "modifier_innate_late_bloomer"
end

--------------------------------------------------------------------------------

modifier_innate_late_bloomer = class({})

function modifier_innate_late_bloomer:IsHidden() return false end
function modifier_innate_late_bloomer:IsDebuff() return false end
function modifier_innate_late_bloomer:IsPurgable() return false end
function modifier_innate_late_bloomer:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end
function modifier_innate_late_bloomer:GetTexture() return "innates/innate_champion" end

function modifier_innate_late_bloomer:OnCreated(keys)
	self.parent = self:GetParent()
	self:OnRefresh(keys)

	if IsServer() then
		local dota_time = math.max(0, GameRules:GetDOTATime(false, false))
		local initial_stacks = math.floor(dota_time / 30) + 1
		self:SetStackCount(math.max(1, initial_stacks))
		self:StartIntervalThink(30.0)
	end
end

function modifier_innate_late_bloomer:OnRefresh(keys)
	self.parent = self:GetParent()
	local ability = self:GetAbility()
	if not ability then return end

	local stat_val = ability:GetSpecialValueFor("stats_per_stack")
	if not stat_val or stat_val == 0 then stat_val = 0.35 end
	self.stats_per_stack = stat_val

	if ability:HasInnateUpgrade("lb_increased_effect") then
		local bonus = ability:GetSpecialValueFor("stats_per_stack_bonus")
		if not bonus or bonus == 0 then bonus = 0.12 end
		self.stats_per_stack = self.stats_per_stack + bonus
	end

	self.has_overtime = ability:HasInnateUpgrade("lb_overtime")
	self.has_duel = ability:HasInnateUpgrade("lb_duel")
end

function modifier_innate_late_bloomer:OnIntervalThink()
	if not IsServer() then return end
	if not self.parent or self.parent:IsNull() then return end
	self:IncrementStackCount()
end

function modifier_innate_late_bloomer:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_STATS_INTELLECT_BONUS,
		MODIFIER_EVENT_ON_HERO_KILLED
	}
end

function modifier_innate_late_bloomer:OnHeroKilled(keys)
	if not IsServer() then return end
	if keys.attacker == self.parent and keys.target and keys.target:IsRealHero() and keys.target:GetTeamNumber() ~= self.parent:GetTeamNumber() then
		local bonus_stacks = self.has_duel and 4 or 2
		self:SetStackCount(self:GetStackCount() + bonus_stacks)
		local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_treant/treant_livingarmor.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent)
		ParticleManager:ReleaseParticleIndex(pfx)
	end
end

function modifier_innate_late_bloomer:GetBonusMultiplier()
	if self.has_overtime and self.parent and not self.parent:IsNull() then
		if self.parent:GetHealthPercent() <= 50 then
			return 2.25
		end
	end
	return 1.0
end

function modifier_innate_late_bloomer:GetModifierBonusStats_Strength()
	return (self.stats_per_stack or 0.35) * self:GetStackCount() * self:GetBonusMultiplier()
end

function modifier_innate_late_bloomer:GetModifierBonusStats_Agility()
	return (self.stats_per_stack or 0.35) * self:GetStackCount() * self:GetBonusMultiplier()
end

function modifier_innate_late_bloomer:GetModifierBonusStats_Intellect()
	return (self.stats_per_stack or 0.35) * self:GetStackCount() * self:GetBonusMultiplier()
end
