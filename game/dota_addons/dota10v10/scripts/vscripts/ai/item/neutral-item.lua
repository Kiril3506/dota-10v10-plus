local ____lualib = require("lualib_bundle")
local __TS__Class = ____lualib.__TS__Class
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local __TS__SparseArrayNew = ____lualib.__TS__SparseArrayNew
local __TS__SparseArrayPush = ____lualib.__TS__SparseArrayPush
local __TS__SparseArraySpread = ____lualib.__TS__SparseArraySpread
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local __TS__Number = ____lualib.__TS__Number
local __TS__Iterator = ____lualib.__TS__Iterator
local __TS__ObjectValues = ____lualib.__TS__ObjectValues
local __TS__ObjectEntries = ____lualib.__TS__ObjectEntries
local __TS__ArrayReduce = ____lualib.__TS__ArrayReduce
local ____exports = {}
____exports.NeutralItemManager = __TS__Class()
local NeutralItemManager = ____exports.NeutralItemManager
NeutralItemManager.name = "NeutralItemManager"
function NeutralItemManager.prototype.____constructor(self)
end
function NeutralItemManager.GetTierStartTimes(self)
    local baseTimeMin = {
        0,
        5,
        10,
        15,
        20
    }
    local multiplier = GameRules.Option.direGoldXpMultiplier
    local addTimeMin = {
        0,
        0,
        0,
        0,
        0
    }
    if multiplier >= 15 then
        addTimeMin = {
            0,
            0,
            0,
            0,
            0
        }
    elseif multiplier >= 10 then
        addTimeMin = {
            1,
            1,
            1,
            1,
            2
        }
    elseif multiplier >= 8 then
        addTimeMin = {
            2,
            2,
            2,
            3,
            4
        }
    elseif multiplier >= 6 then
        addTimeMin = {
            3,
            3,
            4,
            5,
            6
        }
    elseif multiplier >= 4 then
        addTimeMin = {
            4,
            5,
            6,
            7,
            9
        }
    else
        addTimeMin = {
            5,
            6,
            7,
            8,
            10
        }
    end
    local baseTime = __TS__ArrayMap(
        baseTimeMin,
        function(____, time, index) return time * 60 + addTimeMin[index + 1] * 60 end
    )
    return baseTime
