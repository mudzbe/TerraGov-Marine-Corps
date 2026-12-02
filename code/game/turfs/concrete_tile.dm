/turf/open/floor/concrete
	name = "concrete tile"
	desc = "A freshly built concrete tile built by military forces, it speeds up humanoids and vehicles."
	icon = 'icons/turf/concrete_tile.dmi'
	icon_state = "concrete_0"
	var/speedboost = 0.2

/turf/open/floor/concrete/Initialize(mapload)
	. = ..()
	icon_state = pick("concrete_0", "concrete_1", "concrete_2")

	var/static/list/connections = list(
		COMSIG_FIND_FOOTSTEP_SOUND = TYPE_PROC_REF(/atom/movable, footstep_override),
		COMSIG_ATOM_ENTERED = PROC_REF(on_loc_entered),
	)
	AddElement(/datum/element/connect_loc, connections)

/turf/open/floor/concrete/proc/on_loc_entered(datum/source, atom/movable/crosser)
	if(!isxeno(crosser))
		return
	if(crosser.throwing || crosser.buckled)
		return
	if(crosser.pass_flags & PASS_LOW_STRUCTURE)
		return
	//we don't want to slowdown the crosser if there is something on top of the resin
	for(var/obj/object in orange(0, crosser))
		if(!object.density)
			continue
		if(object == crosser)
			continue
		return

	if(isvehicle(crosser))
		var/obj/vehicle/vehicle = crosser
		COOLDOWN_INCREMENT(vehicle, cooldown_vehicle_move, -speedboost)
		return
	if(!ishuman(crosser))
		return
	var/mob/living/carbon/human/beneficiary = crosser
	if(beneficiary.lying_angle)
		return
	beneficiary.next_move_slowdown -= speedboost
	// . = ..()
	// if(isxeno(crosser))
	// 	return
	// if(ishuman(crosser) || )
	// 	crosser.next_move_slowdown -= speedboost

	// if(isvehicle(crosser))

	// var/mob/living/carbon/xenomorph/xeno = crosser
	// xeno.next_move_slowdown += xeno?.xeno_caste?.weeds_speed_mod

/turf/open/floor/concrete/broken_states()
	return icon_state

/turf/open/floor/concrete/burnt_states()
	return icon_state

// ///Slows down non xeno crossers
// /turf/open/floor/concrete/proc/speed_up_crosser(atom/movable/crosser, speed_amount = 1)
// 	if(!isxeno(crosser))
// 		return
// 	if(crosser.throwing || crosser.buckled)
// 		return
// 	if(crosser.pass_flags & PASS_LOW_STRUCTURE)
// 		return
// 	//we don't want to slowdown the crosser if there is something on top of the resin
// 	for(var/obj/object in orange(0, crosser))
// 		if(!object.density)
// 			continue
// 		if(object == crosser)
// 			continue
// 		return

// 	if(isvehicle(crosser))
// 		var/obj/vehicle/vehicle = crosser
// 		COOLDOWN_INCREMENT(vehicle, cooldown_vehicle_move, -speedboost)
// 		return
// 	if(!ishuman(crosser))
// 		return
// 	var/mob/living/carbon/human/beneficiary = crosser
// 	if(beneficiary.lying_angle)
// 		return
// 	beneficiary.next_move_slowdown -= speed_amount

// /obj/alien/weeds/on_loc_entered(datum/source, atom/movable/crosser)
// 	. = ..()
// 	if(!isxeno(crosser))
// 		return
// 	var/mob/living/carbon/xenomorph/xeno = crosser
// 	xeno.next_move_slowdown += xeno?.xeno_caste?.weeds_speed_mod

// /// Destroy the alien effect when the weed it was on is destroyed
// /obj/alien/proc/weed_removed()
// 	SIGNAL_HANDLER
// 	obj_destruction(damage_flag = "melee")

// ///special behavior when atoms enter our loc
// /obj/alien/proc/on_loc_entered(datum/source, atom/movable/crosser)
// 	SIGNAL_HANDLER
// 	return

// ///Slows down non xeno crossers
// /obj/alien/proc/slow_down_crosser(atom/movable/crosser, slow_amount = 1)
// 	if(isxeno(crosser))
// 		return
// 	if(crosser.throwing || crosser.buckled)
// 		return
// 	if(crosser.pass_flags & PASS_LOW_STRUCTURE)
// 		return
// 	//we don't want to slowdown the crosser if there is something on top of the resin
// 	for(var/obj/object in orange(0, crosser))
// 		if(!object.density)
// 			continue
// 		if(object == crosser)
// 			continue
// 		return

// 	if(ismecha(crosser) || istype(crosser, /obj/vehicle/unmanned))
// 		var/obj/vehicle/vehicle = crosser
// 		COOLDOWN_INCREMENT(vehicle, cooldown_vehicle_move, slow_amount)
// 		return
// 	if(!ishuman(crosser))
// 		return
// 	var/mob/living/carbon/human/victim = crosser
// 	if(victim.lying_angle)
// 		return
// 	victim.next_move_slowdown += slow_amount
