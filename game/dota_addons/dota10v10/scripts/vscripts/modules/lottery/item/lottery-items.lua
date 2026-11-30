--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
--- 物品抽奖池，Tier 7-1。配合 POOL_RATES 累计阈值使用（见 item-lottery-helper）。
____exports.itemTiers = {
    {level = 7, names = {"item_tome_of_luoshu", "item_passive_skill_tome"}},
    {level = 6, names = {"item_awaken_stone", "item_inventory_slot_unlock"}},
    {level = 5, names = {
        "item_fusion_hawkeye",
        "item_fusion_forbidden",
        "item_fusion_brutal",
        "item_fusion_beast",
        "item_fusion_life",
        "item_fusion_shadow",
        "item_fusion_magic",
        "item_fusion_agile"
    }},
    {level = 4, names = {
        "item_tome_of_ability_reset",
        "item_tome_of_agility",
        "item_tome_of_intelligence",
        "item_tome_of_strength",
        "item_ultimate_scepter_2",
        "item_hydras_breath",
        "item_roshans_banner",
        "item_light_part",
        "item_dark_part",
        "item_veil_of_discord_2"
    }},
    {level = 3, names = {
        "item_consumable_gem",
        "item_candy_candy",
        "item_force_staff_2",
        "item_sange_and_yasha",
        "item_kaya_and_sange",
        "item_yasha_and_kaya",
        "item_bfury",
        "item_solar_crest",
        "item_aether_lens_2",
        "item_wings_of_haste",
        "item_crellas_crozier",
        "item_specialists_array",
        "item_hand_of_group"
    }},
    {level = 2, names = {
        "item_tome_of_knowledge",
        "item_aghanims_shard",
        "item_great_famango",
        "item_hand_of_midas",
        "item_force_staff",
        "item_glimmer_cape",
        "item_essence_distiller",
        "item_ancient_janggo",
        "item_holy_locket",
        "item_consecrated_wraps",
        "item_veil_of_discord"
    }},
    {level = 1, names = {
        "item_bracer",
        "item_wraith_band",
        "item_null_talisman",
        "item_infused_raindrop",
        "item_magic_wand",
        "item_bottle",
        "item_arcane_boots",
        "item_phase_boots",
        "item_power_treads"
    }}
}
return ____exports
