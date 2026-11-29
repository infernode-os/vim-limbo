" Vim syntax file
" Language:	Limbo, the programming language of Inferno and InferNode
" Maintainer:	The InferNode project (infernode.io)
" Follows the native compiler's lexer (limbo/lex.c: keywords[], lexnum,
" escchar) and Limbo for VS Code's grammar.

if exists('b:current_syntax')
	finish
endif
let s:cpo_save = &cpo
set cpo&vim

syn keyword	limboTodo	contained TODO FIXME XXX BUG NOTE
syn match	limboComment	"#.*$" contains=limboTodo,@Spell

" strings: "..." with escapes, to the end of the line at most; `raw`,
" across lines; characters
syn match	limboEscape	contained "\\\(u\x\{4}\|U\x\{8}\|['\"\\abfnrtv0]\)"
syn match	limboBadEscape	contained "\\\(u\x\{4}\|U\x\{8}\|['\"\\abfnrtv0]\)\@!."
syn region	limboString	start=+"+ skip=+\\\\\|\\"+ end=+"+ end=+$+ oneline contains=limboEscape,limboBadEscape,@Spell
syn region	limboRawString	start=+`+ end=+`+
syn match	limboChar	"'\(\\u\x\{4}\|\\U\x\{8}\|\\.\|[^\\']\)'" contains=limboEscape,limboBadEscape

" numbers: integer, real, radix (16rFF, 2r1010); where two start at one
" place Vim takes the last defined, so the longer forms come after
syn match	limboNumber	"\<\d\+\>"
syn match	limboFloat	"\<\d\+\.\d*\([eE][-+]\=\d\+\)\="
syn match	limboFloat	"\(\w\)\@<!\.\d\+\([eE][-+]\=\d\+\)\=\>"
syn match	limboFloat	"\<\d\+[eE][-+]\=\d\+\>"
syn match	limboNumber	"\<\d\+[rR][0-9A-Za-z]\+\>"

" the compiler's keywords, by what they do
syn keyword	limboConditional	if else case
syn keyword	limboRepeat	for while do
syn keyword	limboStatement	alt break continue return exit spawn or to
syn keyword	limboException	raise raises exception
syn keyword	limboInclude	include implement import load
syn keyword	limboStructure	adt module pick
syn keyword	limboKeyword	fn con type
syn keyword	limboStorageClass	ref cyclic self dynamic of
syn keyword	limboType	array list chan fixed int big byte real string
syn keyword	limboOperatorWord	hd tl len tagof
syn keyword	limboConstant	nil iota

" names by convention: ALL_CAPS constants, Capitalised modules and adts
syn match	limboTypeName	"\<\u\w*\>"
syn match	limboConstName	"\<\u[A-Z0-9_]\+\>"

" a function's body begins in column 0: name(...) or Adt.name(...)
syn match	limboFuncDef	"^\h\w*\(\.\h\w*\)\=\ze\s*("

" operators Limbo has and C has not
syn match	limboOperator	"<-=\="
syn match	limboOperator	":="
syn match	limboOperator	"=>"
syn match	limboOperator	"::"
syn match	limboOperator	"->"
syn match	limboOperator	"\*\*=\="

hi def link limboTodo		Todo
hi def link limboComment	Comment
hi def link limboEscape		SpecialChar
hi def link limboBadEscape	Error
hi def link limboString		String
hi def link limboRawString	String
hi def link limboChar		Character
hi def link limboNumber		Number
hi def link limboFloat		Float
hi def link limboConditional	Conditional
hi def link limboRepeat		Repeat
hi def link limboStatement	Statement
hi def link limboException	Exception
hi def link limboInclude	Include
hi def link limboStructure	Structure
hi def link limboKeyword	Keyword
hi def link limboStorageClass	StorageClass
hi def link limboType		Type
hi def link limboOperatorWord	Operator
hi def link limboConstant	Constant
hi def link limboConstName	Constant
hi def link limboTypeName	Type
hi def link limboFuncDef	Function
hi def link limboOperator	Operator

syn sync minlines=100

let b:current_syntax = 'limbo'
let &cpo = s:cpo_save
unlet s:cpo_save
