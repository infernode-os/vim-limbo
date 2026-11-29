" What the filetype and compiler files share: the tree a file is in and
" its native compiler.

" The Inferno root: $ROOT if it holds module/sys.m, else the nearest
" directory above the file that does; '' if none.
function! limbo#root() abort
	if exists('g:limbo_root') && filereadable(g:limbo_root . '/module/sys.m')
		return fnamemodify(g:limbo_root, ':p:s?/$??')
	endif
	if $ROOT !=# '' && filereadable($ROOT . '/module/sys.m')
		return fnamemodify($ROOT, ':p:s?/$??')
	endif
	let l:sys = findfile('module/sys.m', expand('%:p:h') . ';')
	return l:sys ==# '' ? '' : fnamemodify(l:sys, ':p:h:h')
endfunction

" The tree's native compiler for this machine (never dis/limbo.dis), else
" limbo on PATH.
function! limbo#compiler(root) abort
	if exists('g:limbo_compiler')
		return g:limbo_compiler
	endif
	if a:root !=# ''
		let l:os = has('win32') ? 'Nt' : (has('mac') || has('macunix')) ? 'MacOSX' : 'Linux'
		let l:m = has('win32') ? 'x86_64' : trim(system('uname -m'))
		let l:arch = get({'x86_64': 'amd64', 'amd64': 'amd64', 'aarch64': 'arm64', 'arm64': 'arm64', 'riscv64': 'riscv64'}, l:m, l:m)
		let l:limbo = a:root . '/' . l:os . '/' . l:arch . '/bin/limbo' . (has('win32') ? '.exe' : '')
		if executable(l:limbo)
			return l:limbo
		endif
	endif
	return 'limbo'
endfunction

" The compiler's messages: file:line: message and file:line: warning:
" message.  An error in an included file is inc.m:3: main.b:2: message,
" where it is and then the include that led there, which stays in the
" message.
let limbo#errorformat = '%f:%l:\ %tarning:\ %m,%f:%l:\ %m,%-G%.%#'
