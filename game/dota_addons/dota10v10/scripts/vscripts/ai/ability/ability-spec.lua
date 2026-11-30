--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 技能目标方向，对应 Dota KV 中 AbilityUnitTargetTeam / AbilityUnitTargetType 的常见组合。
--  - EnemyHero / EnemyCreep:   复用 bot-base 预搜的 aroundEnemyHeroes / aroundEnemyCreeps
--  - EnemyBuilding:            复用 bot-base 预搜的 aroundEnemyBuildings（防御塔/兵营等）
--  - FriendlyHero:             复用 bot-base 预搜的 aroundFriendlyHeroes（含自己）
--  - FriendlyCreep:            复用 bot-base 预搜的 aroundFriendlyCreeps（900 范围）
--  - FriendlyBuilding:         复用 bot-base 预搜的 aroundFriendlyBuildings（防御塔/兵营等）
--  - Self:                     直接以施法者为目标
--  - Tree:                     施法者附近最近的一棵树
-- 
-- 使用 const object + 字面量联合，TSTL 编译为零开销字符串常量。
____exports.TargetSide = {
    EnemyHero = "enemyHero",
    EnemyCreep = "enemyCreep",
    EnemyBuilding = "enemyBuilding",
    FriendlyHero = "friendlyHero",
    FriendlyCreep = "friendlyCreep",
    FriendlyBuilding = "friendlyBuilding",
    Self = "self",
    Tree = "tree"
}
return ____exports
