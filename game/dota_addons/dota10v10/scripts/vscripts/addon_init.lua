pcall(function() require('utils/functions_client') end)

LinkLuaModifier("modifier_generic_knockback_lua", "modifiers/modifier_generic_knockback_lua", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_generic_arc_lua", "modifiers/modifier_generic_arc_lua", LUA_MODIFIER_MOTION_BOTH)
LinkLuaModifier("modifier_generic_ring_lua", "modifiers/modifier_generic_ring_lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_leader_disabled", "modifiers/modifier_leader_disabled", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_building_create", "modifiers/modifier_building_create", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_unit_dragging", "modifiers/modifier_unit_dragging", LUA_MODIFIER_MOTION_NONE )


LinkLuaModifier( "modifier_ability_leader_drag_cooldown", "abilities/ability_leader_drag.lua", LUA_MODIFIER_MOTION_NONE )
LinkLuaModifier("modifier_birzha_high_five", "modifiers/modifier_birzha_high_five", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_birzha_high_five_thinker", "modifiers/modifier_birzha_high_five", LUA_MODIFIER_MOTION_NONE)

SendToConsole("r_farz 25000")
Convars:SetInt("r_farz", 25000)
SendToConsole("dota_fog_offset 5000")
Convars:SetInt("dota_fog_offset", 5000)

if IsServer() then
    return
end

-- local t = {}
-- local ent = Entities:First()
-- while ent do
--     if ent.GetModelName and ent:GetModelName() == "models/props_gameplay/gold_bag.vmdl" then
--         print("fdafds")
--         FireEntityIOInputString(ent:GetEntityHandle(), "SetScale", tostring(0.01))
--     end
--     ent = Entities:Next(ent)
-- end

-- for k,v in pairs(t) do
--     print(k, v)
-- end
ListenToGameEvent("event_toggle_alt_cast", function(event)
    local ability = EntIndexToHScript(event.ent_index)
    if ability then
        ability.alt_casted = event.is_alted == 1
    end
end,nil)