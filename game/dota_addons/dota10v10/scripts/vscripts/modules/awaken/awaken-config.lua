local ____lualib = require("lualib_bundle")
local __TS__ArrayIncludes = ____lualib.__TS__ArrayIncludes
local ____exports = {}
____exports.ABILITY_REPLACEMENTS = {
    {heroName = "npc_dota_hero_centaur", newAbility = "special_bonus_unique_centaur_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_antimage", newAbility = "special_bonus_unique_antimage_mana_suppression_awaken", newLevel = 1},
    {heroName = "npc_dota_hero_terrorblade", newAbility = "terrorblade_sunder_awakened_status", newLevel = 1},
    {heroName = "npc_dota_hero_bounty_hunter", targetAbility = "bounty_hunter_track", newAbility = "bounty_hunter_track_awaken", newLevel = 0},
    {heroName = "npc_dota_hero_nyx_assassin", newAbility = "special_bonus_unique_nyx_assassin_mobile_burrow_awaken", newLevel = 1},
    {heroName = "npc_dota_hero_beastmaster", newAbility = "special_bonus_unique_beastmaster_awaken", newLevel = 1},
    {heroName = "npc_dota_hero_beastmaster", targetAbility = "beastmaster_wild_axes", newAbility = "beastmaster_wild_axes_awaken", newLevel = 0},
    {heroName = "npc_dota_hero_earthshaker", newAbility = "special_bonus_unique_earthshaker_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_abyssal_underlord", newAbility = "special_bonus_unique_underlord_demons_reach_awaken", newLevel = 1},
    {heroName = "npc_dota_hero_slark", newAbility = "special_bonus_unique_slark_permanent_essence_awaken", newLevel = 1},
    {heroName = "npc_dota_hero_abaddon", newAbility = "special_bonus_unique_abaddon_quickening_awaken", newLevel = 1},
    {heroName = "npc_dota_hero_skywrath_mage", newAbility = "skywrath_mage_staff_of_the_scion", newLevel = 1},
    {heroName = "npc_dota_hero_skywrath_mage", newAbility = "special_bonus_unique_skywrath_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_dazzle", newAbility = "special_bonus_unique_dazzle_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_storm_spirit", newAbility = "special_bonus_unique_storm_spirit_upgrade", newLevel = 1},
    {
        heroName = "npc_dota_hero_elder_titan",
        targetAbility = "elder_titan_ancestral_spirit",
        newAbility = "elder_titan_ancestral_spirit_awaken",
        newLevel = 0,
        keepHiddenWhile = "elder_titan_return_spirit"
    },
    {heroName = "npc_dota_hero_techies", newAbility = "techies_squees_scope", newLevel = 1},
    {heroName = "npc_dota_hero_undying", newAbility = "special_bonus_unique_undying_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_lich", newAbility = "special_bonus_unique_lich_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_doom_bringer", targetAbility = "doom_bringer_doom", newAbility = "doom_bringer_doom_awakened", newLevel = 0},
    {heroName = "npc_dota_hero_keeper_of_the_light", newAbility = "special_bonus_unique_keeper_of_the_light_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_crystal_maiden", newAbility = "special_bonus_unique_crystal_maiden_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_tiny", newAbility = "special_bonus_unique_tiny_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_legion_commander", targetSlot = 4, newAbility = "legion_commander_auto_duel", newLevel = 1},
    {heroName = "npc_dota_hero_phoenix", newAbility = "special_bonus_unique_phoenix_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_warlock", newAbility = "special_bonus_unique_warlock_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_sven", newAbility = "special_bonus_unique_sven_upgrade", newLevel = 0, inheritLevelFrom = "sven_storm_bolt"},
    {heroName = "npc_dota_hero_rattletrap", newAbility = "special_bonus_unique_rattletrap_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_windrunner", targetAbility = "windrunner_focusfire", newAbility = "windrunner_whirlwind_custom", newLevel = 0},
    {heroName = "npc_dota_hero_kunkka", targetSlot = 3, newAbility = "kunkka_torrent_storm", newLevel = 1},
    {
        heroName = "npc_dota_hero_ogre_magi",
        targetAbility = "ogre_magi_dumb_luck",
        newAbility = "ogre_magi_multicast_lua",
        newLevel = 0,
        inheritLevelFrom = "ogre_magi_multicast"
    },
    {heroName = "npc_dota_hero_winter_wyvern", newAbility = "special_bonus_unique_winter_wyvern_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_monkey_king", newAbility = "special_bonus_unique_monkey_king_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_lina", newAbility = "special_bonus_unique_lina_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_bristleback", newAbility = "special_bonus_unique_bristleback_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_drow_ranger", newAbility = "special_bonus_unique_drow_ranger_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_nevermore", newAbility = "special_bonus_unique_nevermore_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_witch_doctor", newAbility = "special_bonus_unique_witch_doctor_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_phantom_assassin", targetAbility = "phantom_assassin_stifling_dagger", newAbility = "special_bonus_unique_phantom_assassin_upgrade", newLevel = 0},
    {heroName = "npc_dota_hero_zuus", newAbility = "special_bonus_unique_zuus_upgrade", newLevel = 1},
    {heroName = "npc_dota_hero_necrolyte", targetAbility = "necrolyte_heartstopper_aura", newAbility = "necrolyte_heartstopper_aura_datadriven", newLevel = 0},
    {heroName = "npc_dota_hero_axe", targetSlot = 3, newAbility = "axe_auto_culling_blade", newLevel = 1},
    {heroName = "npc_dota_hero_sniper", targetAbility = "sniper_assassinate", newAbility = "special_bonus_unique_sniper_assassinate_upgrade", newLevel = 0},
    {heroName = "npc_dota_hero_juggernaut", targetAbility = "juggernaut_blade_fury", newAbility = "juggernaut_blade_fury_custom", newLevel = 0},
    {heroName = "npc_dota_hero_pudge", targetAbility = "pudge_meat_hook", newAbility = "pudge_meat_hook_lua", newLevel = 0}
}
--- 限时免费体验清单：清单内英雄不需积分解锁，选它出场即自动觉醒。
-- 新觉醒发布时加入，下次发版由 awaken-ability skill 流程确认移出。
____exports.FREE_TRIAL_HEROES = {
    "npc_dota_hero_centaur",
    "npc_dota_hero_antimage",
    "npc_dota_hero_terrorblade",
    "npc_dota_hero_bounty_hunter",
    "npc_dota_hero_phantom_assassin",
    "npc_dota_hero_drow_ranger",
    "npc_dota_hero_kunkka",
    "npc_dota_hero_storm_spirit",
    "npc_dota_hero_rattletrap"
}
--- 可觉醒英雄名去重列表（随机抽选的英雄池真源）
function ____exports.getAwakenHeroNames(self)
    local names = {}
    for ____, replacement in ipairs(____exports.ABILITY_REPLACEMENTS) do
        if not __TS__ArrayIncludes(names, replacement.heroName) then
            names[#names + 1] = replacement.heroName
        end
    end
    return names
end
return ____exports
