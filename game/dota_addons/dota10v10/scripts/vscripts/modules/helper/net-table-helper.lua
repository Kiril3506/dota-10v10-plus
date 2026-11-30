local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local ____exports = {}
local function Boolean(self, value)
    return value == 1
end
____exports.NetTableHelper = __TS__Class()
local NetTableHelper = ____exports.NetTableHelper
NetTableHelper.name = "NetTableHelper"
function NetTableHelper.prototype.____constructor(self)
end
function NetTableHelper.GetLotteryStatus(self, steamAccountID)
    local lotteryStatusData = CustomNetTables:GetTableValue("lottery_status", steamAccountID)
    if not lotteryStatusData then
        return {
            isActiveAbilityRefreshed = false,
            isPassiveAbilityRefreshed = false,
            isPassiveAbilityRefreshed2 = false,
            activePaidRefreshCount = 0,
            passivePaidRefreshCount = 0,
            passivePaidRefreshCount2 = 0,
            abilityResettableCount = 0,
            showAbilityResetButton = false
        }
    end
    return {
        activeAbilityName = lotteryStatusData.activeAbilityName,
        activeAbilityLevel = lotteryStatusData.activeAbilityLevel,
        isActiveAbilityRefreshed = Boolean(nil, lotteryStatusData.isActiveAbilityRefreshed),
        passiveAbilityName = lotteryStatusData.passiveAbilityName,
        passiveAbilityLevel = lotteryStatusData.passiveAbilityLevel,
        isPassiveAbilityRefreshed = Boolean(nil, lotteryStatusData.isPassiveAbilityRefreshed),
        passiveAbilityName2 = lotteryStatusData.passiveAbilityName2,
        passiveAbilityLevel2 = lotteryStatusData.passiveAbilityLevel2,
        isPassiveAbilityRefreshed2 = Boolean(nil, lotteryStatusData.isPassiveAbilityRefreshed2),
        activePaidRefreshCount = lotteryStatusData.activePaidRefreshCount or 0,
        passivePaidRefreshCount = lotteryStatusData.passivePaidRefreshCount or 0,
        passivePaidRefreshCount2 = lotteryStatusData.passivePaidRefreshCount2 or 0,
        abilityResettableCount = lotteryStatusData.abilityResettableCount,
        showAbilityResetButton = Boolean(nil, lotteryStatusData.showAbilityResetButton)
    }
end
return ____exports
