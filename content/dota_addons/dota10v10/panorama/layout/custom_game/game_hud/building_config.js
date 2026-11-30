// Building definitions with tab support
// layout: { tab: 0-2, row: 0-N, col: 0-5 }
// tab 0 = РЕСУРСЫ, tab 1 = АТАКА, tab 2 = ЗАЩИТА

let building_deffinotion = {
    npc_dota_goodguys_healers: {
        real_unit_name:"npc_dota_goodguys_healers",
        title: "Святыня",
        description: "Позволяет установить святыню, которая при активации будет восстанавливать здоровье и ману вашим союзникам <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
        sub_descriptions: [
            "<b>Восстанавление здоровья</b>: 90 %+% 2% от макс. здоровья",
            "<b>Восстановление маны</b>: 50 %+% 2% от макс. маны"
        ],
        cooldown: 300,
        aoe: 500,
        cost_gold: 800,
        // cost_wood: 100,
        layout: { tab: 0, row: 0, col: 4 },
        icon: "s2r://panorama/images/healer_png.vtex"
    },
    npc_sawmill: {
        real_unit_name:"npc_sawmill",
        building_can_upgrade: true,
        title: "Лесопилка",
        description: "Выпускает пилу в случайном направлении, которая срубает деревья на своем пути. <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
        sub_descriptions: [
            "<b>Радиус</b>: 200",
            "<b>Дальность полета</b>: 1200"
        ],
        building_time: 60,
        radius: 0,
        cost_gold: 300,
        cost_wood: 150,
        layout: { tab: 0, row: 0, col: 1 },
        icon: "s2r://panorama/images/npc_sawmill_png.vtex",
        upgrades: [
            {
                title: "Лесопилка (Ур. 2)",
                description: "Каждые 180 секунд срубает все деревья в радиусе своего действия. <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
                sub_descriptions: [
                    "<b>Радиус</b>: 200",
                    "<b>Дальность полета</b>: 1600"
                ],
                aoe: 2500,
                cost_gold: 500,
                building_time: 30,
            },
            {
                title: "Лесопилка (Ур. 3)",
                description: "Увеличивает награду за срубленные деревья (1-3) => (4-6) <br> Уменьшает интервал появления пил в 2 раза <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
                sub_descriptions: [
                    "<b>Радиус</b>: 200",
                    "<b>Дальность полета</b>: 2000"
                ],
                produced_resources: {
                    gold: "100/мин",
                },
                cost_gold: 800,
                building_time: 30,
            }
        ]
    },
    npc_dota_lotus_pool_custom_old: {
        real_unit_name:"npc_dota_lotus_pool_custom_old",
        title: "Пруд Лотосов",
        description: "Производит лотосы со временем. <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
        building_time: 60,
        building_can_upgrade: true,
        produced_resources: {
            lotus: "1/120сек",
        },
        // radius: 700,
        cost_gold: 400,
        cost_lotus: 2,
        layout: { tab: 0, row: 0, col: 2 },
        icon: "s2r://panorama/images/npc_dota_lotus_pool_custom_old_png.vtex",
        upgrades: [
            {
                title: "Пруд Лотосов (Ур. 2)",
                produced_resources: {
                    lotus: "1/60сек",
                },
                cost_gold: 1100,
                cost_lotus: 4,
                building_time: 30,
            },
            {
                title: "Пруд Лотосов (Ур. 3)",
                produced_resources: {
                    lotus: "1/40сек",
                },
                cost_lotus: 6,
                cost_gold: 1500,
                building_time: 30,
            }
        ]
    },
    npc_dota_gold_bag_dropper: {
        real_unit_name:"npc_dota_gold_bag_dropper",
        title: "Шахта",
        description: "Каждые 60-80 секунд производит мешок с золотом в котором будет 80 + 7/мин золота. <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
        produced_resources: {
            gold: "80/(60-80)сек %+% 7/мин",
        },
        building_can_upgrade: true,
        cost_gold: 600,
        cost_bounty: 2,
        layout: { tab: 0, row: 0, col: 3 },
        building_time: 60,
        icon: "s2r://panorama/images/npc_dota_gold_bag_dropper_png.vtex",
        upgrades: [
            {
                title: "Шахта (Ур. 2)",
                description: "Шахта приносит дополнительный мешок с золотом. <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
                cost_gold: 1000,
                building_time: 30,
            },
            {
                title: "Шахта (Ур. 3)",
                description: "Шахта приносит дополнительный мешок с золотом. <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
                cost_gold: 1200,
                building_time: 30,
            }
        ]
    },
    npc_dota_rune_spawner: {
        real_unit_name:"npc_dota_rune_spawner",
        title: "Спавнер баунти",
        description: "Создает баунти руны со временем <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
        produced_resources: {
            bounty: "1/3мин",
        },
        // building_can_upgrade: true,
        cost_gold: 400,
        layout: { tab: 0, row: 0, col: 0 },
        building_time: 60,
        icon_radiant: "s2r://panorama/images/npc_dota_rune_spawner_radiant_png.vtex",
        icon_dire: "s2r://panorama/images/npc_dota_rune_spawner_dire_png.vtex",
        upgrades: [
            {
                title: "Спавнер баунти (Ур. 2)",
                description: "Быстрее создает баунти руны <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
                produced_resources: {
                    bounty: "1/2.5мин",
                },
                cost_gold: 700,
                building_time: 30,
            },
            {
                title: "Спавнер баунти (Ур. 3)",
                description: "Еще быстрее создает баунти руны <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
                produced_resources: {
                    bounty: "1/2мин",
                },
                cost_gold: 1000,
                building_time: 30,
            }
        ]
    },
    npc_dota_wisdom_shrine: {
        real_unit_name:"npc_dota_wisdom_shrine",
        title: "Алтарь опыта",
        description: "Активируется каждые 3 минуты и приносит 140 %+% 70/3мин опыта <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
        building_can_upgrade: true,
        // cost_gold: 1500,
        cost_bounty: 3,
        layout: { tab: 0, row: 0, col: 7 },
        building_time: 60,
        icon: "s2r://panorama/images/npc_dota_wisdom_shrine_png.vtex",
        upgrades: [
            {
                title: "Алтарь опыта (Ур. 2)",
                description: "Активируется каждые 3 минуты и приносит 280 %+% 140/3мин опыта <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
                cost_bounty: 1,
                cost_gold: 1800,
                building_time: 30,
            },
            {
                title: "Алтарь опыта (Ур. 3)",
                description: "Активируется каждые 3 минуты и приносит 350 %+% 210/3мин опыта <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
                cost_bounty: 1,
                cost_gold: 2500,
                building_time: 30,
            }
        ]
    },
    npc_dota_tower_basic: {
        real_unit_name:"npc_dota_tower_basic",
        title: "Башня",
        description: "Устанавливает башню, которая атакует вражеских юнитов в радиусе действия.",
        building_can_upgrade: true,
        radius: 700,
        sub_descriptions: [
            "<b>Броня</b>: 16",
            "<b>Урон</b>: 170 - 174",
            "<b>Здоровье</b>: 2500",
        ],
        cost_gold: 1000,
        cost_wood: 400,
        cost_lotus: 4,
        layout: { tab: 1, row: 0, col: 0 },
        building_time: 20,
        icon_radiant: "s2r://panorama/images/npc_dota_tower_basic_radiant_png.vtex",
        icon_dire: "s2r://panorama/images/npc_dota_tower_basic_dire_png.vtex",
        upgrades: [
            {
                title: "Башня (Ур. 2)",
                description: "Башня получит увеличенные характеристики и способность защита от обхода",
                radius: 700,
                sub_descriptions: [
                    "<b>Броня</b>: 16 => 20",
                    "<b>Урон</b>: 170-174 => 252-256",
                    "<b>Здоровье</b>: 2500 => 3200",
                ],
                cost_gold: 1500,
                cost_wood: 300,
                cost_lotus: 1,
                building_time: 10,
            },
            {
                title: "Башня (Ур. 3)",
                description: "Башня получит увеличенные характеристики",
                radius: 700,
                sub_descriptions: [
                    "<b>Броня</b>: 20 => 24",
                    "<b>Урон</b>: 252-256 => 334-338",
                    "<b>Здоровье</b>: 3200 => 3900",
                ],
                cost_gold: 1500,
                cost_wood: 300,
                cost_lotus: 1,
                building_time: 10,
            }
        ]
    },
    npc_dota_tower_double: {
        real_unit_name:"npc_dota_tower_double",
        title: "Башня Двухголовая",
        description: "Устанавливает башню, которая атакует вражеских юнитов в радиусе действия.",
        building_can_upgrade: true,
        radius: 700,
        sub_descriptions: [
            "<b>Броня</b>: 16",
            "<b>Урон</b>: 88 - 92",
            "<b>Здоровье</b>: 2500",
        ],
        cost_gold: 1000,
        cost_wood: 600,
        // cost_lotus: 5,
        cost_bounty: 1,
        layout: { tab: 1, row: 0, col: 1 },
        building_time: 20,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon_radiant: "s2r://panorama/images/npc_dota_tower_double_radiant_png.vtex",
        icon_dire: "s2r://panorama/images/npc_dota_tower_double_dire_png.vtex",
        upgrades: [
            {
                title: "Башня Двухголовая (Ур. 2)",
                description: "Башня получит увеличенные характеристики и способность защита от обхода",
                radius: 700,
                sub_descriptions: [
                    "<b>Броня</b>: 16 => 20",
                    "<b>Урон</b>: 88-92 => 170-174",
                    "<b>Здоровье</b>: 2500 => 3200",
                ],
                cost_gold: 1500,
                cost_wood: 400,
                cost_bounty: 1,
                building_time: 10,
            },
            {
                title: "Башня Двухголовая (Ур. 3)",
                description: "Башня получит увеличенные характеристики",
                radius: 700,
                sub_descriptions: [
                    "<b>Броня</b>: 20 => 24",
                    "<b>Урон</b>: 170-174 => 252-256",
                    "<b>Здоровье</b>: 3200 => 3900",
                ],
                cost_gold: 1500,
                cost_wood: 400,
                cost_bounty: 1,
                building_time: 10,
            }
        ]
    },
    npc_dota_tower_splash: {
        real_unit_name:"npc_dota_tower_splash",
        title: "Башня Сплеш",
        description: "Устанавливает башню, которая атакует вражеских юнитов в радиусе действия.",
        building_can_upgrade: true,
        radius: 700,
        sub_descriptions: [
            "<b>Броня</b>: 16",
            "<b>Урон</b>: 220 - 230",
            "<b>Здоровье</b>: 2500",
        ],
        cost_gold: 1000,
        cost_wood: 700,
        cost_lotus: 1,
        cost_bounty: 1,
        layout: { tab: 1, row: 0, col: 2 },
        building_time: 20,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon_radiant: "s2r://panorama/images/npc_dota_tower_splash_radiant_png.vtex",
        icon_dire: "s2r://panorama/images/npc_dota_tower_splash_dire_png.vtex",
        upgrades: [
            {
                title: "Башня Сплеш (Ур. 2)",
                description: "Башня получит увеличенные характеристики и способность защита от обхода",
                radius: 700,
                sub_descriptions: [
                    "<b>Броня</b>: 16 => 20",
                    "<b>Урон</b>: 220-230 => 425-435",
                    "<b>Здоровье</b>: 2500 => 3200",
                ],
                cost_gold: 1500,
                cost_wood: 400,
                cost_lotus: 1,
                cost_bounty: 1,
                building_time: 10,
            },
            {
                title: "Башня Сплеш (Ур. 3)",
                description: "Башня получит увеличенные характеристики",
                radius: 700,
                sub_descriptions: [
                    "<b>Броня</b>: 20 => 24",
                    "<b>Урон</b>: 425-435 => 630-640",
                    "<b>Здоровье</b>: 3200 => 3900",
                ],
                cost_gold: 1500,
                cost_wood: 400,
                cost_lotus: 1,
                cost_bounty: 1,
                building_time: 10,
            }
        ]
    },
    npc_dota_tower_mini: {
        real_unit_name:"npc_dota_tower_mini",
        title: "Башня Мини",
        description: "Устанавливает башню, которая атакует вражеских юнитов в радиусе действия.",
        building_can_upgrade: true,
        radius: 700,
        sub_descriptions: [
            "<b>Броня</b>: 6",
            "<b>Урон</b>: 44 - 46",
            "<b>Здоровье</b>: 900",
        ],
        cost_gold: 350,
        cost_wood: 130,
        // cost_lotus: 1,
        // cost_bounty: 2,
        layout: { tab: 1, row: 0, col: 3 },
        building_time: 20,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon_radiant: "s2r://panorama/images/npc_dota_tower_basic_radiant_png.vtex",
        icon_dire: "s2r://panorama/images/npc_dota_tower_basic_dire_png.vtex",
        upgrades: [
            {
                title: "Башня Мини (Ур. 2)",
                description: "Башня получит увеличенные характеристики и способность защита от обхода",
                radius: 700,
                sub_descriptions: [
                    "<b>Броня</b>: 6 => 8",
                    "<b>Урон</b>: 44-46 => 85-87",
                    "<b>Здоровье</b>: 900 => 1250",
                ],
                cost_gold: 350,
                cost_wood: 100,
                building_time: 10,
            },
            {
                title: "Башня Мини (Ур. 3)",
                description: "Башня получит увеличенные характеристики",
                radius: 700,
                sub_descriptions: [
                    "<b>Броня</b>: 8 => 10",
                    "<b>Урон</b>: 85-87 => 126-128",
                    "<b>Здоровье</b>: 1250 => 1600",
                ],
                cost_gold: 350,
                cost_wood: 100,
                building_time: 10,
            }
        ]
    },
    npc_dota_rax_mele_shield: {
        real_unit_name:"npc_dota_rax_mele_shield",
        title: "Защитный Барак",
        description: "Устанавливает защитный барак, который дает вашим крипам-мечникам щит равный 80% их здоровья.",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 2000,
        cost_wood: 500,
        cost_lotus: 1,
        cost_bounty: 5,
        layout: { tab: 1, row: 0, col: 4 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon_radiant: "s2r://panorama/images/npc_dota_rax_mele_shield_radiant_png.vtex",
        icon_dire: "s2r://panorama/images/npc_dota_rax_mele_shield_dire_png.vtex",
        upgrades: [
            {
                title: "Защитный Барак (Ур. 2)",
                description: "Устанавливает защитный барак, который дает вашим крипам-мечникам щит равный 105% их здоровья.",
                // radius: 700,
                cost_gold: 1500,
                building_time: 30,
            },
            {
                title: "Защитный Барак (Ур. 3)",
                description: "Устанавливает защитный барак, который дает вашим крипам-мечникам щит равный 130% их здоровья.",
                // radius: 700,
                cost_gold: 1500,
                building_time: 30,
            }
        ]
    },
    npc_dota_rax_range_damage: {
        real_unit_name:"npc_dota_rax_range_damage",
        title: "Атакующий Барак",
        description: "Увеличивает урон ваших крипов-магов на 15%",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1000,
        cost_wood: 500,
        cost_lotus: 1,
        cost_bounty: 5,
        layout: { tab: 1, row: 0, col: 5 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon_radiant: "s2r://panorama/images/npc_dota_rax_range_damage_radiant_png.vtex",
        icon_dire: "s2r://panorama/images/npc_dota_rax_range_damage_dire_png.vtex",
        upgrades: [
            {
                title: "Атакующий Барак (Ур. 2)",
                description: "Увеличивает урон ваших крипов-магов на 28%",
                // radius: 700,
                cost_gold: 1500,
                building_time: 30,
            },
            {
                title: "Атакующий Барак (Ур. 3)",
                description: "Увеличивает урон ваших крипов-магов на 41%",
                // radius: 700,
                cost_gold: 1500,
                building_time: 30,
            }
        ]
    },
    npc_dota_building_healer: {
        real_unit_name:"npc_dota_building_healer",
        title: "Целитель Построек",
        description: "Все ваши постройки получают 2 восстановления здоровья",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1000,
        cost_wood: 300,
        cost_lotus: 3,
        cost_bounty: 2,
        layout: { tab: 1, row: 0, col: 6 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon_radiant: "s2r://panorama/images/npc_dota_building_healer_radiant_png.vtex",
        icon_dire: "s2r://panorama/images/npc_dota_building_healer_dire_png.vtex",
        upgrades: [
            {
                title: "Целитель (Ур. 2)",
                description: "Все ваши постройки получают 4 восстановления здоровья",
                // radius: 700,
                cost_gold: 1500,
                building_time: 30,
            },
            {
                title: "Целитель (Ур. 3)",
                description: "Все ваши постройки получают 6 восстановления здоровья",
                // radius: 700,
                cost_gold: 1500,
                building_time: 30,
            }
        ]
    },
    npc_dota_building_courriers_upgrade: {
        real_unit_name:"npc_dota_building_courriers_upgrade",
        title: "Конюшня",
        description: "Улучшает курьеров команды, увеличивая их скорость до 700 и давая неуязвимость <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
        cost_wood: 800,
        cost_lotus: 5,
        layout: { tab: 1, row: 0, col: 7 },
        icon: "s2r://panorama/images/npc_dota_building_courriers_upgrade_png.vtex"
    },
    npc_dota_building_mango: {
        real_unit_name:"npc_dota_building_mango",
        title: "Манго-дерево",
        description: "Каждые 2 минуты герой с наименьшим колличеством маны получает манго <br> *считается в процентах от макс <br> <font color='#defc58'> Эту постройку можете уничтожить только вы, используя специальный предмет в инвентаре </font>",
        cost_wood: 600,
        // cost_gold: 200,
        layout: { tab: 0, row: 0, col: 6 },
        icon: "s2r://panorama/images/npc_dota_building_mango_png.vtex"
    },
    npc_dota_healer_custom: {
        real_unit_name:"npc_dota_healer_custom",
        title: "Целитель",
        description: "Восстанавливает союзным существам в радиусе 700 2.5%",
        building_can_upgrade: true,
        // radius: 700,
        // cost_gold: 1000,
        // cost_wood: 200,
        cost_lotus: 2,
        // cost_bounty: 2,
        layout: { tab: 0, row: 0, col: 8 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon: "s2r://panorama/images/npc_dota_healer_custom_png.vtex",
        upgrades: [
            {
                title: "Целитель (Ур. 2)",
                description: "Восстанавливает союзным существам в радиусе 700 4%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            },
            {
                title: "Целитель (Ур. 3)",
                description: "Восстанавливает союзным существам в радиусе 700 5.5%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            }
        ]
    },
    npc_dota_ward_buff_cd: {
        real_unit_name:"npc_dota_ward_buff_cd",
        title: "Перезарядка Вард",
        description: "Уменьшает время перезарядки способностей всех союзных юнитов на 8%",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1800,
        cost_wood: 200,
        cost_lotus: 5,
        cost_bounty: 3,
        layout: { tab: 2, row: 0, col: 0 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon: "s2r://panorama/images/npc_dota_ward_buff_cd_png.vtex",
        upgrades: [
            {
                title: "Перезарядка Вард (Ур. 2)",
                description: "Уменьшает время перезарядки способностей всех союзных юнитов на 16%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            },
            {
                title: "Перезарядка Вард (Ур. 3)",
                description: "Уменьшает время перезарядки способностей всех союзных юнитов на 24%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            }
        ]
    },
    npc_dota_ward_buff_building_damage: {
        real_unit_name:"npc_dota_ward_buff_building_damage",
        title: "Вард Урон по Постройкам",
        description: "Увеличивает урон по постройкам на  8%",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1000,
        cost_wood: 300,
        cost_lotus: 5,
        cost_bounty: 3,
        layout: { tab: 2, row: 0, col: 1 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon: "s2r://panorama/images/npc_dota_ward_buff_building_damage_png.vtex",
        upgrades: [
            {
                title: "Вард Урон по Постройкам (Ур. 2)",
                description: "Увеличивает урон по постройкам на 16%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            },
            {
                title: "Вард Урон по Постройкам (Ур. 3)",
                description: "Увеличивает урон по постройкам на 24%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            }
        ]
    },
    npc_dota_ward_buff_extra_health: {
        real_unit_name:"npc_dota_ward_buff_extra_health",
        title: "Вард Доп. Здоровье",
        description: "Увеличивает макс здоровье на 8%",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1000,
        cost_wood: 300,
        cost_lotus: 5,
        cost_bounty: 3,
        layout: { tab: 2, row: 0, col: 2 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon: "s2r://panorama/images/npc_dota_ward_buff_extra_health_png.vtex",
        upgrades: [
            {
                title: "Вард Доп. Здоровье (Ур. 2)",
                description: "Увеличивает макс здоровье на 16%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            },
            {
                title: "Вард Доп. Здоровье (Ур. 3)",
                description: "Увеличивает макс здоровье на 24%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            }
        ]
    },
    npc_dota_ward_buff_ms: {
        real_unit_name:"npc_dota_ward_buff_ms",
        title: "Вард Скорость Передвижения",
        description: "Увеличивает макс здоровье на 8%",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1000,
        cost_wood: 300,
        cost_lotus: 5,
        cost_bounty: 3,
        layout: { tab: 2, row: 0, col: 3 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon: "s2r://panorama/images/npc_dota_ward_buff_ms_png.vtex",
        upgrades: [
            {
                title: "Вард Скорость Передвижения (Ур. 2)",
                description: "Увеличивает макс здоровье на 16%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            },
            {
                title: "Вард Скорость Передвижения (Ур. 3)",
                description: "Увеличивает макс здоровье на 24%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            }
        ]
    },
    npc_dota_ward_buff_m_res: {
        real_unit_name:"npc_dota_ward_buff_m_res",
        title: "Вард Маг. Сопротивление",
        description: "Увеличивает маг резист всех союзников на карте на 20",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1000,
        cost_wood: 300,
        cost_lotus: 5,
        cost_bounty: 3,
        layout: { tab: 2, row: 0, col: 4 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon: "s2r://panorama/images/npc_dota_ward_buff_m_res_png.vtex",
        upgrades: [
            {
                title: "Вард Маг. Сопротивление (Ур. 2)",
                description: "Увеличивает маг резист всех союзников на карте на 30",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            },
            {
                title: "Вард Маг. Сопротивление (Ур. 3)",
                description: "Увеличивает маг резист всех союзников на карте на 40",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            }
        ]
    },
    npc_dota_ward_buff_armor: {
        real_unit_name:"npc_dota_ward_buff_armor",
        title: "Вард Броня",
        description: "Увеличивает броню всех союзников на карте на 15",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1000,
        cost_wood: 300,
        cost_lotus: 5,
        cost_bounty: 3,
        layout: { tab: 2, row: 0, col: 5 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon: "s2r://panorama/images/npc_dota_ward_buff_armor_png.vtex",
        upgrades: [
            {
                title: "Вард Броня (Ур. 2)",
                description: "Увеличивает броню всех союзников на карте на 24",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            },
            {
                title: "Вард Броня (Ур. 3)",
                description: "Увеличивает броню всех союзников на карте на 33",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            }
        ]
    },
    npc_dota_ward_buff_respawn: {
        real_unit_name:"npc_dota_ward_buff_respawn",
        title: "Вард Ускоренное Время Возрождения",
        description: "Ускоряет время возраждения всех игроков вашей команды на 15%",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1000,
        cost_wood: 300,
        cost_lotus: 5,
        cost_bounty: 3,
        layout: { tab: 2, row: 0, col: 6 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon: "s2r://panorama/images/npc_dota_ward_buff_respawn_png.vtex",
        upgrades: [
            {
                title: "Вард Ускоренное Время Возрождения (Ур. 2)",
                description: "Ускоряет время возраждения всех игроков вашей команды 20%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            },
            {
                title: "Вард Ускоренное Время Возрождения (Ур. 3)",
                description: "Ускоряет время возраждения всех игроков вашей команды на 25%",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            }
        ]
    },
    npc_dota_ward_buff_cast_aoe: {
        real_unit_name:"npc_dota_ward_buff_cast_aoe",
        title: "Вард aoe заклинаний",
        description: "Увеличивает дальность на 225 и АОЕ всех заклинаний игроков вашей команды на 75.",
        building_can_upgrade: true,
        // radius: 700,
        cost_gold: 1000,
        cost_wood: 300,
        cost_lotus: 5,
        cost_bounty: 3,
        layout: { tab: 2, row: 0, col: 7 },
        building_time: 60,
        is_locked: "0",
        // unlock_condition: "Требования: Башня",
        icon: "s2r://panorama/images/npc_dota_ward_buff_cast_aoe_png.vtex",
        upgrades: [
            {
                title: "Вард aoe заклинаний (Ур. 2)",
                description: "Увеличивает дальность на 350 и АОЕ всех заклинаний игроков вашей команды на 100",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            },
            {
                title: "Вард aoe заклинаний (Ур. 3)",
                description: "Увеличивает дальность 475 и АОЕ всех заклинаний игроков вашей команды на 125",
                // radius: 700,
                cost_gold: 1500,
                cost_lotus: 2,
                building_time: 30,
            }
        ]
    },
    // BuffTower: {
    //     title: "Гильдия магов",
    //     description: "Позволяет применять кратковременные бафы на союзных юнитов.",
    //     // sub_descriptions: "",
    //     is_locked: "1",
    //     unlock_condition: "Условия: Святыня, Лесопилка, Пруд Лотосов",
    //     // radius: 0,
    //     // aoe: 0,
    //     cost_wood: 500,
    //     // cost_stone: 500,
    //     cost_gold: 300,
    //     cost_bounty: 5,
    //     cost_lotus: 10,
    //     layout: { tab: 2, row: 0, col: 0 },
    // }
}

function GetBuildingDefByButtonID(buttonId) {
    return building_deffinotion[buttonId];
}

