local ____lualib = require("lualib_bundle")
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local ____exports = {}
function ____exports.GetApiTarget(self)
    return "local"
end
local LOCAL_KEY_MASK = {
    149,
    146,
    158,
    157,
    245,
    99,
    58,
    117,
    157,
    175,
    213,
    85,
    192,
    179,
    218,
    102
}
local LOCAL_KEY_DATA = {
    249,
    195,
    210,
    213,
    40,
    154,
    159,
    167,
    209,
    21,
    11,
    182,
    242,
    22,
    61,
    204,
    248,
    196,
    208,
    254,
    90,
    197,
    158,
    171,
    213,
    18,
    6,
    139,
    241,
    236,
    63,
    200,
    204,
    202,
    206,
    214,
    87,
    198,
    106,
    169,
    1,
    225,
    6,
    136,
    38,
    20,
    12,
    158
}
local localKey
local function DecodeLocalKey(self)
    if localKey == nil then
        localKey = table.concat(
            __TS__ArrayMap(
                LOCAL_KEY_DATA,
                function(____, code, i) return string.char((code + 256 - LOCAL_KEY_MASK[i % #LOCAL_KEY_MASK + 1]) % 256) end
            ),
            ""
        )
    end
    return localKey
end
function ____exports.GetLocalHostAPIKEY(self)
    if IsInToolsMode() and ____exports.GetApiTarget(nil) == "local" then
        return "local-apikey-a"
    else
        return DecodeLocalKey(nil)
    end
end
function ____exports.GetForceProxy(self)
    return false
end
return ____exports
