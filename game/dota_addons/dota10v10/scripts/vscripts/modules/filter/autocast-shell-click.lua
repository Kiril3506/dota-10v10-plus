local ____lualib = require("lualib_bundle")
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
--- 觉醒自动施法壳技能：左键与快捷键点击只翻转自动施法开关，不产生施法事件。
local AUTOCAST_SHELL_ABILITIES = {
    "legion_commander_auto_duel",
    "axe_auto_culling_blade",
    "special_bonus_unique_zuus_upgrade",
    "special_bonus_unique_bristleback_upgrade",
    "special_bonus_unique_skywrath_upgrade"
}
--- 命中壳技能的点击命令时翻转自动施法并返回 true，调用方应丢弃该命令。
function ____exports.interceptAutoCastShellClick(self, args)
    if args.order_type ~= DOTA_UNIT_ORDER_CAST_NO_TARGET or not args.entindex_ability then
        return false
    end
    local ability = EntIndexToHScript(args.entindex_ability)
    if not ability or not __TS__ArrayIncludes(
        AUTOCAST_SHELL_ABILITIES,
        ability:GetAbilityName()
    ) then
        return false
    end
    ability:ToggleAutoCast()
    return true
end
return ____exports
