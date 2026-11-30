LinkLuaModifier("modifier_oracle_astral_help", "heroes/hero_oracle/astral_help", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_oracle_astral_help_illusion", "heroes/hero_oracle/astral_help", LUA_MODIFIER_MOTION_NONE)

oracle_astral_help = class({})

function oracle_astral_help:OnSpellStart()
	if not IsServer() then return end
	local caster = self:GetCaster()
	local duration = self:GetSpecialValueFor("duration")
	local outgoing_damage = self:GetSpecialValueFor("outgoing_damage")
	local incoming_damage = self:GetSpecialValueFor("incoming_damage")
	local count = self:GetSpecialValueFor("count")
	local distance = self:GetSpecialValueFor("distance")
	local target = self:GetCursorTarget()
	local illusions = CreateIllusions(
		target,
		target, {
			outgoing_damage = outgoing_damage,
			incoming_damage = incoming_damage,
			duration = duration
		},
		count,
		distance,
		true,
		true
	)
	for _, illusion in pairs(illusions) do
		illusion:AddNewModifier(caster, self, "modifier_oracle_astral_help", {duration = duration, target = target:entindex()})
	end
end

modifier_oracle_astral_help = class({
	IsHidden = function() return true end,
	IsPurgable = function() return false end,
	DeclareFunctions = function() return {
		MODIFIER_PROPERTY_IGNORE_CAST_ANGLE,
		MODIFIER_EVENT_ON_ORDER,
		MODIFIER_PROPERTY_ATTACK_RANGE_BONUS
	} end,
	CheckState = function() return {
		[MODIFIER_STATE_UNTARGETABLE] = true,
		[MODIFIER_STATE_UNSELECTABLE] = true,
		[MODIFIER_STATE_INVULNERABLE] = true,
		[MODIFIER_STATE_NO_HEALTH_BAR] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true
	} end,
	GetModifierIgnoreCastAngle = function() return 1 end,
	GetModifierAttackRangeBonus = function(self) return self.distance end,
	GetStatusEffectName = function() return "particles/status_fx/status_effect_terrorblade_reflection.vpcf" end
})

function modifier_oracle_astral_help:OnCreated(kv)
	self.ability = self:GetAbility()
	self.parent = self:GetParent()

	self:OnRefresh()
	if not IsServer() then return end
	self.target = EntIndexToHScript(kv.target)
	self:StartIntervalThink(FrameTime())
end

function oracle_astral_help:OnUpgrade()
	if not IsServer() then return end
	
	local caster = self:GetCaster()
	local ethereal_distributor = caster:FindAbilityByName("oracle_ethereal_distributor")
	
	if ethereal_distributor then
		ethereal_distributor:SetLevel(self:GetLevel())
	end
end

function modifier_oracle_astral_help:OnIntervalThink()
	if not IsServer() then return end
	self.parent:SetAbsOrigin(self.target:GetAbsOrigin() + self.target:GetForwardVector() * -self.distance)
	self.parent:SetForwardVector(self.target:GetForwardVector())
end

function modifier_oracle_astral_help:OnRefresh()
	self.distance = self.ability:GetSpecialValueFor("distance")
end

function modifier_oracle_astral_help:OnOrder(keys)
	if not IsServer() then return end
	if (keys.unit == self.target) then
		if (keys.order_type == (DOTA_UNIT_ORDER_ATTACK_TARGET)) then
			ExecuteOrderFromTable({
				UnitIndex = self.parent:entindex(),
				OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
				TargetIndex = keys.target:entindex()
			})
		end
	end
end