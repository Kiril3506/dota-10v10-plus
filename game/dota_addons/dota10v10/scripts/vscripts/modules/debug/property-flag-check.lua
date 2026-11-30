local ____lualib = require("lualib_bundle")
local __TS__StringIncludes = ____lualib.__TS__StringIncludes
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__ArrayFind = ____lualib.__TS__ArrayFind
local ____exports = {}
local ____property_controller = require("modules.property.property_controller")
local PropertyController = ____property_controller.PropertyController
local TAG = "[flag-check]"
local PROPERTY_LEVEL = 8
local FAST_BASE_SPEED = 1000
local SLOW_CANDIDATES = {{"item_skadi", "modifier_item_skadi_slow"}, {"item_diffusal_blade", "modifier_item_diffusal_blade_slow"}, {"item_orchid", "modifier_item_ethereal_blade_slow"}}
local function out(self, line)
    print((TAG .. " ") .. line)
end
local function verdict(self, ok, text)
    out(nil, ((ok and "PASS" or "FAIL") .. " ") .. text)
end
local function propertyModifiers(self, hero, name)
    return table.concat(
        __TS__ArrayFilter(
            __TS__ArrayMap(
                hero:FindAllModifiers(),
                function(____, modifier) return modifier:GetName() end
            ),
            function(____, modifierName) return __TS__StringIncludes(modifierName, name) end
        ),
        ","
    )
end
local function removeProperty(self, hero, name)
    hero:RemoveModifierByName("property_" .. name)
    hero:RemoveModifierByName("modifier_player_property_" .. name)
end
local function applyProperty(self, hero, name)
    PropertyController:LevelupHeroProperty(hero, {name = "property_" .. name, level = PROPERTY_LEVEL})
end
local function checkMovespeedLimit(self, hero)
    local name = "ignore_movespeed_limit"
    local baseSpeed = hero:GetBaseMoveSpeed()
    removeProperty(nil, hero, name)
    hero:SetBaseMoveSpeed(FAST_BASE_SPEED)
    local capped = hero:GetIdealSpeed()
    applyProperty(nil, hero, name)
    local uncapped = hero:GetIdealSpeed()
    out(
        nil,
        ((((("movespeed capped=" .. tostring(capped)) .. " with property=") .. tostring(uncapped)) .. " modifiers=[") .. propertyModifiers(nil, hero, name)) .. "]"
    )
    verdict(nil, uncapped > capped, "ignore movespeed limit lifts the cap")
    verdict(nil, uncapped >= FAST_BASE_SPEED, "ignore movespeed limit reaches base speed")
    removeProperty(nil, hero, name)
    hero:SetBaseMoveSpeed(baseSpeed)
end
local function applySlow(self, hero, enemy)
    for ____, ____value in ipairs(SLOW_CANDIDATES) do
        local itemName = ____value[1]
        local modifierName = ____value[2]
        local item = CreateItem(
            itemName,
            enemy:GetPlayerOwner(),
            enemy
        )
        hero:AddNewModifier(enemy, item, modifierName, {duration = 5})
        if hero:HasModifier(modifierName) and hero:GetIdealSpeed() < hero:GetIdealSpeedNoSlows() then
            return modifierName
        end
        hero:RemoveModifierByName(modifierName)
    end
    return nil
end
local function checkSlowImmune(self, hero, enemy)
    local name = "slow_immune"
    removeProperty(nil, hero, name)
    local slowName = applySlow(nil, hero, enemy)
    if not slowName then
        verdict(nil, false, "no slow candidate slowed the hero")
        return
    end
    local slowed = hero:GetIdealSpeed()
    local unslowed = hero:GetIdealSpeedNoSlows()
    applyProperty(nil, hero, name)
    local immune = hero:GetIdealSpeed()
    out(
        nil,
        ((((((((("slow " .. slowName) .. " slowed=") .. tostring(slowed)) .. " no-slow=") .. tostring(unslowed)) .. " with property=") .. tostring(immune)) .. " modifiers=[") .. propertyModifiers(nil, hero, name)) .. "]"
    )
    verdict(nil, slowed < unslowed, "slow applies without the property")
    verdict(nil, immune == unslowed, "slow immune property ignores the slow")
    hero:RemoveModifierByName(slowName)
    removeProperty(nil, hero, name)
end
local player = PlayerResource:GetSelectedHeroEntity(0)
local ____player_0
if player then
    ____player_0 = __TS__ArrayFind(
        HeroList:GetAllHeroes(),
        function(____, hero) return hero:GetTeam() ~= player:GetTeam() and hero:IsRealHero() end
    )
else
    ____player_0 = nil
end
local enemy = ____player_0
if not player or not enemy then
    out(nil, "FAIL player or enemy hero missing")
else
    out(
        nil,
        "enablePlayerAttribute=" .. tostring(GameRules.Option.enablePlayerAttribute)
    )
    checkMovespeedLimit(nil, player)
    checkSlowImmune(nil, player, enemy)
    out(nil, "done")
end
return ____exports
