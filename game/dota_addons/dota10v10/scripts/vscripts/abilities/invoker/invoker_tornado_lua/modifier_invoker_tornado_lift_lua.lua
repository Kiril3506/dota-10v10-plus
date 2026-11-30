modifier_invoker_tornado_lift_lua = class({})
function modifier_invoker_tornado_lift_lua:IsHidden() return false end
function modifier_invoker_tornado_lift_lua:IsDebuff() return true end
function modifier_invoker_tornado_lift_lua:IsPurgable() return false end
function modifier_invoker_tornado_lift_lua:IsStunDebuff() return false end
function modifier_invoker_tornado_lift_lua:GetEffectName()
    return "particles/units/heroes/hero_invoker/invoker_tornado_child.vpcf"
end
function modifier_invoker_tornado_lift_lua:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_invoker_tornado_lift_lua:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
        [MODIFIER_STATE_INVULNERABLE] = true,
        [MODIFIER_STATE_NO_UNIT_COLLISION] = true,
        [MODIFIER_STATE_FLYING_FOR_PATHING_PURPOSES_ONLY] = true,
        [MODIFIER_STATE_ROOTED] = true,
        [MODIFIER_STATE_OUT_OF_GAME] = true,
    }
end

if IsServer() then
    function modifier_invoker_tornado_lift_lua:OnCreated()
        self:StartIntervalThink(FrameTime())
        self.lift_height = 400
        self.start_pos = self:GetParent():GetAbsOrigin()
        self.speed_mult = 2.016 
    end

    function modifier_invoker_tornado_lift_lua:OnIntervalThink()
        if not self:GetParent():IsNull() then
            local t = (self:GetDuration() - self:GetRemainingTime()) / self:GetDuration()
            local t_shape = math.pow(math.sin(math.pi * t), 0.7)
            local height = self.lift_height * t_shape
            local pos = self.start_pos + Vector(0, 0, height)
            self:GetParent():SetAbsOrigin(pos)
            local angle = 720 * self.speed_mult * t
            self:GetParent():SetAngles(0, angle, 0)
        end
    end

    function modifier_invoker_tornado_lift_lua:OnDestroy()
        if not self:GetParent():IsNull() then
            self:GetParent():SetAngles(0, 0, 0)
            self:GetParent():RemoveNoDraw()
            FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
        end
    end
end
