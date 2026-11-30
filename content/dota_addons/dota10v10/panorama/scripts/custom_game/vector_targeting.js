// ----------------------------------------------------------
// Vector Targeting Library (Customized for Birzha / DotaNew)
// ----------------------------------------------------------

const CONSUME_EVENT = true;
const CONTINUE_PROCESSING_EVENT = false;

var vectorTargetParticle;
var vectorTargetUnit;
var vectorStartPosition;
var vectorRange = 800;
var useDual = false;
var currentlyActiveVectorTargetAbility = undefined;
var isDragging = false;

// Specific Julius radius indicator particles
var jullRadiusParticle = undefined;       // Dynamic projected range ring
var jullMaxRadiusParticle = undefined;    // Faint boundary ring for max radius
var jullCustomParticle = undefined;       // particles/birzha_actions/jull_radius.vpcf (Birzha runes & smoke)
var jullLineParticle = undefined;         // Pointer line from center to cursor
var lastJullRadius = 0;

const defaultAbilities = ["pangolier_swashbuckle", "clinkz_burning_army", "dark_seer_wall_of_replica", "void_spirit_aether_remnant", "broodmother_sticky_snare"];
const ignoreAbilities = ["tusk_walrus_kick", "marci_companion_run"];

// Mouse Callback to handle click & drag states
GameUI.SetMouseCallback(function(eventName, arg) {
	// Cancel on right click (arg == 1)
	if (arg === 1 && eventName === "pressed") {
		if (currentlyActiveVectorTargetAbility !== undefined || vectorTargetParticle !== undefined || jullRadiusParticle !== undefined) {
			OnVectorTargetingEnd();
		}
		return CONTINUE_PROCESSING_EVENT;
	}

	// Left click press (arg == 0)
	if (arg === 0 && eventName === "pressed") {
		if (currentlyActiveVectorTargetAbility !== undefined) {
			const cursor = GameUI.GetCursorPosition();
			const worldPosition = GameUI.GetScreenWorldPosition(cursor);
			if (worldPosition != null) {
				vectorStartPosition = worldPosition;
				isDragging = true;
				
				const netTable = CustomNetTables.GetTableValue("vector_targeting", currentlyActiveVectorTargetAbility.toString());
				const startWidth = netTable ? netTable.startWidth : 125;
				const endWidth = netTable ? netTable.endWidth : startWidth;
				const castLength = netTable ? netTable.castLength : 800;
				const dual = netTable ? netTable.dual : false;
				const ignoreArrow = netTable ? netTable.ignoreArrow : false;

				StartVectorParticle(startWidth, endWidth, castLength, dual, ignoreArrow);
			}
		}
	}

	// Left click release (arg == 0)
	if (arg === 0 && eventName === "released") {
		if (isDragging) {
			$.Schedule(0.05, function() {
				const clickBehavior = GameUI.GetClickBehaviors();
				if (clickBehavior !== 9 && clickBehavior !== 3) {
					OnVectorTargetingEnd();
				}
			});
		}
	}

	return CONTINUE_PROCESSING_EVENT;
});

// Listen for class changes on HUD panels
$.RegisterForUnhandledEvent("StyleClassesChanged", CheckAbilityVectorTargeting);

