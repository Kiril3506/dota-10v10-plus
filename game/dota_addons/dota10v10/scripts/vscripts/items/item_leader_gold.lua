LinkLuaModifier( "modifier_item_leader_gold", "items/item_leader_gold.lua", LUA_MODIFIER_MOTION_NONE )

item_leader_gold = class({})
item_leader_gold_radiant = item_leader_gold
item_leader_gold_dire = item_leader_gold

function item_leader_gold:CanUnitPickUp(hUnit)
    if hUnit.isLeader then
        return true
    end
    CustomGameEventManager:Send_ServerToPlayer(PlayerResource:GetPlayer(hUnit:GetPlayerOwnerID()), "SendCustomError", {msg = "#error_leader_pickup"})
    return false
end

function item_leader_gold:OnSpellStart()
    print("item_leader_gold used")
    if self.fow then
        RemoveFOWViewer(self.team, self.fow)
    end
    if self:GetParent():GetTeamNumber() == DOTA_TEAM_GOODGUYS then
        _G.notify_gold_radiant = true
    else
        _G.notify_gold_dire = true
    end
    EmitSoundOnLocationForPlayer("pickupgold", self:GetContainer():GetOrigin(), self:GetCaster():GetPlayerOwnerID())
    CreateEffectGold( self:GetCurrentCharges(), self, self:GetContainer():GetOrigin() )

    local nFXIndex = ParticleManager:CreateParticleForPlayer( "particles/items2_fx/veil_of_discord.vpcf", PATTACH_CUSTOMORIGIN, self:GetContainer(), PlayerResource:GetPlayer(self:GetParent():GetPlayerID()))
    ParticleManager:SetParticleControl( nFXIndex, 0, self:GetContainer():GetOrigin() )
    ParticleManager:SetParticleControl( nFXIndex, 1, Vector( 35, 35, 25 ) )
    ParticleManager:ReleaseParticleIndex( nFXIndex )

    MeepoBossMode.TeamResources[self:GetCaster():GetTeamNumber()]["gold"] = MeepoBossMode.TeamResources[self:GetCaster():GetTeamNumber()]["gold"] + self:GetCurrentCharges()
    CustomNetTables:SetTableValue("teams_resouces", tostring(self:GetCaster():GetTeamNumber()), MeepoBossMode.TeamResources[self:GetCaster():GetTeamNumber()])
    
    UTIL_Remove(self:GetContainer())
    UTIL_Remove(self)
end