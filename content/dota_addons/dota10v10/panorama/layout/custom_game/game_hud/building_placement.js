
// ---------------------------------------------------------
// Building Placement & Vector Logic
// ---------------------------------------------------------

const TRANSPORT_PARTICLE = "particles/tests/build_testtarget.vpcf";
let build_particle = undefined;
let build_check_particle = undefined;
let all_buildings_particles = [];
let current_building_target = null;
let last_closest_building = undefined;
let active_building_id = null;
let last_build_position = [0,0,0];
let is_valid_placement = true;
let building_cancelled = false;

let building_aoe = 0
let building_radius = 0
let conf = null
let model_index = 0

const icon_to_model = {
    ["s2r://panorama/images/healer_png.vtex"] : 0,
    ["s2r://panorama/images/npc_dota_building_courriers_upgrade_png.vtex"] : 1,
    ["s2r://panorama/images/npc_dota_building_healer_dire_png.vtex"] : 3,
    ["s2r://panorama/images/npc_dota_building_healer_radiant_png.vtex"] : 28,
    ["s2r://panorama/images/npc_dota_building_mango_png.vtex"] : 22,
    ["s2r://panorama/images/npc_dota_gold_bag_dropper_png.vtex"] : 5,
    ["s2r://panorama/images/npc_dota_healer_custom_png.vtex"] : 17,
    ["s2r://panorama/images/npc_dota_lotus_pool_custom_old_png.vtex"] : 13,
    ["s2r://panorama/images/npc_dota_rax_mele_shield_dire_png.vtex"] : 15,
    ["s2r://panorama/images/npc_dota_rax_mele_shield_radiant_png.vtex"] : 27,
    ["s2r://panorama/images/npc_dota_rax_range_damage_dire_png.vtex"] : 16,
    ["s2r://panorama/images/npc_dota_rax_range_damage_radiant_png.vtex"] : 26,
    ["s2r://panorama/images/npc_dota_rune_spawner_dire_png.vtex"] : 12,
    ["s2r://panorama/images/npc_dota_rune_spawner_radiant_png.vtex"] : 29,
    ["s2r://panorama/images/npc_dota_tower_basic_dire_png.vtex"] : 19,
    ["s2r://panorama/images/npc_dota_tower_basic_radiant_png.vtex"] : 25,
    ["s2r://panorama/images/npc_dota_tower_double_dire_png.vtex"] : 20,
    ["s2r://panorama/images/npc_dota_tower_double_radiant_png.vtex"] : 24,
    ["s2r://panorama/images/npc_dota_tower_splash_dire_png.vtex"] : 18,
    ["s2r://panorama/images/npc_dota_tower_splash_radiant_png.vtex"] : 23,

    ["s2r://panorama/images/npc_dota_ward_buff_armor_png.vtex"] : 10,
    ["s2r://panorama/images/npc_dota_ward_buff_building_damage_png.vtex"] : 6,
    ["s2r://panorama/images/npc_dota_ward_buff_cast_aoe_png.vtex"] : 30,
    ["s2r://panorama/images/npc_dota_ward_buff_cd_png.vtex"] : 3,
    ["s2r://panorama/images/npc_dota_ward_buff_extra_health_png.vtex"] : 7,
    ["s2r://panorama/images/npc_dota_ward_buff_ms_png.vtex"] : 8,
    ["s2r://panorama/images/npc_dota_ward_buff_m_res_png.vtex"] : 9 ,
    ["s2r://panorama/images/npc_dota_ward_buff_respawn_png.vtex"] : 11,
    ["s2r://panorama/images/npc_dota_wisdom_shrine_png.vtex"] : 21,
    ["s2r://panorama/images/npc_sawmill_png.vtex"] : 4,
}
// Exclusion lists for building placement
// Buildings that ignore minimum radius requirement (can be placed closer to anchor)
const IGNORE_MIN_RADIUS_BUILDINGS = [
    // "npc_dota_building_example",
];