function CheckAbilityVectorTargeting(panel) {
	if (panel == null) return;

	const abilityIndex = GetAbilityFromPanel(panel);
	if (abilityIndex >= 0) {
		const netTable = CustomNetTables.GetTableValue("vector_targeting", abilityIndex.toString());
		if (netTable == undefined) {
			let behavior = Abilities.GetBehavior(abilityIndex);
			if ((behavior & DOTA_ABILITY_BEHAVIOR.DOTA_ABILITY_BEHAVIOR_VECTOR_TARGETING) !== 0) {
				GameEvents.SendCustomGameEventToServer("check_ability", { "abilityIndex": abilityIndex });
			}
		}

		if (panel.BHasClass("is_active")) {
			currentlyActiveVectorTargetAbility = abilityIndex;
			
			// If already in vector drag (e.g. quickcast or click-drag)
			if (GameUI.GetClickBehaviors() === 9) {
				const cursor = GameUI.GetCursorPosition();
				const worldPosition = GameUI.GetScreenWorldPosition(cursor);
				if (worldPosition != null) {
					vectorStartPosition = worldPosition;
					isDragging = true;
					const startWidth = netTable ? netTable.startWidth : 125;
					const endWidth = netTable ? netTable.endWidth : startWidth;
					const castLength = netTable ? netTable.castLength : 800;
					const dual = netTable ? netTable.dual : false;
					const ignoreArrow = netTable ? netTable.ignoreArrow : false;
					StartVectorParticle(startWidth, endWidth, castLength, dual, ignoreArrow);
				}
			} else if (GameUI.GetClickBehaviors() === 3) {
				// Hovering before first click
				isDragging = false;
				const cursor = GameUI.GetCursorPosition();
				const worldPosition = GameUI.GetScreenWorldPosition(cursor);
				if (worldPosition != null) {
					vectorStartPosition = worldPosition;
				}
				StartVectorParticle(100, 100, 500, false, false);
			}
		} else if (abilityIndex === currentlyActiveVectorTargetAbility) {
			OnVectorTargetingEnd();
		}
	}
}

// Find ability or item entity index from panel
function GetAbilityFromPanel(panel) {
	if (panel.paneltype === "DOTAAbilityPanel") {
		const parent = panel.GetParent();
		if (parent != undefined && (parent.id === "abilities" || parent.id === "inventory_list")) {
			const abilityImage = panel.FindChildTraverse("AbilityImage");
			if (abilityImage && abilityImage.abilityname) {
				return abilityImage.contextEntityIndex;
			}
			const itemImage = panel.FindChildTraverse("ItemImage");
			if (itemImage) {
				return itemImage.contextEntityIndex;
			}
		}
	}
	return -1;
}

