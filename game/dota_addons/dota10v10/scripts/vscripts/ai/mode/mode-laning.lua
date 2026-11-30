local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local ____exports = {}
local ____mode_2Dbase = require("ai.mode.mode-base")
local ModeBase = ____mode_2Dbase.ModeBase
local ____mode_2Denum = require("ai.mode.mode-enum")
local ModeEnum = ____mode_2Denum.ModeEnum
____exports.ModeLaning = __TS__Class()
local ModeLaning = ____exports.ModeLaning
ModeLaning.name = "ModeLaning"
__TS__ClassExtends(ModeLaning, ModeBase)
function ModeLaning.prototype.____constructor(self, ...)
    ModeBase.prototype.____constructor(self, ...)
    self.mode = ModeEnum.LANING
end
function ModeLaning.prototype.GetDesire(self, heroAI)
    local desire = 0
    if heroAI:GetHero():GetLevel() < heroAI.PushLevel then
        desire = desire + 0.55
    else
    end
    local ____opt_0 = GameRules.AI.BotTeam
    if ____opt_0 and ____opt_0:isAfterPhaseStart() then
        desire = desire * 0.08
        desire = math.min(desire, 0.08)
    end
    desire = math.min(desire, 0.7)
    desire = math.max(desire, 0)
    return desire
end
return ____exports
