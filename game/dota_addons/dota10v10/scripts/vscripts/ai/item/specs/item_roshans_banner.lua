--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
local ____item_2Dspec = require("ai.item.item-spec")
local ItemPriority = ____item_2Dspec.ItemPriority
--- 肉山的战旗（肉山掉落）：推塔时插在塔前给兵线加成，团战时插在敌人堆里；放在备用栏也能用。
____exports.SPECS = {{
    itemName = "item_roshans_banner",
    priority = ItemPriority.Buff,
    targetSide = TargetSide.EnemyBuilding,
    condition = {self = {friendlyCreepNearby = {count = {gte = 3}}}},
    usableFromBackpack = true
}, {
    itemName = "item_roshans_banner",
    priority = ItemPriority.Buff,
    targetSide = TargetSide.EnemyHero,
    condition = {target = {count = {gte = 2}}, self = {allyHeroInRange = 1200}},
    usableFromBackpack = true
}}
return ____exports
