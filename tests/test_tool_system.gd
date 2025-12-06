extends "res://addons/gut/test.gd"

var ts: ToolSystem
var T 

func before_each():
	ts = ToolSystem.new()
	T = ToolSystem.Tool


func test_initial_state_is_none_and_empty_seed():
	assert_eq(ts.get_selected_tool(), T.NONE, "Initial tool should be NONE")
	assert_eq(ts.get_selected_seed(), "", "Initial selected seed should be empty string")


func test_select_tool_updates_state_and_emits_signal():
	watch_signals(ts)
	ts.select_tool(T.HOE)
	assert_eq(ts.get_selected_tool(), T.HOE, "Tool should be set to HOE")
	assert_signal_emitted(ts, "tool_changed")
	assert_signal_emitted_with_parameters(ts, "tool_changed", [T.HOE])


func test_select_same_tool_does_not_emit_signal():
	ts.select_tool(T.HOE)

	watch_signals(ts)
	ts.select_tool(T.HOE)

	assert_eq(ts.get_selected_tool(), T.HOE)
	assert_signal_not_emitted(ts, "tool_changed")


func test_select_seed_updates_state_and_emits_signal():
	watch_signals(ts)

	ts.select_seed("Tomato")

	assert_eq(ts.get_selected_seed(), "Tomato")
	assert_signal_emitted(ts, "seed_changed")
	assert_signal_emitted_with_parameters(ts, "seed_changed", ["Tomato"])


func test_select_same_seed_does_not_emit_signal():
	ts.select_seed("Tomato")

	watch_signals(ts)
	ts.select_seed("Tomato")

	assert_eq(ts.get_selected_seed(), "Tomato")
	assert_signal_not_emitted(ts, "seed_changed")


func test_select_next_tool_from_none_goes_to_shovel():
	assert_eq(ts.get_selected_tool(), T.NONE)
	ts.select_next_tool()
	assert_eq(ts.get_selected_tool(), T.SHOVEL,
		"From NONE, select_next_tool() should jump to SHOVEL")


func test_select_next_tool_cycles_in_order():
	ts.select_tool(T.HOE)
	ts.select_next_tool()
	assert_eq(ts.get_selected_tool(), T.WATER, "HOE -> WATER")

	ts.select_next_tool()
	assert_eq(ts.get_selected_tool(), T.SHOVEL, "WATER -> SHOVEL")

	ts.select_next_tool()
	assert_eq(ts.get_selected_tool(), T.HOE, "SHOVEL -> HOE (wrap around)")

func test_select_previous_tool_cycles_backward():
	ts.select_tool(T.HOE)
	ts.select_previous_tool()
	assert_eq(ts.get_selected_tool(), T.SHOVEL, "HOE -> SHOVEL (wrap backward)")

	ts.select_previous_tool()
	assert_eq(ts.get_selected_tool(), T.WATER, "SHOVEL -> WATER")

	ts.select_previous_tool()
	assert_eq(ts.get_selected_tool(), T.HOE, "WATER -> HOE")
