--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____bot_2Dbuild_2Dtemplate = require("ai.build-item.bot-build-template")
local HeroTemplate = ____bot_2Dbuild_2Dtemplate.HeroTemplate
local ____item_2Dtier_2Dconfig = require("ai.build-item.item-tier-config")
local ItemTier = ____item_2Dtier_2Dconfig.ItemTier
--- 所有英雄的出装配置
____exports.HeroBuilds = {
    npc_dota_hero_bounty_hunter = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_hand_of_midas",
            "item_power_treads",
            "item_vanguard",
            "item_wraith_band",
            "item_orb_of_corrosion",
            "item_quelling_blade_2_datadriven",
            "item_falcon_blade",
            "item_magic_wand"
        },
        [ItemTier.T2] = {
            "item_sange_and_yasha",
            "item_monkey_king_bar",
            "item_black_king_bar",
            "item_desolator",
            "item_bfury",
            "item_hand_of_group",
            {item = "item_echo_sabre_2", weight = 2}
        },
        [ItemTier.T3] = {
            "item_wasp_callous",
            "item_satanic",
            "item_butterfly",
            "item_dodo_desolator",
            "item_sacred_trident",
            "item_armlet_pro_max",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_blue_fantasy",
            "item_sange_and_yasha_1",
            "item_black_king_bar_2",
            "item_infernal_desolator",
            "item_wasp_golden",
            "item_excalibur",
            {item = "item_abyssal_blade_v2", weight = 2}
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_magic_sword",
            "item_switchable_crit_blade",
            "item_sacred_six_vein",
            "item_time_gem",
            "item_beast_armor",
            "item_withered_spring"
        }
    }},
    npc_dota_hero_bloodseeker = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_phase_boots",
            "item_wraith_band",
            "item_vanguard",
            "item_orb_of_corrosion",
            "item_magic_wand",
            "item_falcon_blade",
            "item_lesser_crit"
        },
        [ItemTier.T2] = {
            "item_basher",
            "item_echo_sabre_2",
            "item_sange_and_yasha",
            "item_black_king_bar",
            "item_bfury",
            "item_hand_of_group",
            "item_desolator"
        },
        [ItemTier.T3] = {
            "item_mjollnir",
            "item_wasp_callous",
            "item_radiance_2",
            "item_satanic",
            "item_butterfly",
            "item_dodo_desolator",
            "item_sacred_trident",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_blue_fantasy",
            "item_abyssal_blade_v2",
            "item_infernal_desolator",
            "item_wasp_golden",
            "item_black_king_bar_2",
            "item_excalibur"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_magic_sword",
            "item_sacred_six_vein",
            "item_switchable_crit_blade",
            "item_beast_armor",
            "item_time_gem"
        }
    }},
    npc_dota_hero_riki = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_falcon_blade",
            "item_magic_wand",
            "item_quelling_blade_2_datadriven",
            "item_vanguard",
            "item_lesser_crit"
        },
        [ItemTier.T2] = {
            "item_bfury",
            "item_sange_and_yasha",
            "item_basher",
            "item_hand_of_group",
            "item_desolator",
            "item_black_king_bar",
            "item_echo_sabre_2",
            "item_monkey_king_bar"
        },
        [ItemTier.T3] = {
            "item_greater_crit",
            "item_dodo_desolator",
            "item_butterfly",
            "item_wasp_despotic",
            "item_sacred_trident",
            "item_radiance_2",
            "item_satanic",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_infernal_desolator",
            "item_blue_fantasy",
            "item_sange_and_yasha_1",
            "item_abyssal_blade_v2",
            "item_satanic_2",
            "item_excalibur",
            "item_bfury_ultra",
            "item_refresh_core"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_magic_sword",
            "item_switchable_crit_blade",
            "item_time_gem",
            "item_sacred_six_vein",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_meepo = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_orb_of_corrosion",
            "item_wraith_band",
            "item_magic_wand",
            "item_mask_of_madness",
            "item_vanguard",
            "item_falcon_blade"
        },
        [ItemTier.T2] = {
            "item_echo_sabre_2",
            "item_yasha_and_kaya",
            "item_hand_of_group",
            "item_black_king_bar",
            "item_bfury",
            "item_desolator",
            "item_sange_and_yasha",
            "item_monkey_king_bar"
        },
        [ItemTier.T3] = {
            "item_wasp_callous",
            "item_dodo_desolator",
            "item_armlet_pro_max",
            "item_satanic",
            "item_butterfly",
            "item_sacred_trident",
            "item_greater_crit",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_black_king_bar_2",
            "item_infernal_desolator",
            "item_abyssal_blade_v2",
            "item_wasp_golden",
            {item = "item_jump_jump_jump", weight = 2},
            "item_excalibur",
            "item_bfury_ultra",
            "item_refresh_core",
            "item_sange_and_yasha_1",
            "item_saint_orb"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_magic_sword",
            "item_switchable_crit_blade",
            "item_sacred_six_vein",
            "item_beast_armor",
            "item_withered_spring",
            "item_beast_shield",
            "item_time_gem"
        }
    }},
    npc_dota_hero_luna = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_mask_of_madness",
            "item_magic_wand",
            "item_lesser_crit",
            "item_vanguard"
        },
        [ItemTier.T2] = {
            "item_sange_and_yasha",
            "item_hand_of_group",
            "item_black_king_bar",
            "item_hurricane_pike",
            "item_desolator",
            "item_specialists_array",
            "item_monkey_king_bar",
            "item_maelstrom",
            "item_shotgun"
        },
        [ItemTier.T3] = {
            {item = "item_hurricane_pike_2", weight = 2},
            "item_wasp_callous",
            "item_dodo_desolator",
            "item_shotgun_v2",
            "item_hydras_breath",
            "item_butterfly",
            "item_sacred_trident",
            "item_satanic",
            "item_mjollnir",
            "item_greater_crit",
            "item_vladmir_2",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_infernal_desolator",
            "item_wasp_golden",
            "item_satanic_2",
            "item_skadi_2",
            "item_excalibur",
            "item_black_king_bar_2",
            "item_hydras_breath_2",
            "item_refresh_core",
            "item_saint_orb"
        },
        [ItemTier.T5] = {
            "item_hawkeye_turret",
            "item_rapier_ultra_bot_1",
            "item_switchable_crit_blade",
            "item_swift_glove",
            "item_sacred_six_vein",
            "item_dracula_mask",
            "item_magic_sword",
            "item_time_gem",
            "item_beast_shield",
            "item_beast_armor"
        }
    }},
    npc_dota_hero_medusa = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_magic_wand",
            "item_lesser_crit",
            "item_quelling_blade_2_datadriven",
            {item = "item_mask_of_madness", weight = 2}
        },
        [ItemTier.T2] = {
            "item_hand_of_group",
            "item_hurricane_pike",
            "item_desolator",
            "item_maelstrom",
            "item_black_king_bar",
            "item_monkey_king_bar",
            "item_specialists_array",
            "item_sange_and_yasha"
        },
        [ItemTier.T3] = {
            {item = "item_hurricane_pike_2", weight = 2},
            "item_shotgun_v2",
            "item_dodo_desolator",
            "item_mjollnir",
            "item_hydras_breath",
            "item_wasp_callous",
            "item_sacred_trident",
            "item_greater_crit",
            "item_butterfly",
            "item_skadi",
            "item_revenants_brooch_ultra",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_infernal_desolator",
            "item_wasp_golden",
            "item_excalibur",
            "item_black_king_bar_2",
            "item_hydras_breath_2",
            "item_skadi_2",
            "item_refresh_core",
            "item_mjollnir_2",
            "item_sange_and_yasha_1",
            "item_kaya_and_sange_1"
        },
        [ItemTier.T5] = {
            "item_hawkeye_turret",
            "item_switchable_crit_blade",
            "item_swift_glove",
            "item_sacred_six_vein",
            "item_beast_shield",
            "item_time_gem",
            "item_rapier_ultra_bot_1",
            "item_beast_armor",
            "item_six_paths_reincarnation_gun"
        }
    }},
    npc_dota_hero_phantom_assassin = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_falcon_blade",
            "item_orb_of_corrosion",
            "item_magic_wand",
            "item_quelling_blade_2_datadriven",
            "item_lesser_crit"
        },
        [ItemTier.T2] = {
            {item = "item_desolator", weight = 2},
            "item_bfury",
            {item = "item_basher", weight = 2},
            "item_echo_sabre",
            "item_hand_of_group",
            "item_black_king_bar",
            "item_monkey_king_bar",
            "item_sange_and_yasha"
        },
        [ItemTier.T3] = {
            "item_dodo_desolator",
            "item_skadi",
            "item_satanic",
            "item_vladmir_2",
            "item_sacred_trident",
            "item_wasp_despotic",
            "item_armlet_pro_max",
            "item_adi_king_plus",
            "item_greater_crit",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_infernal_desolator",
            "item_black_king_bar_2",
            "item_refresh_core",
            "item_abyssal_blade_v2",
            "item_satanic_2",
            "item_excalibur",
            "item_bfury_ultra",
            "item_skadi_2",
            "item_wasp_golden"
        },
        [ItemTier.T5] = {
            "item_magic_sword",
            "item_switchable_crit_blade",
            "item_sacred_six_vein",
            "item_time_gem",
            "item_rapier_ultra_bot_1",
            "item_dracula_mask",
            "item_beast_shield",
            "item_swift_glove",
            "item_beast_armor",
            "item_shadow_judgment"
        }
    }},
    npc_dota_hero_nevermore = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_mask_of_madness",
            "item_falcon_blade",
            "item_magic_wand",
            "item_lesser_crit"
        },
        [ItemTier.T2] = {
            "item_blink",
            "item_travel_boots",
            "item_hand_of_group",
            "item_yasha_and_kaya",
            "item_black_king_bar",
            "item_desolator",
            "item_hurricane_pike",
            "item_octarine_core",
            "item_refresher",
            "item_specialists_array",
            "item_aether_lens_2",
            "item_maelstrom"
        },
        [ItemTier.T3] = {
            "item_wasp_callous",
            "item_hurricane_pike_2",
            "item_shotgun_v2",
            "item_dodo_desolator",
            "item_hydras_breath",
            "item_sacred_trident",
            "item_arcane_blink_2",
            "item_mjollnir",
            "item_greater_crit",
            "item_satanic",
            "item_vladmir_2",
            {item = "item_monkey_king_bar_2", weight = 2},
            "item_arcane_octarine_core"
        },
        [ItemTier.T4] = {
            "item_black_king_bar_2",
            "item_infernal_desolator",
            "item_wasp_golden",
            "item_arcane_blink",
            "item_skadi_2",
            "item_satanic_2",
            "item_excalibur",
            "item_refresh_core",
            "item_hydras_breath_2"
        },
        [ItemTier.T5] = {
            "item_hawkeye_turret",
            "item_time_gem",
            "item_sacred_six_vein",
            "item_switchable_crit_blade",
            "item_rapier_ultra_bot_1",
            "item_swift_glove",
            "item_dracula_mask",
            "item_beast_shield",
            "item_beast_armor"
        }
    }},
    npc_dota_hero_juggernaut = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_quelling_blade_2_datadriven",
            "item_orb_of_corrosion",
            "item_falcon_blade",
            "item_wraith_band",
            "item_magic_wand",
            "item_lesser_crit"
        },
        [ItemTier.T2] = {
            "item_hand_of_group",
            {item = "item_bfury", weight = 2},
            {item = "item_basher", weight = 2},
            "item_sange_and_yasha",
            "item_blink",
            "item_echo_sabre",
            "item_desolator",
            "item_monkey_king_bar",
            "item_refresher",
            "item_black_king_bar"
        },
        [ItemTier.T3] = {
            "item_dodo_desolator",
            "item_sacred_trident",
            "item_skadi",
            "item_mjollnir",
            "item_armlet_pro_max",
            "item_silver_edge_2",
            "item_butterfly",
            "item_wasp_despotic",
            "item_adi_king_plus",
            "item_greater_crit",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_bfury_ultra",
            "item_infernal_desolator",
            "item_excalibur",
            "item_refresh_core",
            "item_black_king_bar_2",
            "item_sange_and_yasha_1",
            "item_blue_fantasy",
            "item_skadi_2",
            "item_abyssal_blade_v2",
            {item = "item_jump_jump_jump", weight = 2}
        },
        [ItemTier.T5] = {
            "item_magic_sword",
            "item_switchable_crit_blade",
            "item_sacred_six_vein",
            "item_time_gem",
            "item_swift_glove",
            "item_beast_shield",
            "item_rapier_ultra_bot_1",
            "item_dracula_mask",
            "item_beast_armor"
        }
    }},
    npc_dota_hero_drow_ranger = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_falcon_blade",
            "item_mask_of_madness",
            "item_magic_wand",
            "item_vanguard",
            "item_lesser_crit"
        },
        [ItemTier.T2] = {
            "item_hurricane_pike",
            "item_hand_of_group",
            "item_desolator",
            "item_black_king_bar",
            "item_shotgun",
            "item_sange_and_yasha",
            "item_monkey_king_bar"
        },
        [ItemTier.T3] = {
            "item_hurricane_pike_2",
            "item_shotgun_v2",
            "item_butterfly",
            "item_hydras_breath",
            "item_dodo_desolator",
            "item_wasp_callous",
            "item_mjollnir",
            "item_sacred_trident",
            {item = "item_monkey_king_bar_2", weight = 2},
            {item = "item_silver_edge_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_excalibur",
            "item_satanic_2",
            "item_black_king_bar_2",
            "item_infernal_desolator",
            "item_wasp_golden",
            "item_hydras_breath_2",
            "item_sange_and_yasha_1"
        },
        [ItemTier.T5] = {
            "item_hawkeye_turret",
            "item_switchable_crit_blade",
            "item_swift_glove",
            "item_dracula_mask",
            "item_beast_shield",
            "item_time_gem",
            "item_rapier_ultra_bot_1",
            "item_six_paths_reincarnation_gun"
        }
    }},
    npc_dota_hero_sniper = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_mask_of_madness",
            "item_magic_wand",
            "item_lesser_crit",
            "item_falcon_blade"
        },
        [ItemTier.T2] = {
            "item_sange_and_yasha",
            "item_maelstrom",
            "item_hand_of_group",
            "item_desolator",
            "item_monkey_king_bar",
            "item_specialists_array",
            "item_black_king_bar",
            "item_hurricane_pike"
        },
        [ItemTier.T3] = {
            "item_hurricane_pike_2",
            "item_shotgun_v2",
            "item_dodo_desolator",
            "item_hydras_breath",
            "item_mjollnir",
            "item_wasp_despotic",
            "item_satanic",
            "item_butterfly",
            "item_sacred_trident",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_satanic_2",
            "item_black_king_bar_2",
            "item_infernal_desolator",
            "item_excalibur",
            "item_hydras_breath_2",
            "item_wasp_golden",
            "item_mjollnir_2",
            "item_sange_and_yasha_1",
            "item_refresh_core",
            "item_skadi_2"
        },
        [ItemTier.T5] = {
            "item_hawkeye_turret",
            "item_switchable_crit_blade",
            "item_swift_glove",
            "item_dracula_mask",
            "item_beast_shield",
            "item_rapier_ultra_bot_1",
            "item_time_gem",
            "item_six_paths_reincarnation_gun"
        }
    }},
    npc_dota_hero_viper = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_vanguard",
            "item_falcon_blade",
            "item_magic_wand",
            "item_mask_of_madness"
        },
        [ItemTier.T2] = {
            "item_sange_and_yasha",
            "item_travel_boots",
            "item_hand_of_group",
            "item_hurricane_pike",
            "item_black_king_bar",
            "item_desolator",
            "item_shivas_guard",
            "item_aether_lens_2"
        },
        [ItemTier.T3] = {
            "item_hurricane_pike_2",
            "item_wasp_callous",
            "item_shotgun_v2",
            "item_hydras_breath",
            "item_dodo_desolator",
            "item_sacred_trident",
            "item_radiance_2",
            "item_mjollnir",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_black_king_bar_2",
            "item_wasp_golden",
            "item_refresh_core",
            "item_skadi_2",
            "item_excalibur",
            "item_infernal_desolator",
            "item_hydras_breath_2"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_hawkeye_turret",
            "item_time_gem",
            "item_sacred_six_vein",
            "item_beast_armor",
            "item_magic_sword"
        }
    }},
    npc_dota_hero_vengefulspirit = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_falcon_blade",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_mask_of_madness",
            "item_soul_ring"
        },
        [ItemTier.T2] = {
            "item_desolator",
            "item_sange_and_yasha",
            "item_hand_of_group",
            {item = "item_solar_crest", weight = 2},
            "item_glimmer_cape",
            "item_hurricane_pike",
            "item_black_king_bar",
            "item_bfury",
            "item_shotgun",
            "item_monkey_king_bar"
        },
        [ItemTier.T3] = {
            "item_hurricane_pike_2",
            "item_wasp_callous",
            "item_dodo_desolator",
            "item_shotgun_v2",
            "item_hydras_breath",
            "item_mjollnir",
            "item_sacred_trident",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_infernal_desolator",
            "item_black_king_bar_2",
            "item_wasp_golden",
            "item_skadi_2",
            "item_excalibur",
            "item_hydras_breath_2",
            "item_bfury_ultra"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_hawkeye_turret",
            "item_magic_sword",
            "item_sacred_six_vein",
            "item_beast_shield",
            "item_time_gem",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_windrunner = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_mask_of_madness",
            "item_wraith_band",
            "item_vanguard",
            "item_falcon_blade",
            "item_lesser_crit"
        },
        [ItemTier.T2] = {
            "item_hand_of_group",
            "item_monkey_king_bar",
            "item_desolator",
            "item_hurricane_pike",
            "item_black_king_bar",
            "item_shotgun",
            "item_sange_and_yasha"
        },
        [ItemTier.T3] = {
            "item_wasp_despotic",
            "item_hurricane_pike_2",
            "item_greater_crit",
            "item_mjollnir",
            "item_dodo_desolator",
            "item_shotgun_v2",
            "item_hydras_breath",
            "item_sacred_trident",
            "item_satanic",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_infernal_desolator",
            "item_black_king_bar_2",
            "item_wasp_golden",
            "item_skadi_2",
            "item_excalibur",
            "item_hydras_breath_2",
            "item_satanic_2",
            "item_refresh_core"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_hawkeye_turret",
            "item_sacred_six_vein",
            "item_magic_sword",
            "item_time_gem",
            "item_dracula_mask",
            "item_six_paths_reincarnation_gun"
        }
    }},
    npc_dota_hero_spectre = {template = HeroTemplate.Agility, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_wraith_band",
            "item_magic_wand",
            "item_vanguard",
            "item_veil_of_discord",
            "item_orb_of_corrosion"
        },
        [ItemTier.T2] = {
            "item_blade_mail",
            "item_hand_of_group",
            "item_lotus_orb",
            "item_radiance",
            "item_sange_and_yasha",
            "item_black_king_bar",
            "item_armlet",
            "item_shivas_guard"
        },
        [ItemTier.T3] = {
            "item_blade_mail_2",
            "item_radiance_2",
            "item_heart",
            "item_consecrated_wraps_2",
            "item_sacred_trident",
            "item_aeon_pendant",
            "item_armlet_pro_max",
            "item_vladmir_2",
            "item_dodo_desolator"
        },
        [ItemTier.T4] = {
            "item_undying_heart",
            "item_blue_fantasy",
            "item_shivas_guard_2",
            {item = "item_jump_jump_jump", weight = 2},
            "item_satanic_2",
            "item_saint_orb",
            "item_sange_and_yasha_1",
            "item_force_field_ultra"
        },
        [ItemTier.T5] = {
            "item_beast_armor",
            "item_withered_spring",
            "item_sacred_six_vein",
            "item_beast_shield",
            "item_time_gem",
            "item_magic_sword",
            "item_switchable_crit_blade",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_lion = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_tranquil_boots",
            "item_null_talisman",
            "item_hand_of_midas",
            "item_magic_wand",
            "item_soul_ring",
            "item_falcon_blade",
            "item_vanguard"
        },
        [ItemTier.T2] = {
            "item_aether_lens_2",
            "item_hand_of_group",
            "item_blink",
            "item_glimmer_cape",
            {item = "item_solar_crest", weight = 2},
            "item_force_staff",
            "item_octarine_core",
            "item_refresher",
            "item_rod_of_atos",
            "item_meteor_hammer"
        },
        [ItemTier.T3] = {
            "item_aeon_pendant",
            "item_phylactery",
            "item_dagon_5",
            "item_magic_scepter",
            "item_arcane_blink_2",
            "item_sheepstick",
            "item_arcane_octarine_core",
            "item_meteor_hammer_2",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_hallowed_scepter",
            "item_necronomicon_staff",
            "item_refresh_core",
            "item_arcane_blink",
            "item_gungir_2",
            "item_yasha_and_kaya_1",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_magic_crit_blade",
            "item_sacred_six_vein",
            "item_forbidden_staff",
            "item_withered_spring",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_lina = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_null_talisman",
            "item_arcane_boots",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_vanguard",
            "item_falcon_blade",
            "item_soul_ring"
        },
        [ItemTier.T2] = {
            "item_rod_of_atos",
            "item_glimmer_cape",
            "item_hand_of_group",
            "item_blink",
            {item = "item_force_staff", weight = 2},
            {item = "item_aether_lens_2", weight = 2},
            "item_travel_boots",
            "item_octarine_core",
            "item_yasha_and_kaya",
            "item_black_king_bar",
            "item_maelstrom",
            "item_meteor_hammer"
        },
        [ItemTier.T3] = {
            "item_sacred_trident",
            "item_magic_scepter",
            "item_hurricane_pike_2",
            "item_revenants_brooch_ultra",
            "item_hydras_breath",
            "item_ethereal_blade",
            "item_shotgun_v2",
            "item_meteor_hammer_2",
            "item_mjollnir",
            "item_dodo_desolator",
            "item_devastator",
            "item_aeon_pendant",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_hallowed_scepter",
            "item_necronomicon_staff",
            "item_refresh_core",
            "item_arcane_blink",
            "item_gungir_2",
            "item_shivas_guard_2",
            "item_yasha_and_kaya_1",
            "item_kaya_and_sange_1",
            "item_devastator_2",
            "item_black_king_bar_2",
            "item_hydras_breath_2"
        },
        [ItemTier.T5] = {
            "item_magic_crit_blade",
            "item_time_gem",
            "item_sacred_six_vein",
            "item_forbidden_staff",
            "item_hawkeye_turret",
            "item_withered_spring",
            "item_six_paths_reincarnation_gun"
        }
    }},
    npc_dota_hero_shadow_shaman = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_null_talisman",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_vanguard",
            "item_falcon_blade",
            "item_soul_ring"
        },
        [ItemTier.T2] = {
            "item_holy_locket",
            {item = "item_glimmer_cape", weight = 2},
            "item_force_staff",
            {item = "item_aether_lens_2", weight = 2},
            "item_blink",
            "item_hand_of_group",
            "item_octarine_core",
            "item_refresher",
            "item_cyclone",
            "item_meteor_hammer",
            {item = "item_solar_crest", weight = 2}
        },
        [ItemTier.T3] = {
            "item_orb_of_the_brine",
            "item_aeon_pendant",
            "item_magic_scepter",
            "item_meteor_hammer_2",
            "item_sacred_trident",
            "item_phylactery",
            "item_arcane_blink_2",
            "item_sheepstick",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_black_king_bar_2",
            "item_arcane_blink",
            "item_necronomicon_staff",
            "item_refresh_core",
            "item_hallowed_scepter",
            "item_yasha_and_kaya_1",
            "item_kaya_and_sange_1",
            "item_saint_orb",
            "item_gungir_2",
            "item_undying_heart",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            "item_withered_spring",
            "item_time_gem",
            "item_magic_crit_blade",
            "item_sacred_six_vein",
            "item_forbidden_staff",
            "item_beast_shield",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_skywrath_mage = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_null_talisman",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_soul_ring",
            "item_falcon_blade",
            "item_vanguard"
        },
        [ItemTier.T2] = {
            "item_rod_of_atos",
            "item_force_staff",
            "item_glimmer_cape",
            "item_refresher",
            "item_aether_lens_2",
            "item_hand_of_group",
            "item_octarine_core",
            "item_kaya_and_sange",
            "item_yasha_and_kaya"
        },
        [ItemTier.T3] = {
            "item_sacred_trident",
            "item_bloodstone",
            "item_magic_scepter",
            "item_phylactery",
            "item_revenants_brooch_ultra",
            "item_dagon_5",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_hallowed_scepter",
            "item_refresh_core",
            "item_necronomicon_staff",
            "item_kaya_and_sange_1",
            "item_yasha_and_kaya_1",
            "item_gungir_2",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_magic_crit_blade",
            "item_forbidden_staff",
            "item_sacred_six_vein",
            "item_shadow_impact",
            "item_beast_shield",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_zuus = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_null_talisman",
            "item_magic_wand",
            "item_soul_ring",
            "item_hand_of_midas"
        },
        [ItemTier.T2] = {
            {item = "item_aether_lens_2", weight = 2},
            "item_hand_of_group",
            "item_octarine_core",
            "item_refresher",
            {item = "item_glimmer_cape", weight = 2},
            "item_hurricane_pike",
            "item_kaya_and_sange",
            "item_specialists_array",
            "item_black_king_bar",
            "item_witch_blade"
        },
        [ItemTier.T3] = {
            "item_magic_scepter",
            "item_hurricane_pike_2",
            "item_revenants_brooch_ultra",
            "item_dagon_5",
            "item_phylactery",
            "item_devastator",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_arcane_blink",
            "item_refresh_core",
            "item_hallowed_scepter",
            "item_yasha_and_kaya_1",
            "item_kaya_and_sange_1",
            "item_devastator_2",
            "item_gungir_2",
            "item_necronomicon_staff",
            "item_black_king_bar_2",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            "item_hawkeye_fighter",
            "item_magic_crit_blade",
            "item_time_gem",
            "item_sacred_six_vein",
            "item_hawkeye_turret",
            "item_shadow_impact",
            "item_forbidden_staff",
            "item_dracula_mask",
            "item_beast_shield"
        }
    }},
    npc_dota_hero_tinker = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_null_talisman",
            "item_arcane_boots",
            "item_magic_wand",
            "item_soul_ring",
            "item_hand_of_midas"
        },
        [ItemTier.T2] = {
            {item = "item_blink", weight = 10},
            {item = "item_aether_lens_2", weight = 2},
            "item_glimmer_cape",
            "item_hand_of_group",
            "item_kaya_and_sange",
            "item_gungir",
            "item_black_king_bar",
            "item_crellas_crozier"
        },
        [ItemTier.T3] = {
            {item = "item_arcane_blink_2", weight = 10},
            {item = "item_arcane_octarine_core", weight = 2},
            {item = "item_phylactery", weight = 2},
            {item = "item_magic_scepter", weight = 2},
            "item_dagon_5",
            "item_sheepstick",
            "item_aeon_pendant",
            "item_sphere_2",
            "item_ethereal_blade"
        },
        [ItemTier.T4] = {
            {item = "item_arcane_blink", weight = 10},
            {item = "item_hallowed_scepter", weight = 2},
            {item = "item_necronomicon_staff", weight = 2},
            {item = "item_refresh_core", weight = 2},
            "item_blue_fantasy",
            "item_gungir_2",
            "item_yasha_and_kaya_1",
            "item_black_king_bar_2",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            {item = "item_arcane_blink", weight = 10},
            {item = "item_magic_crit_blade", weight = 2},
            {item = "item_time_gem", weight = 2},
            {item = "item_shadow_impact", weight = 2},
            "item_forbidden_staff",
            "item_sacred_six_vein",
            "item_withered_spring"
        }
    }},
    npc_dota_hero_jakiro = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_null_talisman",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_soul_ring",
            "item_falcon_blade",
            "item_vanguard",
            "item_mekansm"
        },
        [ItemTier.T2] = {
            "item_hand_of_group",
            "item_aether_lens_2",
            "item_rod_of_atos",
            "item_glimmer_cape",
            "item_octarine_core",
            "item_refresher",
            "item_hurricane_pike",
            "item_gungir",
            "item_yasha_and_kaya",
            "item_specialists_array",
            "item_meteor_hammer",
            {item = "item_solar_crest", weight = 2}
        },
        [ItemTier.T3] = {
            "item_dagon_5",
            "item_hurricane_pike_2",
            "item_magic_scepter",
            "item_revenants_brooch_ultra",
            "item_aeon_pendant",
            "item_meteor_hammer_2",
            "item_bloodstone",
            "item_devastator",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_refresh_core",
            "item_hallowed_scepter",
            "item_gungir_2",
            "item_shivas_guard_2",
            "item_necronomicon_staff",
            "item_yasha_and_kaya_1",
            "item_devastator_2",
            "item_kaya_and_sange_1",
            "item_black_king_bar_2"
        },
        [ItemTier.T5] = {
            "item_magic_crit_blade",
            "item_time_gem",
            "item_hawkeye_turret",
            "item_sacred_six_vein",
            "item_forbidden_staff",
            "item_dracula_mask",
            "item_beast_shield",
            "item_withered_spring"
        }
    }},
    npc_dota_hero_warlock = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_magic_wand",
            "item_hand_of_midas",
            "item_arcane_boots",
            "item_null_talisman",
            "item_soul_ring",
            "item_falcon_blade",
            "item_vanguard"
        },
        [ItemTier.T2] = {
            "item_holy_locket",
            "item_rod_of_atos",
            "item_glimmer_cape",
            "item_force_staff",
            "item_refresher",
            "item_aether_lens_2",
            "item_hand_of_group",
            "item_octarine_core",
            "item_gungir",
            "item_kaya_and_sange",
            "item_meteor_hammer",
            {item = "item_solar_crest", weight = 2}
        },
        [ItemTier.T3] = {
            "item_orb_of_the_brine",
            "item_sheepstick",
            "item_aeon_pendant",
            "item_dagon_5",
            "item_magic_scepter",
            "item_meteor_hammer_2",
            "item_arcane_blink_2",
            "item_phylactery",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_hallowed_scepter",
            "item_refresh_core",
            "item_shivas_guard_2",
            "item_guardian_greaves_artifact",
            "item_kaya_and_sange_1",
            "item_yasha_and_kaya_1",
            "item_gungir_2",
            "item_saint_orb",
            "item_undying_heart",
            "item_necronomicon_staff",
            "item_black_king_bar_2"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_magic_crit_blade",
            "item_withered_spring",
            "item_forbidden_staff",
            "item_sacred_six_vein",
            "item_beast_shield",
            "item_shadow_impact"
        }
    }},
    npc_dota_hero_abaddon = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_phase_boots",
            "item_bracer",
            "item_vanguard",
            "item_soul_ring",
            "item_orb_of_corrosion",
            "item_falcon_blade"
        },
        [ItemTier.T2] = {
            "item_hand_of_group",
            "item_blink",
            "item_blade_mail",
            "item_black_king_bar",
            "item_echo_sabre_2",
            "item_radiance",
            "item_shivas_guard"
        },
        [ItemTier.T3] = {
            "item_radiance_2",
            "item_orb_of_the_brine",
            "item_overwhelming_blink",
            "item_blade_mail_2",
            "item_heart",
            "item_consecrated_wraps_2",
            "item_aeon_pendant"
        },
        [ItemTier.T4] = {
            "item_shivas_guard_2",
            "item_saint_orb",
            "item_insight_armor",
            "item_black_king_bar_2",
            "item_undying_heart",
            {item = "item_jump_jump_jump", weight = 2},
            "item_refresh_core"
        },
        [ItemTier.T5] = {
            "item_magic_sword",
            "item_time_gem",
            "item_withered_spring",
            "item_beast_armor",
            "item_beast_shield",
            "item_sacred_six_vein"
        }
    }},
    npc_dota_hero_axe = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_phase_boots",
            "item_bracer",
            "item_vanguard",
            "item_soul_ring",
            "item_falcon_blade",
            "item_orb_of_corrosion"
        },
        [ItemTier.T2] = {
            "item_blink",
            "item_blade_mail",
            "item_echo_sabre_2",
            "item_radiance",
            "item_black_king_bar",
            "item_basher",
            "item_shivas_guard"
        },
        [ItemTier.T3] = {
            "item_blade_mail_2",
            "item_radiance_2",
            "item_overwhelming_blink",
            "item_abyssal_blade",
            "item_heart",
            "item_consecrated_wraps_2",
            "item_armlet_pro_max"
        },
        [ItemTier.T4] = {
            {item = "item_jump_jump_jump", weight = 2},
            "item_insight_armor",
            "item_black_king_bar_2",
            "item_abyssal_blade_v2",
            "item_shivas_guard_2",
            "item_undying_heart",
            "item_saint_orb",
            "item_refresh_core"
        },
        [ItemTier.T5] = {
            "item_withered_spring",
            "item_beast_shield",
            "item_beast_armor",
            "item_sacred_six_vein",
            "item_time_gem",
            "item_forbidden_staff"
        }
    }},
    npc_dota_hero_pudge = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_bracer",
            "item_vanguard",
            "item_phase_boots",
            "item_magic_wand",
            "item_veil_of_discord",
            "item_soul_ring"
        },
        [ItemTier.T2] = {
            "item_blink",
            "item_rod_of_atos",
            "item_blade_mail",
            "item_aether_lens_2",
            "item_hand_of_group",
            "item_lotus_orb",
            "item_octarine_core",
            "item_black_king_bar",
            "item_sange_and_yasha",
            "item_consecrated_wraps",
            "item_armlet"
        },
        [ItemTier.T3] = {
            "item_heart",
            "item_blade_mail_2",
            "item_radiance_2",
            "item_overwhelming_blink",
            "item_aeon_pendant",
            "item_sacred_trident",
            "item_armlet_pro_max",
            "item_vladmir_2",
            "item_bloodstone",
            "item_consecrated_wraps_2",
            "item_magic_scepter",
            "item_arcane_octarine_core"
        },
        [ItemTier.T4] = {
            "item_undying_heart",
            "item_refresh_core",
            "item_black_king_bar_2",
            "item_saint_orb",
            "item_shivas_guard_2",
            "item_abyssal_blade_v2",
            "item_insight_armor",
            "item_sange_and_yasha_1",
            "item_overwhelming_blink_2",
            "item_hallowed_scepter"
        },
        [ItemTier.T5] = {
            "item_beast_armor",
            "item_withered_spring",
            "item_sacred_six_vein",
            "item_beast_shield",
            "item_time_gem",
            "item_dracula_mask",
            "item_forbidden_staff"
        }
    }},
    npc_dota_hero_dragon_knight = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_bracer",
            "item_mask_of_madness",
            "item_magic_wand",
            "item_lesser_crit",
            "item_falcon_blade"
        },
        [ItemTier.T2] = {
            {item = "item_armlet", weight = 2},
            {item = "item_blink", weight = 2},
            "item_heavens_halberd",
            "item_sange_and_yasha",
            "item_hand_of_group",
            "item_black_king_bar",
            "item_desolator",
            "item_maelstrom",
            "item_lotus_orb",
            "item_monkey_king_bar"
        },
        [ItemTier.T3] = {
            "item_overwhelming_blink",
            "item_wasp_despotic",
            "item_vladmir_2",
            "item_greater_crit",
            "item_dodo_desolator",
            "item_shotgun_v2",
            "item_armlet_pro_max",
            "item_heart",
            "item_radiance_2",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_black_king_bar_2",
            "item_wasp_golden",
            {item = "item_jump_jump_jump", weight = 2},
            "item_satanic_2",
            "item_infernal_desolator",
            "item_excalibur",
            "item_refresh_core",
            "item_sange_and_yasha_1"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_switchable_crit_blade",
            "item_hawkeye_turret",
            "item_sacred_six_vein",
            "item_swift_glove",
            "item_beast_shield",
            "item_dracula_mask",
            "item_beast_armor",
            "item_withered_spring",
            "item_magic_sword"
        }
    }},
    npc_dota_hero_sven = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_bracer",
            "item_quelling_blade_2_datadriven",
            "item_mask_of_madness",
            "item_vanguard",
            "item_falcon_blade",
            "item_magic_wand"
        },
        [ItemTier.T2] = {
            "item_sange_and_yasha",
            "item_blink",
            "item_echo_sabre_2",
            "item_black_king_bar",
            "item_hand_of_group",
            "item_desolator",
            "item_monkey_king_bar",
            "item_armlet"
        },
        [ItemTier.T3] = {
            "item_vladmir_2",
            "item_wasp_despotic",
            "item_armlet_pro_max",
            "item_dodo_desolator",
            "item_greater_crit",
            "item_sacred_trident",
            "item_heart",
            "item_satanic",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_black_king_bar_2",
            "item_infernal_desolator",
            "item_wasp_golden",
            "item_undying_heart",
            "item_excalibur",
            "item_refresh_core",
            "item_sange_and_yasha_1"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_switchable_crit_blade",
            "item_sacred_six_vein",
            "item_magic_sword",
            "item_withered_spring",
            "item_beast_shield",
            "item_dracula_mask",
            "item_swift_glove",
            "item_time_gem"
        }
    }},
    npc_dota_hero_kunkka = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_bracer",
            "item_magic_wand",
            "item_lesser_crit",
            "item_quelling_blade_2_datadriven",
            "item_vanguard"
        },
        [ItemTier.T2] = {
            "item_bfury",
            "item_armlet",
            "item_blade_mail",
            "item_hand_of_group",
            "item_black_king_bar",
            "item_desolator",
            "item_sange_and_yasha"
        },
        [ItemTier.T3] = {
            {item = "item_greater_crit", weight = 2},
            "item_vladmir_2",
            {item = "item_silver_edge_2", weight = 2},
            "item_wasp_despotic",
            "item_bloodstone",
            "item_dodo_desolator",
            "item_armlet_pro_max",
            "item_sacred_trident",
            "item_radiance_2"
        },
        [ItemTier.T4] = {
            "item_black_king_bar_2",
            "item_infernal_desolator",
            "item_wasp_golden",
            "item_refresh_core",
            "item_abyssal_blade_v2",
            "item_excalibur",
            "item_bfury_ultra",
            "item_sange_and_yasha_1"
        },
        [ItemTier.T5] = {
            "item_switchable_crit_blade",
            "item_magic_sword",
            "item_sacred_six_vein",
            "item_time_gem",
            "item_rapier_ultra_bot_1",
            "item_withered_spring",
            "item_beast_armor",
            "item_beast_shield",
            "item_swift_glove"
        }
    }},
    npc_dota_hero_chaos_knight = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_bracer",
            "item_magic_wand",
            "item_vanguard",
            "item_soul_ring",
            "item_falcon_blade"
        },
        [ItemTier.T2] = {
            {item = "item_armlet", weight = 2},
            "item_sange_and_yasha",
            "item_echo_sabre_2",
            {item = "item_basher", weight = 2},
            "item_echo_sabre",
            "item_hand_of_group",
            "item_black_king_bar",
            "item_bfury",
            "item_desolator"
        },
        [ItemTier.T3] = {
            "item_vladmir_2",
            "item_dodo_desolator",
            "item_armlet_pro_max",
            "item_sacred_trident",
            "item_heart",
            "item_overwhelming_blink",
            "item_blade_mail_2"
        },
        [ItemTier.T4] = {
            "item_infernal_desolator",
            "item_insight_armor",
            "item_undying_heart",
            "item_abyssal_blade_v2",
            "item_excalibur",
            "item_black_king_bar_2",
            "item_bfury_ultra",
            "item_sange_and_yasha_1"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_beast_shield",
            "item_withered_spring",
            "item_magic_sword",
            "item_sacred_six_vein",
            "item_switchable_crit_blade",
            "item_beast_armor",
            "item_time_gem"
        }
    }},
    npc_dota_hero_tiny = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_bracer",
            "item_vanguard",
            "item_quelling_blade_2_datadriven",
            "item_falcon_blade",
            "item_lesser_crit",
            "item_magic_wand"
        },
        [ItemTier.T2] = {
            {item = "item_blink", weight = 2},
            {item = "item_echo_sabre", weight = 2},
            "item_hand_of_group",
            "item_echo_sabre_2",
            "item_sange_and_yasha",
            "item_black_king_bar",
            "item_desolator",
            "item_armlet",
            "item_bfury",
            "item_monkey_king_bar"
        },
        [ItemTier.T3] = {
            "item_overwhelming_blink",
            "item_vladmir_2",
            "item_wasp_despotic",
            "item_greater_crit",
            "item_armlet_pro_max",
            "item_dodo_desolator",
            "item_silver_edge",
            "item_sacred_trident",
            "item_heart",
            "item_radiance_2",
            "item_blade_mail_2",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            "item_black_king_bar_2",
            "item_wasp_golden",
            "item_undying_heart",
            {item = "item_jump_jump_jump", weight = 2},
            "item_excalibur",
            "item_infernal_desolator",
            "item_refresh_core",
            "item_bfury_ultra",
            "item_saint_orb"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_switchable_crit_blade",
            "item_withered_spring",
            "item_magic_sword",
            "item_sacred_six_vein",
            "item_swift_glove",
            "item_beast_shield",
            "item_beast_armor",
            "item_time_gem",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_earthshaker = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_bracer",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_vanguard",
            "item_soul_ring",
            "item_falcon_blade"
        },
        [ItemTier.T2] = {
            {item = "item_blink", weight = 2},
            "item_force_staff",
            "item_blade_mail",
            "item_heavens_halberd",
            {item = "item_echo_sabre_2", weight = 2},
            "item_octarine_core",
            "item_hand_of_group",
            "item_black_king_bar",
            "item_refresher",
            "item_aether_lens_2",
            "item_yasha_and_kaya",
            "item_gungir",
            "item_meteor_hammer"
        },
        [ItemTier.T3] = {
            "item_overwhelming_blink",
            "item_magic_scepter",
            "item_aeon_pendant",
            "item_heart",
            "item_radiance_2",
            "item_blade_mail_2",
            "item_vladmir_2",
            "item_revenants_brooch_ultra",
            "item_meteor_hammer_2",
            "item_dodo_desolator",
            "item_wasp_despotic",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_shivas_guard_2",
            "item_refresh_core",
            "item_abyssal_blade_v2",
            "item_undying_heart",
            {item = "item_jump_jump_jump", weight = 2},
            "item_black_king_bar_2",
            "item_yasha_and_kaya_1",
            "item_hallowed_scepter",
            "item_kaya_and_sange_1",
            "item_gungir_2"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_withered_spring",
            "item_sacred_six_vein",
            "item_magic_crit_blade",
            "item_beast_shield",
            "item_beast_armor",
            "item_forbidden_staff",
            "item_magic_sword",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_skeleton_king = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_phase_boots",
            "item_bracer",
            "item_quelling_blade_2_datadriven",
            "item_magic_wand",
            "item_buckler",
            "item_falcon_blade"
        },
        [ItemTier.T2] = {
            {item = "item_armlet", weight = 2},
            {item = "item_blink", weight = 2},
            "item_echo_sabre",
            "item_heavens_halberd",
            "item_sange_and_yasha",
            "item_echo_sabre_2",
            "item_hand_of_group",
            "item_bfury",
            "item_black_king_bar"
        },
        [ItemTier.T3] = {
            "item_overwhelming_blink",
            "item_adi_king_plus",
            "item_assault",
            "item_dodo_desolator",
            "item_radiance_2",
            "item_blade_mail_2",
            "item_armlet_pro_max",
            "item_sacred_trident",
            "item_vladmir_2",
            "item_consecrated_wraps_2",
            {item = "item_monkey_king_bar_2", weight = 2}
        },
        [ItemTier.T4] = {
            {item = "item_jump_jump_jump", weight = 2},
            "item_blue_fantasy",
            "item_infernal_desolator",
            "item_excalibur",
            "item_black_king_bar_2",
            "item_bfury_ultra",
            "item_refresh_core",
            "item_saint_orb",
            "item_undying_heart",
            "item_sange_and_yasha_1"
        },
        [ItemTier.T5] = {
            "item_rapier_ultra_bot_1",
            "item_magic_sword",
            "item_beast_armor",
            "item_beast_shield",
            "item_switchable_crit_blade",
            "item_withered_spring",
            "item_time_gem",
            "item_hawkeye_fighter",
            "item_sacred_six_vein"
        }
    }},
    npc_dota_hero_bristleback = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_power_treads",
            "item_vanguard",
            "item_bracer",
            "item_soul_ring",
            "item_falcon_blade",
            "item_magic_wand"
        },
        [ItemTier.T2] = {
            {item = "item_blade_mail", weight = 2},
            {item = "item_echo_sabre", weight = 2},
            "item_echo_sabre_2",
            "item_consecrated_wraps",
            "item_lotus_orb",
            "item_sange_and_yasha",
            "item_octarine_core",
            "item_black_king_bar",
            "item_kaya_and_sange",
            "item_aether_lens_2",
            "item_armlet",
            "item_crimson_guard"
        },
        [ItemTier.T3] = {
            "item_radiance_2",
            "item_heavens_halberd_v2",
            "item_blade_mail_2",
            "item_heart",
            "item_sacred_trident",
            "item_vladmir_2",
            "item_armlet_pro_max",
            "item_bloodstone",
            "item_consecrated_wraps_2",
            "item_sphere_2",
            "item_arcane_octarine_core"
        },
        [ItemTier.T4] = {
            "item_saint_orb",
            "item_insight_armor",
            "item_sange_and_yasha_1",
            "item_undying_heart",
            "item_refresh_core",
            "item_shivas_guard_2",
            "item_black_king_bar_2",
            "item_kaya_and_sange_1",
            "item_hallowed_scepter",
            "item_infernal_desolator"
        },
        [ItemTier.T5] = {
            "item_beast_armor",
            "item_sacred_six_vein",
            "item_withered_spring",
            "item_time_gem",
            "item_beast_shield",
            "item_magic_sword",
            "item_dracula_mask",
            "item_forbidden_staff"
        }
    }},
    npc_dota_hero_bane = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_hand_of_midas",
            "item_arcane_boots",
            "item_null_talisman",
            "item_magic_wand",
            "item_soul_ring",
            "item_falcon_blade",
            "item_vanguard"
        },
        [ItemTier.T2] = {
            "item_rod_of_atos",
            "item_glimmer_cape",
            "item_force_staff",
            "item_holy_locket",
            "item_aeon_disk",
            "item_hand_of_group",
            "item_guardian_greaves",
            "item_shivas_guard",
            "item_blink",
            {item = "item_aether_lens_2", weight = 2},
            "item_meteor_hammer",
            {item = "item_solar_crest", weight = 2}
        },
        [ItemTier.T3] = {
            "item_sheepstick",
            "item_aeon_pendant",
            "item_orb_of_the_brine",
            "item_magic_scepter",
            "item_phylactery",
            "item_arcane_blink_2",
            "item_ethereal_blade",
            "item_arcane_octarine_core",
            "item_meteor_hammer_2",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_gungir_2",
            "item_guardian_greaves_artifact",
            "item_necronomicon_staff",
            "item_refresh_core",
            "item_shivas_guard_2",
            "item_hallowed_scepter",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_magic_crit_blade",
            "item_sacred_six_vein",
            "item_forbidden_staff",
            "item_withered_spring",
            "item_beast_shield"
        }
    }},
    npc_dota_hero_crystal_maiden = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_null_talisman",
            "item_tranquil_boots",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_vanguard",
            "item_falcon_blade",
            "item_soul_ring"
        },
        [ItemTier.T2] = {
            "item_rod_of_atos",
            "item_blink",
            "item_hand_of_group",
            "item_glimmer_cape",
            {item = "item_solar_crest", weight = 2},
            "item_aether_lens_2",
            "item_force_staff",
            "item_black_king_bar",
            "item_octarine_core",
            "item_refresher",
            "item_gungir",
            "item_meteor_hammer"
        },
        [ItemTier.T3] = {
            "item_orb_of_the_brine",
            "item_sheepstick",
            "item_aeon_pendant",
            "item_magic_scepter",
            "item_meteor_hammer_2",
            "item_sacred_trident",
            "item_revenants_brooch_ultra",
            "item_arcane_blink_2",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_necronomicon_staff",
            "item_refresh_core",
            "item_hallowed_scepter",
            "item_black_king_bar_2",
            "item_gungir_2",
            "item_yasha_and_kaya_1",
            "item_kaya_and_sange_1",
            "item_saint_orb"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_magic_crit_blade",
            "item_forbidden_staff",
            "item_beast_shield",
            "item_withered_spring",
            "item_hawkeye_turret"
        }
    }},
    npc_dota_hero_lich = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_tranquil_boots",
            "item_null_talisman",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_soul_ring",
            "item_falcon_blade",
            "item_vanguard"
        },
        [ItemTier.T2] = {
            "item_aether_lens_2",
            "item_blink",
            "item_rod_of_atos",
            "item_glimmer_cape",
            "item_holy_locket",
            "item_force_staff",
            "item_octarine_core",
            "item_hand_of_group",
            "item_refresher",
            {item = "item_solar_crest", weight = 2}
        },
        [ItemTier.T3] = {
            "item_aeon_pendant",
            "item_sheepstick",
            "item_magic_scepter",
            "item_phylactery",
            "item_sacred_trident",
            "item_dagon_5",
            "item_orb_of_the_brine",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_refresh_core",
            "item_gungir_2",
            "item_hallowed_scepter",
            "item_necronomicon_staff",
            "item_shivas_guard_2",
            "item_yasha_and_kaya_1",
            "item_kaya_and_sange_1",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_magic_crit_blade",
            "item_withered_spring",
            "item_sacred_six_vein",
            "item_forbidden_staff",
            "item_beast_shield"
        }
    }},
    npc_dota_hero_witch_doctor = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_null_talisman",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_vanguard",
            "item_falcon_blade",
            "item_soul_ring"
        },
        [ItemTier.T2] = {
            "item_blink",
            {item = "item_holy_locket", weight = 2},
            "item_glimmer_cape",
            {item = "item_aether_lens_2", weight = 2},
            "item_force_staff",
            "item_hand_of_group",
            "item_octarine_core",
            "item_gungir",
            "item_black_king_bar",
            "item_meteor_hammer",
            {item = "item_solar_crest", weight = 2}
        },
        [ItemTier.T3] = {
            "item_orb_of_the_brine",
            "item_sheepstick",
            "item_magic_scepter",
            "item_meteor_hammer_2",
            "item_aeon_pendant",
            "item_revenants_brooch_ultra",
            "item_phylactery",
            "item_wind_waker",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_refresh_core",
            "item_hallowed_scepter",
            "item_gungir_2",
            "item_yasha_and_kaya_1",
            "item_kaya_and_sange_1",
            "item_black_king_bar_2",
            "item_necronomicon_staff",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_magic_crit_blade",
            "item_forbidden_staff",
            "item_withered_spring",
            "item_beast_shield",
            "item_hawkeye_turret"
        }
    }},
    npc_dota_hero_oracle = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_magic_wand",
            "item_hand_of_midas",
            "item_vanguard",
            "item_falcon_blade",
            "item_soul_ring"
        },
        [ItemTier.T2] = {
            {item = "item_holy_locket", weight = 2},
            "item_blink",
            "item_rod_of_atos",
            "item_glimmer_cape",
            {item = "item_force_staff", weight = 2},
            "item_hand_of_group",
            "item_aether_lens_2",
            "item_octarine_core",
            "item_refresher",
            "item_guardian_greaves",
            "item_meteor_hammer",
            {item = "item_solar_crest", weight = 2}
        },
        [ItemTier.T3] = {
            "item_orb_of_the_brine",
            "item_aeon_pendant",
            "item_arcane_blink_2",
            "item_magic_scepter",
            "item_sheepstick",
            "item_phylactery",
            "item_revenants_brooch_ultra",
            "item_meteor_hammer_2",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_gungir_2",
            "item_shivas_guard_2",
            "item_necronomicon_staff",
            "item_refresh_core",
            "item_arcane_blink",
            "item_saint_orb",
            "item_yasha_and_kaya_1",
            "item_hallowed_scepter",
            "item_kaya_and_sange_1",
            "item_black_king_bar_2",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_withered_spring",
            "item_magic_crit_blade",
            "item_forbidden_staff",
            "item_sacred_six_vein",
            "item_beast_shield"
        }
    }},
    npc_dota_hero_omniknight = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_phase_boots",
            "item_vanguard",
            "item_bracer",
            "item_magic_wand",
            "item_mekansm",
            "item_falcon_blade",
            "item_quelling_blade_2_datadriven"
        },
        [ItemTier.T2] = {
            "item_holy_locket",
            "item_blink",
            "item_glimmer_cape",
            "item_octarine_core",
            "item_echo_sabre",
            "item_hand_of_group",
            "item_echo_sabre_2",
            "item_black_king_bar",
            "item_lotus_orb",
            "item_sange_and_yasha"
        },
        [ItemTier.T3] = {
            "item_orb_of_the_brine",
            "item_radiance_2",
            "item_aeon_pendant",
            "item_heavens_halberd_v2",
            "item_blade_mail_2",
            "item_sacred_trident",
            "item_armlet_pro_max",
            "item_heart",
            "item_consecrated_wraps_2",
            "item_arcane_octarine_core"
        },
        [ItemTier.T4] = {
            "item_insight_armor",
            "item_undying_heart",
            "item_refresh_core",
            "item_saint_orb",
            "item_black_king_bar_2",
            "item_sange_and_yasha_1",
            "item_shivas_guard_2"
        },
        [ItemTier.T5] = {
            "item_withered_spring",
            "item_beast_armor",
            "item_sacred_six_vein",
            "item_time_gem",
            "item_magic_sword",
            "item_beast_shield"
        }
    }},
    npc_dota_hero_ogre_magi = {template = HeroTemplate.Strength, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_orb_of_corrosion",
            "item_magic_wand",
            "item_bracer",
            "item_ancient_janggo",
            "item_mekansm",
            "item_soul_ring"
        },
        [ItemTier.T2] = {
            "item_hand_of_group",
            "item_aether_lens_2",
            "item_glimmer_cape",
            "item_force_staff",
            "item_blink",
            "item_octarine_core",
            "item_refresher",
            "item_kaya_and_sange",
            "item_black_king_bar",
            "item_yasha_and_kaya",
            "item_sange_and_yasha",
            "item_meteor_hammer",
            {item = "item_solar_crest", weight = 2}
        },
        [ItemTier.T3] = {
            "item_dagon_5",
            "item_phylactery",
            "item_magic_scepter",
            "item_armlet_pro_max",
            "item_heart",
            "item_sacred_trident",
            "item_aeon_pendant",
            "item_radiance_2",
            "item_meteor_hammer_2",
            "item_blade_mail_2",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_refresh_core",
            "item_arcane_blink",
            "item_abyssal_blade_v2",
            "item_hallowed_scepter",
            "item_necronomicon_staff",
            "item_kaya_and_sange_1",
            "item_blue_fantasy",
            "item_yasha_and_kaya_1",
            "item_undying_heart",
            "item_black_king_bar_2",
            "item_angels_demise"
        },
        [ItemTier.T5] = {
            "item_time_gem",
            "item_shadow_impact",
            "item_magic_crit_blade",
            "item_withered_spring",
            "item_beast_armor",
            "item_beast_shield",
            "item_magic_sword",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_necrolyte = {template = HeroTemplate.Intelligence, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_null_talisman",
            "item_arcane_boots",
            "item_magic_wand",
            "item_veil_of_discord",
            "item_essence_distiller",
            "item_hand_of_midas"
        },
        [ItemTier.T2] = {
            "item_holy_locket",
            "item_glimmer_cape",
            "item_travel_boots",
            "item_hand_of_group",
            "item_lotus_orb",
            "item_octarine_core",
            "item_aether_lens_2",
            "item_sange_and_yasha",
            "item_black_king_bar",
            "item_consecrated_wraps",
            "item_kaya_and_sange",
            "item_refresher"
        },
        [ItemTier.T3] = {
            "item_radiance_2",
            "item_heart",
            "item_sheepstick",
            "item_blade_mail_2",
            "item_sacred_trident",
            "item_aeon_pendant",
            "item_magic_scepter",
            "item_consecrated_wraps_2",
            "item_armlet_pro_max",
            "item_revenants_brooch_ultra",
            "item_arcane_octarine_core"
        },
        [ItemTier.T4] = {
            "item_undying_heart",
            "item_saint_orb",
            "item_hallowed_scepter",
            "item_refresh_core",
            "item_shivas_guard_2",
            "item_necronomicon_staff",
            "item_kaya_and_sange_1",
            "item_sange_and_yasha_1",
            "item_insight_armor",
            "item_black_king_bar_2"
        },
        [ItemTier.T5] = {
            "item_withered_spring",
            "item_magic_crit_blade",
            "item_time_gem",
            "item_forbidden_staff",
            "item_dracula_mask",
            "item_hawkeye_turret",
            "item_shadow_impact"
        }
    }},
    npc_dota_hero_death_prophet = {template = HeroTemplate.Universal, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_null_talisman",
            "item_magic_wand",
            "item_vanguard",
            "item_soul_ring",
            "item_falcon_blade",
            "item_mekansm"
        },
        [ItemTier.T2] = {
            {item = "item_aether_lens_2", weight = 2},
            "item_glimmer_cape",
            "item_cyclone",
            "item_hand_of_group",
            "item_hurricane_pike",
            "item_octarine_core",
            "item_black_king_bar",
            "item_kaya_and_sange"
        },
        [ItemTier.T3] = {
            "item_aeon_pendant",
            "item_sheepstick",
            "item_hurricane_pike_2",
            "item_shotgun_v2",
            "item_sacred_trident",
            "item_magic_scepter",
            "item_revenants_brooch_ultra",
            "item_radiance_2",
            "item_arcane_octarine_core"
        },
        [ItemTier.T4] = {
            "item_shivas_guard_2",
            "item_refresh_core",
            "item_hallowed_scepter",
            "item_necronomicon_staff",
            "item_black_king_bar_2"
        },
        [ItemTier.T5] = {
            "item_magic_crit_blade",
            "item_sacred_six_vein",
            "item_time_gem",
            "item_hawkeye_turret",
            "item_withered_spring",
            "item_beast_shield",
            "item_forbidden_staff",
            "item_dracula_mask"
        }
    }},
    npc_dota_hero_dazzle = {template = HeroTemplate.Universal, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_arcane_boots",
            "item_magic_wand",
            "item_mekansm",
            "item_vanguard",
            "item_falcon_blade",
            "item_soul_ring"
        },
        [ItemTier.T2] = {
            "item_holy_locket",
            "item_glimmer_cape",
            "item_aether_lens_2",
            "item_force_staff",
            "item_hand_of_group",
            "item_guardian_greaves",
            "item_octarine_core",
            {item = "item_solar_crest", weight = 2}
        },
        [ItemTier.T3] = {
            "item_orb_of_the_brine",
            "item_sheepstick",
            "item_aeon_pendant",
            "item_dagon_5",
            "item_radiance_2",
            "item_hurricane_pike_2",
            "item_arcane_octarine_core",
            "item_force_staff_3"
        },
        [ItemTier.T4] = {
            "item_saint_orb",
            "item_guardian_greaves_artifact",
            "item_necronomicon_staff",
            "item_gungir_2",
            "item_refresh_core",
            "item_hallowed_scepter",
            "item_yasha_and_kaya_1",
            "item_black_king_bar_2"
        },
        [ItemTier.T5] = {
            "item_forbidden_staff",
            "item_beast_shield",
            "item_time_gem",
            "item_hawkeye_turret",
            "item_withered_spring",
            "item_sacred_six_vein",
            "item_shadow_impact",
            "item_magic_crit_blade"
        }
    }},
    npc_dota_hero_sand_king = {template = HeroTemplate.Universal, targetItemsByTier = {
        [ItemTier.T1] = {
            "item_quelling_blade_2_datadriven",
            "item_magic_wand",
            "item_power_treads",
            "item_vanguard",
            "item_falcon_blade",
            "item_orb_of_corrosion"
        },
        [ItemTier.T2] = {
            "item_aether_lens_2",
            "item_blink",
            "item_blade_mail",
            "item_holy_locket",
            "item_hand_of_group",
            "item_black_king_bar",
            "item_octarine_core",
            "item_lotus_orb",
            "item_radiance",
            "item_gungir",
            "item_sange_and_yasha",
            "item_refresher"
        },
        [ItemTier.T3] = {
            "item_blade_mail_2",
            "item_overwhelming_blink",
            "item_sheepstick",
            "item_radiance_2",
            "item_sacred_trident",
            "item_heart",
            "item_bloodstone",
            "item_aeon_pendant",
            "item_armlet_pro_max",
            "item_revenants_brooch_ultra",
            "item_consecrated_wraps_2",
            "item_arcane_octarine_core"
        },
        [ItemTier.T4] = {
            "item_shivas_guard_2",
            "item_black_king_bar_2",
            "item_refresh_core",
            "item_undying_heart",
            {item = "item_jump_jump_jump", weight = 2},
            "item_hallowed_scepter",
            "item_saint_orb",
            "item_gungir_2",
            "item_yasha_and_kaya_1",
            "item_kaya_and_sange_1",
            "item_sange_and_yasha_1"
        },
        [ItemTier.T5] = {
            "item_beast_armor",
            "item_time_gem",
            "item_withered_spring",
            "item_sacred_six_vein",
            "item_magic_crit_blade",
            "item_beast_shield",
            "item_forbidden_staff",
            "item_magic_sword",
            "item_dracula_mask"
        }
    }}
}
--- 获取英雄的出装配置
-- 如果英雄没有配置，返回 undefined
function ____exports.getHeroBuildConfig(self, heroName)
    return ____exports.HeroBuilds[heroName]
end
return ____exports
