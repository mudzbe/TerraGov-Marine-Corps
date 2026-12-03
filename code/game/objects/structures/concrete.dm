

/obj/structure/concrete
	name = "uncured concrete frame"
	density = FALSE
	anchored = TRUE
	icon_state = "tile_frame"
	icon = 'icons/obj/structures/concrete_molds.dmi'
	resistance_flags = XENO_DAMAGEABLE
	layer = OBJ_LAYER
	max_integrity = 15
	//Construction vars
	var/concrete_cost = 1
	var/concrete_poured = 0
	var/reinforcement = /obj/item/stack/rods
	var/reinforcement_needed = 0
	var/repair_cost = 1
	var/build_action = CONCRETE_BUILDING1_CONCRETE
	var/half_wet_state = "concrete_half_wet"
	var/poured_state = "concrete_wet"
	var/cured_object = /turf/open/floor/concrete
	//Health vars
	var/curing_health = 15
	var/reinforcement_health = 15
	var/acid_nuetralization_cost = 1 //How much concrete to neutralize acid
	var/interruption_delay = 20 SECONDS //How much additional time does
	//Curing Stage vars
	var/cure_time = 30 SECONDS
	var/cure_timer
	var/paused_time = 0

	//RegisterSignal(src, COMSIG_ATOM_GET_SELF_ACID, PROC_REF(pause_curing))

///This proc starts the curing process for the concrete
/obj/structure/concrete/proc/start_curing()
	if(cure_timer)//if the concrete curetimer has been paused
		cure_time = cure_timer
	cure_timer = addtimer(CALLBACK(src, PROC_REF(finish_curing)), cure_time, TIMER_STOPPABLE)

/obj/structure/concrete/proc/pause_curing()
	if(!timeleft(cure_timer))
		return
	paused_time = timeleft(cure_timer) + interruption_delay
	deltimer(cure_timer)

///This proc finishes the curing process and spawns a cured concrete object
/obj/structure/concrete/proc/finish_curing()
	new cured_object(loc)
	qdel(src)

///Change construction state
/obj/structure/concrete/proc/attempt_construction(action, mob/user, obj/item/item)
	switch(action)
		if(CONCRETE_BUILDING1_CONCRETE)
			if(!istype(item, /obj/item/tool/shovel))
				return
			var/obj/item/tool/shovel/shovel = item

			if(!shovel.has_concrete())
				return

			var/concrete_transfer = min(shovel.dirt_amt, concrete_cost-concrete_poured)

			if(!do_after(user, 1 SECONDS, NONE, src, BUSY_ICON_BUILD))
				return
			if(QDELETED(shovel) || shovel.dirt_amt < concrete_transfer)
				return
			concrete_poured += concrete_transfer
			shovel.remove_material(concrete_transfer)

			playsound(user.loc, SFX_RUSTLE, 30, 1, SHORT_SOUND_RANGE)

			if(concrete_poured == concrete_cost)
				balloon_alert_to_viewers("[name] begins curing after [user.name] shovels concrete into it")
				build_action = CONCRETE_BUILDING1_CURING
				start_curing()
				modify_max_integrity(curing_health)
				icon_state = poured_state

		if(CONCRETE_BUILDING1_REINFORCEMENT)
			var/obj/item/stack/sheet/stack = item
			if(stack.amount < reinforcement_needed)
				return
			to_chat(user, span_notice("Now adding metal support rods..."))
			if(!do_after(user, 4 SECONDS /(user.skills.getRating(SKILL_ENGINEER) + 1), NONE, src, BUSY_ICON_BUILD))
				return
			if(QDELETED(stack) || stack.amount < reinforcement_needed)
				return
			stack.use(reinforcement_needed)
			to_chat(user, span_notice("You added the plating!"))
			build_action = CONCRETE_BUILDING1_CONCRETE

