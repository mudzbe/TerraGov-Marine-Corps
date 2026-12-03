/turf/open/floor/concrete
	name = "concrete tile"
	desc = "A freshly built concrete tile built by military forces, it speeds up humanoids and vehicles."
	icon = 'icons/turf/concrete_tile.dmi'
	icon_state = "concrete_0"

/turf/open/floor/concrete/Initialize(mapload)
	. = ..()
	icon_state = pick("concrete_0", "concrete_1", "concrete_2")
	RegisterSignals(src, list(COMSIG_TURF_JUMP_ENDED_HERE, COMSIG_TURF_THROW_ENDED_HERE), PROC_REF(atom_entered))

/turf/open/floor/concrete/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	return atom_entered(src, arrived)

///Effects applied to anything that lands in the concrete
/turf/open/floor/concrete/proc/atom_entered(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	if(isliving(arrived) && !isxeno(arrived))
		var/mob/living_target = arrived
		if(living_target.throwing || arrived.buckled)
			return
		if(living_target.pass_flags & PASS_LOW_STRUCTURE)
			return
		if(living_target.lying_angle)
			return
		living_target.next_move_slowdown -= CONCRETE_HUMANOID_SPEEDBOOST
		return

	if(isvehicle(arrived))
		var/obj/vehicle/vehicle = arrived
		COOLDOWN_INCREMENT(vehicle, cooldown_vehicle_move, -CONCRETE_VEHICLE_SPEEDBOOST)

/turf/open/floor/concrete/broken_states()
	return icon_state

/turf/open/floor/concrete/burnt_states()
	return icon_state
