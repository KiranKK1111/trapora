extends GutTest
## These numbers decide what every generated level looks like. If they change, every player gets different levels.

const PINNED: Array[int] = [3630687087, 2772974634, 4217930956, 2514442164, 2585062432]


func test_sequence_is_pinned() -> void:
	var random := SeededRandom.new(1)
	var numbers: Array[int] = []
	for index: int in 5:
		numbers.append(random.next())
	assert_eq(numbers, PINNED)


func test_range_includes_both_ends() -> void:
	var random := SeededRandom.new(99)
	var seen: Dictionary[int, bool] = {}
	for index: int in 300:
		seen[random.between(-2, 2)] = true
	var values: Array[int] = seen.keys()
	values.sort()
	assert_eq(values, [-2, -1, 0, 1, 2] as Array[int])


func test_neighbouring_seeds_are_unrelated() -> void:
	var first: Dictionary[int, bool] = {}
	for number: int in 200:
		first[SeededRandom.new(number).next()] = true
	assert_eq(first.size(), 200)
