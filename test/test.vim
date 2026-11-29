" test/test.vim - run by test/run.sh
let s:here = expand('<sfile>:p:h')
let s:out = []
let s:fails = 0
function! s:ok(c, what) abort
	call add(s:out, (a:c ? 'PASS: ' : 'FAIL: ') . a:what)
	if !a:c | let s:fails += 1 | endif
endfunction

let s:tmp = tempname()
call mkdir(s:tmp, 'p')
function! s:file(name, lines) abort
	call writefile(a:lines, s:tmp . '/' . a:name)
	execute 'silent edit! ' . fnameescape(s:tmp . '/' . a:name)
	syntax sync fromstart
endfunction
" the highlight group at the first match of pat on line lnum, by link
function! s:grp(lnum, pat) abort
	let l:c = match(getline(a:lnum), a:pat) + 1
	if l:c == 0 | return '(no ' . a:pat . ')' | endif
	" the group the syntax item is linked to: limboString is String
	let l:n = synIDattr(synID(a:lnum, l:c, 1), 'name')
	if l:n ==# '' | return '' | endif
	if exists('*hlget')
		let l:h = hlget(l:n)
		return empty(l:h) || !has_key(l:h[0], 'linksto') ? l:n : l:h[0].linksto
	endif
	let l:to = get(nvim_get_hl(0, {'name': l:n}), 'link', '')
	return l:to ==# '' ? l:n : l:to
