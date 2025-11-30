package day_06

import "../lib"
import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:text/scanner"

sample_input :: ``

@(test)
test_part_one :: proc(t: ^testing.T) {
	{
		expected := "0"
		lib.test_run(
			t,
			lib.Solution{name = "Part one", run = part_one, expected = expected},
			strings.trim(sample_input, "\n"),
		)
	}
}

part_one :: proc(output: ^strings.Builder, input: string) -> (err: Maybe(string)) {
	result: int

	fmt.sbprintf(output, "%d", result)
	return
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	{
		expected := "0"
		lib.test_run(
			t,
			lib.Solution{name = "Part two", run = part_two, expected = expected},
			strings.trim(sample_input, "\n"),
		)
	}
}

part_two :: proc(output: ^strings.Builder, input: string) -> (err: Maybe(string)) {
	result: int

	fmt.sbprintf(output, "%d", result)
	return
}

main :: proc() {
	input := #load("input.txt", string)
	lib.solution_run(lib.Solution{name = "Part one", run = part_one}, input)
	lib.solution_run(lib.Solution{name = "Part two", run = part_two}, input)
}
