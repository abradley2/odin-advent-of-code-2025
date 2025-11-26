package day_01

import "../lib"
import "core:fmt"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:text/scanner"

Error :: enum u8 {
	Parser_Expected_Int = 1,
	Parser_Invalid_Int  = 2,
}

parse_input :: proc(
	output: ^strings.Builder,
	s: ^scanner.Scanner,
	values: ^[dynamic]int,
) -> (
	err: Maybe(u8),
) {
	for tok := scanner.scan(s); tok != scanner.EOF; tok = scanner.scan(s) {
		is_negative: bool
		if tok == '-' {
			is_negative = true
			tok = scanner.scan(s)
		}
		if tok == '+' {
			is_negative = false
			tok = scanner.scan(s)
		}
		if tok == scanner.Int {
			parsed_int, ok := strconv.parse_int(scanner.token_text(s), 10)
			if !ok {
				err = u8(Error.Parser_Invalid_Int)
				return
			}
			if is_negative {
				parsed_int = parsed_int * -1
			}
			append(values, parsed_int)

			if scanner.peek(s) == ',' {
				scanner.scan(s)
			}
			continue
		}

		err = u8(Error.Parser_Expected_Int)
		return
	}

	return
}

@(test)
test_part_one :: proc(t: ^testing.T) {
	{
		input := `+1, +1, -2`
		expected := "0"
		lib.test_run(
			t,
			lib.Solution{name = "Part one", run = part_one, expected = expected},
			input,
		)
	}
	{
		input := `-1, -2, -3`
		expected := "-6"
		lib.test_run(
			t,
			lib.Solution{name = "Part one", run = part_one, expected = expected},
			input,
		)
	}
}

part_one :: proc(output: ^strings.Builder, input: string) -> (err: Maybe(u8)) {
	result: int

	values := make([dynamic]int)
	defer delete(values)

	s: scanner.Scanner
	scanner.init(&s, input)
	if err, has_err := parse_input(output, &s, &values).?; has_err {
		fmt.sbprintf(output, "Error at %v", scanner.position(&s))
		return err
	}

	for value in values {
		result += value
	}

	fmt.sbprintf(output, "%d", result)
	return
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	{
		input := `-6, +3, +8, +5, -6`
		expected := "5"
		lib.test_run(
			t,
			lib.Solution{name = "Part two", run = part_two, expected = expected},
			input,
		)
	}

	{
		input := `+7, +7, -2, -7, -4`
		expected := "14"
		lib.test_run(
			t,
			lib.Solution{name = "Part two", run = part_two, expected = expected},
			input,
		)
	}
}

part_two :: proc(output: ^strings.Builder, input: string) -> (err: Maybe(u8)) {
	result: int

	values := make([dynamic]int)
	defer delete(values)

	s: scanner.Scanner
	scanner.init(&s, input)
	if err, has_err := parse_input(output, &s, &values).?; has_err {
		fmt.sbprintf(output, "Error at %v", scanner.position(&s))
		return err
	}

	hm := make(map[int]struct{})
	defer delete(hm)
	outer: for {
		for value in values {
			result += value
			if _, exists := hm[result]; exists {
				break outer
			}
			hm[result] = {}
		}
	}

	fmt.sbprintf(output, "%d", result)
	return
}

main :: proc() {
	input := #load("input.txt", string)
	lib.solution_run(lib.Solution{name = "Part one", run = part_one}, input)
	lib.solution_run(lib.Solution{name = "Part two", run = part_two}, input)
}