endfunction
function! s:hl(lnum, pat, want) abort
	let l:g = s:grp(a:lnum, a:pat)
	call s:ok(l:g ==# a:want, &ft . ' line ' . a:lnum . ' "' . a:pat . '" is ' . a:want . (l:g ==# a:want ? '' : ' (got ' . l:g . ')'))
endfunction

" which file is which
for [s:n, s:l, s:want] in [
		\ ['a.b', ['implement A;'], 'limbo'],
		\ ['a.m', ['A: module', '{', '};'], 'limbo'],
		\ ['o.m', ['#import <Foundation/Foundation.h>', '@interface Foo : NSObject'], 'objc'],
		\ ['profile', ['load std', 'if {~ $#x 0} {x=1}', 'fn f { echo $* }'], 'infernosh'],
		\ ['mkfile', ['<../mkconfig'], 'mk'],
		\ ['mkfile-Linux', ['X=1'], 'mk'],
		\ ['mkconfig', ['ROOT=/'], 'mk'],
		\ ['s', ['#!/dis/sh.dis -n', 'load std'], 'infernosh'],
		\ ['i.sh', ['load std', 'for i in a b {', '	echo $i', '}'], 'infernosh'],
		\ ['p.sh', ['#!/bin/sh', 'for i in a b; do echo $i; done'], 'sh'],
		\ ]
	call s:file(s:n, s:l)
	call s:ok(&ft ==# s:want, s:n . ' is ' . s:want . (&ft ==# s:want ? '' : ' (got ' . &ft . ')'))
endfor

call s:file('h.b', [
	\ 'implement Hello;',
	\ 'include "sys.m";	# the system',
	\ 'Hello: module { init: fn(nil: ref Draw->Context, a: list of string); };',
	\ 'MAX: con 16r1F;',
	\ 'init(nil: ref Draw->Context, a: list of string)',
	\ '{',
	\ '	s := "a\tb\q";',
	\ '	c := ''\n'';',
	\ '	r := 1.5e3 + 2 + .5;',
	\ '	x := `raw',
	\ 'string`;',
	\ '	if(a != nil) spawn f(<-ch, hd a);',
	\ '}'])
call s:hl(1, 'implement', 'Include')
call s:hl(1, 'Hello', 'Type')
call s:hl(2, '"sys', 'String')
call s:hl(2, '# the', 'Comment')
call s:hl(3, 'module', 'Structure')
call s:hl(3, 'fn', 'Keyword')
call s:hl(3, 'ref', 'StorageClass')
call s:hl(3, 'list', 'Type')
call s:hl(3, 'string', 'Type')
call s:hl(4, 'MAX', 'Constant')
call s:hl(4, '16r1F', 'Number')
call s:hl(5, 'init', 'Function')
call s:hl(7, '\\t', 'SpecialChar')
call s:hl(7, '\\q', 'Error')
call s:hl(8, '''', 'Character')
call s:hl(9, '1.5e3', 'Float')
call s:hl(9, '\<2\>', 'Number')
call s:hl(9, '\.5', 'Float')
call s:hl(10, '`', 'String')
call s:hl(11, 'string', 'String')
call s:hl(12, 'if', 'Conditional')
call s:hl(12, 'nil', 'Constant')
call s:hl(12, 'spawn', 'Statement')
call s:hl(12, '<-', 'Operator')
call s:hl(12, 'hd', 'Operator')
call s:ok(&commentstring ==# '# %s', 'limbo commentstring')
call s:ok(&makeprg =~# 'limbo.* -e -w', 'limbo makeprg: ' . &makeprg)

call s:file('t.sh', [
	\ '#!/dis/sh.dis -n',
	\ 'load std',
	\ 'fn greet { echo hello '' it''''s '' $1 }',
	\ 'for i in ${tl $*} {',
	\ '	x = `{cat /dev/user}',
	\ '	if {~ $i -v} {echo $#x >[2] /dev/null}',
	\ '}'])
call s:hl(1, '#!', 'Comment')
call s:hl(2, 'load', 'Statement')
call s:hl(3, 'fn', 'Keyword')
call s:hl(3, '''', 'String')
call s:hl(3, '''''', 'SpecialChar')
call s:hl(3, '\$1', 'Identifier')
call s:hl(4, 'for', 'Repeat')
call s:hl(4, '${', 'PreProc')
call s:hl(5, '\<x\>', 'Identifier')
call s:hl(5, '`{', 'PreProc')
call s:hl(6, 'if', 'Conditional')
call s:hl(6, '\$#x', 'Identifier')
call s:hl(6, '>\[2]', 'Operator')

call s:file('mkfile', [
	\ '<../../mkconfig',
	\ 'TARG=\',
	\ '	a.dis\',
	\ '# a comment',
	\ 'DISBIN=$ROOT/dis',
	\ '%.dis:	%.b',
	\ '	limbo -o $target $stem.b',
	\ '<$ROOT/mkfiles/mkdis'])
call s:hl(1, '<', 'Include')
call s:hl(2, 'TARG', 'Identifier')
call s:hl(4, '#', 'Comment')
call s:hl(5, '$ROOT', 'Identifier')
call s:hl(6, '%', 'Operator')
call s:hl(7, 'limbo', 'mkRecipe')
call s:hl(7, '$target', 'Special')
call s:ok(&makeprg =~# 'mk install', 'mk makeprg: ' . &makeprg)

" the compiler's messages
set efm<
compiler limbo
" :cgetexpr reads the global value; :make the buffer's
let &g:errorformat = &l:errorformat
cgetexpr ['x.b:4: z is not declared', 'w.b:4: warning: local y not referenced', 'bad.m:2: y.b:2: bad is not declared', 'nothing here']
let s:q = getqflist()
call s:ok(len(filter(copy(s:q), 'v:val.valid')) == 3, 'three messages read from the compiler output')
call s:ok(bufname(s:q[0].bufnr) =~# 'x\.b$' && s:q[0].lnum == 4 && s:q[0].text ==# 'z is not declared', 'an error')
call s:ok(s:q[1].type ==# 'w' && s:q[1].text ==# 'local y not referenced', 'a warning')
call s:ok(bufname(s:q[2].bufnr) =~# 'bad\.m$' && s:q[2].lnum == 2, 'an error in an included file')

" indenting: test/indent.b comes through gg=G as it is
execute 'silent edit! ' . fnameescape(s:here . '/indent.b')
let s:before = getline(1, '$')
silent normal! gg=G
let s:after = getline(1, '$')
let s:diff = filter(range(len(s:before)), 's:before[v:val] !=# s:after[v:val]')
call s:ok(empty(s:diff), 'indent.b indented as it is' . (empty(s:diff) ? '' : ': lines ' . join(map(s:diff[:5], 'v:val + 1 . ": " . string(s:after[v:val])'), ', ')))
set nomodified

" every file of a tree
let s:tree = $INFERNODE
if s:tree !=# '' && isdirectory(s:tree . '/module')
	let s:files = split(globpath(s:tree, 'appl/**/*.b'), "\n") + split(globpath(s:tree, 'module/*.m'), "\n")
		\ + split(globpath(s:tree, '**/mkfile'), "\n") + split(globpath(s:tree, 'lib/sh/*'), "\n")
		\ + split(globpath(s:tree, 'appl/**/*.sh'), "\n") + split(globpath(s:tree, 'tests/inferno/*.sh'), "\n")
	let s:open = []
	let s:bad = []
	let s:count = {}
	for s:f in s:files
		if s:f =~# '/\.git/' || !filereadable(s:f) | continue | endif
		let v:errmsg = ''
		execute 'silent! edit! ' . fnameescape(s:f)
		let s:count[&ft] = get(s:count, &ft, 0) + 1
		if &ft !~# '^\(limbo\|mk\|infernosh\)$' | continue | endif
		" Vim's sh.vim, loaded first for a file Vim takes for sh, says this
		" under :silent!; it is not these files'
		if v:errmsg !=# '' && v:errmsg !~# 'ShFoldIfDoFor' | call add(s:bad, s:f . ': ' . v:errmsg) | endif
		syntax sync fromstart
		silent! $put =nr2char(1)
		let s:st = map(synstack(line('$'), 1), 'synIDattr(v:val, "name")')
		if !empty(s:st) | call add(s:open, fnamemodify(s:f, ':.') . ' (' . join(s:st) . ')') | endif
		set nomodified
	endfor
	call s:ok(empty(s:bad), 'no errors loading ' . len(s:files) . ' files: ' . string(s:count) . (empty(s:bad) ? '' : ' ' . join(s:bad[:4], '; ')))
	call s:ok(empty(s:open), 'no file ends in an open region' . (empty(s:open) ? '' : ': ' . len(s:open) . ' do: ' . join(s:open[:9], ', ')))

	" gg=G over every eighth Limbo file of the tree (not yacc's output, nor
	" tables made by programs) changes few lines: the tree's own style
	let s:lines = 0
	let s:changed = 0
	let s:lfiles = filter(copy(s:files), 'v:val =~# "\\.[bm]$" && v:val !~# "/convcs/gen"')
	for s:i in range(0, len(s:lfiles) - 1, 8)
		execute 'silent! edit! ' . fnameescape(s:lfiles[s:i])
		if search('yyexca\|YYLAST', 'nw') | continue | endif
		let s:a = map(getline(1, '$'), 'v:val =~# "^\\s*$" ? "" : v:val')
		silent! normal! gg=G
		let s:b = map(getline(1, '$'), 'v:val =~# "^\\s*$" ? "" : v:val')
		let s:lines += len(s:a)
		let s:changed += len(filter(range(len(s:a)), 's:a[v:val] !=# s:b[v:val]'))
		set nomodified
	endfor
	call s:ok(s:changed * 100 < s:lines * 3, printf('gg=G over the tree changes %d of %d lines (under 3%%)', s:changed, s:lines))

	" :make with the tree's limbo
	let s:lim = limbo#compiler(s:tree)
	if executable(s:lim)
		let $ROOT = s:tree
		call s:file('g.b', ['implement G;', 'include "sys.m";', 'G: module', '{', 'init: fn();', '};', 'init()', '{', 'if(1){', 'x := 1;', '}', '}'])
		call s:ok(findfile('sys.m') =~# 'module/sys\.m$', 'include "sys.m" found in the tree: ' . findfile('sys.m'))
		normal! gg=G
		call s:ok(getline(5, 12) ==# ['	init: fn();', '};', 'init()', '{', '	if(1){', '		x := 1;', '	}', '}'], 'indenting: ' . string(getline(5, 12)))
		for [s:src, s:want] in [['init() { z = 2; }', ' z is not declared'], ['init() { y := 1; }', 'wlocal y not referenced']]
			call s:file('m.b', ['implement M;', 'include "sys.m";', 'M: module { init: fn(); };', s:src])
			silent make
			let s:q = map(filter(getqflist(), 'v:val.valid'), 'v:val.type . (v:val.type ==# "" ? " " : "") . v:val.text')
			call s:ok(s:q ==# [s:want] && getqflist()[0].lnum == 4, ':make with the tree''s limbo: ' . string(s:q))
		endfor
	else
		call add(s:out, 'SKIP: no native limbo in the tree')
	endif
else
	call add(s:out, 'SKIP: INFERNODE not set: the tree not loaded')
endif

call add(s:out, (s:fails ? 'FAIL' : 'ALL PASS') . ' (' . (has('nvim') ? 'nvim' : 'vim') . ')')
call writefile(s:out, s:here . '/result')
qall!
