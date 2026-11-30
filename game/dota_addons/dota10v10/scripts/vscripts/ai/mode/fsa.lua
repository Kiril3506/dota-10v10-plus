local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____mode_2Dattack = require("ai.mode.mode-attack")
local ModeAttack = ____mode_2Dattack.ModeAttack
local ____mode_2Dlaning = require("ai.mode.mode-laning")
local ModeLaning = ____mode_2Dlaning.ModeLaning
local ____mode_2Dpush = require("ai.mode.mode-push")
local ModePush = ____mode_2Dpush.ModePush
local ____mode_2Dretreat = require("ai.mode.mode-retreat")
local ModeRetreat = ____mode_2Dretreat.ModeRetreat
____exports.FSA = __TS__Class()
local FSA = ____exports.FSA
FSA.name = "FSA"
function FSA.prototype.____constructor(self)
    self.ModeList = {}
    local ____self_ModeList_0 = self.ModeList
    ____self_ModeList_0[#____self_ModeList_0 + 1] = __TS__New(ModeLaning)
    local ____self_ModeList_1 = self.ModeList
    ____self_ModeList_1[#____self_ModeList_1 + 1] = __TS__New(ModeAttack)
    local ____self_ModeList_2 = self.ModeList
    ____self_ModeList_2[#____self_ModeList_2 + 1] = __TS__New(ModeRetreat)
    local ____self_ModeList_3 = self.ModeList
    ____self_ModeList_3[#____self_ModeList_3 + 1] = __TS__New(ModePush)
end
function FSA.prototype.GetMode(self, heroAI)
    local currentMode = heroAI.mode
    local maxDesire = 0
    local desireMode
    for ____, mode in ipairs(self.ModeList) do
        local desire = mode:GetDesire(heroAI)
        if desire > maxDesire then
            maxDesire = desire
            desireMode = mode.mode
        end
    end
    if maxDesire >= ____exports.FSA.MODE_SWITCH_THRESHOLD then
        return desireMode
    else
        return currentMode
    end
end
FSA.MODE_SWITCH_THRESHOLD = 0.5
FSA = __TS__DecorateLegacy({reloadable}, FSA)
____exports.FSA = FSA
return ____exports