// Buildings that are not considered when calculating collision with other buildings
const EXCLUDED_FROM_COLLISION_CHECK = [
    "", 
];

// Minimum distance between buildings (collision radius)
const BUILDING_COLLISION_RADIUS = 900;

const Vector = {};
Vector.len = (vec_array) => {
    return Math.sqrt(vec_array[0] * vec_array[0] + vec_array[1] * vec_array[1] + vec_array[2] * vec_array[2]);
};
Vector.len2D = (vec) => {
    return Math.sqrt(vec[0] * vec[0] + vec[1] * vec[1]);
};
Vector.norm2D = (vec) => {
    const mag = Math.sqrt(vec[0] * vec[0] + vec[1] * vec[1]);
    if (mag === 0) return [1, 0, 0];
    return [vec[0] / mag, vec[1] / mag, 0];
};
Vector.add = (vec_1, vec_2) => {
    return [vec_1[0] + vec_2[0], vec_1[1] + vec_2[1], vec_1[2] + vec_2[2]];
};
Vector.sub = (vec_1, vec_2) => {
    return [vec_1[0] - vec_2[0], vec_1[1] - vec_2[1], vec_1[2] - vec_2[2]];
};
Vector.mult = (vec, mult) => {
    return [vec[0] * mult, vec[1] * mult, vec[2] * mult];
};

function GetAllTeamBuildings(excludeCollisionCheck = false) {
    let buildings = [];
    let all_entities = Entities.GetAllEntities();
    let team = Players.GetTeam(Game.GetLocalPlayerID());

    for (const entity of all_entities) {
        if (Entities.GetTeamNumber(entity) == team && Entities.IsBuilding(entity) && Entities.GetClassNameAsCStr(entity) != "npc_dota_thinker") {
            let unit_name = Entities.GetUnitName(entity);
            if (unit_name != "") {
                // Skip special entities that are not real buildings or shouldn't be anchors
                if (EXCLUDED_FROM_COLLISION_CHECK.includes(unit_name)) {
                    continue;
                }
                
                let building_location = Entities.GetAbsOrigin(entity);
                if (Vector.len(building_location) > 1) {
                    buildings.push({
                        entity: entity,
                        name: unit_name,
                        position: building_location
                    });
                }
            }
        }
    }
    return buildings;
}

function FindClosestBuildingLocation(world_position) {
	if (world_position === null) { return null };
	let buildings = GetAllTeamBuildings(false);
	let min_distance = Infinity;
    let closest_tp_target = null;

	for (const building of buildings) {
        let current_distance = Vector.len2D(Vector.sub(world_position, building.position));
        if (current_distance < min_distance) {
            min_distance = current_distance;
            closest_tp_target = building.entity;
        }
	}

	return closest_tp_target;
}

// Check if position has any collision with other buildings
function CheckPlacementValid(position, anchorBuilding, collisionRadius) {
    let screenX = Game.WorldToScreenX(position[0], position[1], position[2]);
    let screenY = Game.WorldToScreenY(position[0], position[1], position[2]);
    let postion_new = Game.ScreenXYToWorld(screenX, screenY);
    if (build_particle) {
        Particles.SetParticleControl(build_particle, 7, postion_new);
    }
    print(postion_new[2])
    if (postion_new[2] > 300 || postion_new[2] < -300) return false; // Prevent building on cliffs with high ground advantage
    let buildings = GetAllTeamBuildings(true);

    for (const building of buildings) {
        let isFountain = Entities.GetUnitName(building.entity) === "dota_fountain";
        let dist = Vector.len2D(Vector.sub(position, building.position));
        
        if (isFountain && dist < 1400) return false;

        if (building.entity === anchorBuilding) continue;
        if (dist < collisionRadius) return false;
    }
    return true;
}

