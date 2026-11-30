local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local ____exports = {}
--- 缓存已加载的Bot Build配置
local botBuildCache = __TS__New(Map)
--- 从KV文件读取英雄的Bot Build配置
-- 
-- @param heroName 英雄名称
-- @returns Bot Build配置，如果英雄没有配置则返回null
function ____exports.GetBotBuildConfig(self, heroName)
    if botBuildCache:has(heroName) then
        return botBuildCache:get(heroName) or nil
    end
    local heroesKV = LoadKeyValues("scripts/npc/npc_heroes_custom.txt")
    if not heroesKV then
        print("[BotBuildConfig] GetBotBuildConfig: Failed to load KV file")
        botBuildCache:set(heroName, nil)
        return nil
    end
    local heroData = heroesKV[heroName]
    local ____opt_0 = heroData and heroData.Bot
    if not (____opt_0 and ____opt_0.Build) then
        botBuildCache:set(heroName, nil)
        return nil
    end
    local buildConfig = heroData.Bot.Build
    botBuildCache:set(heroName, buildConfig)
    return buildConfig
end
return ____exports
