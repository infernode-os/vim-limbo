" Vim compiler file
" Compiler:	mk, the build tool of an Inferno or InferNode tree
" :make runs mk install in the file's directory with the tree's native
" tools on PATH and ROOT set, and reads the Limbo compiler's messages.

if exists('current_compiler')
	finish
endif
let current_compiler = 'mk'
if exists(':CompilerSet') != 2
	command -nargs=* CompilerSet setlocal <args>
endif

let s:root = limbo#root()
let s:bin = fnamemodify(limbo#compiler(s:root), ':h')
let s:cmd = 'cd %:p:h && '
if s:root !=# ''
	let s:cmd .= 'ROOT=' . shellescape(s:root) . ' '
endif
if s:bin !=# '.'
	let s:cmd .= 'PATH=' . shellescape(s:bin) . ':$PATH '
endif
let s:cmd .= 'mk install'
execute 'CompilerSet makeprg=' . escape(s:cmd, ' \|"')
execute 'CompilerSet errorformat=' . g:limbo#errorformat
