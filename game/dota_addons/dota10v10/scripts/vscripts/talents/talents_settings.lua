DEFAULT_TALENTS_PER_GAME_BY_ONE_HERO = 10
DEFAULT_RESETS_PER_GAME_BY_ONE_HERO = 3
GAINED_LEVELS_TALENTS = {
    10, 15, 25, 35, 45
}

TalentsList = {
    npc_dota_hero_windrunner = {
        {
            ability_name = "ability_windrunner_shackleshot",
            line1 = {
                {
                    talent_name = "ability_windrunner_shackleshot_plus_duration_1",
                    values = {
                        plus_duration = 3
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_cd_5",
                    values = {
                        cd = 8
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_armor",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 25
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_plus_target",
                    values = {
                        target = 5
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_windrunner_shackleshot_damage_500",
                    values = {
                        damage = 4000
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_puddle", --лужа
                    values = {
                        damage = 1000,
                        radius= 300,
                        duration = 5
                    },
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_aura", -- 100% mag amp
                    values = {
                        aura = 1500,
                        XCDV  = 500
                    },
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_windrunner_shackleshot_damage_500_bonus", -- повтор, потому что такой же талант, как и выше
                    values = {
                        damage = 4000
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_puddle_damage", --дпс лужи +400
                    values = {
                        puddle_damage = 3000
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_aoe_range",
                    values = {
                        aoe_range = 400
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_mag_resist", --минус 10% резиста целей
                    values = {
                        mag_resist = 30
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_damage_buff",
                    values = {
                        damage_buff = 3000,
                        damage_buff_duration = 10
                    },
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_windrunner_shackleshot_life_steal_hp", --50% от нанесен нанесенного урона
                    values = {
                        life_steal_hp = 500
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_shackleshot_aoe",
                },--DONE
            },
        },
        {
            ability_name = "ability_windrunner_powershot",
            line1 = {
                {
                    talent_name = "ability_windrunner_powershot_damage_reduction", --уменьшает уменьшение урона за врага на 10%
                    values = {
                        damage_reduction = 20
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_line_time_reduction", --уменьшает время макс. время произнесения павершота
                    values = {
                        line_time_reduction = 0.9
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_damage", --увеличивает дамаг на 150
                    values = {
                        damage = 1500
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_radius", --увеличивает радиус павершота на 30
                    values = {
                        powershot_radius = 100
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_windrunner_powershot_four_arrow", --выпускает 4 стрелы
                    values = {
                        arrow_count = 4
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_damage_per_second", --дебаф маг дпса от стрелы с 20% шансом
                    values = {
                        damage_per_second = 1500,
                        chance = 100,
                        duration = 5
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_attack_speed_reduction", --замедляет атакспид цели на 50
                    values = {
                        attack_speed_reduction = 150,
                        duration = 5
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_windrunner_powershot_cd_reduction", --
                    values = {
                        cd_reduction = 12
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_armor_reduction", --снижает армор на 15
                    values = {
                        armor_reduction = 150,
                        duration = 5
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_damage_2", --дамаг2
                    values = {
                        damage_2 = 3000
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_radius_2", --радиус2
                    values = {
                        radius_2 = 100
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_damage_reduction_2", --уменьшение урона на 10%_2
                    values = {
                        damage_reduction_2 = 20
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_windrunner_powershot_ult_damage_from_attack", --добавляет к павершоту урон 50% от атак 
                    values = {
                        ult_damage_from_attack = 5000
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_powershot_ult_attack_proc", --прок павершота от атак 35%
                    values = {
                        proc_chance = 35
                    }
                },--DONE         
            },
        },
        {
            ability_name = "ability_windrunner_windrun",
            line1 = {
                {
                    talent_name = "ability_windrunner_windrun_duration", --длительноть виндрана
                    values = {
                        duration = 3
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_ms", --movespeed bonus%
                    values = {
                        ms = 200
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_cd_reduction", --cd 
                    values = {
                        cd_reduction = 15
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_miss", --мисы%
                    values = {
                        miss = 30
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_windrunner_windrun_aura", --при активации дает скорость атаки в радиусе 300
                    values = {
                        aura = 500,
                        radius = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_damage", --баф физ урона
                    values = {
                        damage = 3000
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_radiance_aura", --аура маг урона
                    values = {
                        damage = 1500,
                        radius = 600
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_windrunner_windrun_duration_2", --на 4 сек
                    values = {
                        duration_2 = 10
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_ms_2", --ms%
                    values = {
                        ms_2 = 300
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_cd_reduction_2",
                    values = {
                        cd_reduction_2 = 7
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_miss_2", 
                    values = {
                        miss_2 = 20
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_aura_2",
                    values = {
                        aura_2 = 2000
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_windrunner_windrun_ult_passive", --становится пассивкой и работает всегда
                },--DONE
                {
                    talent_name = "ability_windrunner_windrun_ult_burn", --увеличивает урон от горения виндрана (треюует вкаченный талант на мог горение)
                    values = {
                        windrun_ult_burn = 4000
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_windrunner_focusfire",
            line4 = {
                {
                    talent_name = "ability_windrunner_focusfire_ult_aoe_damage", --атаки по области, кд
                    values = {
                        cd_reduction = 47,
                        radius = 600
                    }
                },--DONE
                {
                    talent_name = "ability_windrunner_focusfire_ult_mage_attack", --маг тычки
                    values = {
                        mult= 50
                    }
                },--DONE
            },
        },
    },--DONE

    npc_dota_hero_lina = {
        {
            ability_name = "ability_lina_dragon_slave",
            line1 = {
                {
                    talent_name = "ability_lina_dragon_slave_range", 
                    values = {
                        dragon_slave_range = 800
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_damage",
                    values = {
                        dragon_slave_damage = 500
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_cd_reduction",
                    values = {
                        dragon_slave_cd_reduction = 2
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_mana_cost",
                    values = {
                        dragon_slave_mana_cost = 150
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_lina_dragon_slave_mag_resist",
                    values = {
                        dragon_slave_mag_resist = 50,
                        duration = 6
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_root", --руты, 30 дамага в секунду
                    values = {
                        duration = 4,
                        root_damage = 1500,
                        root_damage_period = 0.5,
                        cooldown =  6
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_armor_reduction", -- минус 15 армора на 15 секунд
                    values = {
                        dragon_slave_armor_reduction = 150,
                        duration = 15
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_lina_dragon_slave_armor", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 50
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_damage_2", --
                    values = {
                        dragon_slave_damage_2 = 2500
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_cd_reduction_2", 
                    values = {
                        dragon_slave_cd_reduction_2 = 3
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_attack_damage", --100 к урону с руки
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_armor_reduction_2",  -- ПЛЮС 15 к снижению брони, ПЛЮС 15 ко времени действия дебафа
                    values = {
                        dragon_slave_armor_reduction_2 = 50,
                        duration = 15
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_lina_dragon_slave_ult_sun_ray", --наносит урон от ragon slave 1 раз в секунду, на протяжении 6 секунд
                    values = {
                        dragon_slave_ult_sun_ray_duration = 6,
                        dragon_slave_ult_sun_ray_period = 0.5,
                        dragon_slave_ult_sun_ray_turn_rate = 90
                    }
                },--DONE
                {
                    talent_name = "ability_lina_dragon_slave_ult_passive", -- превращается в пассивку, которая дает 200 урона
                    values = {
                       passive_damage = 3000
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_lina_light_strike_array",
            line1 = {
                {
                    talent_name = "ability_lina_light_strike_array_damage", 
                    values = {
                        light_strike_array_damage = 550
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_range", 
                    values = {
                        light_strike_array_range = 400
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_amplify", --5% маг урона
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 200
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_attack_damage_and_armor", --30 урона + 5 брони
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 500,
                        armor = 25
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_lina_light_strike_array_aoe_stun", --Light Strike Array станит и наносит урона всем юнитам вокруг персонажа в радиусе 300
                    values = {
                        range = 800
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_ms_buff", -- movespeed buff, duration 4
                    values = {
                        lina_ms = 400,
                        duration = 5
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_illusion", --Light Strike Array при использовании создает 2 иллюзии лины ,которые имеют 100% урона и рабочие модифи от итемов героя, время жизни 15 секунд
                    values = {
                        illusion_outgoing = 100,
                        illusion_incoming = 100,
                        illusion_count = 2,
                        duration = 15
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_lina_light_strike_array_attack_damage_and_movespeed", --70 физ. урона + 30 мувспида
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 350,
                        movespeed = 100
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_damage_2", 
                    values = {
                        light_strike_array_damage_2 = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_illusion_2", --Light Strike Array создается еще дополнительная иллюзия (требует в каченного таланта на иллюзии)
                    values = {
                        illusion_count = 2
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_armor", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 25
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_gold",
                    modifier_name = "modifier_custom_gold_per_minute",
                    values = {
                        gold = 1000
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_lina_light_strike_array_ult_illusion_inv", --бессмертные иллюзии, 200% урона от самой лины
                    values = {
                        illusion_damage = 300
                    }
                },--DONE
                {
                    talent_name = "ability_lina_light_strike_array_ult_bkb", --Каждое использование Light Strike Array дает эффект бкб лине на 3 секунды.
                    values = {
                        duration = 5
                    }
                },--DONE     
            },
        },
        {
            ability_name = "ability_lina_fiery_soul",
            line1 = {
                {
                    talent_name = "ability_lina_fiery_soul_attack_damage_and_armor", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 350,
                        armor = 15
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_ms_bonus", --testmovespeed bonus% за 1 эффект
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        hp = 5000
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_attack_speed", --Доп скорость атаки за эффект увеличена на 10
                    values = {
                        lina_fiery_soul_attack_speed = 20
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_magical_amplify", --5% к маг урону
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 250
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_lina_fiery_soul_stack", --Максимально эффектов больше на 1
                    values = {
                        lina_fiery_soul_stack = 3
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_damage", --Fiery soul дает 50 урона за эффект
                    values = {
                        damage = 150
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_mag_amp", --Fiery soul теперь дает дополнительно 10% магического урона за 1 эффект
                    values = {
                        lina_fiery_soul_mag_amp = 50
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_lina_fiery_soul_buff_time", --Fiery soul действует на 60 секунд больше
                    values = {
                        lina_fiery_soul_buff_time = 60
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_mag_amp_2", --Fiery soul еще 15% маг. урона за эффект
                    values = {
                        lina_fiery_soul_mag_amp_2 = 15
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_damage_2", --Fiery soul дает еще 100 урона за эффект
                    values = {
                        lina_fiery_soul_damage_2 = 50
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_armor", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 15
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_attack_speed_2", --Доп скорость атаки за эффект увеличена на 20
                    values = {
                        lina_fiery_soul_attack_speed_2 = 50
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_lina_fiery_soul_ult_crit", --Fiery soul даёт физическим атакам критический урон, 600%, с шансом 25 %
                    values = {
                        lina_fiery_soul_ult_crit = 600,
                        lina_fiery_soul_ult_chance = 25
                    }
                },--DONE
                {
                    talent_name = "ability_lina_fiery_soul_ult_refresh", --становится активкой и рефрешит все способности и предметы Лины, кроме рефрешера. КД 100 секунд
                    values = {
                        lina_fiery_soul_ult_refresh_cd = 100
                    }
                },--DONE              
            },
        },
        {
            ability_name = "ability_lina_laguna_blade",
            line4 = {
                {
                    talent_name = "ability_lina_laguna_blade_damage_per_kill", -- Каждое убийство с помощью laguna blade добавляет 500 к урону от laguna blade
                    values = {
                        laguna_blade_damage_per_kill = 4000
                    }
                },--DONE
                {
                    talent_name = "ability_lina_laguna_blade_nimbus", --Создается нимбус, который хуячит laguna blade текущего уровня 1 раз в 2 секунды. Время действия 20 секунд, кд 50 секунд
                    values = {
                        laguna_blade_nimbus_duration = 20,
                        laguna_blade_nimbus_radius = 500,
                        laguna_blade_nimbus_damage_period = 0.3
                    }
                },--DONE
            },
        },
    },--DONE
    npc_dota_hero_warlock = {
        {
            ability_name = "ability_warlock_fatal_bonds",
            line1 = {
                {
                    talent_name = "ability_warlock_armor_damage", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 25,
                        damage = 500
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_mag_amp_hp",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 300,
                        hp = 2500
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_fatal_bond_disturbed_damage", --распределяемый урон на 5%
                    values = {
                        fatal_bond_disturbed_damage = 15
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_fatal_bond_cd", 
                    values = {
                        warlock_fatal_bond_cd = 10
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_warlock_fatal_bond_damage", --50 damage per second
                    values = {
                        warlock_fatal_bond_damage = 1000,
                        period = 0.5
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_fatal_bond_allies", --можно применять на подконтрольных юнитов, при использовании на подконтрольных  юнитов, добавляет им урон, броню и скорость атаки пропорционально 50% этих параметров самого варлока.
                    values = {
                        warlock_stats_for_aliies = 50
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_fatal_bond_range", -- Fatal bond действует в рейндже 1500, при этом связывая юнитов в тумане войны
                    values = {
                        warlock_fatal_bond_range = 800
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_warlock_fatal_bond_linked_units", --Число связываемых юнитов Fatal bond увеличивается на 4
                    values = {
                        warlock_fatal_bond_linked_units = 4
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_fatal_bond_allies_2", --Fatal bond дают союзным юнитам на 20% больше параметров усиления от статов варлока
                    values = {
                        warlock_fatal_bond_allies_2 = 50
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_fatal_bond_armor_damage", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 35,
                        damage = 7500
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_fatal_bond_cd_2", --Уменьшает кд скилла на 5 секунд
                    values = {
                        warlock_fatal_bond_cd_2 = 7
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_fatal_bond_damage_2",  -- Увеличивает урон от Fatal bond на 300 в секунду
                    values = {
                        warlock_fatal_bond_damage_2 = 3000
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_warlock_fatal_bond_ult_resurrection", --Убитые юниты с помощью Fatal bond воскресают в виде копий с 15% шансом, копии появляются на месте смерти. Кремя действия копий 15 секунд(должна быть отключен скилл для респавна(название: respawn_strong) и не должны появляться копии, если юнит помечен "IsBossMonster")
                    values = {
                        warlock_fatal_bond_ult_resurrection_chance = 100,
                        warlock_fatal_bond_ult_resurrection_duration = 15
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_fatal_bond_ult_puddle", -- Fatal bond накладывает лужу, под юнитами, попавшими под скилл, которая дамажит в размере 500 урона в секунду, рейндж лужи 200.
                    values = {
                        warlock_fatal_bond_ult_puddle_duration = 5,
                        warlock_fatal_bond_ult_puddle_damage = 10000,
                        warlock_fatal_bond_ult_puddle_range = 600
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_warlock_shadow_word",
            line1 = {
                {
                    talent_name = "ability_warlock_shadow_word_cd", 
                    values = {
                        warlock_shadow_word_cd = 5
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_mag_amp", --10% маг амп 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 250
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_damage", --Урон и лечение от shadow word увеличен на 30
                    values = {
                        warlock_shadow_word_damage = 2000
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_duration", --Длительность shadow word  увеличена на 3 секунды
                    values = {
                        warlock_shadow_word_duration = 3
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_warlock_shadow_word_aoe", --shadow word становится ауе, рейндж 150
                    values = {
                        warlock_shadow_word_aoe_range = 650
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_buff", -- shadow word дает баф на скорость атаки (20% от скорости атаки варлока) и урон (20% от урона варлока)
                    values = {
                        warlock_shadow_word_buff_attack_speed = 100,
                        warlock_shadow_word_buff_damage = 100
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_buff_mag_amp", --shadow word дает баф на 20% маг амп
                    values = {
                        warlock_shadow_word_buff_mag_amp = 666
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_warlock_shadow_word_mag_amp_2", --10% маг амп
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 250
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_duration_2", 
                    values = {
                        warlock_shadow_word_duration_2 = 5
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_aoe_2",
                    values = {
                        warlock_shadow_word_aoe_2 = 100
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_damage_2", 
                    values = {
                        warlock_shadow_word_damage_2 = 2500
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_phys_damage", --100 рона с руки
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 2000
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_warlock_shadow_word_ult_crit", --Shadow word может быть критическим. 300% с 25% шансом
                    values = {
                        warlock_shadow_word_ult_crit = 1000,
                        warlock_shadow_word_ult_crit_chance = 50
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_shadow_word_ult_aura", --Shadow word дает ауру, которая наносит маг урон всем вокруг (рот пуджа, который вешается как баф) 100 урона в секунду.
                    values = {
                        warlock_shadow_word_ult_aura_damage = 10000,
                        warlock_shadow_word_ult_aura_range = 800
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_warlock_upheaval",
            line1 = {
                {
                    talent_name = "ability_warlock_upheaval_cd", 
                    values = {
                        warlock_upheaval_cd = 3
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_upheaval_damage", 
                    values = {
                        warlock_upheaval_max_damage = 3000,
                        warlock_upheaval_damage = 2000,
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_upheaval_radius", --Увеличен радиус на 50
                    values = {
                        warlock_upheaval_radius = 100
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_upheaval_duration", --Длительность увеличена на 3 секунды
                    values = {
                        warlock_upheaval_duration = 3
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_warlock_upheaval_ult_clear_damage", --Урон от апхивел становится чистым
                },--DONE   
                {
                    talent_name = "ability_warlock_upheaval_spawn", --Каждые 5 секунд апхивел спавнит подконтрольного голема (голем стат: 100 урона, 20 брони, 3000к хп, 400 мса). Время жизни 25 секунд.
                    values = {
                        golem_duration = 25,
                        golem_hp = 3000,
                        golem_damage = 100,
                        golem_armor = 20,
                        golem_movespeed = 400,
                        spawn_period = 5
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_upheaval_buff", --Upheaval дает всем(не только подконтрольным) попавшим под него союзным юнитам 100 урона, 10% маг амп, 15 брони и 100 мувспида
                    values = {
                        warlock_upheaval_buff_damage = 500,
                        warlock_upheaval_buff_mag_amp = 300,
                        warlock_upheaval_buff_armor = 55,
                        warlock_upheaval_buff_ms = 100
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_warlock_upheaval_cd_2", --Уменьшение перезарядки на 5 секунд
                    values = {
                        warlock_upheaval_cd_2 = 5
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_upheaval_damage_2", --Урон в секунду увеличен на 100
                    values = {
                        warlock_upheaval_max_damage_2 = 5000,
                        warlock_upheaval_damage_2 = 4000,
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_upheaval_radius_2", --Увеличен радиус на 50
                    values = {
                        warlock_upheaval_radius_2 = 100
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_upheaval_duration_2", 
                    values = {
                        warlock_upheaval_duration_2 = 5
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_upheaval_hp", --3000хп
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        hp = 20000
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_warlock_upheaval_ult_passive", --Апхивел становится пассивным, но при этом он дает 500 физ. урона.
                    values = {
                        warlock_upheaval_ult_passive_damage_buff = 15000
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_upheaval_interrupt", --Upheaval теперь можно прервать, но эффект от него остается(теперь игрок двигается, атакует и кастует заклинания во время апхивела)
                },--DONE
            },
        },
        {
            ability_name = "ability_warlock_rain_of_chaos",
            line4 = {
                {
                    talent_name = "ability_warlock_chaotic_offering_ult_ward", -- Вместо голема, варлок призывает вард, который увеличивает все характеристики союзников в радиусе 600 на 20%
                    values = {
                        warlock_chaotic_offering_ult_ward_buff = 100,
                        warlock_chaotic_offering_ult_ward_radius = 600,
                        warlock_chaotic_offering_ult_ward_duration = 25
                    }
                },--DONE
                {
                    talent_name = "ability_warlock_chaotic_offering_ult_kaboom", --Урон от взрыва голема 20к
                    values = {
                        ability_warlock_chaotic_offering_ult_kaboom_damage = 30000
                    }
                },--DONE
            },
        },
    },--DONE
    npc_dota_hero_sniper = {
        {
            ability_name = "ability_sniper_shrapnel",
            line1 = {
                {
                    talent_name = "ability_sniper_shrapnel_phys_damage", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_mag_amp",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 150
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_shrapnel_charge_cd", --Восстановление заряда shrapnel уменьшается на 3 секунды
                    values = {
                        sniper_shrapnel_charge_cd = 5
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_shrapnel_damage_per_second", --увеличен дамаг на 50
                    values = {
                        sniper_shrapnel_damage_per_second = 500
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_sniper_shrapnel_armor_reduction", --shrapnel снижает броню всех попавших в нее на 15
                    values = {
                        sniper_shrapnel_armor_reduction = 100,
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_shrapnel_mag_resist", --shrapnel снижает сопротивление магии всех попавших в нее на 5%
                    values = {
                        sniper_shrapnel_mag_resist = 50
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_shrapnel_root", -- shrapnel рутит врагов, которые попали под нее на 4 секунды, кд рутов 20 секунд
                    values = {
                        sniper_shrapnel_root_duration = 3,
                        sniper_shrapnel_root_cd = 5
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_sniper_shrapnel_armor_reduction_2", --shrapnel снижает броню дополнительно на 25
                    values = {
                        sniper_shrapnel_armor_reduction_2 = 150
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_shrapnel_mag_resist_2", --shrapnel снижает сопротивление магии юнитов еще на 10%
                    values = {
                        sniper_shrapnel_mag_resist_2 = 15
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_shrapnel_phys_damage_2", --200 к урону физ. 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 3000
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_shrapnel_damage_per_second_2", --Урон от шрапнель увеличен на 150
                    values = {
                        sniper_shrapnel_damage_per_second_2 = 2000
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_shrapnel_charge_cd_2",  --Кд на восстановление заряда уменьшено на 10 секунд
                    values = {
                        sniper_shrapnel_charge_cd_2 = 10
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_sniper_shrapnel_ult_auto_use", --shrapnel с шансом в 10% используется во врага в радиусе 800 от снайпера с кд 7 секунд
                    values = {
                        sniper_shrapnel_ult_auto_use_chance = 10,
                        sniper_shrapnel_ult_auto_use_cd = 5
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_shrapnel_poison", --shrapnel накладывает яд, маг урон, который дамажит 200 урона в секунду, яд действует, пока действует шрапнель
                    values = {
                        sniper_shrapnel_poison_damage = 25000
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_sniper_headshot",
            line1 = {
                {
                    talent_name = "ability_sniper_headshot_damage", 
                    values = {
                        sniper_headshot_damage = 500
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_mag_amp", --10% маг амп 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 150
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_attack_slow", --Замедление от атак headshot увеличено на 10
                    values = {
                        sniper_headshot_attack_slow = 50
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_phys_damage", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 550
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_sniper_headshot_nuke", --Headshot становится нюком, урон от которого равен урону от headshot.
                    values = {
                        sniper_headshot_nuke_cd = 3
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_disarm", --headshot с шансом в 10% может наложить на цель обезоруживание на 3 секунды
                    values = {
                        sniper_headshot_disarm_chance = 10,
                        sniper_headshot_disarm_duration = 3
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_attack_speed_buff", --headshot становится также активным, но при его использовании герой получает +50 к атак спиду, кд 15 секунд
                    values = {
                        sniper_headshot_attack_speed_buff = 500,
                        sniper_headshot_attack_speed_buff_cd = 15,
                        sniper_headshot_attack_speed_buff_duration = 5
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_sniper_headshot_mag_amp_2", --15% маг амп
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 350
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_damage_2", 
                    values = {
                        sniper_headshot_damage_2 = 2500
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_attack_slow_2",
                    values = {
                        sniper_headshot_attack_slow_2 = 50
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_attack_buff_2", --headshot дает еще 30 атак спида при активации (нужен 3 талант на 30 лвле) 
                    values = {
                        sniper_headshot_attack_buff_2 = 100
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_phys_damage_2", --120 рона с руки
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 2500
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_sniper_headshot_ult_damage_reduction", --headshot пассивно начинает снижать урон по герою на 15%
                    values = {
                        sniper_headshot_ult_damage_reduction = 20
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_headshot_ult_damage_from_units", --headshot увеличивает свой урон за каждого врага на 70, который находится в рейндже 600
                    values = {
                        sniper_headshot_ult_damage_from_units = 500,
                        sniper_headshot_ult_damage_from_units_range = 3500
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_sniper_take_aim",
            line1 = {
                {
                    talent_name = "ability_sniper_take_aim_mag_amp", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 150
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_agility",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        agility = 100
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_slow", --Минус замедление движения при активации на 5%
                    values = {
                        sniper_take_aim_slow = 5
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_cd", --Перезарядка уменьшена на 2 секунды
                    values = {
                        sniper_take_aim_cd = 2
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_sniper_take_aim_split_shot", --Take aim пассивно разделяет атаки снайпера на 4 без потери урона (эффект как сплит шот медузы)
                    values = {
                        ability_sniper_take_aim_split_shot_split = 4
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_buff", --Take aim дает баф на 150% усиления маг амп на время действия скилла
                    values = {
                        sniper_take_aim_buff_amp = 550
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_attack_speed", --Take aim дает 150 к скорости атаки при активации
                    values = {
                        sniper_take_aim_attack_speed = 300
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_sniper_take_aim_split_shot_split_count", --Увеличено количество целей take aim на 2
                    values = {
                        sniper_take_aim_split_shot_split_count = 2
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_mag_amp_2", --10% маг амп
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 250
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_armor", --15 armor
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 70
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_duration", 
                    values = {
                        sniper_take_aim_duration = 3
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_phys_damage", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 2500
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_sniper_take_aim_ult_drow", --При использовании take aim есть 2% шанс на то, что нанесется атака, которая игнорирует полностью броню цели(действует, когда take aim активна)
                    values = {
                        sniper_take_aim_ult_drow_chance = 10

                    }
                },--DONE
                {
                    talent_name = "ability_sniper_take_aim_ult_split",
                },--DONE
            },
        },
        {
            ability_name = "ability_sniper_assassinate",
            line4 = {
                {
                    talent_name = "ability_sniper_assassinate_ult_phys", --Тип урона Assassinate становится физическим, в урон асасинейта переводится 100% физ урона, а время подготовки перед использованием устанавливается на 0.1 сек
                    values = {
                        sniper_assassinate_ult_phys_prepare_time = 0.1,
                        sniper_assassinate_ult_phys_damage_from_phys_attack = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_sniper_assassinate_ult_crit", --Критический урон от ассасинейта 1000% с шансом 30%
                    values = {
                        sniper_assassinate_ult_crit_chance = 50,
                        sniper_assassinate_ult_crit = 1500,

                    }
                },--DONE
            },
        },
    },--DONE
    npc_dota_hero_juggernaut = {
        {
            ability_name = "ability_juggernaut_blade_fury",
            line1 = {
                {
                    talent_name = "ability_juggernaut_blade_fury_duration", 
                    values = {
                        juggernaut_blade_fury_duration = 2
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_radius",
                    values = {
                        juggernaut_blade_fury_radius = 100
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_cd", 
                    values = {
                        juggernaut_blade_fury_cd = 2
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_damage", --увеличен дамаг на 50
                    values = {
                        juggernaut_blade_fury_damage = 300
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_juggernaut_blade_fury_circle", --резня с блейд фьюри вокруг, ты знаешь
                    values = {
                        instant_damage = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_stun", --blade fury станит всех врагов на 1 секунду.
                    values = {
                        juggernaut_blade_fury_stun_duration = 2
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_attack", -- Во время blade fury можно полноценно атаковать 
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_juggernaut_blade_fury_duration_2", --Длительность blade fury увеличена на 3 секунды
                    values = {
                        juggernaut_blade_fury_duration_2 = 3
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_damage_2", --shrapnel снижает сопротивление магии юнитов еще на 10%
                    values = {
                        juggernaut_blade_fury_damage_2 = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_stun_duration",  --
                    values = {
                        juggernaut_blade_fury_stun_duration = 1
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_radius_2", --Радиус от blade fury увеличен на 100
                    values = {
                        juggernaut_blade_fury_radius_2 = 120
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_cd_2", --
                    values = {
                        juggernaut_blade_fury_cd_2 = 2
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_juggernaut_blade_fury_ult_circle", --еще одна линия блейд фьюри
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_fury_ult_phys", --blade fury можно запустить на рейндж 1200 нанося урон всем, кто был на пути у blade fury
                    values = {
                        pct = 100
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_juggernaut_healing_ward",
            line1 = {
                {
                    talent_name = "ability_juggernaut_healing_ward_cd", 
                    values = {
                        juggernaut_healing_ward_cd = 15
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_aura_range", --
                    values = {
                        juggernaut_healing_ward_aura_range = 600
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_agility", --
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        agility = 100
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_duration", 
                    values = {
                        bonus_duration = 15
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_juggernaut_healing_ward_phys_attack", --healing ward при призыве начинает атаковать цель физическими атаками, 100% от атаки джагера
                    values = {
                        juggernaut_healing_ward_attack = 300
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_mag_attack", --healing ward при призыве начинает атаковать цель магическими атаки, которые зависят от маг урона джагера
                    values = {
                        juggernaut_healing_ward_mag_attack = 100
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_aura_buff", --healing ward аура дает 30% урона от текущего всем юнитам, которые находятся под аурой
                    values = {
                        juggernaut_healing_ward_aura_buff_damage = 100
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_juggernaut_healing_ward_cd_2", --
                    values = {
                        juggernaut_healing_ward_cd_2 = 10
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_aura_range_2", 
                    values = {
                        juggernaut_healing_ward_aura_range_2 = 300
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_agi_damage",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        agility = 100,
                        damage = 500
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_duration_2", 
                    values = {
                        bonus_duration = 15
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_armor_mag_amp", --30 брони + 70% маг амп
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                       armor = 20,
                       amplify = 250
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_juggernaut_healing_ward_ult_split", --Количество атакуемых целей healing ward увеличивается до 5
                    values = {
                        juggernaut_healing_ward_ult_split = 4
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_healing_ward_ult_bounty_kill", --Убийства юнитов с помощью healing ward приносит на 200 золота за юнита больше.
                    values = {
                        juggernaut_healing_ward_ult_bounty_kill = 300
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_juggernaut_blade_dance",
            line1 = {
                {
                    talent_name = "ability_juggernaut_blade_dance_mag_amp", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 100
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_phys_damage",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        damage = 250
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_armor", --
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        armor = 20
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_crit_buff", --20% к криту от blade dance
                    values = {
                        juggernaut_blade_dance_crit_buff = 100
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_juggernaut_blade_dance_increase_chance",
                    values = {
                        new_chance = 100,
                        cd = 10,
                        manacost = 250,
                        duration = 5
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_magical_crit", 
                    values = {
                        mult = 250
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_array_of_attacks", 
                    values = {
                        manacost = 250,
                        cd = 7,
                        interval = 0.15,
                        attacks = 10,
                        stun_duration = 0.5,
                        radius = 800
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_juggernaut_blade_dance_array_bonus_attacks", 
                    values = {
                        bonus_attack = 2
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_ic_duration",
                    values = {
                        bonus_duration = 2
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_crit_buff_2", --Blade dance крит на 50% больше
                    values = {
                        juggernaut_blade_dance_crit_buff_2 = 250
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_agility", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        agility = 150,
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_phys_damage_2", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 1000
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_juggernaut_blade_dance_ult_array_of_attacks_critical",
                },--DONE
                {
                    talent_name = "ability_juggernaut_blade_dance_ult_bonus_damage",
                    values = {
                        bonus_damage = 5000,
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_juggernaut_omni_slash",
            line4 = {
                {
                    talent_name = "ability_juggernaut_ult_omnislash_punch", --Вместо omnislash, джаггернаут выполняет 1, но мощный удар по врагу(типа ульты тускара), урон скилла наносится физический и магический и равен физ. урону джаггернаута х5 + маг урону х10, а кд устанавливается на 25 секунд
                    values = {
                        juggernaut_ult_omnislash_punch_cd = 5,
                        juggernaut_ult_omnislash_punch_phys_damage_ratio = 50,
                        juggernaut_ult_omnislash_punch_mage_damage_ratio = 50
                    }
                },--DONE
                {
                    talent_name = "ability_juggernaut_ult_omnislash_focus", --omnislash используется только по 1 юниту, на которого он был использован. Доп. урон увеличен на 500, длительность на 1 секунду, доп. скорость атаки увеличена на 100.
                    values = {
                        juggernaut_ult_omnislash_focus_damage = 10000,
                        juggernaut_ult_omnislash_focus_duration = 2,
                        juggernaut_ult_omnislash_focus_attack_speed = 600
                    }
                },--DONE
            },
        },
    },--DONE
    npc_dota_hero_luna = {
        {
            ability_name = "ability_luna_lucent_beam",
            line1 = {
                {
                    talent_name = "ability_luna_lucent_beam_mag_amp",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        amplify = 100
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_damage",
                    values = {
                        luna_lucent_beam_damage = 500
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_armor",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        armor = 20
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_cd", 
                    values = {
                        luna_lucent_beam_cd = 1
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_luna_lucent_beam_auto", --Beam применяется автоматически на рандомную цель в рейндже 800, с кулдауном Beam 
                    values = {
                        range = 800
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_aoe", --Beam применяется в аое рейндже 300
                    values = {
                        luna_lucent_beam_aoe = 400
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_attack_speed_buff", --Использование Beam дает баф на 150 к скорости атаки на 15 секунд (не складывается, если заюзать Beam несколько раз)
                    values = {
                        luna_lucent_beam_attack_speed_buff = 500,
                        luna_lucent_beam_attack_speed_buff_duration = 10
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_luna_lucent_beam_mag_amp_2", --
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 250
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_damage_2", --300 урона от бима
                    values = {
                        luna_lucent_beam_damage_2 = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_auto_2", --Beam применяется автоматически на рандомную цель, но с кулдауном  3 секунды(сли вкачан талант на 30лвле)
                    values = {
                        luna_lucent_beam_auto_2_cd = 3
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_aoe_2", --Beam аое рейдж увеличен на 200
                    values = {
                        luna_lucent_beam_aoe_2_range = 200
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_phys_damage",  --Урон phys + 300
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 1500
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_luna_lucent_beam_ult_x3", --Beam применяется по целям 3 раза
                    values = {
                        luna_lucent_beam_ult_x3 = 2
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lucent_beam_ult_mag_damage_buff", --Beam дает +50% в маг. урону за каждое попадание Beam по врагу
                    values = {
                        luna_lucent_beam_ult_mag_damage_buff = 100,
                        luna_lucent_beam_ult_mag_damage_buff_duration = 8
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_luna_moon_glaive",
            line1 = {
                {
                    talent_name = "ability_luna_moon_glaives_mag_amp",
                    modifier_name = "modifier_custom_main_bonuses",  
                    values = {
                        amplify = 100
                    }
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_rebound", --Число отскоков увеличено на 1
                    values = {
                        luna_moon_glaives_rebound = 1
                    }
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_damage_reduction", --Снижение урона за отскок уменьшено на 10%
                    values = {
                        luna_moon_glaives_damage_reduction = 10
                    }
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_phys_damage",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        damage = 125
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_luna_moon_glaives_damage_rebound_increase", --Moon glaives увеличивают урон за отскок на 20%
                    values = {
                        luna_moon_glaives_damage_rebound_increase = 30
                    }
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_mag_damage", --Moon glaives добавляется урон от магии, который равен всему магическому урону луны
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_armor_reduction_debuff", --Moon glaives снижает броню юнитам на 20
                    values = {
                        armor_reduction = 75,
                        duration = 5
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_luna_moon_glaives_mag_amp_2", --100% маг амп
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 250
                    }
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_damage_rebound_increase_2", --Moon glaives урон за отскок увеличен еще на 10%
                    values = {
                        luna_moon_glaives_damage_rebound_increase_2 = 10
                    }
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_phys_damage_2",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_armor_reduction_debuff_2", --Moon glaives снижает броню юнитам еще на 10
                    values = {
                        luna_moon_glaives_armor_reduction_debuff_2 = 20
                    }
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_ms", --200 к скорости передвижения
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                       movespeed = 200
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_luna_moon_glaives_ult_mag_resist", --Moon glaives даёт сопротивление магии в 40% 
                    values = {
                        mag_resist = 40
                    }
                },--DONE
                {
                    talent_name = "ability_luna_moon_glaives_chakram", --Moon glaives становится активным, при использовании герой запускает бумеранг (как чакрам, кек), который наносит урон равный маг.урону луны + физ.урону на рейндж 1200, с действием дамага по аое в радиусе 300 и сразу же пропадает, кд 7 секунд.
                    values = {
                        distance = 1500,
                        cd = 7,
                        manacost=150,
                        radius=300,
                        speed=900
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_luna_lunar_blessing",
            line1 = {
                {
                    talent_name = "ability_luna_lunar_blessing_strength", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        strength = 20
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_attack_speed",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        attack_speed = 100
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_aura_damage",
                    values = {
                        luna_lunar_blessing_aura_damage = 100
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_agility", --
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        agility = 20
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_luna_lunar_blessing_all_stats_collector", --Lunar blessing накапливает 0.1 всех статов за 1 убитого крипа в ауру, рейндж 400
                    values = {
                        luna_lunar_blessing_all_stats_collector = 1.2,
                        radius = 700
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_phys_damage_stats_collector", --Lunar blessing накапливает 0.3 физ урона на 1 убитого крипа в ауру, рейндж 400
                    values = {
                        luna_lunar_blessing_phys_damage_stats_collector = 2,
                        radius = 700
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_map_amp_stats_collector", --Lunar blessing накапливает 0.5% маг усиления за 1 убитого крипа в ауру, рейндж 400
                    values = {
                        luna_lunar_blessing_map_amp_stats_collector = 1.5,
                        radius=700
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_luna_lunar_blessing_phys_damage", --200 к урону
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_armor", --15 к броне
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 20
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_regen_hp",
                    modifier_name = "modifier_custom_main_bonuses", --
                    values = {
                        hp_regen = 100
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_map_amp",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        amplify = 150
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_attack_speed_2", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        attack_speed = 200
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_luna_lunar_blessing_ult_buff_multiplayer", --Активация Lunar blessing умножает бонусы на 30 уровне в 2 раза на 6 секунд, кд 60, но может на это накладываться на любого союзника как баф по клику
                    values = {
                        luna_lunar_blessing_ult_buff_multiplayer = 2,
                        luna_lunar_blessing_ult_buff_multiplayer_duration = 6,
                        luna_lunar_blessing_ult_buff_multiplayer_cd = 40
                    }
                },--DONE
                {
                    talent_name = "ability_luna_lunar_blessing_ult_aura_multiplier", --Активация Lunar blessing умножает бонусы на 30 уровне в 5 раз на 6 секунд, кд 60
                    values = {
                        luna_lunar_blessing_ult_aura_multiplier = 5,
                        luna_lunar_blessing_ult_aura_multiplier_duration = 6,
                        luna_lunar_blessing_ult_aura_multiplier_cd = 40
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_luna_eclipse",
            line4 = {
                {
                    talent_name = "ability_luna_eclipse_ult_phys_damage", --В урон от eclipse переходит весь физический урона луны, а кд устанавливается на 40 секунд
                    values = {
                        luna_eclipse_ult_phys_damage_cd = 10,
                    }
                },--DONE
                {
                    talent_name = "ability_luna_eclipse_ult_nolimit", --Эклипс не имеет ограничений по лучам на одну цель и изменияет свои характеристики: кд 40 секунд, длительность 9 секунд, всего лучей 20
                    values = {
                        luna_eclipse_ult_nolimit_cd = 40,
                        luna_eclipse_ult_nolimit_beams = 30,
                        interval = 0.3
                    }
                },--DONE
            },
        },
    },--DONE
    npc_dota_hero_axe = {
        {
            ability_name = "ability_axe_berserkers_call",
            line1 = {
                {
                    talent_name = "ability_axe_berserkers_call_str",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        strength = 100
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_ms",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        movespeed = 150
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_bonus_armor",
                    values = {
                        armor = 35
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_hp_regen",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        hp_regen = 100
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_axe_berserkers_call_blade_mail",
                    values = {
                        returned = 100 --PCT
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_crits",
                    values = {
                        chance = 50,
                        mult = 900
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_more_income_damage",
                    values = {
                        income = 300 -- PCT
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_axe_berserkers_call_str_2",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        strength = 250
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_hp_regen_2",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        hp_regen = 250
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_cd_reduction",
                    values = {
                        cd = 3
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_attack_damage",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        damage = 1500
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_radius_increase",
                    values = {
                        radius = 400
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_axe_berserkers_call_armor_for_all",
                    values = {
                        duration_bonus = 1
                    }
                },--DONE
                {
                    talent_name = "ability_axe_berserkers_call_damage",
                    values = {
                        damage_from_max_health = 10 --PCT
                    }
                },--DONE
            },
        },--DONE
        {
            ability_name = "ability_axe_battle_hunger",
            line1 = {
                {
                    talent_name = "ability_axe_battle_hunger_str",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        strength = 70
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_hp_regen",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        hp_regen = 70
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_gpm",
                    modifier_name = "modifier_custom_gold_per_minute",
                    values = {
                        gold = 600
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_damage",
                    values = {
                        damage = 1000
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_axe_battle_hunger_armor_mult",
                    values = {
                        mult = 3
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_reduction",
                    values = {
                        damage_reduction = 30,
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_reverse",
                    values = {
                        damage_reduction = 30,
                        attack_speed = 150
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_axe_battle_hunger_armor",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 50
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_armor_mult_bonus",
                    values = {
                        bonus_mult = 1
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_attack_damage",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                       damage = 1500
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_reverse_bonus",
                    values = {
                        damage_reduction = 10
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_damage_2",
                    values = {
                        damage = 2000
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_axe_battle_hunger_on_self",
                    values = {
                        radius = 800,
                        movespeed = 350,
                        attackspeed = 500
                    }
                },--DONE
                {
                    talent_name = "ability_axe_battle_hunger_clear_damage",
                    values = {
                        damage_from_max_health = 1
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_axe_counter_helix",
            line1 = {
                {
                    talent_name = "ability_axe_counter_helix_chance",
                    values = {
                        chance = 10
                    }
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_radius",
                    values = {
                        radius = 250
                    }
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_attack_damage", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 350
                    }
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_damage",
                    values = {
                        damage = 550
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_axe_counter_helix_self_attacks",
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_armor_stack",
                    values = {
                        armor_per_stack = 5,
                        max_stacks = 300,
                        duration = 15,
                    }
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_armor_reduction",
                    values = {
                        reduction = 150,
                        duration = 5
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_axe_counter_helix_radius_2",
                    values = {
                        radius = 100
                    }
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_chance_2",
                    values = {
                        chance = 20
                    }
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_armor_stack_bonus",
                    values = {
                        bonus_armor_per_stack = 1,
                    }
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_damage_2",
                    values = {
                        damage = 2500
                    }
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_armor_reduction_bonus",
                    values = {
                        reduction = 50
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_axe_counter_helix_active",
                    values = {
                        mana = 50,
                        cd = 8,
                        duration = 5,
                        bonus_chance = 50
                    }
                },--DONE
                {
                    talent_name = "ability_axe_counter_helix_damage_from_strength",
                    values = {
                        mult = 10
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_axe_culling_blade",
            line4 = {
                {
                    talent_name = "ability_axe_culling_blade_attack",
                },--DONE
                {
                    talent_name = "ability_axe_culling_blade_polarity",
                    values = {
                        bonus_distance = 1500,
                    }
                },--DONE
            },
        },
    },--DONE
    npc_dota_hero_abyssal_underlord = {
        {
            ability_name = "ability_underlord_firestorm",
            line1 = {
                {
                    talent_name = "ability_underlord_firestorm_bonus_strength",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        strength = 100
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_wave_damage",
                    values = {
                        bonus = 500
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_radius",
                    values = {
                        radius = 100
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_bonus_regen",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        hp_regen = 120
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_underlord_firestorm_on_self",
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_disable",
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_on_attacks",
                    values = {
                        chance = 30,
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_underlord_firestorm_bonus_strength2",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        strength = 100
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_wave_damage2",
                    values = {
                        bonus = 1000
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_bonus_amplify",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        amplify = 450
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_cd",
                    values = {
                        cd = 3
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_attack_damage",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 1450
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_underlord_firestorm_stacks",
                },--DONE
                {
                    talent_name = "ability_underlord_firestorm_buff",
                    values = {
                        movespeed_bonus = 500,
                        attackspeed_bonus = 550,
                        duration = 5
                    }
                },--DONE
            },
        },--DONE
        {
            ability_name = "ability_underlord_pit_of_malice",
            line1 = {
                {
                    talent_name = "ability_underlord_pit_of_malice_strength",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        strength = 100
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_amplify",
                    modifier_name = "modifier_custom_main_bonuses", 
                    values = {
                        amplify = 250
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_attack_damage",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 500
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_radius",
                    values = {
                        radius = 100
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_underlord_pit_of_malice_buff",
                    values = {
                        attackspeed_bonus = 250
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_armor_reduction",
                    values = {
                        reduction = 150,
                        duration=5,
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_pull",
                    values = {
                        pull_speed = 150,
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_underlord_pit_of_malice_armor",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 100
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_armor_reduction_bonus",
                    values = {
                        bonus = 100
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_attack_damage2",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                       damage = 2000
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_buff_bonus",
                    values = {
                        bonus = 150
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_stun_duration",
                    values = {
                        bonus = 0.5
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_underlord_pit_of_malice_damage",
                    values = {
                        damage = 20000,
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_pit_of_malice_archers",
                    values = {
                        archers = 8,
                        archers_pct_damage = 500,
                        archers_attack_rate = 0.6,
                        archers_attack_range = 800,
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_underlord_atrophy_aura",
            line1 = {
                {
                    talent_name = "ability_underlord_atrophy_aura_damage_from_boss",
                    values = {
                        bonus = 100
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_damage_from_creep",
                    values = {
                        bonus = 10
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_attack_damage", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 550
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_damage_reduction",
                    values = {
                        bonus = 10
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_underlord_atrophy_aura_armor_reduction",
                    values = {
                        reduction = 100,
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_amplify",
                    values = {
                        amplify_per_creep = 5,
                        amplify_per_boss = 50,
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_regeneration",
                    values = {
                        regen_per_creep = 0.25,
                        regen_per_boss = 7
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_underlord_atrophy_aura_damage_from_boss_bonus",
                    values = {
                        bonus = 50
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_armor_reduction_bonus",
                    values = {
                        bonus = 35
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_amplify_bonus",
                    values = {
                        bonus_creep = 2,
                        bonus_boss = 10
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_creep_duration",
                    values = {
                        bonus = 30.0,
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_armor", 
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        armor = 70
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_underlord_atrophy_aura_radiance",
                    values = {
                        damage = 3000,
                        interval = 1.0
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_atrophy_aura_global",
                },--DONE
            },
        },
        {
            ability_name = "ability_underlord_dark_rift",
            line4 = {
                {
                    talent_name = "ability_underlord_dark_rift_health_reduce",
                    values = {
                        damage_pct_from_max_health = 20,
                    }
                },--DONE
                {
                    talent_name = "ability_underlord_dark_rift_bonus_damage",
                    values = {
                        bonus_damage = 15000,
                        duration=15
                    }
                },--DONE
            },
        },
    },
    npc_dota_hero_doom_bringer = {
        {
            ability_name = "ability_doom_devour",
            line1 = {
                {
                    talent_name = "ability_doom_devour_cd_1",
                    values = {
                        cd = 20
                    }
                },--DONE
                {
                    talent_name = "ability_doom_devour_attack_damage_1",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 150
                    }
                },--DONE
                {
                    talent_name = "ability_doom_devour_amplify_1",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 50
                    }
                },--DONE
                {
                    talent_name = "ability_doom_devour_max_creep_level_1",
                    values = {
                        bonus = 1
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_doom_devour_active_cd_reduction",
                    values = {
                        cd = 30
                    }
                },--DONE
                {
                    talent_name = "ability_doom_devour_eat",
                    values = {
                        chance = 10
                    },
                },--DONE
                {
                    talent_name = "ability_doom_devour_amplify_from_cast",
                    values = {
                        amplify = 10
                    },
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_doom_devour_cd_2",
                    values = {
                        cd = 20
                    }
                },--DONE
                {
                    talent_name = "ability_doom_devour_eat_bonus_1",
                    values = {
                        bonus = 5
                    }
                },--DONE
                {
                    talent_name = "ability_doom_devour_max_creep_level_2",
                    values = {
                        bonus = 3
                    }
                },--DONE
                {
                    talent_name = "ability_doom_devour_max_creep_level_3",
                    values = {
                        bonus = 3
                    }
                },--DONE
                {
                    talent_name = "ability_doom_devour_amplify_2",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 350
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_doom_devour_get_damage_magical",
                    values = {
                        delimeter = 55
                    }
                },--DONE
                {
                    talent_name = "ability_doom_devour_get_damage_physical",
                    values = {
                        delimeter_phys = 6
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_doom_scorched_earth",
            line1 = {
                {
                    talent_name = "ability_doom_scorched_earth_attack_damage_1",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 150
                    }
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_cd_1",
                    values = {
                        cd = 5
                    }
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_radius_1",
                    values = {
                        radius = 100
                    }
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_damage_1",
                    values = {
                        damage = 200
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_doom_scorched_earth_strength",
                    values = {
                        mult_pct = 100
                    }
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_attacks",
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_passive",
                    values = {
                        crit_chance = 35,
                        crit_mult = 1000
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_doom_scorched_earth_attack_damage_2",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 400
                    }
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_cd_2",
                    values = {
                        cd = 7
                    }
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_damage_2",
                    values = {
                        damage = 500
                    }
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_radius_2",
                    values = {
                        radius = 150
                    }
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_cd_3",
                    values = {
                        cd = 7
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_doom_scorched_earth_always_active",
                },--DONE
                {
                    talent_name = "ability_doom_scorched_earth_passive_crit_bonus",
                    values = {
                        bonus_per_kill = 3
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_doom_infernal_blade",
            line1 = {
                {
                    talent_name = "ability_doom_infernal_blade_attack_damage_1",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 150
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_amplify_1",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 50
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_health_pct_1",
                    values = {
                        bonus = 50
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_duration_1",
                    values = {
                        bonus = 1
                    }
                },--DONE
            },
            line2 = {
                {
                    talent_name = "ability_doom_infernal_blade_stun_duration",
                    values = {
                        bonus = 0.2
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_armor_reduction",
                    values = {
                        reduction = 100
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_magical_resistance",
                    values = {
                        reduction = 20
                    }
                },--DONE
            },
            line3 = {
                {
                    talent_name = "ability_doom_infernal_blade_attack_damage_2",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        damage = 300
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_amplify_2",
                    modifier_name = "modifier_custom_main_bonuses",
                    values = {
                        amplify = 100
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_health_pct_2",
                    values = {
                        bonus = 150
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_armor_reduction_bonus",
                    values = {
                        bonus = 50
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_magical_resistance_bonus",
                    values = {
                        bonus = 10
                    }
                },--DONE
            },
            line4 = {
                {
                    talent_name = "ability_doom_infernal_blade_enemy_pct",
                    values = {
                        pct = 0.3
                    }
                },--DONE
                {
                    talent_name = "ability_doom_infernal_blade_rampage",
                    values = {
                        bonus_ms = 300,
                        attack_damage = 300,
                        duration = 4,
                        debuff_duration = 4,
                        debuff_damage_amplify = 25
                    }
                },--DONE
            },
        },
        {
            ability_name = "ability_doom_doom",
            line4 = {
                {
                    talent_name = "ability_doom_doom_magic_crits",
                },
                {
                    talent_name = "ability_doom_doom_invul",
                    values = {
                        reduction=50
                    }
                },--DONE
            },
        },
    },
}