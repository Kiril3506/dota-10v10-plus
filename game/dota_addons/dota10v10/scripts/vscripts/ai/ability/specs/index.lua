--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____index_2Da_2Dd = require("ai.ability.specs.index-a-d")
local registerAbilitySpecsAToD = ____index_2Da_2Dd.registerAbilitySpecsAToD
local ____index_2De_2Dl = require("ai.ability.specs.index-e-l")
local registerAbilitySpecsEToL = ____index_2De_2Dl.registerAbilitySpecsEToL
local ____index_2Dm_2Dr = require("ai.ability.specs.index-m-r")
local registerAbilitySpecsMToR = ____index_2Dm_2Dr.registerAbilitySpecsMToR
local ____index_2Ds_2Dz = require("ai.ability.specs.index-s-z")
local registerAbilitySpecsSToZ = ____index_2Ds_2Dz.registerAbilitySpecsSToZ
--- 技能 AI spec 聚合注册入口。
-- 
-- 一个技能一个文件，不区分原生/lottery —— 技能就是技能，spec 跟着技能走。
-- 每个 import 在 Lua 里都是顶层局部变量，单文件超过 200 个会加载失败，所以按技能名首字母分文件注册。
-- 
-- 不同技能之间的注册顺序不影响施放：同一英雄的多个技能由 dispatcher 按槽位顺序遍历；
-- 同名技能多条 spec 按各 SPECS 数组内顺序逐条尝试。
function ____exports.registerAbilitySpecs(self)
    registerAbilitySpecsAToD(nil)
    registerAbilitySpecsEToL(nil)
    registerAbilitySpecsMToR(nil)
    registerAbilitySpecsSToZ(nil)
end
return ____exports
