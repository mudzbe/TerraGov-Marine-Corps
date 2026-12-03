
/datum/component/concrete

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
	var/concrete_cost = 1
	var/concrete_poured = 0
	var/reinforcement = /obj/item/stack/rods
	var/reinforcement_needed = 0
	var/repair_cost = 1
	var/build_action = CONCRETE_BUILDING1_CONCRETE
	var/icon = 'icons/turf/concrete_tile.dmi'
	var/icon_state = "concrete_0"

/datum/component/concrete/RegisterWithParent()
	. = ..()
	RegisterSignal(parent, COMSIG_ATOM_ATTACKBY, PROC_REF(handle_attackby))
	RegisterSignal(parent, COMSIG_ATOM_GET_SELF_ACID, PROC_REF(pause_curing))

/datum/component/concrete/UnregisterFromParent()
	. = ..()
	if(mob_master)
		unassign_mob_master()
	UnregisterSignal(parent, COMSIG_ATOM_ATTACKBY)
	UnregisterSignal(parent, COMSIG_ATOM_GET_SELF_ACID)

///This proc starts the curing process for the concrete
/datum/component/concrete/proc/start_curing()
	cure_timer = addtimer(CALLBACK(src, PROC_REF(finish_curing)), cure_time, TIMER_STOPPABLE)

/datum/component/concrete/proc/pause_curing()
	if(!timeleft(cure_timer))
		return
	cure_time = timeleft(cure_timer) + interruption_delay
	deltimer(cure_timer)

///This proc finishes the curing process and spawns a cured concrete object
/datum/component/concrete/proc/finish_curing()
	return

///Change construction state
/datum/component/concrete/proc/attempt_construction(action, mob/user, obj/item/item)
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
				parent.balloon_alert_to_viewers("[name] begins curing after [user.name] shovels concrete into it")
				build_action = CONCRETE_BUILDING1_CURING
				start_curing()
				parent.modify_max_integrity(curing_health)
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

/datum/component/concrete/proc/handle_attackby(obj/item/I, mob/user, params)\
	if(istype(I, /obj/item/tool/shovel))
		var/obj/item/tool/shovel/shovel = I

		if(!shovel.has_concrete())
			return

		if(parent.get_self_acid())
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

/datum/component/concrete/barricade_frame
	icon_state = "cade_frame"
	poured_state = "cade_frame_wet"
	half_wet_state = "cade_frame_half_wet"
	cured_object = /obj/structure/barricade/concrete/cured
	curing_health = 200
	acid_nuetralization_cost = CONCRETE_BARRICADE_ACID_NEUTRALIZATION_COST
	build_action = CONCRETE_BUILDING1_REINFORCEMENT

/datum/component/concrete/tile/finish_curing()
	parent.icon = 'icons/turf/concrete_tile.dmi'
	parent.icon_state = "concrete_0"