// Start the vector targeting particle
function StartVectorParticle(fStartWidth, fEndWidth, fCastLength, bDual, bIgnoreArrow) {
	OnVectorTargetingEnd();

	const mainSelected = Players.GetLocalPlayerPortraitUnit();
	vectorTargetUnit = mainSelected;

	const cursor = GameUI.GetCursorPosition();
	const worldPosition = GameUI.GetScreenWorldPosition(cursor);
	if (worldPosition == null) return;

	if (!vectorStartPosition) {
		vectorStartPosition = worldPosition;
	}

	if (!currentlyActiveVectorTargetAbility) return;

	const abilityName = Abilities.GetAbilityName(currentlyActiveVectorTargetAbility);
	if (ignoreAbilities.includes(abilityName)) return;

	// SPECIAL CASE: Julius 1st ability (jull_crive_realy) -> expanding radius indicator!
	if (abilityName === "jull_crive_realy") {
		const min_radius = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "min_radius") || 100;
		const max_radius = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "max_radius") || 500;
		lastJullRadius = min_radius;

		// 1. Dynamic expanding range ring (crisp projected ground circle)
		jullRadiusParticle = Particles.CreateParticle("particles/range_indicator.vpcf", ParticleAttachment_t.PATTACH_CUSTOMORIGIN, mainSelected);
		Particles.SetParticleControl(jullRadiusParticle, 0, vectorStartPosition);
		Particles.SetParticleControl(jullRadiusParticle, 1, [min_radius, 0, 0]);
		Particles.SetParticleControl(jullRadiusParticle, 2, [0, 255, 220]); // Cyan / teal

		// 2. Faint outer boundary ring indicating max radius limit (500)
		jullMaxRadiusParticle = Particles.CreateParticle("particles/range_indicator.vpcf", ParticleAttachment_t.PATTACH_CUSTOMORIGIN, mainSelected);
		Particles.SetParticleControl(jullMaxRadiusParticle, 0, vectorStartPosition);
		Particles.SetParticleControl(jullMaxRadiusParticle, 1, [max_radius, 0, 0]);
		Particles.SetParticleControl(jullMaxRadiusParticle, 2, [70, 130, 255]); // Subtle deep blue

		// 3. Custom Birzha effects particle (sparks, runes, ground smoke)
		jullCustomParticle = Particles.CreateParticle("particles/birzha_actions/jull_radius.vpcf", ParticleAttachment_t.PATTACH_CUSTOMORIGIN, mainSelected);
		Particles.SetParticleControl(jullCustomParticle, 0, vectorStartPosition);
		Particles.SetParticleControl(jullCustomParticle, 1, [min_radius, 0, 0]);
		Particles.SetParticleControl(jullCustomParticle, 2, [min_radius, min_radius, min_radius]);

		// 4. Directional range pointer line from center to drag point
		jullLineParticle = Particles.CreateParticle("particles/ui_mouseactions/custom_range_finder_cone.vpcf", ParticleAttachment_t.PATTACH_CUSTOMORIGIN, mainSelected);
		Particles.SetParticleControl(jullLineParticle, 1, Vector_raiseZ(vectorStartPosition, 20));
		Particles.SetParticleControl(jullLineParticle, 2, Vector_raiseZ(vectorStartPosition, 20));
		Particles.SetParticleControl(jullLineParticle, 3, [35, 35, 0]);
		Particles.SetParticleControl(jullLineParticle, 4, [0, 255, 220]);

		UpdateVectorParticleLoop();
		return;
	}

	// Normal vector abilities (lines / cones)
	let startWidth = fStartWidth || 125;
	let endWidth = fEndWidth || startWidth;
	vectorRange = fCastLength || 800;
	let ignoreArrowWidth = bIgnoreArrow ? 1 : 0;
	useDual = (bDual == 1 || bDual === true);

	if (defaultAbilities.includes(abilityName)) {
		if (abilityName === "void_spirit_aether_remnant") {
			startWidth = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "start_radius");
			endWidth = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "end_radius");
			vectorRange = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "remnant_watch_distance");
			ignoreArrowWidth = 1;
		} else if (abilityName === "dark_seer_wall_of_replica") {
			vectorRange = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "width");
			let multiplier = 1;
			if (Entities.HasScepter(mainSelected)) {
				multiplier = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "scepter_length_multiplier") || 1;
			}
			vectorRange = vectorRange * multiplier;
			useDual = true;
		} else if (abilityName === "broodmother_sticky_snare") {
			useDual = true;
		} else {
			vectorRange = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "range");
		}
	}

	if (useDual) {
		vectorRange = vectorRange / 2;
	}

	let particleName = "particles/ui_mouseactions/custom_range_finder_cone.vpcf";
	if (useDual) {
		particleName = "particles/ui_mouseactions/custom_range_finder_cone_dual.vpcf";
	}

	vectorTargetParticle = Particles.CreateParticle(particleName, ParticleAttachment_t.PATTACH_CUSTOMORIGIN, mainSelected);
	Particles.SetParticleControl(vectorTargetParticle, 1, Vector_raiseZ(vectorStartPosition, 100));
	Particles.SetParticleControl(vectorTargetParticle, 3, [endWidth, startWidth, ignoreArrowWidth]);
	Particles.SetParticleControl(vectorTargetParticle, 4, [0, 255, 0]);

	const unitPosition = Entities.GetAbsOrigin(mainSelected);
	const direction = Vector_normalize(Vector_sub(vectorStartPosition, unitPosition));
	const newPosition = Vector_add(vectorStartPosition, Vector_mult(direction, vectorRange));

	if (!useDual) {
		Particles.SetParticleControl(vectorTargetParticle, 2, newPosition);
	} else {
		Particles.SetParticleControl(vectorTargetParticle, 7, newPosition);
		const secondPosition = Vector_add(vectorStartPosition, Vector_mult(Vector_negate(direction), vectorRange));
		Particles.SetParticleControl(vectorTargetParticle, 8, secondPosition);
	}

	UpdateVectorParticleLoop();
}

