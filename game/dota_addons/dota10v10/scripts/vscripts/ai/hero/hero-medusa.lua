local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerModifier = ____dota_ts_adapter.registerModifier
local ____action_2Dability = require("ai.action.action-ability")
local ActionAbility = ____action_2Dability.ActionAbility
local ____bot_2Dbase = require("ai.hero.bot-base")
local BotBaseAIModifier = ____bot_2Dbase.BotBaseAIModifier
____exports.MedusaAIModifier = __TS__Class()
local MedusaAIModifier = ____exports.MedusaAIModifier
MedusaAIModifier.name = "MedusaAIModifier"
__TS__ClassExtends(MedusaAIModifier, BotBaseAIModifier)
function MedusaAIModifier.prototype.UseAbilityEnemy(self)
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "medusa_mystic_snake") then
        return true
    end
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "medusa_gorgon_grasp") then
        return true
    end
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "medusa_stone_gaze", {target = {count = {gte = 2}}}) then
        return true
    end
    return false
end
function MedusaAIModifier.prototype.UseAbilityCreep(self)
    if ActionAbility:CastAbilityOnFindEnemyCreep(self, "medusa_mystic_snake", {target = {count = {gte = 2}}}) then
        return true
    end
    if ActionAbility:CastAbilityOnFindEnemyCreep(self, "medusa_gorgon_grasp", {target = {count = {gte = 2}}}) then
        return true
    end
    return false
end
MedusaAIModifier = __TS__DecorateLegacy(
    {registerModifier(nil, "ai/hero/hero-medusa")},
    MedusaAIModifier
)
____exports.MedusaAIModifier = MedusaAIModifier
return ____exports
