LinkLuaModifier( "modifier_item_building_destroy", "items/item_building_destroy.lua", LUA_MODIFIER_MOTION_NONE )

item_building_destroy = class({})

function item_building_destroy:CastFilterResultTarget(hTarget)
    if hTarget:IsTower() or hTarget:IsBarracks() or hTarget:GetUnitName() == "dota_fountain" or hTarget:GetUnitName() == "npc_dota_goodguys_fort" or hTarget:GetUnitName() == "npc_dota_badguys_fort" then
        return UF_FAIL_OTHER
    end
    if IsServer() and not hTarget.cost then
        return UF_FAIL_OTHER
    end
    if hTarget:GetUnitName() == "npc_dota_tower_splash" and self:GetCaster():GetTeamNumber() == hTarget:GetTeamNumber() then
        return UF_SUCCESS
    end
    return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BUILDING, DOTA_UNIT_TARGET_FLAG_INVULNERABLE, self:GetCaster():GetTeamNumber())
end

function item_building_destroy:OnSpellStart()
    print("item_building_destroy")
    local target = self:GetCursorTarget()
    local team = self:GetCaster():GetTeamNumber()
    if target.cost then
        for resource, cost in pairs(target.cost) do
            MeepoBossMode.TeamResources[team][resource] = MeepoBossMode.TeamResources[team][resource] + cost
        end
        if target.cost["lotus"] then
            MeepoBossMode.Lotuses_stash[team] = MeepoBossMode.Lotuses_stash[team] + target.cost["lotus"]
        end
    end
    self:GetParent():EmitSound("destroy")
    target:Kill(nil,nil)
    local pcf = ParticleManager:CreateParticle("particles/dire_fx/building_damage__2major.vpcf", PATTACH_POINT_FOLLOW, target)
    Timers:CreateTimer(3,function()
        UTIL_Remove(target)
    end)
    if not IsInToolsMode() then
        self:SpendCharge(0)
    end
end