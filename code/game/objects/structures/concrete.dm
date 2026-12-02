

/obj/structure/concrete
	name = "uncured concrete frame"
	density = FALSE
	anchored = TRUE
	icon_state = "concrete_half_wet"
	icon = 'icons/turf/concrete_tile.dmi'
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
			concrete_poured += concrete_transfer
			shovel.remove_material(concrete_transfer)

			playsound(user.loc, SFX_RUSTLE, 30, 1, SHORT_SOUND_RANGE)
			balloon_alert(user, span_notice("You shovel [concrete_transfer] layers of concrete into the [name]."))
			user.visible_message(span_notice("[user] shovels concrete into the [name]."))

			if(concrete_poured == concrete_cost)
				balloon_alert_to_viewers("[name] begins curing")
				build_action = CONCRETE_BUILDING1_CURING
				start_curing()
				modify_max_integrity(curing_health)

		if(CONCRETE_BUILDING1_REINFORCEMENT)
			var/obj/item/stack/sheet/stack = item
			if(stack.amount < reinforcement_needed)
				return
			to_chat(user, span_notice("Now adding metal support rods..."))
			if(!do_after(user, 4 SECONDS * user.skills.getRating(SKILL_ENGINEER), NONE, src, BUSY_ICON_BUILD))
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
			if(shovel.dirt_amt < repair_cost)
				balloon_alert(user, span_notice("You dont have enough concrete to repair [name]. You need [repair_cost] concrete."))
			else
				shovel.remove_material(repair_cost)
				remove_acid()
				return

		if(build_action != CONCRETE_BUILDING1_CONCRETE && build_action != CONCRETE_BUILDING1_CURING)
			balloon_alert(user, span_notice("Concrete isn't added at this stage."))
			return

		if(build_action == CONCRETE_BUILDING1_CONCRETE)
			attempt_construction(CONCRETE_BUILDING1_CONCRETE)

	if(!istype(I, reinforcement))
		if(build_action < CONCRETE_BUILDING1_REINFORCEMENT)
			balloon_alert(user, span_notice("Reinforcement isn't needed."))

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
	desc = "A concrete tile frame waiting to sprout into a"
	icon = 'icons/turf/concrete_tile.dmi'
	icon_state = "concrete_wet"
	half_wet_state = "concrete_half_wet"
	cured_object = /turf/open/floor/concrete
	cure_time = 30 SECONDS
	var/static/list/default_connections = list(
		COMSIG_ATOM_ENTERED = PROC_REF(atom_entered),
	)

/obj/structure/concrete/tile_frame/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ATOM_ENTERED, PROC_REF(atom_entered), TRUE)

///Effects applied to anything that lands in the concrete
/obj/structure/concrete/tile_frame/proc/atom_entered(datum/source, atom/movable/arrived)
	SIGNAL_HANDLER
	if(!isliving(arrived))
		return
	var/mob/living_target = arrived
	living_target.next_move_slowdown += (living_target.get_liquid_slowdown())

/obj/structure/concrete/barricade_frame
	name = "uncured concrete barricade frame"
	icon = 'icons/obj/structures/concrete_molds.dmi'
	desc = "A hardcrete reinforced barricade, it is immovable without a power loader. Cannot be wired."
	density = TRUE
	layer = BELOW_OBJ_LAYER
	atom_flags = ON_BORDER
	obj_flags = CAN_BE_HIT | IGNORE_DENSITY | BLOCKS_CONSTRUCTION_DIR
	resistance_flags = XENO_DAMAGEABLE
	allow_pass_flags = PASS_DEFENSIVE_STRUCTURE|PASSABLE|PASS_WALKOVER
	interaction_flags = INTERACT_CHECK_INCAPACITATED
	max_integrity = 80
	barrier_flags = HANDLE_BARRIER_CHANCE
	cured_object = /obj/structure/barricade/concrete/cured
