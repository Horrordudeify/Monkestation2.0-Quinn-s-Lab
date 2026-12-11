/obj/item/circuit_component/chem/filter
	display_name = "Chemical Filter"
	desc = "Routes chemicals named in the Filter List to Filtered Chemicals. The list must contain reagent names as strings; all other chemicals go to Unfiltered Chemicals."
	category = "Chemistry"
	energy_usage_per_input = 25

	///this is our chosen chemical
	var/datum/port/input/chemical_input

	var/datum/port/input/filter_list

	///this is where the chemicals get shot out from
	var/datum/port/output/filtered_output
	///this is where the chemicals get shot out from
	var/datum/port/output/junk_output

	circuit_flags = CIRCUIT_FLAG_INPUT_SIGNAL|CIRCUIT_FLAG_OUTPUT_SIGNAL



/obj/item/circuit_component/chem/filter/populate_ports()
	. = ..()
	chemical_input = add_input_port("Chemicals", PORT_TYPE_CHEMICAL_LIST)
	filtered_output = add_output_port("Filtered Chemicals", PORT_TYPE_CHEMICAL_LIST, port_type = /datum/port/output/singular)
	junk_output = add_output_port("Unfiltered Chemicals", PORT_TYPE_CHEMICAL_LIST, port_type = /datum/port/output/singular)
	filter_list = add_input_port("Filter List", PORT_TYPE_LIST(PORT_TYPE_STRING))

/obj/item/circuit_component/chem/filter/input_received(datum/port/input/port, list/return_values)
	var/list/chemical_types_to_filter = list()
	var/list/filter_names = filter_list.value

	if(islist(filter_names))
		for(var/name in filter_names)
			var/reagent_type = GLOB.name2reagent[name]
			if(reagent_type)
				chemical_types_to_filter |= reagent_type

	var/list/inputted_chemicals = chemical_input.value
	var/list/output_reagents = list()
	var/list/rest_reagents = list()
	if(islist(inputted_chemicals))
		for(var/reagent_type in inputted_chemicals)
			if(reagent_type in chemical_types_to_filter)
				output_reagents += reagent_type
				output_reagents[reagent_type] = inputted_chemicals[reagent_type]
			else
				rest_reagents += reagent_type
				rest_reagents[reagent_type] = inputted_chemicals[reagent_type]

	junk_output.set_output(rest_reagents)
	filtered_output.set_output(output_reagents)

/obj/item/circuit_component/chem/filter/after_work_call()
	clear_all_temp_ports()

/obj/item/circuit_component/chem/filter/clear_all_temp_ports()
	chemical_input.value = null
	filtered_output.value = null
	junk_output.value = null
