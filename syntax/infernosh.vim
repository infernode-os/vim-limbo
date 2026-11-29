" Vim syntax file
" Language:	The Inferno shell, sh(1) and sh-std(1) of Inferno and InferNode
" Maintainer:	The InferNode project (infernode.io)
" It is rc-like and not POSIX: 'quotes' doubled to quote one, ${hd list},
" `{command}, >[2=1], fn and subfn, load std. Follows Limbo for VS Code's
" grammar.

if exists('b:current_syntax')
	finish
endif
let s:cpo_save = &cpo
set cpo&vim

syn keyword	infshTodo	contained TODO FIXME XXX BUG NOTE
syn match	infshComment	"#.*$" contains=infshTodo,@Spell

" 'a string', '' in it a quote
syn region	infshString	start=+'+ skip=+''+ end=+'+ contains=infshQuote
syn match	infshQuote	contained "''"
" '' alone, the empty string (the region would take it for a quote in one)
syn match	infshString	"''"

" $name $#name $"name, ${builtin args}, `{cmd} "{cmd} <{cmd} >{cmd}
syn match	infshVariable	"\$[#"]\=[[:alnum:]_*]\+"
syn region	infshSubst	matchgroup=infshSubstDelim start="\${\s*\%([^ \t{}'#;&|^$`\"()<>=]\+\)\=" end="}" contains=TOP
syn region	infshCmdSubst	matchgroup=infshSubstDelim start="[`\"<>]{" end="}" contains=TOP

" blocks, lists
syn region	infshBlock	matchgroup=infshBrace start="@\={" end="}" contains=TOP fold transparent
syn region	infshList	matchgroup=infshParen start="(" end=")" contains=TOP transparent

" sh's builtins and std's; definitions, loops and assignments where a
" command begins (after ; & { | or at a line's start)
syn keyword	infshControl	if while and or no apply getlines rescue raise break continue
syn keyword	infshBuiltin	load unload loaded run builtin whatis exit status pctl flag quote unquote
syn match	infshFnDef	"\%(\%(^\|[;&{|]\)\s*\)\@<=\<\(sub\)\=fn\s\+[^ \t{}'#;&|^$`\"()<>=]\+" contains=infshFnKw
syn keyword	infshFnKw	contained fn subfn
syn match	infshFor	"\%(\%(^\|[;&{|]\)\s*\)\@<=\<for\s\+[^ \t{}'#;&|^$`\"()<>=]\+\s\+in\>" contains=infshForKw
syn keyword	infshForKw	contained for in
syn match	infshAssign	"\%(\%(^\|[;&{|]\)\s*\)\@<=\h[[:alnum:]_*]*\ze\s*:\==\%(=\)\@!"

" redirections and operators
syn match	infshRedir	">>\|<>\|[<>]\[\d\+\(=\d*\)\=\]\||\[\d\+\(=\d\+\)\=\]\|[<>]"
syn match	infshOperator	"[|&^@~]"

hi def link infshTodo		Todo
hi def link infshComment	Comment
hi def link infshString		String
hi def link infshQuote		SpecialChar
hi def link infshVariable	Identifier
hi def link infshSubstDelim	PreProc
hi def link infshBrace		Delimiter
hi def link infshParen		Delimiter
hi def link infshControl	Conditional
hi def link infshBuiltin	Statement
hi def link infshFnDef		Function
hi def link infshFnKw		Keyword
hi def link infshForKw		Repeat
hi def link infshAssign		Identifier
hi def link infshRedir		Operator
hi def link infshOperator	Operator

syn sync minlines=100

let b:current_syntax = 'infernosh'
let &cpo = s:cpo_save
unlet s:cpo_save
