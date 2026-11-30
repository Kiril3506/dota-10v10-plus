local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerAbility = ____dota_ts_adapter.registerAbility
local ____auto_2Dcast_2Dability = require("abilities.ts_abilities.shared.auto-cast-ability")
local AutoCastAbility = ____auto_2Dcast_2Dability.AutoCastAbility
local castImmediatelyOnTarget = ____auto_2Dcast_2Dability.castImmediatelyOnTarget
local findAutoCastTarget = ____auto_2Dcast_2Dability.findAutoCastTarget
local getFullCastRange = ____auto_2Dcast_2Dability.getFullCastRange
local willReflect = ____auto_2Dcast_2Dability.willReflect
local ARC_LIGHTNING_CREEP_MIN_LEVEL = 3
--- 宙斯 神王-觉醒：autocast 开启后，自动对各技能施法距离内的敌人施放弧形闪电/雷击。
-- 优先英雄；没有英雄时，弧形闪电达到等级门槛、雷击学会范围天赋才会对小兵施放。宙斯不可对魔免单位施放。
____exports.SpecialBonusUniqueZuusUpgrade = __TS__Class()
local SpecialBonusUniqueZuusUpgrade = ____exports.SpecialBonusUniqueZuusUpgrade
SpecialBonusUniqueZuusUpgrade.name = "SpecialBonusUniqueZuusUpgrade"
__TS__ClassExtends(SpecialBonusUniqueZuusUpgrade, AutoCastAbility)
function SpecialBonusUniqueZuusUpgrade.prototype.OnAutoCastThink(self, caster)
    local arc = caster:FindAbilityByName("zuus_arc_lightning")
    if arc and arc:IsFullyCastable() then
        local target = findAutoCastTarget(
            nil,
            caster,
            getFullCastRange(nil, caster, arc),
            arc:GetLevel() >= ARC_LIGHTNING_CREEP_MIN_LEVEL,
            DOTA_UNIT_TARGET_FLAG_NONE,
            willReflect
        )
        if target then
            castImmediatelyOnTarget(nil, caster, arc, target)
        end
    end
    local bolt = caster:FindAbilityByName("zuus_lightning_bolt")
    if bolt and bolt:IsFullyCastable() then
        local target = findAutoCastTarget(
            nil,
            caster,
            getFullCastRange(nil, caster, bolt),
            bolt:GetSpecialValueFor("aoe_radius") > 0,
            DOTA_UNIT_TARGET_FLAG_NONE,
            willReflect
        )
        if target ~= nil then
            castImmediatelyOnTarget(nil, caster, bolt, target)
        end
    end
end
SpecialBonusUniqueZuusUpgrade = __TS__DecorateLegacy(
    {registerAbility(nil, "special_bonus_unique_zuus_upgrade")},
    SpecialBonusUniqueZuusUpgrade
)
____exports.SpecialBonusUniqueZuusUpgrade = SpecialBonusUniqueZuusUpgrade
return ____exports
