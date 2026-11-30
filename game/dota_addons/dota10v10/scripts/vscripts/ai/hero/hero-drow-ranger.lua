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
____exports.DrowRangerAIModifier = __TS__Class()
local DrowRangerAIModifier = ____exports.DrowRangerAIModifier
DrowRangerAIModifier.name = "DrowRangerAIModifier"
__TS__ClassExtends(DrowRangerAIModifier, BotBaseAIModifier)
function DrowRangerAIModifier.prototype.UseAbilityEnemy(self)
    local attackRange = self.hero:Script_GetAttackRange()
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "drow_ranger_wave_of_silence") then
        return true
    end
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "drow_ranger_glacier", {target = {range = {lte = attackRange + 200}}}) then
        return true
    end
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "drow_ranger_multishot", {target = {range = {lte = attackRange + 275}}}) then
        return true
    end
    return false
end
function DrowRangerAIModifier.prototype.UseAbilityCreep(self)
    local attackRange = self.hero:Script_GetAttackRange()
    if ActionAbility:CastAbilityOnFindEnemyCreep(self, "drow_ranger_multishot", {target = {range = {lte = attackRange + 275}, count = {gte = 3}}}) then
        return true
    end
    return false
end
DrowRangerAIModifier = __TS__DecorateLegacy(
    {registerModifier(nil, "ai/hero/hero-drow-ranger")},
    DrowRangerAIModifier
)
____exports.DrowRangerAIModifier = DrowRangerAIModifier
return ____exports
