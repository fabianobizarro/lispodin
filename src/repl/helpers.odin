package repl

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"

HISTORY_FILE_NAME :: "history.log"
DEBUG_FILE_NAME :: "debug.log"
LOGS_DIR: string

history_file_path :: proc() -> string {
	return(
		filepath.join({LOGS_DIR, HISTORY_FILE_NAME}) or_else panic(
			"Failed to retrieve History file path.",
		) \
	)
}

debug_file_path :: proc() -> string {
	return(
		filepath.join({LOGS_DIR, DEBUG_FILE_NAME}) or_else panic(
			"Failed to retrieve Debug file path.",
		) \
	)
}

print_cursor :: proc() {
	fmt.printf("\x1b[32m%s\x1b[39m ", CURSOR_PREFIX)
}

print_welcome :: proc() {
	fmt.println("LispOdin - Simple Lisp Interpreter \\o/")
}


debug_history :: proc(h: ^BufferHistory) {
	if LOGS_DIR == "" do return

	builder := strings.builder_make()
	defer strings.builder_destroy(&builder)

	path := history_file_path()
	defer delete(path)

	file, err := os.open(path, {.Write, .Append, .Create})
	defer os.close(file)
	if err != nil {

		fmt.eprint("Error when creating the debug file\n")
		fmt.eprintln(os.error_string(err))
		os.exit(1)
	}

	fmt.sbprintln(&builder, "current_pos: ", h.current)
	for record, i in h.buffer_history {
		fmt.sbprintln(&builder, i, " > ", string(record[:]))
	}
	fmt.sbprintln(&builder)
	fmt.sbprintln(&builder)

	os.write_string(file, strings.to_string(builder))
}

debug_file :: proc(buff: ^[dynamic]byte, current_pos: int) {
	if LOGS_DIR == "" do return

	path := debug_file_path()
	defer delete(path)

	builder := strings.builder_make()
	defer strings.builder_destroy(&builder)

	file, err := os.open(path, {.Write, .Append, .Create})
	defer os.close(file)
	if err != nil {
		fmt.eprint("Error when creating the debug file\n")
		fmt.eprintln(err)
		os.exit(1)
	}


	fmt.sbprintln(&builder, "buffer: ", string(buff[:]))
	fmt.sbprintln(&builder, "current_pos: ", current_pos)
	fmt.sbprintln(&builder)

	_, _ = os.write_string(file, strings.to_string(builder))
}

print_line :: proc(buff: ^[dynamic]byte, current_pos: int) {
	fmt.print("\r\x1b[K")
	print_cursor()
	fmt.print(string(buff[:]))

	col := CURSOR_PREFIX_OFFSET + current_pos
	fmt.printf("\x1b[%dG", col + 1)
}
