pcall(require, "heroes/innates/innates_support")
innate_cascading_arcana = class({})
function innate_cascading_arcana:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_cascading_arcana:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_cascading_arcana:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_cascading_arcana", "heroes/innates/cascading_arcana", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_cascading_arcana_debuff", "heroes/innates/cascading_arcana", LUA_MODIFIER_MOTION_NONE)

function innate_cascading_arcana:GetIntrinsicModifierName()
	return "modifier_innate_cascading_arcana"
end

--------------------------------------------------------------------------------

modifier_innate_cascading_arcana = class({})

function modifier_innate_cascading_arcana:IsHidden() return true end
function modifier_innate_cascading_arcana:IsDebuff() return false end
function modifier_innate_cascading_arcana:IsPurgable() return false end
function modifier_innate_cascading_arcana:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_cascading_arcana:OnCreated()
	self.caster = self:GetParent()
	self.ability = self:GetAbility()
end

function modifier_innate_cascading_arcana:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE
	}
end

function modifier_innate_cascading_arcana:OnTakeDamage(params)
	if not IsServer() then return end
	if not self.caster or self.caster:IsNull() or not self.ability or self.ability:IsNull() then return end
	if params.attacker ~= self.caster or not params.unit or params.unit:IsNull() then return end
	if params.unit:GetTeamNumber() == self.caster:GetTeamNumber() then return end

	-- Check that damage is from ability/spell
	if not params.inflictor then return end

	local debuff = params.unit:FindModifierByNameAndCaster("modifier_innate_cascading_arcana_debuff", self.caster)
	if not debuff or debuff:IsNull() then
		debuff = params.unit:AddNewModifier(self.caster, self.ability, "modifier_innate_cascading_arcana_debuff", { duration = 12.0 })
	end

	if debuff and not debuff:IsNull() then
		debuff:IncrementStackCount()
		debuff:SetDuration(12.0, true)

		-- Contagion upgrade: spread to nearby enemies
		if self.ability:HasInnateUpgrade("ca_shared_stacks") then
			local nearby = FindUnitsInRadius(
				self.caster:GetTeamNumber(),
				params.unit:GetAbsOrigin(),
				nil,
				600,
				DOTA_UNIT_TARGET_TEAM_ENEMY,
				DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
				0,
				FIND_ANY_ORDER,
				false
			)
			for _, enemy in ipairs(nearby) do
				if enemy ~= params.unit and IsValidEntity(enemy) and enemy:IsAlive() then
					local other_debuff = enemy:FindModifierByNameAndCaster("modifier_innate_cascading_arcana_debuff", self.caster)
					if not other_debuff or other_debuff:IsNull() then
						other_debuff = enemy:AddNewModifier(self.caster, self.ability, "modifier_innate_cascading_arcana_debuff", { duration = 12.0 })
					end
					if other_debuff and not other_debuff:IsNull() and other_debuff:GetStackCount() < debuff:GetStackCount() then
						other_debuff:IncrementStackCount()
						other_debuff:SetDuration(12.0, true)
					end
				end
			end
		end
	end
end

--------------------------------------------------------------------------------

modifier_innate_cascading_arcana_debuff = class({})

function modifier_innate_cascading_arcana_debuff:IsHidden() return self:GetStackCount() <= 0 end
function modifier_innate_cascading_arcana_debuff:IsDebuff() return true end
function modifier_innate_cascading_arcana_debuff:IsPurgable() return false end
function modifier_innate_cascading_arcana_debuff:GetTexture() return "innates/innate_cascading_arcana" end

function modifier_innate_cascading_arcana_debuff:OnCreated(keys)
	self.parent = self:GetParent()
	self.caster = self:GetCaster()
	self:OnRefresh()
end

function modifier_innate_cascading_arcana_debuff:OnRefresh()
	local ability = self:GetAbility()
	if not ability then return end

	self.reduction_stack = ability:GetSpecialValueFor("reduction_stack") or 1.0
	if not self.reduction_stack or self.reduction_stack == 0 then self.reduction_stack = 1.0 end
	self.reduction_max = ability:GetSpecialValueFor("reduction_max") or 160

	if ability:HasInnateUpgrade("ca_increased_effect") then
		self.reduction_max = ability:GetSpecialValueFor("reduction_max_upgrade") or 300
	end

	self.armor_reduction_stack = 0
	self.armor_reduction_max = 0
	if ability:HasInnateUpgrade("ca_reduces_armor") then
		self.armor_reduction_stack = ability:GetSpecialValueFor("armor_reduction_stack") or 0.7
		self.armor_reduction_max = ability:GetSpecialValueFor("armor_reduction_max") or 120
	end
end

function modifier_innate_cascading_arcana_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_PROPERTY_TOOLTIP
	}
end

function modifier_innate_cascading_arcana_debuff:OnTooltip()
	return math.min(self.reduction_max or 160, (self.reduction_stack or 1.0) * self:GetStackCount())
end

function modifier_innate_cascading_arcana_debuff:GetModifierMagicalResistanceBonus()
	local total = (self.reduction_stack or 1.0) * self:GetStackCount()
	return -math.min(self.reduction_max or 160, total)
end

function modifier_innate_cascading_arcana_debuff:GetModifierPhysicalArmorBonus()
	if not self.armor_reduction_stack or self.armor_reduction_stack <= 0 then return 0 end
	local total = self.armor_reduction_stack * self:GetStackCount()
	return -math.min(self.armor_reduction_max or 120, total)
end
