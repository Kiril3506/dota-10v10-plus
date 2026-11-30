--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____item_2Dtier_2Dconfig = require("ai.build-item.item-tier-config")
local ItemTier = ____item_2Dtier_2Dconfig.ItemTier
--- 英雄模板类型枚举
-- 按英雄真实主属性（AttributePrimary）划分，与出装的属性三选一配件（护腕/怨灵系带/空灵挂件）匹配
____exports.HeroTemplate = HeroTemplate or ({})
____exports.HeroTemplate.Strength = "Strength"
____exports.HeroTemplate.Agility = "Agility"
____exports.HeroTemplate.Intelligence = "Intelligence"
____exports.HeroTemplate.Universal = "Universal"
--- 力量模板
-- 适用于: Axe, Pudge, Sven等
local StrengthTemplate = {name = ____exports.HeroTemplate.Strength, itemsByTier = {
    [ItemTier.T1] = {"item_phase_boots", "item_bracer", "item_vanguard"},
    [ItemTier.T2] = {
        "item_blink",
        "item_blade_mail",
        "item_echo_sabre_2",
        "item_radiance",
        "item_black_king_bar"
    },
    [ItemTier.T3] = {"item_overwhelming_blink", "item_blade_mail_2", "item_heart", "item_radiance_2"},
    [ItemTier.T4] = {
        "item_black_king_bar_2",
        "item_jump_jump_jump",
        "item_insight_armor",
        "item_undying_heart",
        "item_abyssal_blade_v2",
        "item_shivas_guard_2"
    },
    [ItemTier.T5] = {"item_beast_shield", "item_beast_armor", "item_withered_spring"}
}, consumablesByTier = {
    [ItemTier.T1] = {"item_blood_grenade"},
    [ItemTier.T2] = {"item_aghanims_shard", "item_wings_of_haste"},
    [ItemTier.T3] = {"item_ultimate_scepter_2", "item_moon_shard_datadriven"},
    [ItemTier.T4] = {"item_tome_of_strength"},
    [ItemTier.T5] = {}
}}
--- 敏捷模板
-- 适用于: PA, Riki, Luna, Drow, Sniper等敏捷英雄（近战/远程共用，差异化留给英雄专属池）
local AgilityTemplate = {name = ____exports.HeroTemplate.Agility, itemsByTier = {
    [ItemTier.T1] = {"item_power_treads", "item_wraith_band", "item_vanguard", "item_mask_of_madness"},
    [ItemTier.T2] = {"item_sange_and_yasha", "item_monkey_king_bar", "item_black_king_bar"},
    [ItemTier.T3] = {"item_wasp_callous", "item_satanic", "item_monkey_king_bar_2"},
    [ItemTier.T4] = {
        "item_black_king_bar_2",
        "item_wasp_golden",
        "item_infernal_desolator",
        "item_excalibur",
        "item_abyssal_blade_v2",
        "item_satanic_2"
    },
    [ItemTier.T5] = {"item_rapier_ultra_bot_1", "item_magic_sword", "item_switchable_crit_blade", "item_hawkeye_turret"}
}, consumablesByTier = {
    [ItemTier.T1] = {"item_blood_grenade"},
    [ItemTier.T2] = {"item_aghanims_shard", "item_wings_of_haste"},
    [ItemTier.T3] = {"item_ultimate_scepter_2"},
    [ItemTier.T4] = {"item_tome_of_agility"},
    [ItemTier.T5] = {}
}}
--- 智力模板
-- 适用于: Lion, Lina, Shadow Shaman, Crystal Maiden, Lich等智力英雄（核心/辅助共用，差异化留给英雄专属池）
local IntelligenceTemplate = {name = ____exports.HeroTemplate.Intelligence, itemsByTier = {
    [ItemTier.T1] = {
        "item_arcane_boots",
        "item_null_talisman",
        "item_hand_of_midas",
        "item_tranquil_boots",
        "item_magic_wand"
    },
    [ItemTier.T2] = {
        "item_octarine_core",
        "item_rod_of_atos",
        "item_glimmer_cape",
        "item_force_staff",
        "item_aether_lens_2",
        "item_aeon_disk",
        "item_refresher",
        "item_holy_locket",
        "item_hand_of_group",
        "item_guardian_greaves"
    },
    [ItemTier.T3] = {
        "item_arcane_blink_2",
        "item_magic_scepter",
        "item_sheepstick",
        "item_aeon_pendant",
        "item_orb_of_the_brine"
    },
    [ItemTier.T4] = {
        "item_arcane_blink",
        "item_hallowed_scepter",
        "item_necronomicon_staff",
        "item_refresh_core",
        "item_shivas_guard_2",
        "item_gungir_2",
        "item_guardian_greaves_artifact"
    },
    [ItemTier.T5] = {"item_time_gem", "item_magic_crit_blade"}
}, consumablesByTier = {
    [ItemTier.T1] = {"item_infused_raindrop"},
    [ItemTier.T2] = {"item_aghanims_shard", "item_wings_of_haste"},
    [ItemTier.T3] = {"item_ultimate_scepter_2"},
    [ItemTier.T4] = {"item_tome_of_intelligence"},
    [ItemTier.T5] = {}
}}
--- 全才模板
-- 适用于: AttributePrimary 为 ALL 的英雄。不含护腕/怨灵系带/空灵挂件这类属性三选一配件
-- （无法判断该倾向哪个属性），只用不依赖单一属性的中性装备与常规强力装备线
local UniversalTemplate = {name = ____exports.HeroTemplate.Universal, itemsByTier = {
    [ItemTier.T1] = {"item_power_treads", "item_magic_wand", "item_hand_of_midas", "item_vanguard"},
    [ItemTier.T2] = {
        "item_black_king_bar",
        "item_sange_and_yasha",
        "item_force_staff",
        "item_blink",
        "item_aether_lens_2"
    },
    [ItemTier.T3] = {"item_satanic", "item_aeon_pendant", "item_blade_mail_2"},
    [ItemTier.T4] = {"item_black_king_bar_2", "item_refresh_core", "item_excalibur", "item_shivas_guard_2"},
    [ItemTier.T5] = {"item_time_gem", "item_switchable_crit_blade"}
}, consumablesByTier = {[ItemTier.T2] = {"item_aghanims_shard", "item_wings_of_haste"}, [ItemTier.T3] = {"item_ultimate_scepter_2"}, [ItemTier.T5] = {}}}
--- 主属性对三种属性之书的加权（供 tome 阶段循环购买使用）
-- 全才（Attributes.ALL）三者均分
____exports.PrimaryAttributeTomeWeights = {[DOTA_ATTRIBUTE_STRENGTH] = {strength = 0.5, agility = 0.25, intelligence = 0.25}, [DOTA_ATTRIBUTE_AGILITY] = {strength = 0.25, agility = 0.5, intelligence = 0.25}, [DOTA_ATTRIBUTE_INTELLECT] = {strength = 0.25, agility = 0.25, intelligence = 0.5}, [DOTA_ATTRIBUTE_ALL] = {strength = 1 / 3, agility = 1 / 3, intelligence = 1 / 3}}
--- 根据难度倍率获取 tome 购买上限（不含洛书）
function ____exports.GetTomePurchaseCap(self, multiplier)
    if multiplier < 3 then
        return 6
    elseif multiplier < 6 then
        return 12
    elseif multiplier < 10 then
        return 20
    elseif multiplier < 15 then
        return 30
    else
        return 60
    end
end
--- 所有英雄模板配置
____exports.HeroTemplates = {[____exports.HeroTemplate.Strength] = StrengthTemplate, [____exports.HeroTemplate.Agility] = AgilityTemplate, [____exports.HeroTemplate.Intelligence] = IntelligenceTemplate, [____exports.HeroTemplate.Universal] = UniversalTemplate}
--- 根据模板类型获取模板配置
function ____exports.getHeroTemplate(self, template)
    return ____exports.HeroTemplates[template]
end
--- 根据模板和 tier 获取推荐装备列表
function ____exports.getTemplateItemsByTier(self, template, tier)
    local templateConfig = ____exports.HeroTemplates[template]
    if not templateConfig then
        return {}
    end
    return templateConfig.itemsByTier[tier] or ({})
end
--- 根据模板和 tier 获取消耗品列表
function ____exports.getTemplateConsumablesByTier(self, template, tier)
    local templateConfig = ____exports.HeroTemplates[template]
    if not templateConfig or not templateConfig.consumablesByTier then
        return {}
    end
    return templateConfig.consumablesByTier[tier] or ({})
end
return ____exports
