local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local IsSolarCrestOnEnemy, SOLAR_CREST
local ____autocast_2Dshell_2Dclick = require("modules.filter.autocast-shell-click")
local interceptAutoCastShellClick = ____autocast_2Dshell_2Dclick.interceptAutoCastShellClick
function IsSolarCrestOnEnemy(self, ability, target)
    return ability:GetAbilityName() == SOLAR_CREST and target:GetTeamNumber() ~= ability:GetCaster():GetTeamNumber()
end
____exports.AEON_DISK_BUFF = "modifier_item_aeon_disk_buff"
____exports.IMMORTALITY_MODIFIER = "modifier_item_helm_of_the_undying_active"
local CULLING_BLADE = "axe_culling_blade"
SOLAR_CREST = "item_solar_crest"
____exports.DragonWishFilter = __TS__Class()
local DragonWishFilter = ____exports.DragonWishFilter
DragonWishFilter.name = "DragonWishFilter"
function DragonWishFilter.prototype.____constructor(self)
    GameRules:GetGameModeEntity():SetExecuteOrderFilter(
        function(____, args) return self:filterOrder(args) end,
        self
    )
end
function DragonWishFilter.prototype.filterOrder(self, args)
    if interceptAutoCastShellClick(nil, args) then
        return false
    end
    if args.order_type ~= DOTA_UNIT_ORDER_CAST_TARGET or not args.entindex_ability or not args.entindex_target then
        return true
    end
    local ability = EntIndexToHScript(args.entindex_ability)
    local target = EntIndexToHScript(args.entindex_target)
    if not ability or not target then
        return true
    end
    if IsSolarCrestOnEnemy(nil, ability, target) then
        return false
    end
    if ability:GetAbilityName() ~= CULLING_BLADE then
        return true
    end
    return not target:HasModifier(____exports.IMMORTALITY_MODIFIER)
end
return ____exports
