local ____lualib = require("lualib_bundle")
local __TS__ArraySome = ____lualib.__TS__ArraySome
local ____exports = {}
local NO_CAST_ZONE_RADIUS = 550
local NO_CAST_ZONE_CENTERS = {
    Vector(2756, -2708, 7),
    Vector(-3117, 2291, 7)
}
function ____exports.isInWardNoCastZone(self, location)
    return __TS__ArraySome(
        NO_CAST_ZONE_CENTERS,
        function(____, center) return location:__sub(center):Length2D() <= NO_CAST_ZONE_RADIUS end
    )
end
return ____exports