end
function NeutralItemManager.GetDefaultConfig(self)
    return {
        [1] = {items = {
            {name = "item_kobold_cup", level = 1},
            {name = "item_chipped_vest", level = 1},
            {name = "item_polliwog_charm", level = 1},
            {name = "item_dormant_curio", level = 1},
            {name = "item_duelist_gloves", level = 1},
            {name = "item_weighted_dice", level = 1},
            {name = "item_ash_legion_shield", level = 1},
            {name = "item_possessed_mask", level = 1},
            {name = "item_dagger_of_ristul", level = 1},
            {name = "item_foragers_kit", level = 1},
            {name = "item_stonefeather_satchel", level = 1},
            {name = "item_safety_bubble", level = 1},
            {name = "item_royal_jelly", level = 1},
            {name = "item_arcane_ring", level = 1}
        }, enhancements = {
            global = {
                {name = "item_enhancement_quickened", level = 1},
                {name = "item_enhancement_vital", level = 1},
                {name = "item_enhancement_greedy", level = 1},
                {name = "item_enhancement_wise", level = 1},
                {name = "item_broom_handle", level = 1}
            },
            strength = {{name = "item_enhancement_brawny", level = 1}, {name = "item_enhancement_tough", level = 1}},
            agility = {{name = "item_enhancement_alert", level = 1}, {name = "item_enhancement_brawny", level = 1}},
            intelligence = {{name = "item_enhancement_mystical", level = 1}, {name = "item_enhancement_tough", level = 1}},
            universal = {{name = "item_enhancement_alert", level = 1}, {name = "item_enhancement_mystical", level = 1}}
        }},
        [2] = {items = {
            {name = "item_essence_ring", level = 1},
            {name = "item_mana_draught", level = 1},
            {name = "item_poor_mans_shield", level = 1},
            {name = "item_searing_signet", level = 1},
            {name = "item_defiant_shell", level = 1},
            {name = "item_crippling_crossbow", level = 1},
            {name = "item_medallion_of_courage", level = 1},
            {name = "item_seeds_of_serenity", level = 1},
            {name = "item_orb_of_destruction", level = 1},
            {name = "item_misericorde", level = 1}
        }, enhancements = {
            global = {
                {name = "item_enhancement_quickened", level = 2},
                {name = "item_enhancement_greedy", level = 2},
                {name = "item_enhancement_vital", level = 2},
                {name = "item_enhancement_wise", level = 2},
                {name = "item_enhancement_vast", level = 1},
                {name = "item_enhancement_vampiric", level = 1}
            },
            strength = {{name = "item_enhancement_brawny", level = 2}, {name = "item_enhancement_tough", level = 2}, {name = "item_enhancement_crude", level = 1}},
            agility = {{name = "item_enhancement_alert", level = 2}, {name = "item_enhancement_brawny", level = 2}, {name = "item_enhancement_nimble", level = 1}},
            intelligence = {{name = "item_enhancement_mystical", level = 2}, {name = "item_enhancement_tough", level = 2}, {name = "item_enhancement_keen_eyed", level = 1}},
            universal = {{name = "item_enhancement_alert", level = 2}, {name = "item_enhancement_mystical", level = 2}, {name = "item_enhancement_titanic", level = 1}}
        }},
        [3] = {items = {
            {name = "item_serrated_shiv", level = 1},
            {name = "item_gunpowder_gauntlets", level = 1},
            {name = "item_jidi_pollen_bag", level = 1},
            {name = "item_unrelenting_eye", level = 1},
            {name = "item_cloak_of_flames", level = 1},
            {name = "item_spellslinger", level = 1},
            {name = "item_stormcrafter", level = 1},
            {name = "item_partisans_brand", level = 1},
            {name = "item_spider_legs", level = 1},
            {name = "item_trickster_cloak", level = 1},
            {name = "item_penta_edged_sword", level = 1},
            {name = "item_gale_guard", level = 1},
            {name = "item_princes_knife", level = 1}
        }, enhancements = {
            global = {
                {name = "item_enhancement_quickened", level = 3},
                {name = "item_enhancement_greedy", level = 3},
                {name = "item_enhancement_vast", level = 2},
                {name = "item_enhancement_vampiric", level = 2},
                {name = "item_enhancement_evolved", level = 1},
                {name = "item_enhancement_feverish", level = 1}
            },
            strength = {{name = "item_enhancement_brawny", level = 3}, {name = "item_enhancement_tough", level = 3}, {name = "item_enhancement_crude", level = 2}},
            agility = {{name = "item_enhancement_alert", level = 3}, {name = "item_enhancement_brawny", level = 3}, {name = "item_enhancement_nimble", level = 2}},
            intelligence = {{name = "item_enhancement_mystical", level = 3}, {name = "item_enhancement_tough", level = 3}, {name = "item_enhancement_keen_eyed", level = 2}},
            universal = {{name = "item_enhancement_alert", level = 3}, {name = "item_enhancement_mystical", level = 3}, {name = "item_enhancement_titanic", level = 2}}
        }},
        [4] = {items = {
            {name = "item_giant_maul", level = 1},
            {name = "item_rattlecage", level = 1},
            {name = "item_idol_of_screeauk", level = 1},
            {name = "item_flayers_bota", level = 1},
            {name = "item_metamorphic_mandible", level = 1},
            {name = "item_dandelion_amulet", level = 1},
            {name = "item_prophets_pendulum", level = 1},
            {name = "item_conjurers_catalyst", level = 1},
            {name = "item_panic_button", level = 1},
            {name = "item_havoc_hammer", level = 1},
            {name = "item_imp_claw", level = 1},
            {name = "item_seer_stone", level = 1},
            {name = "item_repair_kit", level = 1},
            {name = "item_mirror_shield", level = 1},
            {name = "item_magnifying_monocle", level = 1}
        }, enhancements = {
            global = {
                {name = "item_enhancement_quickened", level = 4},
                {name = "item_enhancement_timeless", level = 1},
                {name = "item_enhancement_vampiric", level = 3},
                {name = "item_enhancement_boundless", level = 1},
                {name = "item_enhancement_evolved", level = 2},
                {name = "item_enhancement_fierce", level = 1},
                {name = "item_enhancement_dominant", level = 1},
                {name = "item_enhancement_restorative", level = 1},
                {name = "item_enhancement_thick", level = 1},
                {name = "item_mysterious_hat", level = 1}
            },
            strength = {{name = "item_enhancement_brawny", level = 4}, {name = "item_enhancement_tough", level = 4}, {name = "item_enhancement_crude", level = 3}},
            agility = {{name = "item_enhancement_alert", level = 4}, {name = "item_enhancement_brawny", level = 4}, {name = "item_enhancement_nimble", level = 3}},
            intelligence = {{name = "item_enhancement_mystical", level = 4}, {name = "item_enhancement_tough", level = 4}, {name = "item_enhancement_keen_eyed", level = 3}},
            universal = {{name = "item_enhancement_alert", level = 4}, {name = "item_enhancement_mystical", level = 4}, {name = "item_enhancement_titanic", level = 3}}
        }},
        [5] = {items = {
            {name = "item_desolator_2", level = 1},
            {name = "item_fallen_sky", level = 1},
            {name = "item_demonicon", level = 1},
            {name = "item_minotaur_horn", level = 1},
            {name = "item_riftshadow_prism", level = 1},
            {name = "item_dezun_bloodrite", level = 1},
            {name = "item_divine_regalia", level = 1},
            {name = "item_harmonizer", level = 1},
            {name = "item_heavy_blade", level = 1},
            {name = "item_enchanters_bauble", level = 1},
            {name = "item_nemesis_curse", level = 1},
            {name = "item_ceremonial_robe", level = 1},
            {name = "item_ballista", level = 1},
            {name = "item_giants_ring", level = 1},
            {name = "item_ex_machina", level = 1}
        }, enhancements = {
            global = {
                {name = "item_enhancement_timeless", level = 2},
                {name = "item_enhancement_evolved", level = 3},
                {name = "item_enhancement_fleetfooted", level = 1},
                {name = "item_enhancement_vampiric", level = 4},
                {name = "item_enhancement_titanic", level = 4},
                {name = "item_enhancement_crude", level = 4},
                {name = "item_enhancement_boundless", level = 2},
                {name = "item_enhancement_fierce", level = 2},
                {name = "item_enhancement_dominant", level = 2},
                {name = "item_enhancement_restorative", level = 2},
                {name = "item_enhancement_thick", level = 2},
                {name = "item_mysterious_hat", level = 2},
                {name = "item_spell_prism", level = 1},
                {name = "item_paladin_sword", level = 1}
            },
            strength = {{name = "item_enhancement_hulking", level = 1}},
            agility = {{name = "item_enhancement_audacious", level = 1}},
            intelligence = {{name = "item_enhancement_feverish", level = 1}},
            universal = {{name = "item_enhancement_manic", level = 1}}
        }}
    }
