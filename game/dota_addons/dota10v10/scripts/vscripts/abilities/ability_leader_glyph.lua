LinkLuaModifier( "modifier_ability_leader_glyph", "abilities/ability_leader_glyph.lua", LUA_MODIFIER_MOTION_NONE )

ability_leader_glyph = class({})

function ability_leader_glyph:Spawn()
    if not IsServer() then return end
    if not IsInToolsMode() then return end
    self:SetLevel(1)
end

-- function ability_leader_glyph:GetCooldown(iLevel)
--     return 300
-- end

function ability_leader_glyph:OnSpellStart()
	local mod = self:GetCursorTarget():AddNewModifier(self:GetCursorTarget(), self, "modifier_fountain_glyph", {duration = self:GetSpecialValueFor("duration")})
    local pcf = ParticleManager:CreateParticle("particles/items_fx/glyph.vpcf", PATTACH_ABSORIGIN, self:GetCaster())
    ParticleManager:SetParticleControl(pcf, 1, Vector(140,0,0))
    mod:AddParticle(pcf, false, false, -1, false, false)
end
