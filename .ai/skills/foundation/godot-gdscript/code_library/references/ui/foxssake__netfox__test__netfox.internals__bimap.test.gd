# Source:  https://github.com/foxssake/netfox/blob/cf5189d18e98766022c8c1c5e637a6a30c4c3703/test/netfox.internals/bimap.test.gd
# Repo:    foxssake/netfox (star 1121) | License: MIT | Collected: 2026-10-29
# Commit:  cf5189d18e98
extends VestTest

func get_suite_name() -> String:
	return "BiMap"

func suite():
	test("should return by key", func():
		var bimap := _BiMap.new()
		bimap.put(1, "foo")
		bimap.put(2, "bar")

		expect_equal(bimap.get_by_key(1), "foo")
	)

	test("should return by value", func():
		var bimap := _BiMap.new()
		bimap.put(1, "foo")
		bimap.put(2, "bar")

		expect_equal(bimap.get_by_value("foo"), 1)
	)

	test("should return null on unknown key", func():
		var bimap := _BiMap.new()
		bimap.put(1, "foo")
		bimap.put(2, "bar")

		expect_equal(bimap.get_by_key(3), null)
	)

	test("should return null on unknown value", func():
		var bimap := _BiMap.new()
		bimap.put(1, "foo")
		bimap.put(2, "bar")

		expect_equal(bimap.get_by_value("quix"), null)
	)

	test("should rewrite on known key", func():
		var bimap := _BiMap.new()
		bimap.put(1, "foo")
		bimap.put(2, "bar")

		bimap.put(1, "quix")

		expect_equal(bimap.get_by_key(1), "quix")
		expect_equal(bimap.get_by_value("foo"), null)
	)

	test("should rewrite on known value", func():
		var bimap := _BiMap.new()
		bimap.put(1, "foo")
		bimap.put(2, "bar")

		bimap.put(1, "quix")

		expect_equal(bimap.get_by_value("quix"), 1)
		expect_equal(bimap.get_by_value("foo"), null)
	)
