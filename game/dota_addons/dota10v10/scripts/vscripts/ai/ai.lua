local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local ____specs = require("ai.ability.specs.index")
local registerAbilitySpecs = ____specs.registerAbilitySpecs
local ____bot_2Dbase = require("ai.hero.bot-base")
local BotBaseAIModifier = ____bot_2Dbase.BotBaseAIModifier
local ____specs = require("ai.item.specs.index")
local registerItemSpecs = ____specs.registerItemSpecs
local ____hero_2Dtinker = require("ai.hero.hero-tinker")
local tinker_ai_modifier = ____hero_2Dtinker.tinker_ai_modifier
____exports.AI = __TS__Class()
local AI = ____exports.AI
AI.name = "AI"
function AI.prototype.____constructor(self)
    registerAbilitySpecs(nil)
    registerItemSpecs(nil)
end
function AI.prototype.EnableAI(self, hero)
    self:appleAIModifier(
        hero,
        self:getModifierName(hero)
    )
end
function AI.prototype.getModifierName(self, hero)
    if hero:GetUnitName() == "npc_dota_hero_tinker" then
        return tinker_ai_modifier.name
    end
    return BotBaseAIModifier.name
end
function AI.prototype.appleAIModifier(self, hero, modifierName)
    if hero:HasModifier(modifierName) then
        hero:RemoveModifierByName(modifierName)
    end
    hero:AddNewModifier(hero, nil, modifierName, {})
end
return ____exports
