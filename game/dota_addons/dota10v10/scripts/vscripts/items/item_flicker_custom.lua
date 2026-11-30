LinkLuaModifier("modifier_item_flicker_custom", "items/item_flicker_custom", LUA_MODIFIER_MOTION_NONE)

item_flicker_custom = class({})

function item_flicker_custom:OnSpellStart()
	if not IsServer() then return end
	local point = self:GetCaster():GetAbsOrigin()
	local range = self:GetSpecialValueFor("range")
	local min_range = self:GetSpecialValueFor("min_range")
	self:GetCaster():Stop()
    local new_position = point + RandomVector(range)
    local direction = new_position - point
    direction.z = 0

	local effect_cast_a = ParticleManager:CreateParticle( "particles/items_fx/blink_dagger_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast_a, 0, point )
	ParticleManager:SetParticleControlForward( effect_cast_a, 0, direction:Normalized() )
	ParticleManager:ReleaseParticleIndex( effect_cast_a )
	EmitSoundOnLocationWithCaster( point, "DOTA_Item.BlinkDagger.Activate", self:GetCaster() )

    self:GetCaster():SetAbsOrigin(new_position)
	FindClearSpaceForUnit( self:GetCaster(), new_position, true )

	local effect_cast_b = ParticleManager:CreateParticle( "particles/items_fx/blink_dagger_end.vpcf", PATTACH_ABSORIGIN, self:GetCaster() )
	ParticleManager:SetParticleControl( effect_cast_b, 0, self:GetCaster():GetOrigin() )
	ParticleManager:SetParticleControlForward( effect_cast_b, 0, direction:Normalized() )
	ParticleManager:ReleaseParticleIndex( effect_cast_b )
	EmitSoundOnLocationWithCaster( self:GetCaster():GetOrigin(), "DOTA_Item.BlinkDagger.Activate", self:GetCaster() )
end

function item_flicker_custom:GetIntrinsicModifierName()
	return "modifier_item_flicker_custom"
end

modifier_item_flicker_custom = class({})
function modifier_item_flicker_custom:IsHidden() return true end
function modifier_item_flicker_custom:IsPurgable() return false end
function modifier_item_flicker_custom:IsPurgeException() return false end
function modifier_item_flicker_custom:DeclareFunctions()
	return 
    {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_CONSTANT
	}
end
function modifier_item_flicker_custom:GetModifierMoveSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_movement_speed") 
end