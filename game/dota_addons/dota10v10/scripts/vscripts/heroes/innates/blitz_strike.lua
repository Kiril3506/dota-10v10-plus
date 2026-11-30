pcall(require, "heroes/innates/innates_support")
innate_blitz_strike = class({})
function innate_blitz_strike:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_blitz_strike:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_blitz_strike:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_blitz_strike", "heroes/innates/blitz_strike", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_blitz_strike_cooldown", "heroes/innates/blitz_strike", LUA_MODIFIER_MOTION_NONE)

function innate_blitz_strike:GetIntrinsicModifierName()
	return "modifier_innate_blitz_strike"
end

--------------------------------------------------------------------------------

modifier_innate_blitz_strike = class({})

function modifier_innate_blitz_strike:IsHidden() return true end
function modifier_innate_blitz_strike:IsDebuff() return false end
function modifier_innate_blitz_strike:IsPurgable() return false end
function modifier_innate_blitz_strike:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_blitz_strike:OnCreated()
	self.ability = self:GetAbility()
	self.parent = self:GetParent()
	self.team = self.parent:GetTeamNumber()
	self:OnRefresh()
end

function modifier_innate_blitz_strike:OnRefresh()
	local ability = self:GetAbility()
	if not ability then return end

	local crit = ability:GetSpecialValueFor("damage_multiplier") or 200
	if not crit or crit == 0 then crit = 200 end
	self.crit_percent = crit

	self.pct_health_threshold = ability:GetSpecialValueFor("pct_health_threshold") or 60

	self.damage_reduction = 0
	self.reduction_health_threshold = 20

	if ability:HasInnateUpgrade("blitz_crit_damage") then
		local bonus = ability:GetSpecialValueFor("bonus_crit") or 60
		self.crit_percent = self.crit_percent + bonus
	end

	if ability:HasInnateUpgrade("blitz_crit_damage2") then
		local bonus2 = ability:GetSpecialValueFor("bonus_crit2") or 200
		self.crit_percent = self.crit_percent + bonus2
		self.damage_reduction = -50
	end

	self.has_stun = ability:HasInnateUpgrade("blitz_stun")
	self.stun_duration = ability:GetSpecialValueFor("stun_duration") or 1.0
	self.stun_radius = ability:GetSpecialValueFor("stun_radius") or 500
end

function modifier_innate_blitz_strike:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_EVENT_ON_ATTACK_LANDED
	}
end

function modifier_innate_blitz_strike:GetModifierPreAttack_CriticalStrike(params)
	if not params.target or params.target:IsNull() then return end
	if params.target:GetTeamNumber() == self.team then return end

	if params.target:GetHealthPercent() >= self.pct_health_threshold then
		return self.crit_percent or 200
	end
end

function modifier_innate_blitz_strike:GetModifierTotalDamageOutgoing_Percentage(params)
	if not params.target or params.target:IsNull() then return 0 end
	if self.damage_reduction ~= 0 and params.target:GetHealthPercent() < self.reduction_health_threshold then
		return self.damage_reduction
	end
	return 0
end

function modifier_innate_blitz_strike:GetModifierTotalDamageOutgoing_PercentageMastery(params)
	return self:GetModifierTotalDamageOutgoing_Percentage(params)
end

function modifier_innate_blitz_strike:OnAttackLanded(params)
	if not IsServer() then return end
	if params.attacker ~= self.parent or not params.target or params.target:IsNull() then return end
	if params.target:GetTeamNumber() == self.team then return end

	if self.has_stun and not self.parent:HasModifier("modifier_innate_blitz_strike_cooldown") then
		self.parent:AddNewModifier(self.parent, self.ability, "modifier_innate_blitz_strike_cooldown", { duration = 8.0 })

		local targets = FindUnitsInRadius(
			self.team,
			self.parent:GetAbsOrigin(),
			nil,
			self.stun_radius,
			DOTA_UNIT_TARGET_TEAM_ENEMY,
			DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO,
			0,
			FIND_ANY_ORDER,
			false
		)

		for _, target in ipairs(targets) do
			if IsValidEntity(target) and target:IsAlive() then
				target:AddNewModifier(self.parent, self.ability, "modifier_stunned", { duration = self.stun_duration })
				local pfx = ParticleManager:CreateParticle("particles/units/heroes/hero_spirit_breaker/spirit_breaker_greater_bash.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
				ParticleManager:ReleaseParticleIndex(pfx)
			end
		end

		self.parent:EmitSound("Roshan.Bash")
	end
end

--------------------------------------------------------------------------------

modifier_innate_blitz_strike_cooldown = class({})
function modifier_innate_blitz_strike_cooldown:IsHidden() return true end
function modifier_innate_blitz_strike_cooldown:IsDebuff() return true end
function modifier_innate_blitz_strike_cooldown:IsPurgable() return false end
