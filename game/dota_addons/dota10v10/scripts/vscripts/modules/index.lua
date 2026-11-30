local ____lualib = require("lualib_bundle")
local __TS__New = ____lualib.__TS__New
local ____exports = {}
local ____AI = require("ai.AI")
local AI = ____AI.AI
local ____alipay = require("api.alipay")
local AlipayApi = ____alipay.AlipayApi
local ____alipay_2Dproxy = require("api.alipay-proxy")
local AlipayProxy = ____alipay_2Dproxy.AlipayProxy
local ____ga4_2Dplayer_2Dlanguage_2Dtracker = require("api.analytics.ga4.ga4-player-language-tracker")
local GA4PlayerLanguageTracker = ____ga4_2Dplayer_2Dlanguage_2Dtracker.GA4PlayerLanguageTracker
local ____api_2Dclient = require("api.api-client")
local ApiClient = ____api_2Dclient.ApiClient
local ____api_2Dhtml_2Dproxy = require("api.api-html-proxy")
local ApiHtmlProxy = ____api_2Dhtml_2Dproxy.ApiHtmlProxy
local ____conduct = require("api.conduct")
local ConductApi = ____conduct.ConductApi
local ____feedback = require("api.feedback")
local FeedbackApi = ____feedback.FeedbackApi
local ____feedback_2Dproxy = require("api.feedback-proxy")
local FeedbackProxy = ____feedback_2Dproxy.FeedbackProxy
local ____player_2Dstats_2Dradar = require("api.player-stats-radar")
local PlayerStatsRadarApi = ____player_2Dstats_2Dradar.PlayerStatsRadarApi
local ____player_2Dstats_2Dradar_2Dproxy = require("api.player-stats-radar-proxy")
local PlayerStatsRadarProxy = ____player_2Dstats_2Dradar_2Dproxy.PlayerStatsRadarProxy
local ____daily_2Dtask_2Dproxy = require("api.daily-task-proxy")
local DailyTaskProxy = ____daily_2Dtask_2Dproxy.DailyTaskProxy
local ____game_2Dprobe_2Dproxy = require("api.game-probe-proxy")
local GameProbeProxy = ____game_2Dprobe_2Dproxy.GameProbeProxy
local ____game_2Dend_2Dproxy = require("api.game-end-proxy")
local GameEndProxy = ____game_2Dend_2Dproxy.GameEndProxy
local ____game_2Dstart_2Dproxy = require("api.game-start-proxy")
local GameStartProxy = ____game_2Dstart_2Dproxy.GameStartProxy
local ____hero_2Ditem_2Dusage = require("api.analytics.hero-item-usage")
local HeroItemUsage = ____hero_2Ditem_2Dusage.HeroItemUsage
local ____hero_2Ditem_2Dusage = require("api.hero-item-usage")
local HeroItemUsageApi = ____hero_2Ditem_2Dusage.HeroItemUsageApi
local ____player_2Dhero_2Dawakening = require("api.player-hero-awakening")
local PlayerHeroAwakeningApi = ____player_2Dhero_2Dawakening.PlayerHeroAwakeningApi
local ____player_2Dinfo = require("api.player-info")
local PlayerInfoApi = ____player_2Dinfo.PlayerInfoApi
local ____player_2Dinfo_2Dproxy = require("api.player-info-proxy")
local PlayerInfoProxy = ____player_2Dinfo_2Dproxy.PlayerInfoProxy
local ____player_2Dproperty = require("api.player-property")
local PlayerPropertyApi = ____player_2Dproperty.PlayerPropertyApi
local ____player_2Dsetting = require("api.player-setting")
local PlayerGamePresetApi = ____player_2Dsetting.PlayerGamePresetApi
local PlayerSettingApi = ____player_2Dsetting.PlayerSettingApi
local ____player_2Dwrite_2Dproxy = require("api.player-write-proxy")
local PlayerWriteProxy = ____player_2Dwrite_2Dproxy.PlayerWriteProxy
local ____GameConfig = require("modules.GameConfig")
local GameConfig = ____GameConfig.GameConfig
local ____virtual_2Dgold_2Dbank = require("modules.bank.virtual-gold-bank")
local VirtualGoldBank = ____virtual_2Dgold_2Dbank.VirtualGoldBank
local ____daily_2Dtask = require("modules.daily-task.daily-task")
local DailyTask = ____daily_2Dtask.DailyTask
local ____hero_2Ddebug_2Dpanel = require("modules.debug-panel.hero-debug-panel")
local HeroDebugPanel = ____hero_2Ddebug_2Dpanel.HeroDebugPanel
local ____Debug = require("modules.debug.Debug")
local Debug = ____Debug.Debug
local ____event = require("modules.event.event")
local Event = ____event.Event
local ____dragon_2Dwish_2Dfilter = require("modules.filter.dragon-wish-filter")
local DragonWishFilter = ____dragon_2Dwish_2Dfilter.DragonWishFilter
local ____gold_2Dxp_2Dfilter = require("modules.filter.gold-xp-filter")
local GoldXPFilter = ____gold_2Dxp_2Dfilter.GoldXPFilter
local ____lottery = require("modules.lottery.lottery")
local Lottery = ____lottery.Lottery
local ____option = require("modules.option")
local Option = ____option.Option
local ____property_controller = require("modules.property.property_controller")
local PropertyController = ____property_controller.PropertyController
local ____treasure = require("modules.treasure.treasure")
local Treasure = ____treasure.Treasure
local ____ward_2Dslot = require("modules.ward-slot.ward-slot")
local WardSlot = ____ward_2Dslot.WardSlot
--- 这个方法会在game_mode实体生成之后调用，且仅调用一次
-- 因此在这里作为单例模式使用
function ____exports.ActivateModules(self)
    CustomNetTables:SetTableValue(
        "server_env",
        "server_env",
        {is_local_host = ApiClient:IsLocalhost() and 1 or 0}
    )
    if GameRules.GameConfig == nil then
        __TS__New(Debug)
        __TS__New(HeroDebugPanel)
        __TS__New(PropertyController)
        __TS__New(DragonWishFilter)
        __TS__New(VirtualGoldBank)
        __TS__New(PlayerInfoApi)
        __TS__New(PlayerPropertyApi)
        __TS__New(PlayerSettingApi)
        __TS__New(PlayerGamePresetApi)
        __TS__New(PlayerHeroAwakeningApi)
        __TS__New(AlipayApi)
        __TS__New(ConductApi)
        __TS__New(FeedbackApi)
        __TS__New(PlayerStatsRadarApi)
        __TS__New(GA4PlayerLanguageTracker)
        ApiHtmlProxy:Initialize()
        GameProbeProxy:Register()
        GameEndProxy:Register()
        HeroItemUsageApi:Register()
        HeroItemUsage:Initialize()
        GameStartProxy:Register()
        PlayerInfoProxy:Register()
        DailyTaskProxy:Register()
        PlayerWriteProxy:Register()
        AlipayProxy:Register()
        FeedbackProxy:Register()
        PlayerStatsRadarProxy:Register()
    end
    if GameRules.AI == nil then
        GameRules.AI = __TS__New(AI)
    end
    if GameRules.GameConfig == nil then
        GameRules.GameConfig = __TS__New(GameConfig)
    end
    if GameRules.Option == nil then
        GameRules.Option = __TS__New(Option)
    end
    if GameRules.Lottery == nil then
        GameRules.Lottery = __TS__New(Lottery)
    end
    if GameRules.Event == nil then
        GameRules.Event = __TS__New(Event)
    end
    if GameRules.GoldXPFilter == nil then
        GameRules.GoldXPFilter = __TS__New(GoldXPFilter)
    end
    if GameRules.Treasure == nil then
        GameRules.Treasure = __TS__New(Treasure)
    end
    if GameRules.DailyTask == nil then
        GameRules.DailyTask = __TS__New(DailyTask)
    end
    GameRules.WardSlot = __TS__New(WardSlot)
end
return ____exports