/obj/structure/concrete/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(.)
		return

	if(istype(I, /obj/item/tool/shovel))
		var/obj/item/tool/shovel/shovel = I

		if(!shovel.has_concrete())
			return

		if(get_self_acid())
			shovel.try_remove_acid(acid_nuetralization_cost)

		if(build_action != CONCRETE_BUILDING1_CONCRETE && build_action != CONCRETE_BUILDING1_CURING)
			balloon_alert(user, span_notice("Concrete isn't added at this stage."))
			return

		if(build_action == CONCRETE_BUILDING1_CONCRETE)
			attempt_construction(CONCRETE_BUILDING1_CONCRETE, user, shovel)

	if(istype(I, reinforcement))
		if(build_action < CONCRETE_BUILDING1_REINFORCEMENT)
			balloon_alert(user, span_notice("Reinforcement isn't needed."))
		else if(build_action == CONCRETE_BUILDING1_REINFORCEMENT)
			attempt_construction(CONCRETE_BUILDING1_REINFORCEMENT, user, I)

/obj/structure/concrete/examine(mob/user)
	. = ..()
	if(cure_timer)
		. += "It is curing in the open air, watching it dry is the next best thing to watching paint. You feel excited already!"
		. += "It has [timeleft(cure_timer)/SECONDS] seconds left to dry."
	if(paused_time)
		. += "Acid has interrupted the curing process, reapply more concrete to save the [name]."
	if(build_action == CONCRETE_BUILDING1_CONCRETE)
		. += "[name] has [concrete_poured]/[concrete_cost] of the required concrete poured to progress construction."
	if(build_action == CONCRETE_BUILDING1_REINFORCEMENT)
		. += "[name] needs [reinforcement_needed] metal rods to progress construction."

/obj/structure/concrete/tile_frame
	name = "uncured concrete tile frame"
	desc = "A concrete tile frame under construction."
	icon_state = "tile_frame"
	cured_object = /turf/open/floor/concrete
	cure_time = 30 SECONDS


/obj/structure/concrete/tile_frame/Initialize(mapload)
	. = ..()
	var/static/list/connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(on_loc_entered),
	)
	AddElement(/datum/element/connect_loc, connections)

/obj/structure/concrete/tile_frame/finish_curing()
	RemoveElement(/datum/element/connect_loc)
	. = ..()

///Effects applied to anything that lands in the concrete
/obj/structure/concrete/tile_frame/proc/on_loc_entered(datum/source, atom/movable/crosser)
	SIGNAL_HANDLER
	if(isliving(crosser))
		var/mob/living_target = crosser
		if(living_target.throwing || crosser.buckled)
			return
		if(living_target.pass_flags & PASS_LOW_STRUCTURE)
			return
		if(living_target.lying_angle)
			return
		living_target.next_move_slowdown += (living_target.get_liquid_slowdown()*4)
		return

	if(isvehicle(crosser))
		var/obj/vehicle/vehicle = crosser
		COOLDOWN_INCREMENT(vehicle, cooldown_vehicle_move, CONCRETE_WET_VEHICLE_SLOWDOWN)

/obj/structure/concrete/barricade_frame
	name = "uncured concrete barricade frame"
	icon_state = "cade_frame"
	poured_state = "cade_frame_wet"
	half_wet_state = "cade_frame_half_wet"
	desc = "A hardcrete reinforced barricade under construction, it will be immovable without a power loader. Cannot be wired."
	density = TRUE
	build_action = CONCRETE_BUILDING1_REINFORCEMENT
	reinforcement_needed = 4
	layer = BELOW_OBJ_LAYER
	atom_flags = ON_BORDER
	obj_flags = CAN_BE_HIT | IGNORE_DENSITY | BLOCKS_CONSTRUCTION_DIR
	resistance_flags = XENO_DAMAGEABLE
	allow_pass_flags = PASS_DEFENSIVE_STRUCTURE|PASSABLE|PASS_WALKOVER
	interaction_flags = INTERACT_CHECK_INCAPACITATED
	max_integrity = 80
	barrier_flags = HANDLE_BARRIER_CHANCE
	cured_object = /obj/structure/barricade/concrete/cured
	curing_health = 200
	acid_nuetralization_cost = CONCRETE_BARRICADE_ACID_NEUTRALIZATION_COST