function GetEndPoint(world_position) {
    let end_point = [0, 0, 0];
    if (world_position === null) { return end_point };

    let closest_tp_target = FindClosestBuildingLocation(world_position);
    last_closest_building = closest_tp_target;
    
    if (!closest_tp_target) return world_position;

    let building_location = Entities.GetAbsOrigin(closest_tp_target);
    let min_radius = 900;
    let max_radius = 1200;

    if (Entities.GetUnitName(closest_tp_target) === "dota_fountain") {
        min_radius = 1400;
        max_radius = 2500;
    }
    if (Entities.GetUnitName(closest_tp_target) === "npc_dota_watch_tower") {
        min_radius = 400;
        max_radius = 1200;
    }
    if (Entities.IsTower(closest_tp_target)) {
        min_radius = 900;
        max_radius = 2200;
    }
    const delta = Vector.sub(world_position, building_location);
    const distance = Vector.len2D(delta);

    // Check if current building should ignore min radius
    let current_building_name = conf ? (conf.real_unit_name || active_building_id) : null;
    let should_ignore_min_radius = current_building_name && IGNORE_MIN_RADIUS_BUILDINGS.includes(current_building_name);
    let effective_min_radius = should_ignore_min_radius ? 0 : min_radius;

    // Clamp to min/max radius from anchor
    if (distance < 1) {
        const forward = [1, 0, 0];
        end_point = Vector.add(building_location, Vector.mult(forward, effective_min_radius || 50));
    } else if (distance < effective_min_radius) {
        const forward = Vector.norm2D(delta);
        end_point = Vector.add(building_location, Vector.mult(forward, effective_min_radius));
    } else if (distance <= max_radius) {
        end_point = world_position;
    } else {
        const forward = Vector.norm2D(delta);
        end_point = Vector.add(building_location, Vector.mult(forward, max_radius));
    }
    
    // Preserve height from cursor
    // end_point[2] = world_position[2];

    // Check for collisions with other buildings
    let collision_radius = building_radius > 0 ? building_radius : BUILDING_COLLISION_RADIUS;
    is_valid_placement = CheckPlacementValid(end_point, closest_tp_target, collision_radius);

    return end_point;
}

function StartBuildingPlacement(buildingId, icon) {
    let hero = Players.GetPlayerHeroEntityIndex(Game.GetLocalPlayerID());
    let ability = Entities.GetAbilityByName(hero, "ability_point_select");
    model_index = icon_to_model[icon] || 0;
    print(icon, model_index)
    if (ability !== -1) {
        Abilities.ExecuteAbility(ability, hero, false);
    }
    
    // Clear existing building particles if any
    for (const p of all_buildings_particles) {
        Particles.DestroyParticleEffect(p, true);
    }
    all_buildings_particles = [];

    // Create range particles for all friendly buildings
    let buildings = GetAllTeamBuildings(false);
    for (const building of buildings) {
        let radius = BUILDING_COLLISION_RADIUS;
        if (Entities.GetUnitName(building.entity) === "dota_fountain") {
            radius = 1400
        }
        if (Entities.GetUnitName(building.entity) === "npc_dota_watch_tower") {
            radius = 400
        }
        let p = Particles.CreateParticle("particles/ui_mouseactions/range_display_edge.vpcf", ParticleAttachment_t.PATTACH_WORLDORIGIN, -1);
        Particles.SetParticleControl(p, 0, building.position);
        Particles.SetParticleControl(p, 1, [radius, 0, 0]); 
        Particles.SetParticleControl(p, 2, [1, 0, 0]); 
        all_buildings_particles.push(p);
    }

    active_building_id = buildingId;
    conf = GetBuildingDefByButtonID(buildingId)
    building_aoe = conf.aoe || 0
    building_radius = conf.radius || 0
    $.Schedule(0.03, UpdateBuildingParticle);
}

