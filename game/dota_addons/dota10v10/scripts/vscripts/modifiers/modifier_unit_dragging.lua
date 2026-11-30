modifier_unit_dragging = class({})
function modifier_unit_dragging:IsHidden() return true end
function modifier_unit_dragging:IsDebuff() return false end
function modifier_unit_dragging:IsPurgable() return false end
function modifier_unit_dragging:IsPurgeException() return false end
function modifier_unit_dragging:IsStunDebuff() return false end
function modifier_unit_dragging:RemoveOnDeath() return false end
function modifier_unit_dragging:DestroyOnExpire() return false end

function modifier_unit_dragging:OnCreated()
    if not IsServer() then return end
    self:GetParent():EmitSound("impactULT")
    self:GetParent():EmitSound("loop30sec")
    self:GetParent():StartGesture(ACT_DOTA_FLAIL)
end

function modifier_unit_dragging:OnDestroy()
    if not IsServer() then return end
    self:GetParent():StopSound("impactULT")
    self:GetParent():StopSound("loop30sec")
    self:GetParent():FadeGesture(ACT_DOTA_FLAIL)
    FindClearSpaceForUnit(self:GetParent(), self:GetParent():GetAbsOrigin(), true)
end

function modifier_unit_dragging:CheckState()
    return {
        [MODIFIER_STATE_STUNNED] = true,
    }
end

function modifier_unit_dragging:DeclareFunctions()
    return {
        -- MODIFIER_PROPERTY_OVERRIDE_ANIMATION,
        -- MODIFIER_PROPERTY_VISUAL_Z_DELTA
    }
end

function modifier_unit_dragging:GetOverrideAnimation()
    return ACT_DOTA_FLAIL
end

function modifier_unit_dragging:GetVisualZDelta()
    return 150
end

function modifier_unit_dragging:GetEffectName()
    return "particles/units/heroes/hero_windrunner/windrunner_windrun.vpcf"
end

function modifier_unit_dragging:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end