end
function NeutralItemManager.GetEnhancementPoolForHero(self, pools, hero)
    local primary = hero:GetPrimaryAttribute()
    repeat
        local ____switch13 = primary
        local ____cond13 = ____switch13 == DOTA_ATTRIBUTE_STRENGTH
        if ____cond13 then
            return pools.strength
        end
        ____cond13 = ____cond13 or ____switch13 == DOTA_ATTRIBUTE_AGILITY
        if ____cond13 then
            return pools.agility
        end
        ____cond13 = ____cond13 or ____switch13 == DOTA_ATTRIBUTE_INTELLECT
        if ____cond13 then
            return pools.intelligence
        end
        ____cond13 = ____cond13 or ____switch13 == DOTA_ATTRIBUTE_ALL
        if ____cond13 then
            return pools.universal
        end
        do
            return pools.universal
        end
    until true
end
function NeutralItemManager.GetTargetTier(self)
    local gameTime = GameRules:GetDOTATime(false, false)
    local startTimes = self:GetTierStartTimes()
    do
        local i = #startTimes - 1
        while i >= 0 do
            if gameTime > startTimes[i + 1] then
                return i + 1
            end
            i = i - 1
        end
    end
    return 0
end
function NeutralItemManager.GetRandomTierItem(self, tier, neutralItemConfig)
    local ____opt_0 = neutralItemConfig[tier]
    local items = ____opt_0 and ____opt_0.items or ({})
    if #items == 0 then
        return nil
    end
    return self:SelectRandomItem(items)
end
function NeutralItemManager.GetRandomTierEnhancements(self, tier, neutralItemConfig, hero)
    local tierCfg = neutralItemConfig[tier]
    if not tierCfg then
        return nil
    end
    local pools = tierCfg.enhancements
    local primaryPool = self:GetEnhancementPoolForHero(pools, hero)
    local ____array_2 = __TS__SparseArrayNew(unpack(pools.global))
    __TS__SparseArrayPush(
        ____array_2,
        unpack(primaryPool)
    )
    local combined = {__TS__SparseArraySpread(____array_2)}
    if #combined == 0 then
        return nil
    end
    return self:SelectRandomItem(combined)
end
function NeutralItemManager.BuildNeutralTierMap(self)
    local map = __TS__New(Map)
    for ____, ____value in ipairs(__TS__ObjectEntries(self:GetDefaultConfig())) do
        local tier = ____value[1]
        local tierConfig = ____value[2]
        local t = __TS__Number(tier)
        for ____, item in ipairs(tierConfig.items) do
            map:set(
                (item.name .. ":") .. tostring(item.level),
                t
            )
        end
        for ____, pool in ipairs(__TS__ObjectValues(tierConfig.enhancements)) do
            for ____, item in __TS__Iterator(pool) do
                map:set(
                    (tostring(item.name) .. ":") .. tostring(item.level),
                    t
                )
            end
        end
    end
    return map
end
function NeutralItemManager.GetNeutralItemTier(self, itemName, level)
    if not self.neutralTierMap then
        self.neutralTierMap = self:BuildNeutralTierMap()
    end
    return self.neutralTierMap:get((itemName .. ":") .. tostring(level))
end
function NeutralItemManager.SelectRandomItem(self, items)
    if #items == 0 then
        return nil
    end
    local totalWeight = __TS__ArrayReduce(
        items,
        function(____, sum, item) return sum + (item.weight or 1) end,
        0
    )
    local random = RandomFloat(0, totalWeight)
    for ____, item in ipairs(items) do
        random = random - (item.weight or 1)
        if random <= 0 then
            return item
        end
    end
    return items[1]
end
return ____exports
