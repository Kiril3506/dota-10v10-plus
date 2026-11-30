modifier_invoker_deafening_blast_lua_knockback = class({})

function modifier_invoker_deafening_blast_lua_knockback:IsHidden() return false end
function modifier_invoker_deafening_blast_lua_knockback:IsDebuff() return true end
function modifier_invoker_deafening_blast_lua_knockback:IsPurgable() return true end

function modifier_invoker_deafening_blast_lua_knockback:OnCreated(kv)
	if not IsServer() then return end
	self.direction = Vector(kv.direction_x, kv.direction_y, 0)
	self.speed = 100 -- Можно вынести в спец. значение
	self:StartIntervalThink(FrameTime())
end

function modifier_invoker_deafening_blast_lua_knockback:OnIntervalThink()
	if not IsServer() then return end
	local parent = self:GetParent()
	parent:SetOrigin(parent:GetOrigin() + self.direction * self.speed * FrameTime())
end

function modifier_invoker_deafening_blast_lua_knockback:OnDestroy()
	if not IsServer() then return end
	self:GetParent():InterruptMotionControllers(true)
end

function modifier_invoker_deafening_blast_lua_knockback:CheckState()
	return {
		[MODIFIER_STATE_STUNNED] = true,
		[MODIFIER_STATE_NO_UNIT_COLLISION] = true,
	}
end