function UpdateBuildingParticle() {
    if (GameUI.GetClickBehaviors() !== CLICK_BEHAVIORS.DOTA_CLICK_BEHAVIOR_CAST) {
        EndBuildingPlacement();
        return;
    }

    const cursor = GameUI.GetCursorPosition();
	const world_position = GameUI.GetScreenWorldPosition(cursor);
    
    if (world_position) {
        let constrained_pos = GetEndPoint(world_position);
        last_build_position = constrained_pos;

        if (!build_particle) {
            build_particle = Particles.CreateParticle(TRANSPORT_PARTICLE, ParticleAttachment_t.PATTACH_WORLDORIGIN, -1);
            Particles.SetParticleControl(build_particle, 1, [building_radius, 0, 0]); 
            Particles.SetParticleControl(build_particle, 3, [building_aoe, 0, 0]); 
            Particles.SetParticleControl(build_particle, 16, [model_index, 1, 0]); 
            Particles.SetParticleAlwaysSimulate(build_particle);
        }
        
        // Particles.SetParticleControl(build_particle, 7, constrained_pos);
        
        // Set color based on placement validity (CP15: RGB)
        if (is_valid_placement) {
            Particles.SetParticleControl(build_particle, 15, [255, 1, 255]); // Green - valid
        } else {
            Particles.SetParticleControl(build_particle, 15, [1, 255, 255]); // Red - invalid
        }

        if (last_closest_building) {
            if (current_building_target !== last_closest_building) {
                if (build_check_particle) {
                    Particles.DestroyParticleEffect(build_check_particle, true);
                    build_check_particle = undefined;
                }
                let radius = 1200;
                if (Entities.GetUnitName(last_closest_building) === "dota_fountain") {
                    radius = 2500;
                }
                if (Entities.GetUnitName(last_closest_building) === "npc_dota_watch_tower") {
                    radius = 1200;
                }
                if (Entities.IsTower(last_closest_building)) {
                    radius = 2200;
                }
                current_building_target = last_closest_building;
                
                build_check_particle = Particles.CreateParticle("particles/ui_mouseactions/range_display.vpcf", ParticleAttachment_t.PATTACH_WORLDORIGIN, -1);
                Particles.SetParticleControl(build_check_particle, 0, Entities.GetAbsOrigin(last_closest_building));
                Particles.SetParticleControl(build_check_particle, 1, [radius, 0, 0]); 
                Particles.SetParticleAlwaysSimulate(build_check_particle);
            }
        }
    }

    $.Schedule(0, UpdateBuildingParticle);
}

function EndBuildingPlacement() {
    if (build_particle) {
        Particles.DestroyParticleEffect(build_particle, true);
        build_particle = undefined;
    }
    if (build_check_particle) {
        Particles.DestroyParticleEffect(build_check_particle, true);
        build_check_particle = undefined;
    }
    for (const p of all_buildings_particles) {
        Particles.DestroyParticleEffect(p, true);
    }
    all_buildings_particles = [];
    
    // Don't process building if cancelled (RMB)
    if (building_cancelled) {
        current_building_target = null;
        active_building_id = null;
        is_valid_placement = true;
        building_cancelled = false;
        return;
    }
    
    let resources = GetPlayerResources();
    let cost = {}
    for (const [key, value] of Object.entries(conf)) {
        if (key.startsWith("cost_")) {
            let res_name = key.replace("cost_", "");
            cost[res_name] = value;
        }
    }
    if (active_building_id) {
        if (!is_valid_placement) {
            // Show error message - cannot build here
            GameEvents.SendEventClientSide("dota_hud_error_message", {
                "splitscreenplayer": 0,
                "reason": 80,
                "message": "#dota_hud_error_cant_build_here"
            });
        } else {
            GameEvents.SendCustomGameEventToServer("build_unit_command", {
                building_name: GetBuildingDefByButtonID(active_building_id).real_unit_name || active_building_id,
                location: last_build_position,
                building_target: current_building_target,
                building_cost: cost,
                building_time: conf.building_time || 60,
            });
        }
    }
    current_building_target = null;
    active_building_id = null;
    is_valid_placement = true;
    model_index = 0
}