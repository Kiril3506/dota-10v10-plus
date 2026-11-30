LinkLuaModifier( "modifier_ability_leader_ward_destroy", "abilities/ability_leader_ward_destroy.lua", LUA_MODIFIER_MOTION_NONE )

ability_leader_ward_destroy = class({})

function ability_leader_ward_destroy:Spawn()
    if not IsServer() then return end
    if not IsInToolsMode() then return end
    self:SetLevel(1)
end

function ability_leader_ward_destroy:GetAOERadius()
    return self:GetSpecialValueFor("radius")
end

-- function ability_leader_ward_destroy:GetCooldown()
--     return 30
-- end

function ability_leader_ward_destroy:OnSpellStart()
    local radius = self:GetAOERadius()
    AddFOWViewer(self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), radius, 5, false)
	local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCursorPosition(), nil, radius, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_OTHER, DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES, FIND_ANY_ORDER, false)
    for _,unit in pairs(units) do
        print(unit:GetName())
        unit:AddNewModifier(self:GetCaster(), self, "modifier_truesight", {duration = 5})
        if unit:IsWard() then
            unit:Kill(nil,nil)
        end
    end
    local pcf = ParticleManager:CreateParticle("particles/items4_fx/seer_stone.vpcf", PATTACH_WORLDORIGIN, nil)
    ParticleManager:SetParticleControl(pcf, 0, self:GetCursorPosition())
    ParticleManager:SetParticleControl(pcf, 1, Vector(radius,radius,radius))
    ParticleManager:SetParticleControl(pcf, 2, Vector(radius,radius,radius))
    -- ParticleManager:DestroyParticle(pcf, false)
    Timers:CreateTimer(5,function()
        ParticleManager:DestroyParticle(pcf, true)
        ParticleManager:ReleaseParticleIndex(pcf)
    end)
    EmitSoundOnLocationForAllies(self:GetCursorPosition(), "Item.SeerStone", self:GetCaster())
end
