local ____lualib = require("lualib_bundle")
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 闪烁匕首升级链上的各件，撤退与赶路时的闪烁也按这份名单找。
____exports.BLINK_ITEM_NAMES = {
    "item_blink",
    "item_arcane_blink",
    "item_arcane_blink_2",
    "item_overwhelming_blink",
    "item_overwhelming_blink_2",
    "item_swift_blink",
    "item_swift_blink_2",
    "item_jump_jump_jump"
}
--- 闪烁切入：跳到敌人身边与跳入类技能同一门槛，濒死时不往里跳。
____exports.SPECS = __TS__ArrayMap(
    ____exports.BLINK_ITEM_NAMES,
    function(____, itemName) return {itemName = itemName, targetSide = TargetSide.EnemyHero, condition = {self = {canEngage = true, unitCondition = {healthPercent = {gte = 20}}}}} end
)
return ____exports
