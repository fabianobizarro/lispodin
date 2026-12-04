package main

import "core:debug/trace"
import "core:flags"
import "core:fmt"
import "core:os"
import "core:path/filepath"
import "repl"

@(private)
debug_flag: bool = false

main :: proc() {

	track: trace.Tracking_Allocator
	trace.tracking_allocator_init(&track, context.allocator)
	defer trace.tracking_allocator_destroy(&track)

	context.assertion_failure_proc = trace.assertion_failure_proc

	_main()
}


CliOptions :: struct {
	file:    ^os.File `args:"pos=0, requried" usage: "Input file"`,
	debug:   bool `args:"pos=1" usage: "Enable debuging logs"`,
	log_dir: string `usage: "Debug logs directory"`,
}

_main :: proc() {

	options: CliOptions
	style: flags.Parsing_Style = .Unix

	flags.parse_or_exit(&options, os.args, style)

	defer if options.file != nil {
		os.close(options.file)
	}


	if options.log_dir != "" {
		absolute_path, err := filepath.abs(options.log_dir)
		if err != nil {
			fmt.eprintln("Error when reading the Logs directory path:", os.error_string(err))
			os.exit(1)
		}
		if !os.exists(absolute_path) {
			fmt.eprintln("Folder does not exist.")
			os.exit(1)
		}

		if !os.is_dir(absolute_path) {
			fmt.eprintln("The path must point to an existing directory.")
			os.exit(1)
		}

		repl.LOGS_DIR = absolute_path
	}


	debug_flag = options.debug

	if options.file != nil do run_file(options.file)
	else do run_repl()
}
