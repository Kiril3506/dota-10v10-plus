if not _G.old_GetDedicatedServerKeyV3 then
    _G.old_GetDedicatedServerKeyV3 = GetDedicatedServerKeyV3
    function GetDedicatedServerKeyV3(purpose)
        if IsInToolsMode() then
            local custom_key = LoadKeyValues("scripts/custom_key.txt")
            if custom_key and custom_key["CustomDedicatedKey"] then
                return custom_key["CustomDedicatedKey"]
            end
        end
        return _G.old_GetDedicatedServerKeyV3(purpose)
    end
end

function CreateEffectGold( gold, creep, position )
    local pID = creep:GetCaster():GetPlayerOwnerID()
    local player = PlayerResource:GetPlayer( pID )
    if not position then
        position = creep:GetAbsOrigin()
    else
        position.z = position.z + 100
    end
    EmitSoundOnLocationForPlayer("General.Coins", position, pID)
    
    local particlegold = ParticleManager:CreateParticleForPlayer( "particles/generic_gameplay/lasthit_coins.vpcf", PATTACH_CUSTOMORIGIN, nil, player)
    ParticleManager:SetParticleControl( particlegold, 0, position )
    ParticleManager:SetParticleControl( particlegold, 1, position )

    local value = gold
    local symbol = 10
    local color = Vector(255, 100, 33)
    local lifetime = 2.0
    local digits = string.len(tostring(math.floor(value))) + 1
    local particle = ParticleManager:CreateParticleForPlayer( "particles/msg_fx/msg_gold_2.vpcf", PATTACH_CUSTOMORIGIN, nil, player )
    ParticleManager:SetParticleControl( particle, 0, position )
    ParticleManager:SetParticleControl( particle, 1, Vector( symbol, value, 0) )
    ParticleManager:SetParticleControl( particle, 2, Vector( lifetime, digits, 0) )
    ParticleManager:SetParticleControl( particle, 3, color )
end

function event_entity_drag(_,data)
    -- print("event_entity_drag")
    local unit = EntIndexToHScript(data.ent)
    local new_pos = Vector(data.x, data.y, GetGroundHeight(Vector(data.x, data.y, 0), unit))
    local old_pos = unit:GetAbsOrigin()
    if (new_pos - old_pos):Length2D() > 20 then
        local dir = (new_pos - old_pos):Normalized()
        new_pos = old_pos + dir * 20
        new_pos.z = GetGroundHeight(new_pos, unit)
    end
    -- unit:SetAbsOrigin(GetClearSpaceForUnit(unit, new_pos))
    unit:SetAbsOrigin(new_pos)

    unit:AddNewModifier(unit, nil, "modifier_unit_dragging", {})
end

function event_entity_drag_stop(_,data)
    -- print("event_entity_drag_stop")
    local unit = EntIndexToHScript(data.ent)
    if unit.RemoveModifierByName then
        unit:RemoveModifierByName("modifier_unit_dragging")
    end
end