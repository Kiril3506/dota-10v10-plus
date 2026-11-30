modifier_invoker_deafening_blast_lua = class({})

function modifier_invoker_deafening_blast_lua:IsHidden() return false end
function modifier_invoker_deafening_blast_lua:IsDebuff() return true end
function modifier_invoker_deafening_blast_lua:IsPurgable() return true end

function modifier_invoker_deafening_blast_lua:OnCreated(kv)
	if IsServer() then
		self.damage = self:GetAbility():GetOrbSpecialValueFor("damage", "e")
		self.knockback_duration = self:GetAbility():GetOrbSpecialValueFor("knockback_duration", "q")
		self.stun_duration = self:GetAbility():GetOrbSpecialValueFor("stun_duration", "w")
	else
		self.damage = kv.damage or 0
		self.knockback_duration = kv.knockback_duration or 0
		self.stun_duration = kv.stun_duration or 0
	end
end

function modifier_invoker_deafening_blast_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
	}
end

function modifier_invoker_deafening_blast_lua:GetOverrideAnimation()
	return ACT_DOTA_FLAIL
end

function modifier_invoker_deafening_blast_lua:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
	}
end
