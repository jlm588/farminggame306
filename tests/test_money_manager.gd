extends "res://addons/gut/test.gd"

var mm 

func before_each():

	mm = MoneyManager
	mm.set_amount(0) 

func test_set_amount_clamps_and_emits_signal():
	watch_signals(mm)

	mm.set_amount(50)
	assert_eq(mm.current(), 50)
	assert_signal_emitted(mm, "money_changed")

	mm.set_amount(-10)
	assert_eq(mm.current(), 0)
	assert_signal_emitted(mm, "money_changed")

func test_add_can_be_positive_or_negative():
	mm.set_amount(10)
	watch_signals(mm)

	mm.add(5)
	assert_eq(mm.current(), 15)
	assert_signal_emitted(mm, "money_changed")

	mm.add(-20)
	assert_eq(mm.current(), 0, "Money should not go below 0")
	assert_signal_emitted(mm, "money_changed")

func test_try_spend_behaviour():
	mm.set_amount(20)
	watch_signals(mm)

	var ok1 : bool = mm.try_spend(5)
	assert_true(ok1)
	assert_eq(mm.current(), 15)
	assert_signal_emitted(mm, "money_changed")

	var ok2 : bool = mm.try_spend(100)
	assert_false(ok2)
	assert_eq(mm.current(), 15, "Money should not change if spend fails")

	var ok3 : bool = mm.try_spend(0)
	assert_true(ok3)
	assert_eq(mm.current(), 15, "Spending zero should not change money")
