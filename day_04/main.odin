package day_04

import "../lib"
import "core:fmt"
import "core:strings"
import "core:testing"
import "vendor:raylib"

sample_input :: `
..@@.@@@@.
@@@.@.@.@@
@@@@@.@.@@
@.@@@@..@.
@@.@@@@.@@
.@@@@@@@.@
.@.@.@.@@@
@.@@@.@@@@
.@@@@@@@@.
@.@.@@@.@.`

Grid :: struct {
	data:    []rune,
	columns: int,
	rows:    int,
}


@(test)
test_part_one :: proc(t: ^testing.T) {
	expected := "13"
	lib.test_run(
		t,
		lib.Solution{name = "Part one", run = part_one, expected = expected},
		strings.trim(sample_input, "\n"),
	)
}

@(test)
test_coords_to_rune :: proc(t: ^testing.T) {
	grid_data := [4]rune{'@', '.', '.', '@'}
	grid := Grid {
		data    = grid_data[:],
		rows    = 2,
		columns = 2,
	}

	r, _ := coords_to_rune(grid, 0, 0)
	testing.expect(t, r == '@')
	r, _ = coords_to_rune(grid, 1, 0)
	testing.expect(t, r == '.')
	r, _ = coords_to_rune(grid, 0, 1)
	testing.expect(t, r == '.')
	r, _ = coords_to_rune(grid, 1, 1)
	testing.expect(t, r == '@')
}

coords_to_rune :: proc(grid: Grid, x: int, y: int) -> (rune, bool) {
	if x < 0 || y < 0 || x >= grid.columns || y >= grid.rows {
		return 0, false
	}

	idx := (y * grid.columns) + x
	return grid.data[idx], true
}

@(test)
test_idx_to_coords :: proc(t: ^testing.T) {
	grid_data := [4]rune{'@', '@', '@', '@'}

	x, y := idx_to_coords(Grid{data = grid_data[:], columns = 2, rows = 2}, 2)
	testing.expect(t, x == 0)
	testing.expect(t, y == 1)

	x, y = idx_to_coords(Grid{data = grid_data[:], columns = 2, rows = 2}, 3)
	testing.expect(t, x == 1)
	testing.expect(t, y == 1)
}

idx_to_coords :: proc(grid: Grid, idx: int) -> (x: int, y: int) {
	x = idx % grid.columns
	y = idx / grid.columns
	return
}

@(test)
test_collect_neighbors :: proc(t: ^testing.T) {
	grid_data := [8]rune{'.', ',', '@', '@', '@', '@', '@', ','}

	neighbors_len := collect_neighbors(Grid{data = grid_data[:], rows = 2, columns = 4}, 2, 0)

	testing.expect(t, neighbors_len == 3)
}

collect_neighbors :: proc(grid: Grid, x: int, y: int) -> (neighbors_len: int) {
	if r, ok := coords_to_rune(grid, x - 1, y - 1); ok && r == '@' {
		neighbors_len += 1
	}
	if r, ok := coords_to_rune(grid, x, y - 1); ok && r == '@' {
		neighbors_len += 1
	}
	if r, ok := coords_to_rune(grid, x + 1, y - 1); ok && r == '@' {
		neighbors_len += 1
	}
	if r, ok := coords_to_rune(grid, x - 1, y); ok && r == '@' {
		neighbors_len += 1
	}
	if r, ok := coords_to_rune(grid, x + 1, y); ok && r == '@' {
		neighbors_len += 1
	}
	if r, ok := coords_to_rune(grid, x - 1, y + 1); ok && r == '@' {
		neighbors_len += 1
	}
	if r, ok := coords_to_rune(grid, x, y + 1); ok && r == '@' {
		neighbors_len += 1
	}
	if r, ok := coords_to_rune(grid, x + 1, y + 1); ok && r == '@' {
		neighbors_len += 1
	}
	return
}

part_one :: proc(output: ^strings.Builder, input: string) -> (err: Maybe(string)) {
	result: int

	grid_data := make([dynamic]rune, 0, len(input))
	defer delete(grid_data)

	columns := strings.index_rune(input, '\n')
	rows := strings.count(input, "\n") + 1

	for c in strings.trim(input, "\n") {
		if c != '\n' {
			append(&grid_data, c)
		}
	}

	grid := Grid {
		data    = grid_data[:],
		columns = columns,
		rows    = rows,
	}

	for idx in 0 ..< len(grid.data) {
		x, y := idx_to_coords(grid, idx)
		r, ok := coords_to_rune(grid, x, y)
		assert(ok)

		if r == '.' {
			continue
		}
		assert(r == '@')

		neighbors_len := collect_neighbors(grid, x, y)

		if neighbors_len < 4 {
			result += 1
		}
	}

	fmt.sbprintf(output, "%d", result)
	return
}

@(test)
test_part_two :: proc(t: ^testing.T) {
	expected := "43"
	lib.test_run(
		t,
		lib.Solution{name = "Part two", run = part_two, expected = expected},
		strings.trim(sample_input, "\n"),
	)
}


part_two :: proc(output: ^strings.Builder, input: string) -> (err: Maybe(string)) {
	result: int

	grid_data := make([dynamic]rune, 0, len(input))
	defer delete(grid_data)

	columns := strings.index_rune(input, '\n')
	rows := strings.count(input, "\n") + 1

	for c in strings.trim(input, "\n") {
		if c != '\n' {
			append(&grid_data, c)
		}
	}

	grid := Grid {
		data    = grid_data[:],
		columns = columns,
		rows    = rows,
	}


	empty_space: cstring = "."
	filled_space: cstring = "@"

	tile_size: int = 6
	font_size: i32 = 6

	raylib.InitWindow(
		i32(columns * tile_size),
		i32(rows * tile_size),
		"Tony Bradley's Advent of Code 2025 Day 4",
	)
	defer raylib.CloseWindow()

	raylib.SetTargetFPS(24)

	loop_duration: f32 = 16
	current_loop_duration: f32

	idx: int = -1
	work_per_frame: int = 50

	did_move: bool
	raylib_loop: for raylib.WindowShouldClose() == false {
		work_performed: int = 0
		work_loop: for {
			if work_performed > work_per_frame {
				work_performed = 0
				break work_loop
			}

			idx += 1

			if idx == len(grid.data) {
				idx = 0
				if did_move == false {
					break raylib_loop
				}
				did_move = false
			}

			x, y := idx_to_coords(grid, idx)
			r, ok := coords_to_rune(grid, x, y)
			assert(ok)

			if r == '.' {
				continue work_loop
			}
			assert(r == '@')

			neighbors_len := collect_neighbors(grid, x, y)

			if neighbors_len < 4 {
				grid.data[idx] = '.'
				result += 1
				work_performed += 1
				did_move = true
			}
		}


		raylib.BeginDrawing()
		defer raylib.EndDrawing()

		raylib.ClearBackground(raylib.RAYWHITE)

		for y in 0 ..< grid.rows {
			for x in 0 ..< grid.columns {
				r, ok := coords_to_rune(grid, x, y)
				assert(ok)

				if r == '@' {
					raylib.DrawText(
						filled_space,
						i32(x * tile_size),
						i32(y * tile_size),
						font_size,
						raylib.DARKGRAY,
					)
				}

			}
		}
	}


	fmt.sbprintf(output, "%d", result)
	return
}

main :: proc() {
	input := strings.trim(#load("input.txt", string), "\n")
	lib.solution_run(lib.Solution{name = "Part one", run = part_one}, input)
	lib.solution_run(lib.Solution{name = "Part two", run = part_two}, input)
}
