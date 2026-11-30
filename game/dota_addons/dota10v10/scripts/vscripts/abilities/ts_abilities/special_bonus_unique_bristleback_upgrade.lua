local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerAbility = ____dota_ts_adapter.registerAbility
local ____auto_2Dcast_2Dability = require("abilities.ts_abilities.shared.auto-cast-ability")
local AutoCastAbility = ____auto_2Dcast_2Dability.AutoCastAbility
local castImmediatelyOnTarget = ____auto_2Dcast_2Dability.castImmediatelyOnTarget
local findEnemiesInRange = ____auto_2Dcast_2Dability.findEnemiesInRange
local getFullCastRange = ____auto_2Dcast_2Dability.getFullCastRange
local willReflect = ____auto_2Dcast_2Dability.willReflect
--- 钢背兽 自动喷刺-觉醒：autocast 开启后，仅在范围内有敌方英雄时自动施放。
-- 倒刺喷射对自身 AoE，黏液锁最近敌方英雄；离战不放以省蓝。每次自动施放叠战意层。
____exports.SpecialBonusUniqueBristlebackUpgrade = __TS__Class()
local SpecialBonusUniqueBristlebackUpgrade = ____exports.SpecialBonusUniqueBristlebackUpgrade
SpecialBonusUniqueBristlebackUpgrade.name = "SpecialBonusUniqueBristlebackUpgrade"
__TS__ClassExtends(SpecialBonusUniqueBristlebackUpgrade, AutoCastAbility)
function SpecialBonusUniqueBristlebackUpgrade.prototype.OnAutoCastThink(self, caster)
    local quill = caster:FindAbilityByName("bristleback_quill_spray")
    if quill and quill:IsFullyCastable() then
        local radius = quill:GetSpecialValueFor("radius")
        if #findEnemiesInRange(nil, caster, radius, DOTA_UNIT_TARGET_HERO) > 0 then
            caster:CastAbilityImmediately(
                quill,
                caster:GetPlayerOwnerID()
            )
        end
    end
    local goo = caster:FindAbilityByName("bristleback_viscous_nasal_goo")
    if goo and goo:IsFullyCastable() then
        local target = unpack(__TS__ArrayFilter(
            findEnemiesInRange(
                nil,
                caster,
                getFullCastRange(nil, caster, goo),
                1
            ),
            function(____, enemy) return not willReflect(nil, enemy) end
        ))
        if target ~= nil then
            castImmediatelyOnTarget(nil, caster, goo, target)
        end
    end
end
SpecialBonusUniqueBristlebackUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_bristleback_upgrade")},
    SpecialBonusUniqueBristlebackUpgrade
)
____exports.SpecialBonusUniqueBristlebackUpgrade = SpecialBonusUniqueBristlebackUpgrade
return ____exports