// End the particle effect
function OnVectorTargetingEnd() {
	if (vectorTargetParticle !== undefined) {
		Particles.DestroyParticleEffect(vectorTargetParticle, true);
		vectorTargetParticle = undefined;
	}
	if (jullRadiusParticle !== undefined) {
		Particles.DestroyParticleEffect(jullRadiusParticle, true);
		jullRadiusParticle = undefined;
	}
	if (jullMaxRadiusParticle !== undefined) {
		Particles.DestroyParticleEffect(jullMaxRadiusParticle, true);
		jullMaxRadiusParticle = undefined;
	}
	if (jullCustomParticle !== undefined) {
		Particles.DestroyParticleEffect(jullCustomParticle, true);
		jullCustomParticle = undefined;
	}
	if (jullLineParticle !== undefined) {
		Particles.DestroyParticleEffect(jullLineParticle, true);
		jullLineParticle = undefined;
	}
	vectorTargetUnit = undefined;
	currentlyActiveVectorTargetAbility = undefined;
	vectorStartPosition = undefined;
	isDragging = false;
	lastJullRadius = 0;
}

// Update particle effect loop while targeting
function UpdateVectorParticleLoop() {
	const hasAnyParticle = (vectorTargetParticle !== undefined || jullRadiusParticle !== undefined);
	if (hasAnyParticle) {
		const clickBehavior = GameUI.GetClickBehaviors();
		if (clickBehavior !== 3 && clickBehavior !== 9) {
			OnVectorTargetingEnd();
			return;
		}

		const mainSelected = Players.GetLocalPlayerPortraitUnit();
		const cursor = GameUI.GetCursorPosition();
		const worldPosition = GameUI.GetScreenWorldPosition(cursor);

		if (worldPosition == null) {
			$.Schedule(1 / 144, UpdateVectorParticleLoop);
			return;
		}

		if (!currentlyActiveVectorTargetAbility) {
			OnVectorTargetingEnd();
			return;
		}

		const abilityName = Abilities.GetAbilityName(currentlyActiveVectorTargetAbility);

		// Handle Julius radius indicator
		if (abilityName === "jull_crive_realy") {
			const min_radius = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "min_radius") || 100;
			const max_radius = Abilities.GetSpecialValueFor(currentlyActiveVectorTargetAbility, "max_radius") || 500;
			const isCurrentlyDragging = isDragging || (clickBehavior === 9);

			if (!isCurrentlyDragging) {
				// While hovering before click: follow cursor with min radius
				vectorStartPosition = worldPosition;
				if (jullRadiusParticle !== undefined) {
					Particles.SetParticleControl(jullRadiusParticle, 0, worldPosition);
					Particles.SetParticleControl(jullRadiusParticle, 1, [min_radius, 0, 0]);
				}
				if (jullMaxRadiusParticle !== undefined) {
					Particles.SetParticleControl(jullMaxRadiusParticle, 0, worldPosition);
					Particles.SetParticleControl(jullMaxRadiusParticle, 1, [max_radius, 0, 0]);
				}
				if (jullCustomParticle !== undefined) {
					Particles.SetParticleControl(jullCustomParticle, 0, worldPosition);
				}
				if (jullLineParticle !== undefined) {
					Particles.SetParticleControl(jullLineParticle, 1, Vector_raiseZ(worldPosition, 20));
					Particles.SetParticleControl(jullLineParticle, 2, Vector_raiseZ(worldPosition, 20));
				}
			} else {
				// Dragging: center is locked at vectorStartPosition, radius smoothly stretches to cursor distance!
				const dx = worldPosition[0] - vectorStartPosition[0];
				const dy = worldPosition[1] - vectorStartPosition[1];
				const dist = Math.sqrt(dx * dx + dy * dy);
				let radius = dist;
				if (radius < min_radius) radius = min_radius;
				if (radius > max_radius) radius = max_radius;

				// Smooth continuous projected ring scaling
				if (jullRadiusParticle !== undefined) {
					Particles.SetParticleControl(jullRadiusParticle, 0, vectorStartPosition);
					Particles.SetParticleControl(jullRadiusParticle, 1, [radius, 0, 0]);
				}
				if (jullMaxRadiusParticle !== undefined) {
					Particles.SetParticleControl(jullMaxRadiusParticle, 0, vectorStartPosition);
					Particles.SetParticleControl(jullMaxRadiusParticle, 1, [max_radius, 0, 0]);
				}

				// Pointer line from center to cursor
				if (jullLineParticle !== undefined) {
					Particles.SetParticleControl(jullLineParticle, 1, Vector_raiseZ(vectorStartPosition, 20));
					Particles.SetParticleControl(jullLineParticle, 2, Vector_raiseZ(worldPosition, 20));
				}

				// Recreate custom particle at steps of 25 for responsive Birzha particle scaling without flicker
				if (Math.abs(radius - lastJullRadius) >= 25) {
					lastJullRadius = radius;
					if (jullCustomParticle !== undefined) {
						Particles.DestroyParticleEffect(jullCustomParticle, true);
					}
					jullCustomParticle = Particles.CreateParticle("particles/birzha_actions/jull_radius.vpcf", ParticleAttachment_t.PATTACH_CUSTOMORIGIN, mainSelected);
					Particles.SetParticleControl(jullCustomParticle, 0, vectorStartPosition);
					Particles.SetParticleControl(jullCustomParticle, 1, [radius, 0, 0]);
					Particles.SetParticleControl(jullCustomParticle, 2, [radius, radius, radius]);
				}
			}
		} else {
			// Normal vector abilities (cone / line)
			const testVec = Vector_sub(worldPosition, vectorStartPosition);
			if (!(testVec[0] == 0 && testVec[1] == 0 && testVec[2] == 0)) {
				let direction = Vector_normalize(Vector_sub(vectorStartPosition, worldPosition));
				direction = Vector_flatten(Vector_negate(direction));
				const newPosition = Vector_add(vectorStartPosition, Vector_mult(direction, vectorRange));

				if (!useDual) {
					Particles.SetParticleControl(vectorTargetParticle, 2, newPosition);
				} else {
					Particles.SetParticleControl(vectorTargetParticle, 7, newPosition);
					const secondPosition = Vector_add(vectorStartPosition, Vector_mult(Vector_negate(direction), vectorRange));
					Particles.SetParticleControl(vectorTargetParticle, 8, secondPosition);
				}
			}
		}

		if (mainSelected !== vectorTargetUnit && vectorTargetUnit !== undefined) {
			GameUI.SelectUnit(vectorTargetUnit, false);
		}

		$.Schedule(1 / 144, UpdateVectorParticleLoop);
	}
}

// Vector math helper functions
function Vector_normalize(vec) {
	const val = 1 / Math.sqrt(Math.pow(vec[0], 2) + Math.pow(vec[1], 2) + Math.pow(vec[2], 2));
	return [vec[0] * val, vec[1] * val, vec[2] * val];
}

function Vector_mult(vec, mult) {
	return [vec[0] * mult, vec[1] * mult, vec[2] * mult];
}

function Vector_add(vec1, vec2) {
	return [vec1[0] + vec2[0], vec1[1] + vec2[1], vec1[2] + vec2[2]];
}

function Vector_sub(vec1, vec2) {
	return [vec1[0] - vec2[0], vec1[1] - vec2[1], vec1[2] - vec2[2]];
}

function Vector_negate(vec) {
	return [-vec[0], -vec[1], -vec[2]];
}

function Vector_flatten(vec) {
	return [vec[0], vec[1], 0];
}

function Vector_raiseZ(vec, inc) {
	return [vec[0], vec[1], vec[2] + inc];
}
