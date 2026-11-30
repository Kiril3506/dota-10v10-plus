local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ClassExtends = ____lualib.__TS__ClassExtends
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____dragon_2Dwish_2Dfilter = require("modules.filter.dragon-wish-filter")
local AEON_DISK_BUFF = ____dragon_2Dwish_2Dfilter.AEON_DISK_BUFF
local IMMORTALITY_MODIFIER = ____dragon_2Dwish_2Dfilter.IMMORTALITY_MODIFIER
local ____dota_ts_adapter = require("utils.dota_ts_adapter")
local registerAbility = ____dota_ts_adapter.registerAbility
local ____auto_2Dcast_2Dability = require("abilities.ts_abilities.shared.auto-cast-ability")
local AutoCastAbility = ____auto_2Dcast_2Dability.AutoCastAbility
local breakSpellAbsorb = ____auto_2Dcast_2Dability.breakSpellAbsorb
local castImmediatelyOnTarget = ____auto_2Dcast_2Dability.castImmediatelyOnTarget
local findEnemiesInRange = ____auto_2Dcast_2Dability.findEnemiesInRange
local getFullCastRange = ____auto_2Dcast_2Dability.getFullCastRange
local willReflect = ____auto_2Dcast_2Dability.willReflect
--- 斧王 自动淘汰之刃-觉醒：autocast 开启时自动斩杀血量低于阈值的敌方英雄。
-- 自动触发只耗 1 次蓝、不进入 CD；下一 tick 目标仍存活则判定失败并回滚（退蓝 + 刷新 CD）。
____exports.AxeAutoCullingBlade = __TS__Class()
local AxeAutoCullingBlade = ____exports.AxeAutoCullingBlade
AxeAutoCullingBlade.name = "AxeAutoCullingBlade"
__TS__ClassExtends(AxeAutoCullingBlade, AutoCastAbility)
function AxeAutoCullingBlade.prototype.getThinkInterval(self)
    return 0.6
end
function AxeAutoCullingBlade.prototype.OnAutoCastThink(self, caster)
    local culling = caster:FindAbilityByName("axe_culling_blade")
    if not culling or not culling:IsFullyCastable() then
        return
    end
    local pending = self.pendingTarget
    self.pendingTarget = nil
    if pending and not pending:IsNull() and pending:IsAlive() then
        caster:GiveMana(culling:GetManaCost(-1))
        culling:EndCooldown()
        return
    end
    if not culling:IsFullyCastable() then
        return
    end
    if self:GetCurrentAbilityCharges() <= 0 then
        return
    end
    local enemies = findEnemiesInRange(
        nil,
        caster,
        getFullCastRange(nil, caster, culling),
        DOTA_UNIT_TARGET_HERO,
        DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
    )
    local threshold = culling:GetSpecialValueFor("damage") * (1 + caster:GetSpellAmplification(false))
    for ____, enemy in ipairs(enemies) do
        if not enemy:IsNull() and enemy:IsAlive() and not enemy:HasModifier(IMMORTALITY_MODIFIER) and not enemy:HasModifier(AEON_DISK_BUFF) and not willReflect(nil, enemy) and enemy:GetHealth() <= threshold then
            breakSpellAbsorb(nil, enemy, culling)
            castImmediatelyOnTarget(nil, caster, culling, enemy)
            culling:EndCooldown()
            self:SetCurrentAbilityCharges(self:GetCurrentAbilityCharges() - 1)
            self.pendingTarget = enemy
            return
        end
    end
end
AxeAutoCullingBlade = __TS__DecorateLegacy(
    {registerAbility(nil, "axe_auto_culling_blade")},
    AxeAutoCullingBlade
)
____exports.AxeAutoCullingBlade = AxeAutoCullingBlade
return ____exports
