local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__New = ____lualib.__TS__New
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local ____ability_2Dlottery = require("modules.lottery.ability.ability-lottery")
local AbilityLottery = ____ability_2Dlottery.AbilityLottery
local ____passive_2Dtome_2Dlottery = require("modules.lottery.ability.passive-tome-lottery")
local PassiveTomeLottery = ____passive_2Dtome_2Dlottery.PassiveTomeLottery
local ____item_2Dlottery = require("modules.lottery.item.item-lottery")
local ItemLottery = ____item_2Dlottery.ItemLottery
--- 抽奖系统聚合入口。
-- Ability：开局一次性的技能抽奖。
-- Item：藏宝箱触发的瞬时 4 选 1 物品抽奖。
-- PassiveTome：被动技能书触发的瞬时 4 选 1 被动技能抽奖。
____exports.Lottery = __TS__Class()
local Lottery = ____exports.Lottery
Lottery.name = "Lottery"
function Lottery.prototype.____constructor(self)
    self.Ability = __TS__New(AbilityLottery)
    self.Item = __TS__New(ItemLottery)
    self.PassiveTome = __TS__New(PassiveTomeLottery)
end
Lottery = __TS__DecorateLegacy({reloadable}, Lottery)
____exports.Lottery = Lottery
return ____exports
