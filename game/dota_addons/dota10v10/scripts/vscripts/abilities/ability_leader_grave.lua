LinkLuaModifier( "modifier_ability_leader_grave", "abilities/ability_leader_grave.lua", LUA_MODIFIER_MOTION_NONE )

ability_leader_grave = class({})

function ability_leader_grave:Spawn()
    if not IsServer() then return end
    if not IsInToolsMode() then return end
    self:SetLevel(1)
end

-- function ability_leader_grave:GetCooldown()
--     return 150
-- end

function ability_leader_grave:OnSpellStart()
	self:GetCursorTarget():AddNewModifier(self:GetCaster(), self, "modifier_ability_leader_grave", {duration = self:GetSpecialValueFor("duration")})
end

modifier_ability_leader_grave = class({})
function modifier_ability_leader_grave:IsHidden() return false end
function modifier_ability_leader_grave:IsDebuff() return false end
function modifier_ability_leader_grave:IsPurgable() return false end
function modifier_ability_leader_grave:IsPurgeException() return false end
function modifier_ability_leader_grave:IsStunDebuff() return false end
function modifier_ability_leader_grave:RemoveOnDeath() return true end
function modifier_ability_leader_grave:DestroyOnExpire() return true end

function modifier_ability_leader_grave:GetTexture()
    return "dazzle_shallow_grave"
end

function modifier_ability_leader_grave:OnCreated()
    if not IsServer() then return end
	EmitSoundOn( "Hero_Dazzle.Shallow_Grave", self:GetParent() )
end

function modifier_ability_leader_grave:OnDeath()
    if not IsServer() then return end
	StopSoundOn( "Hero_Dazzle.Shallow_Grave", self:GetParent() )
end

function modifier_ability_leader_grave:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MIN_HEALTH,
	}
end
function modifier_ability_leader_grave:GetMinHealth()
	return 1
end

function modifier_ability_leader_grave:GetEffectName()
	return "particles/units/heroes/hero_dazzle/dazzle_shallow_grave.vpcf"
end

function modifier_ability_leader_grave:GetEffectAttachType()
	return PATTACH_ABSORIGIN_FOLLOW
end