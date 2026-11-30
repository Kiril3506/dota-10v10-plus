let abilities_definition = {
    throne_abilities: {
        ability_fort_bm: {
            title: "blade_mail",
            description: "Описание способности 1.",
            // cost_wood: 10,
            is_locked: "0",
            hotkey: "Q",
            icon: "s2r://panorama/images/items/blade_mail_spectre_arcana_alt2_png.vtex" 
        },
        ability_fort_telekinesis: {
            title: "ability_fort_telekinesis",
            description: "Описание способности 2.",
            is_locked: "0",
            hotkey: "W",
            icon: "s2r://panorama/images/spellicons/rubick_telekinesis_png.vtex" 
        },
        ability_fort_ray: {
            title: "ability_fort_ray",
            description: "Описание способности 3.",
            // cost_gold: 100,
            is_locked: "0",
            hotkey: "E",
            icon: "s2r://panorama/images/spellicons/phoenix_sun_ray_png.vtex" 
        }
    },
    player_abilities: {
        ability_leader_smoke: {
            title: "Smoke",
            description: "Применяет эффект Smoke of Deceit на всех союзных героев",
            sub_descriptions: [
                "<b>Радиус</b>: 300",
                "<b>Длительность</b>: 45 сек"
            ],
            // cost_wood: 200,
            is_locked: "0",
            hotkey: "D",
            icon: "s2r://panorama/images/spellicons/ancient_rock_golem_weakening_aura_png.vtex" 
        },
        ability_leader_grave: {
            title: "Grave",
            description: "Применяет эффект Shallow Grave на целевого союзного героя, предотвращая его смерть.",
            sub_descriptions: [
                "<b>Длительность</b>: 2 сек"
            ],
            // cost_lotus: 5,
            is_locked: "0",
            hotkey: "F",
            icon: "s2r://panorama/images/spellicons/berserker_troll_break_png.vtex" 
        },
        ability_leader_drag: {
            title: "Grabbing",
            description: "Дает вам возможность перемещать существ, подконтрольных союзным героям.",
            sub_descriptions: [
                "<b>Длительность</b>: 20 сек"
            ],
            // cost_bounty: 2,
            is_locked: "0",
            hotkey: "R",
            icon: "s2r://panorama/images/spellicons/blue_dragonspawn_overseer_devotion_aura_png.vtex" 
        }
    }
}

function GetAbilityDefByID(abilityId) {
    for (let listKey in abilities_definition) {
        if (abilities_definition[listKey][abilityId]) {
            return abilities_definition[listKey][abilityId];
        }
    }
    return null;
}
