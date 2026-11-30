pcall(require, "heroes/innates/innates_support")
innate_overwhelming_presence = class({})
function innate_overwhelming_presence:HasInnateUpgrade(upgrade_name)
    return self._innate_upgrades and self._innate_upgrades[upgrade_name] == true or false
end

function innate_overwhelming_presence:AddInnateUpgrade(upgrade_name)
    self._innate_upgrades = self._innate_upgrades or {}
    self._innate_upgrades[upgrade_name] = true
end

function innate_overwhelming_presence:HasUpgrade(upgrade_name)
    return self:HasInnateUpgrade(upgrade_name)
end


LinkLuaModifier("modifier_innate_overwhelming_presence", "heroes/innates/overwhelming_presence", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_innate_overwhelming_presence_aura", "heroes/innates/overwhelming_presence", LUA_MODIFIER_MOTION_NONE)

function innate_overwhelming_presence:GetIntrinsicModifierName()
	return "modifier_innate_overwhelming_presence"
end

modifier_innate_overwhelming_presence = class({})

function modifier_innate_overwhelming_presence:IsHidden() return true end
function modifier_innate_overwhelming_presence:IsDebuff() return false end
function modifier_innate_overwhelming_presence:IsPurgable() return false end
function modifier_innate_overwhelming_presence:GetAttributes() return MODIFIER_ATTRIBUTE_PERMANENT + MODIFIER_ATTRIBUTE_IGNORE_INVULNERABLE end

-- Aura Properties
function modifier_innate_overwhelming_presence:IsAura() return true end
function modifier_innate_overwhelming_presence:GetAuraRadius() return self.aura_radius or 300 end
function modifier_innate_overwhelming_presence:GetAuraSearchTeam() return DOTA_UNIT_TARGET_TEAM_ENEMY end
function modifier_innate_overwhelming_presence:GetAuraSearchType() return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC end
function modifier_innate_overwhelming_presence:GetAuraSearchFlags() return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES end
function modifier_innate_overwhelming_presence:GetModifierAura() return "modifier_innate_overwhelming_presence_aura" end


function modifier_innate_overwhelming_presence:OnCreated()
	self.parent = self:GetParent()
	self.ability = self:GetAbility()
	if not IsValidEntity(self.ability) then return end

	self.aura_radius = self.ability:GetSpecialValueFor("aura_radius")

	if not IsServer() then return end
	
	local player = PlayerResource:GetPlayer(self.parent:GetPlayerOwnerID())
	if not IsValidEntity(player) then return end

	self.ring_particle = ParticleManager:CreateParticleForPlayer("particles/custom/innates/overwhelming_presence_radius_indicator.vpcf", PATTACH_ABSORIGIN_FOLLOW, self.parent, player)
	ParticleManager:SetParticleControl(self.ring_particle , 0, self.parent:GetAbsOrigin())

	self:OnRefresh()

	self:AddParticle(self.ring_particle , true, false, 1, false, false)
end


function modifier_innate_overwhelming_presence:OnRefresh()
	if not IsServer() then return end

	-- update radius on refresh
	if self.ring_particle and IsValidEntity(self.ability) then
		self.aura_radius = self.ability:GetSpecialValueFor("aura_radius")

		if self.ability:HasInnateUpgrade("op_extended_radius") then
			self.aura_radius = self.aura_radius + self.ability:GetSpecialValueFor("aura_radius_bonus")
		end

		ParticleManager:SetParticleControl(self.ring_particle , 1, Vector(self.aura_radius, 0, 0))
	end

	if self.ability:HasInnateUpgrade("op_aoe_pull") then
		self.pull_radius = self.ability:GetSpecialValueFor("pull_radius")
		self.pull_speed = self.ability:GetSpecialValueFor("pull_speed") / 30

		self:StartIntervalThink(0)
	end
end


function modifier_innate_overwhelming_presence:OnIntervalThink()
	if not IsValidEntity(self.parent) or not self.parent:IsAlive() then return end
	
	local current_pos = self.parent:GetAbsOrigin()

	local entities = FindUnitsInRadius(
		self.parent:GetTeam(), 
		current_pos, 
		nil, 
		self.pull_radius, 
		DOTA_UNIT_TARGET_TEAM_ENEMY, 
		DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, 
		DOTA_UNIT_TARGET_FLAG_NONE, 
		FIND_ANY_ORDER, 
		false
	)

	for _, entity in pairs(entities or {}) do
		if IsValidEntity(entity) then
			local entity_pos = entity:GetAbsOrigin()
			local difference = current_pos - entity_pos
			if difference:Length2D() >= 200 then
				local direction = difference:Normalized()

				entity:SetAbsOrigin(entity_pos + direction * self.pull_speed)
			end
		end
	end

	ResolveNPCPositions(current_pos, self.pull_radius)
end



modifier_innate_overwhelming_presence_aura = class({})

function modifier_innate_overwhelming_presence:IsDebuff() return false end
function modifier_innate_overwhelming_presence:IsPurgable() return false end
function modifier_innate_overwhelming_presence:GetAttributes() return MODIFIER_ATTRIBUTE_MULTIPLE end


function modifier_innate_overwhelming_presence_aura:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE,
		MODIFIER_PROPERTY_HEAL_AMPLIFY_PERCENTAGE_TARGET, -- GetModifierHealAmplify_PercentageTarget
		MODIFIER_PROPERTY_HP_REGEN_AMPLIFY_PERCENTAGE, -- GetModifierHPRegenAmplify_Percentage
		MODIFIER_PROPERTY_LIFESTEAL_AMPLIFY_PERCENTAGE, -- GetModifierLifestealRegenAmplify_Percentage
		MODIFIER_PROPERTY_SPELL_LIFESTEAL_AMPLIFY_PERCENTAGE, -- GetModifierSpellLifestealRegenAmplify_Percentage
	}
end


function modifier_innate_overwhelming_presence_aura:OnCreated()
	local ability = self:GetAbility()
	if (not ability) or ability:IsNull() then return end

	self.damage_amp = ability:GetSpecialValueFor("damage_amp")
	self.healing_reduction = ability:GetSpecialValueFor("healing_reduction")

	if ability:HasInnateUpgrade("op_increased_effect") then
		self.damage_amp = self.damage_amp + ability:GetSpecialValueFor("damage_amp_bonus")
		self.healing_reduction = self.healing_reduction + ability:GetSpecialValueFor("healing_reduction_bonus")
	end
end


function modifier_innate_overwhelming_presence_aura:GetModifierIncomingDamage_Percentage()
    return self.damage_amp
end


function modifier_innate_overwhelming_presence_aura:GetModifierHealAmplify_PercentageTarget()
	return -self.healing_reduction
end


function modifier_innate_overwhelming_presence_aura:GetModifierHPRegenAmplify_Percentage()
	return -self.healing_reduction
end


function modifier_innate_overwhelming_presence_aura:GetModifierLifestealRegenAmplify_Percentage()
	return -self.healing_reduction
end


function modifier_innate_overwhelming_presence_aura:GetModifierSpellLifestealRegenAmplify_Percentage()
	return -self.healing_reduction
end


function modifier_innate_overwhelming_presence_aura:GetEffectName()
	return "particles/creature/overwhelming_presence_aura_debuff.vpcf"
end


function modifier_innate_overwhelming_presence_aura:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end
