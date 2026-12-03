

// /obj/structure/concrete
// 	name = "uncured concrete frame"
// 	density = FALSE
// 	anchored = TRUE

// 	resistance_flags = XENO_DAMAGEABLE
// 	layer = OBJ_LAYER
// 	max_integrity = 15
// 	//Construction vars
// 	var/concrete_cost = 1
// 	var/concrete_poured = 0
// 	var/reinforcement = /obj/item/stack/rods
// 	var/reinforcement_needed = 0
// 	var/repair_cost = 1
// 	var/build_action = CONCRETE_BUILDING1_CONCRETE

// /obj/structure/concrete/examine(mob/user)
// 	. = ..()
// 	if(cure_timer)
// 		. += "It is curing in the open air, watching it dry is the next best thing to watching paint. You feel excited already!"
// 		. += "It has [timeleft(cure_timer)/SECONDS] seconds left to dry."
// 	if(paused_time)
// 		. += "Acid has interrupted the curing process, reapply more concrete to save the [name]."
// 	if(build_action == CONCRETE_BUILDING1_CONCRETE)
// 		. += "[name] has [concrete_poured]/[concrete_cost] of the required concrete poured to progress construction."
// 	if(build_action == CONCRETE_BUILDING1_REINFORCEMENT)
// 		. += "[name] needs [reinforcement_needed] metal rods to progress construction."

// /obj/structure/concrete/tile_frame
// 	name = "uncured concrete tile frame"
// 	desc = "A concrete tile frame under construction."
// 	icon_state = "tile_frame"
// 	cured_object = /turf/open/floor/concrete
// 	cure_time = 30 SECONDS


// /obj/structure/concrete/tile_frame/Initialize(mapload)
// 	. = ..()
// 	var/static/list/connections = list(
// 		COMSIG_ATOM_ATTACKBY = PROC_REF(on_loc_entered),
// 	)
// 	AddElement(/datum/element/connect_loc, connections)

// /obj/structure/concrete/tile_frame/finish_curing()
// 	RemoveElement(/datum/element/connect_loc)
// 	. = ..()

// ///Effects applied to anything that lands in the concrete
// /obj/structure/concrete/tile_frame/proc/on_loc_entered(datum/source, atom/movable/crosser)
// 	SIGNAL_HANDLER
// 	if(isliving(crosser))
// 		var/mob/living_target = crosser
// 		if(living_target.throwing || crosser.buckled)
// 			return
// 		if(living_target.pass_flags & PASS_LOW_STRUCTURE)
// 			return
// 		if(living_target.lying_angle)
// 			return
// 		living_target.next_move_slowdown += (living_target.get_liquid_slowdown()*4)
// 		return

// 	if(isvehicle(crosser))
// 		var/obj/vehicle/vehicle = crosser
// 		COOLDOWN_INCREMENT(vehicle, cooldown_vehicle_move, CONCRETE_WET_VEHICLE_SLOWDOWN)

// /obj/structure/concrete/barricade_frame
// 	name = "uncured concrete barricade frame"
// 	icon_state = "cade_frame"
// 	poured_state = "cade_frame_wet"
// 	half_wet_state = "cade_frame_half_wet"
// 	cured_object = /obj/structure/barricade/concrete/cured
// 	curing_health = 200
// 	acid_nuetralization_cost = CONCRETE_BARRICADE_ACID_NEUTRALIZATION_COST
// 	build_action = CONCRETE_BUILDING1_REINFORCEMENT

// 	desc = "A hardcrete reinforced barricade under construction, it will be immovable without a power loader. Cannot be wired."
// 	density = TRUE

// 	reinforcement_needed = 4
// 	layer = BELOW_OBJ_LAYER
// 	atom_flags = ON_BORDER
// 	obj_flags = CAN_BE_HIT | IGNORE_DENSITY | BLOCKS_CONSTRUCTION_DIR
// 	resistance_flags = XENO_DAMAGEABLE
// 	allow_pass_flags = PASS_DEFENSIVE_STRUCTURE|PASSABLE|PASS_WALKOVER
// 	interaction_flags = INTERACT_CHECK_INCAPACITATED
// 	max_integrity = 80
// 	barrier_flags = HANDLE_BARRIER_CHANCE
