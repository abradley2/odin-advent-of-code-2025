package day_02

import "../lib"
import "core:fmt"
import "core:strings"
import "core:testing"

Error :: enum u8 {
	None = 0,
}

@(test)
test_part_one :: proc(t: ^testing.T) {
	input := ``
	expected := "0"
	lib.test_run(t, lib.Solution{name = "Part one", run = part_one, expected = expected}, input)
}

part_one :: proc(output: ^strings.Builder, input: string) -> (err: u8) {
	result: i64

	fmt.sbprintf(output, "%d", result)
	return
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	lib.test_run(t, lib.Solution{name = "Part two", run = part_two, expected = "0"}, "")
}

part_two :: proc(output: ^strings.Builder, input: string) -> (err: u8) {
	result: i64

	fmt.sbprintf(output, "%d", result)
	return
}

main :: proc() {
	input := #load("input.txt", string)
	lib.solution_run(lib.Solution{name = "Part one", run = part_one}, input)
	lib.solution_run(lib.Solution{name = "Part two", run = part_two}, input)
}
