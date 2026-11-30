local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerModifier = ____dota_ts_adapter.registerModifier
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____action_2Dability = require("ai.action.action-ability")
local ActionAbility = ____action_2Dability.ActionAbility
local ____bot_2Dbase = require("ai.hero.bot-base")
local BotBaseAIModifier = ____bot_2Dbase.BotBaseAIModifier
____exports.SkeletonAIModifier = __TS__Class()
local SkeletonAIModifier = ____exports.SkeletonAIModifier
SkeletonAIModifier.name = "SkeletonAIModifier"
__TS__ClassExtends(SkeletonAIModifier, BotBaseAIModifier)
function SkeletonAIModifier.prototype.UseAbilityEnemy(self)
    if ActionAbility:CastAbilityOnFindEnemyHero(self, "skeleton_king_hellfire_blast") then
        return true
    end
    return false
end
SkeletonAIModifier = __TS__DecorateLegacy(
    {
        reloadable,
        registerModifier(nil, "ai/hero/hero-skeleton")
    },
    SkeletonAIModifier
)
____exports.SkeletonAIModifier = SkeletonAIModifier
return ____exports
