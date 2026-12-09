package core

import env "../environment"

RuntimeEnvironment :: env.Environment(Atom)


create_runtime_environment :: proc() -> ^RuntimeEnvironment {
	e := new(RuntimeEnvironment)

	return e
}
