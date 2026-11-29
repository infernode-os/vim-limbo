" Vim compiler file
" Compiler:	limbo, the native Limbo compiler of an Inferno or InferNode tree
" :make checks the current file, writing nothing where the runtime loads
" from (the compiler's own -e -w, with the tree's module/ to include).

if exists('current_compiler')
	finish
endif
let current_compiler = 'limbo'
if exists(':CompilerSet') != 2
	command -nargs=* CompilerSet setlocal <args>
endif

let s:root = limbo#root()
let s:cmd = shellescape(limbo#compiler(s:root)) . ' -e -w -I%:p:h'
if s:root !=# ''
	let s:cmd .= ' ' . shellescape('-I' . s:root . '/module')
endif
let s:cmd .= ' -o ' . (has('win32') ? 'NUL' : '/dev/null') . ' %'
execute 'CompilerSet makeprg=' . escape(s:cmd, ' \|"')
execute 'CompilerSet errorformat=' . g:limbo#errorformat
