pcall(require, "heroes/innates/innates_support")
innate_mana_break = class({})
function innate_mana_break:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_mana_break:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_mana_break:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_mana_break", "heroes/innates/mana_break", LUA_MODIFIER_MOTION_NONE)

function innate_mana_break:GetIntrinsicModifierName()
	return "modifier_innate_mana_break"
end

modifier_innate_mana_break = class({})

function modifier_innate_mana_break:IsHidden() return true end
function modifier_innate_mana_break:IsDebuff() return false end
function modifier_innate_mana_break:IsPurgable() return false end
function modifier_innate_mana_break:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

function modifier_innate_mana_break:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PROCATTACK_BONUS_DAMAGE_PHYSICAL,
	}
end

function modifier_innate_mana_break:OnCreated()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()

	self:OnRefresh()
end


function modifier_innate_mana_break:OnRefresh()
	self.mana_to_damage_pct = self.ability:GetLevelSpecialValueFor("mana_to_damage_pct", 1) / 100.0

	if self.ability:HasInnateUpgrade("manabreak_increased_effect") then
		self.pierce_immunity = true
	end

	self.do_restore = self.ability:HasInnateUpgrade("manabreak_restoration")
	self.restoration_pct = self.ability:GetLevelSpecialValueFor("damage_to_healing_pct", 1) / 100.0

	self.use_max_health = self.ability:HasInnateUpgrade("manabreak_uses_health")
	self.health_to_damage_pct = self.ability:GetLevelSpecialValueFor("health_to_damage_pct", 1) / 100.0
end


function modifier_innate_mana_break:GetModifierProcAttack_BonusDamage_Physical(keys)
	if keys.damage_type == DAMAGE_TYPE_PURE then return end
	
	local target = keys.target

	local max_value = self.use_max_health and self.parent:GetMaxHealth() or self.parent:GetMaxMana()
	local multiplier = self.use_max_health and self.health_to_damage_pct or self.mana_to_damage_pct

	local damage = multiplier * max_value
	local mana_to_break = min(damage, target:GetMana())

	if target:IsAlive() and not target:IsMagicImmune() and (self.pierce_immunity or not target:IsDebuffImmune()) and not target:IsBuilding() then
		target:Script_ReduceMana(mana_to_break, nil)

		-- play sounds
		target:EmitSound("Hero_Antimage.ManaBreak")
	
		-- do particle effects
		local particle = ParticleManager:CreateParticle("particles/econ/items/antimage/antimage_weapon_basher_ti5/am_manaburn_basher_ti_5.vpcf", PATTACH_ABSORIGIN, target)
		ParticleManager:SetParticleControl(particle, 0, target:GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(particle)

		if self.do_restore then
			local restoration_value = damage * self.restoration_pct
			self.parent:GiveMana(restoration_value)
			self.parent:Heal(restoration_value, self.ability)
		end

		return damage
	end

	return 0
end
