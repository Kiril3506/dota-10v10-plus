local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ParseInt = ____lualib.__TS__ParseInt
local __TS__ArrayForEach = ____lualib.__TS__ArrayForEach
local __TS__ArraySlice = ____lualib.__TS__ArraySlice
local __TS__DecorateLegacy = ____lualib.__TS__DecorateLegacy
local ____exports = {}
local ____tstl_2Dutils = require("utils.tstl-utils")
local reloadable = ____tstl_2Dutils.reloadable
local runeNames = {
    item_fusion_hawkeye = {zh = "鹰眼符文", en = "Hawkeye Fusion"},
    item_fusion_forbidden = {zh = "禁忌符文", en = "Forbidden Fusion"},
    item_fusion_brutal = {zh = "暴虐符文", en = "Brutal Fusion"},
    item_fusion_beast = {zh = "兽化符文", en = "Beast Fusion"},
    item_fusion_life = {zh = "生命符文", en = "Life Fusion"},
    item_fusion_shadow = {zh = "暗影符文", en = "Shadow Fusion"},
    item_fusion_magic = {zh = "魔化符文", en = "Magic Fusion"},
    item_fusion_agile = {zh = "灵动符文", en = "Agile Fusion"}
}
____exports.FusionRuneManager = __TS__Class()
local FusionRuneManager = ____exports.FusionRuneManager
FusionRuneManager.name = "FusionRuneManager"
function FusionRuneManager.prototype.____constructor(self)
end
function FusionRuneManager.LoadRuneConfigs(self)
    self.runeConfigs = {}
    __TS__ArrayForEach(
        self.RUNE_ITEM_NAMES,
        function(____, itemName)
            local ____opt_0 = LoadKeyValues("scripts/npc/npc_items_custom.txt")
            local itemKV = ____opt_0 and ____opt_0[itemName]
            if itemKV then
                local ____self_runeConfigs_2 = self.runeConfigs
                ____self_runeConfigs_2[#____self_runeConfigs_2 + 1] = {
                    itemName = itemName,
                    initialStockTimeSeconds = (__TS__ParseInt(itemKV.ItemInitialStockTime) or 720) - 60,
                    stockTimeSeconds = __TS__ParseInt(itemKV.ItemStockTime) or 240,
                    initialStock = __TS__ParseInt(itemKV.ItemStockInitial) or 0,
                    maxStock = __TS__ParseInt(itemKV.ItemStockMax) or 3
                }
                print(((((((("[FusionRune] Loaded config for " .. itemName) .. ": initial=") .. tostring(itemKV.ItemInitialStockTime)) .. "s (actual: ") .. tostring((__TS__ParseInt(itemKV.ItemInitialStockTime) or 720) - 60)) .. "s), interval=") .. tostring(itemKV.ItemStockTime)) .. "s")
            else
                print("[FusionRune] Warning: Could not load config for " .. itemName)
            end
        end
    )
    print(("[FusionRune] Loaded " .. tostring(#self.runeConfigs)) .. " rune configurations")
end
function FusionRuneManager.GetHighDifficultyConfig(self)
    local multiplier = GameRules.Option.direGoldXpMultiplier
    if multiplier >= 40 or multiplier >= 20 then
        return {shouldAddExtra = true}
    end
    return {shouldAddExtra = false}
end
function FusionRuneManager.InitializeFusion(self)
    local gameMode = GameRules:GetGameModeEntity()
    if not gameMode then
        print("[FusionRune] GameMode entity not found!")
        return
    end
    self:LoadRuneConfigs()
    if #self.runeConfigs == 0 then
        print("[FusionRune] No rune configs loaded!")
        return
    end
    local multiplier = GameRules.Option.direGoldXpMultiplier
    local difficultyConfig = self:GetHighDifficultyConfig()
    print("[FusionRune] Initializing fusion rune stock system...")
    print("[FusionRune] Difficulty multiplier: " .. tostring(multiplier))
    print("[FusionRune] High difficulty extra refresh: " .. tostring(difficultyConfig.shouldAddExtra))
    __TS__ArrayForEach(
        self.runeConfigs,
        function(____, rune)
            do
                local function ____catch(____error)
                    print((("[FusionRune] Error setting up " .. rune.itemName) .. ": ") .. tostring(____error))
                end
                local ____try, ____hasReturned = pcall(function()
                    self:SetupExtraStockRefresh(rune, difficultyConfig)
                end)
                if not ____try then
                    ____catch(____hasReturned)
                end
            end
        end
    )
    print(("[FusionRune] Initialized " .. tostring(#self.runeConfigs)) .. " fusion runes")
end
function FusionRuneManager.SetupExtraStockRefresh(self, rune, difficultyConfig)
    local runeInfo = runeNames[rune.itemName]
    local runeName = runeInfo and ((tostring(runeInfo.zh) .. " (") .. tostring(runeInfo.en)) .. ")" or rune.itemName
    local kvTimeSequence = {}
    kvTimeSequence[#kvTimeSequence + 1] = rune.initialStockTimeSeconds
    do
        local i = 1
        while i < 20 do
            kvTimeSequence[#kvTimeSequence + 1] = rune.initialStockTimeSeconds + i * rune.stockTimeSeconds
            i = i + 1
        end
    end
    if difficultyConfig.shouldAddExtra then
        local multiplier = GameRules.Option.direGoldXpMultiplier
        local timeMultiplier = multiplier >= 40 and 0.6 or 0.8
        local scaledInitialTime = rune.initialStockTimeSeconds * timeMultiplier
        local scaledInterval = rune.stockTimeSeconds * timeMultiplier
        local dynamicTimeSequence = {}
        local currentTime = scaledInitialTime
        do
            local i = 0
            while i < 20 do
                dynamicTimeSequence[#dynamicTimeSequence + 1] = currentTime
                currentTime = currentTime + scaledInterval
                i = i + 1
            end
        end
        print(((("[FusionRune] " .. rune.itemName) .. ": Dynamic time sequence: ") .. table.concat(
            __TS__ArraySlice(dynamicTimeSequence, 0, 5),
            ", "
        )) .. "...")
        local threshold = scaledInterval / 2
        local extraRefreshCount = 0
        __TS__ArrayForEach(
            dynamicTimeSequence,
            function(____, dynamicTime)
                local tooClose = false
                for ____, kvTime in ipairs(kvTimeSequence) do
                    local timeDiff = math.abs(dynamicTime - kvTime)
                    if timeDiff < threshold then
                        tooClose = true
                        print(((((((((("[FusionRune] " .. rune.itemName) .. ": Skipping dynamic time ") .. tostring(dynamicTime)) .. "s (too close to KV time ") .. tostring(kvTime)) .. "s, diff: ") .. tostring(timeDiff)) .. "s < threshold: ") .. tostring(threshold)) .. "s)")
                        break
                    end
                end
                if not tooClose then
                    extraRefreshCount = extraRefreshCount + 1
                    local refreshIndex = extraRefreshCount
                    Timers:CreateTimer(
                        dynamicTime,
                        function()
                            GameRules:IncreaseItemStock(DOTA_TEAM_GOODGUYS, rune.itemName, 1, -1)
                            GameRules:IncreaseItemStock(DOTA_TEAM_BADGUYS, rune.itemName, 1, -1)
                            print(((((("[FusionRune] " .. rune.itemName) .. ": Extra stock #") .. tostring(refreshIndex)) .. " at ") .. tostring(dynamicTime)) .. "s")
                            GameRules:SendCustomMessage(
                                ((runeName .. "已为高难度玩家单独增配/refreshed (Extra #") .. tostring(refreshIndex)) .. ")",
                                1,
                                0
                            )
                            return nil
                        end
                    )
                    print(((((("[FusionRune] " .. rune.itemName) .. ": Scheduled extra refresh #") .. tostring(refreshIndex)) .. " at ") .. tostring(dynamicTime)) .. "s")
                end
            end
        )
        print(((("[FusionRune] " .. rune.itemName) .. ": Scheduled ") .. tostring(extraRefreshCount)) .. " extra refreshes")
    end
end
FusionRuneManager.RUNE_ITEM_NAMES = {
    "item_fusion_hawkeye",
    "item_fusion_forbidden",
    "item_fusion_brutal",
    "item_fusion_beast",
    "item_fusion_life",
    "item_fusion_shadow",
    "item_fusion_magic",
    "item_fusion_agile"
}
FusionRuneManager.runeConfigs = {}
FusionRuneManager = __TS__DecorateLegacy({reloadable}, FusionRuneManager)
____exports.FusionRuneManager = FusionRuneManager
return ____exports
