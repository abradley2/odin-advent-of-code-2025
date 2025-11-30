package lib

import "core:fmt"
import "core:log"
import "core:mem"
import "core:os"
import "core:strings"
import "core:testing"

test_run :: proc(t: ^testing.T, solution: Solution, input: string) {
	context.logger.options = {.Level, .Short_File_Path, .Line}

	tracking_allocator: mem.Tracking_Allocator
	mem.tracking_allocator_init(&tracking_allocator, context.allocator)

	context.allocator = mem.tracking_allocator(&tracking_allocator)

	defer {
		failed: bool
		if len(tracking_allocator.allocation_map) > 0 {
			failed = true
			log.errorf(
				"=== %v allocations not freed: ===\n",
				len(tracking_allocator.allocation_map),
			)
			for _, entry in tracking_allocator.allocation_map {
				log.errorf("- %v bytes @ %v\n", entry.size, entry.location)
			}
		}
		if len(tracking_allocator.bad_free_array) > 0 {
			failed = true
			log.errorf("=== %v incorrect frees: ===\n", len(tracking_allocator.bad_free_array))
			for entry in tracking_allocator.bad_free_array {
				log.errorf("- %p @ %v\n", entry.memory, entry.location)
			}
		}
		mem.tracking_allocator_destroy(&tracking_allocator)
		testing.expect(t, !failed, "Memory leaks or incorrect frees detected")
	}

	buffer: [1_024]byte
	builder := strings.builder_from_bytes(buffer[:])

	if err, has_err := solution.run(&builder, input).?; has_err {
		log.errorf("Solution returned error: %s", err)
		testing.fail(t)
		return
	}

	expected :=
		solution.expected.? or_else testing.fail_now(t, "No expected value provided for this test")

	actual := strings.to_string(builder)

	if expected != actual {
		log.errorf("Expected %q, got %q", expected, actual)
		testing.fail(t)
		return
	}
}

Solution :: struct {
	name:     string,
	run:      proc(output: ^strings.Builder, input: string) -> (err_type: Maybe(string)),
	expected: Maybe(string),
}

solution_run :: proc(s: Solution, input: string) {
	buffer: [1_024]byte
	builder := strings.builder_from_bytes(buffer[:])

	strings.write_string(&builder, s.name)
	strings.write_string(&builder, ": ")

	err := s.run(&builder, input)

	if err_type, has_error := err.?; has_error {
		fmt.sbprintf(&builder, " (Error: %s)", err_type)
	}

	strings.write_string(&builder, "\n")

	os.write_string(os.stdout, strings.to_string(builder))
	return
}
