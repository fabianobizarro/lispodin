package parser

import "../core"

Token :: core.Token
TokenType :: core.TokenType

Parser :: struct {
	tokens:  []Token,
	current: int,
}


parse :: proc(tokens: []Token) -> (exps: []Expression, errs: []core.Error) {

	p: Parser = {
		current = 0,
		tokens  = tokens,
	}

	errors := make([dynamic]core.Error)
	expressions := make([dynamic]Expression)

	for !is_at_end(&p) {
		exp, err := parse_expression(&p)

		if err == nil do append(&expressions, exp)
		else {
			append(&errors, err)
			sync(&p)
		}

	}

	return expressions[:], errors[:]
}

sync :: proc(p: ^Parser) {

	advance(p)

	for !is_at_end(p) {
		current := peek(p)
		#partial switch current.type {
		case .LEFT_PAREN, .DEF, .PRINT, .LAMBDA, .IF, .BEGIN, .AND, .OR:
			return
		}

		advance(p)
	}
}
