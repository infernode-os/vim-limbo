" Vim indent file
" Language:	Limbo
" Maintainer:	The InferNode project (infernode.io)
" As the Inferno and InferNode trees are written: a block's lines one
" level in, its } at the level of the line that opened it; the arms of
" case, alt and pick (pattern =>) at that level too, and their bodies one
" in; the one statement of an if, for, while or else without braces one
" in, and the line after it back.

if exists('b:did_indent')
	finish
endif
let b:did_indent = 1
setlocal indentexpr=LimboIndent() indentkeys=0{,0},!^F,o,O,e,=>
setlocal nolisp nosmartindent nocindent autoindent
let b:undo_indent = 'setlocal indentexpr< indentkeys< lisp< smartindent< cindent< autoindent<'

if exists('*LimboIndent')
	finish
endif
let s:cpo_save = &cpo
set cpo&vim

" a line without its strings, characters and comment
function! s:code(lnum) abort
	let l:s = getline(a:lnum)
	" each the same length, so that columns stay where they were
	let l:s = substitute(l:s, '"\%([^"\\]\|\\.\)*"', '\=repeat("x", len(submatch(0)))', 'g')
	let l:s = substitute(l:s, '''\%([^''\\]\|\\.\)\+''', '\=repeat("x", len(submatch(0)))', 'g')
	let l:s = substitute(l:s, '`[^`]*`', '\=repeat("x", len(submatch(0)))', 'g')
	return substitute(l:s, '#.*', '', '')
endfunction

function! s:count(s, c) abort
	return len(a:s) - len(substitute(a:s, '\V' . a:c, '', 'g'))
endfunction

" if(...), for(...), while(...), else if(...), else, with nothing after
function! s:dangling(s) abort
	if a:s =~# '^\s*\%(}\s*\)\=else\s*$'
		return 1
	endif
	return a:s =~# '^\s*\%(}\s*\)\=\%(else\s\+\)\=\%(if\|for\|while\)\s*(.*)\s*$'
		\ && s:count(a:s, '(') == s:count(a:s, ')')
endfunction

" the statement from start to end is an if, for, while or else with
" nothing after: its condition may run over lines
function! s:dangles(start, end) abort
	if a:start == a:end
		return s:dangling(s:code(a:start))
	endif
	return s:code(a:start) =~# '^\s*\%(}\s*\)\=\%(else\s\+\)\=\%(if\|for\|while\)\s*('
		\ && s:code(a:end) =~# ')\s*$'
endfunction

function! s:skip() abort
	return synIDattr(synID(line('.'), col('.'), 0), 'name') =~# 'String\|Char\|Comment'
endfunction

" the line holding the { that opens the block around (lnum, col), or 0
function! s:openline(lnum, col) abort
	call cursor(a:lnum, a:col)
	return searchpair('{', '', '}', 'bW', function('s:skip'))
endfunction
function! s:opener(lnum, col) abort
	let l:at = s:openline(a:lnum, a:col)
	return l:at > 0 ? indent(l:at) : -1
endfunction

" Whether the line after p is at the top level, by looking near: p is at
" the margin and leaves no block open (a function's } is), or p is in the
" lines that follow an include.
function! s:attop(p) abort
	let l:s = s:code(a:p)
	if indent(a:p) == 0
		let l:b = substitute(l:s, '^\s*}', '', '')
		return s:count(l:b, '{') <= s:count(l:b, '}') && l:s !~# '^\s*}\s*\h'
	endif
	let l:q = a:p
	while l:q > 0 && l:q > a:p - 100 && getline(l:q) !~# '^\s*$'
		if getline(l:q) =~# '^include\>'
			return 1
		endif
		if getline(l:q) =~# '^\S' && getline(l:q) !~# '^#'
			return 0
		endif
		let l:q -= 1
	endwhile
	return 0
endfunction

" At the top level a file is declarations at the margin, but for what
" follows an include: the module's handle and its imports, one in
"	include "sys.m";
"		sys: Sys;
" up to the next blank line.
function! s:toplevel(lnum, cur) abort
	" (not a module, an adt, a function or a brace: those begin at the margin)
	if a:cur =~# '^\s*\%(include\>\|[{}]\)' || a:cur =~# '(' || a:cur =~# ':\s*\%(module\|adt\)\>'
		return 0
	endif
	let l:p = a:lnum - 1
	while l:p > 0 && getline(l:p) !~# '^\s*$'
		if getline(l:p) =~# '^include\>'
			return shiftwidth()
		endif
		if getline(l:p) =~# '^\S' && getline(l:p) !~# '^#'
			break
		endif
		let l:p -= 1
	endwhile
	return 0
endfunction

" the line a statement carried over lines (by an open parenthesis) began
" on: the line of the ( that the first ) of lnum closing none of its own
" closes, and so on up
function! s:stmtstart(lnum) abort
	if a:lnum <= 0
		return a:lnum
	endif
	let l:s = s:code(a:lnum)
	if s:count(l:s, ')') <= s:count(l:s, '(')
		return a:lnum
	endif
	let l:d = 0
	for l:i in range(len(l:s))
		if l:s[l:i] ==# '('
			let l:d += 1
		elseif l:s[l:i] ==# ')'
			let l:d -= 1
			if l:d < 0
				call cursor(a:lnum, l:i + 1)
				let l:o = searchpair('(', '', ')', 'bW', function('s:skip'))
				return l:o > 0 && l:o < a:lnum ? s:stmtstart(l:o) : a:lnum
			endif
		endif
	endfor
	return a:lnum
endfunction

" the if an else at lnum belongs to: the line above at its indent that
" begins one
function! s:ifof(lnum) abort
	let l:i = indent(a:lnum)
	let l:p = s:prevcode(a:lnum)
	while l:p > 0 && indent(l:p) >= l:i
		if indent(l:p) == l:i && s:code(l:p) =~# '^\s*if\>'
			return l:p
		endif
		let l:p = s:prevcode(l:p)
	endwhile
	return a:lnum
endfunction

" a line ending in a binary operator goes on to the next
let s:binop = '\%(::\|||\|&&\|[-+*/%|^&]\|[^=!<>:]=\|:=\|<-\)\s*$'

" the first line of an expression carried over lines by operators, the
" last of them lnum
function! s:exprstart(lnum) abort
	let l:p = a:lnum
	let l:q = s:prevcode(l:p)
	while l:q > 0 && s:code(l:q) =~# s:binop
		let l:p = l:q
		let l:q = s:prevcode(l:p)
	endwhile
	return l:p
endfunction

" the previous line that holds code (a label does not count)
function! s:prevcode(lnum) abort
	let l:p = prevnonblank(a:lnum - 1)
	while l:p > 0 && s:code(l:p) =~# '^\s*$\|^\s*\h\w*:\s*$'
		let l:p = prevnonblank(l:p - 1)
	endwhile
	return l:p
endfunction

function! LimboIndent() abort
	let l:cur = s:code(v:lnum)
	" a comment carried on under the comment at the end of a line of code
	if getline(v:lnum) =~# '^\s*#' && s:code(v:lnum - 1) =~# '\S' && getline(v:lnum - 1) =~# '\S\s*#'
		return indent(v:lnum)
	endif
	" a label, for break and continue: at the margin
	if l:cur =~# '^\s*\h\w*:\s*$'
		return 0
	endif
	" } where its block was opened; the arms of case, alt and pick too
	" and exception (not the a => b of an array's initializer)
	" and a comment just before an arm
	let l:arm = l:cur =~# '=>' || l:cur =~# '\<or\s*$'
	if !l:arm && getline(v:lnum) =~# '^\s*#'
		let l:n = nextnonblank(v:lnum + 1)
		while l:n > 0 && getline(l:n) =~# '^\s*#'
			let l:n = nextnonblank(l:n + 1)
		endwhile
		let l:arm = l:n > 0 && (s:code(l:n) =~# '=>' || s:code(l:n) =~# '\<or\s*$')
	endif
	if l:cur =~# '^\s*}' || l:arm
		let l:o = s:openline(v:lnum, 1)
		if l:o > 0 && (l:cur =~# '^\s*}' || s:code(l:o) =~# '\<\%(case\|alt\|pick\|exception\)\>')
			return indent(s:stmtstart(l:o))
		endif
	endif
	" a ) that begins a line: where what it closes began
	if l:cur =~# '^\s*)'
		call cursor(v:lnum, match(getline(v:lnum), ')') + 1)
		let l:o = searchpair('(', '', ')', 'bW', function('s:skip'))
		if l:o > 0
			return indent(s:stmtstart(l:o))
		endif
	endif
	let l:p = s:prevcode(v:lnum)
	if l:p == 0
		return 0
	endif
	if s:attop(l:p)
		" a comment there stays where it was put
		if l:cur =~# '^\s*$'
			return indent(v:lnum)
		endif
		let l:prev = s:code(l:p)
		if s:count(l:prev, '(') > s:count(l:prev, ')') || l:prev =~# ':\s*$'
			return indent(l:p) + shiftwidth()
		endif
		" the names of a list declared together (A, B, C: con iota;)
		if l:prev =~# ',\s*$'
			return indent(l:p)
		endif
		return s:toplevel(v:lnum, l:cur)
	endif
	let l:prev = s:code(l:p)
	let l:ind = indent(l:p)
	" a { on a line of its own after an if, for or while: at it (otherwise
	" it is a block of its own, a statement like any other)
	if l:cur =~# '^\s*{' && s:dangles(s:stmtstart(l:p), l:p)
		return indent(s:stmtstart(l:p))
	endif
	" a comment line between: follow the code, not the comment
	let l:body = substitute(l:prev, '^\s*}', '', '')
	let l:open = s:count(l:body, '{') - s:count(l:body, '}')
	let l:paren = s:count(l:prev, '(') - s:count(l:prev, ')')
	if l:open > 0 || l:prev =~# '=>\s*$' || s:dangling(l:prev)
		" (a block opened at the end of a condition carried over lines:
		" from where the condition began)
		let l:ind = indent(s:stmtstart(l:p)) + shiftwidth()
	elseif l:paren > 0
		" a call or condition carried to the next line: one in, or where
		" it was put if that is in at all (lined up with the condition)
		let l:ind = indent(v:lnum) > l:ind ? indent(v:lnum) : l:ind + shiftwidth()
	elseif l:prev =~# s:binop
		" an expression carried over lines by its operator: one in from
		" its first line
		" (or where it was put if that is in at all, lined up)
		let l:b = indent(s:exprstart(l:p))
		return indent(v:lnum) > l:b ? indent(v:lnum) : l:b + shiftwidth()
	elseif l:prev =~# '\<or\s*$'
		" an arm's patterns over lines: a or\n b =>
		let l:ind = indent(l:p)
	else
		" the line before closed a condition or a call carried over lines
		let l:o = s:stmtstart(l:p)
		if l:o < l:p
			let l:end = l:p
			let l:p = l:o
			let l:ind = indent(l:o)
			if s:dangles(l:o, l:end)
				return l:ind + shiftwidth()
			endif
		endif
		" after an expression carried over lines: from its first line
		if l:p > 1 && s:code(s:prevcode(l:p)) =~# s:binop
			let l:p = s:stmtstart(s:exprstart(s:prevcode(l:p)))
			let l:ind = indent(l:p)
		endif
		" after a block's }: from the line that opened it
		if l:prev =~# '^\s*}'
			let l:o = s:openline(l:p, match(getline(l:p), '}') + 1)
			if l:o > 0
				let l:p = s:stmtstart(l:o)
				let l:ind = indent(l:p)
			endif
		endif
		" the statement of an if or else without braces: back out
		" (or of an if inside a for without braces, and so on)
		" else goes back to the nearest if only
		let l:pe = s:prevcode(l:p)
		let l:pp = s:stmtstart(l:pe)
		while l:pp > 0 && s:dangles(l:pp, l:pe) && indent(l:p) > indent(l:pp)
			let l:ind = indent(l:pp)
			if l:cur =~# '^\s*else\>' && s:code(l:pp) =~# '^\s*\%(}\s*\)\=\%(else\s\+\)\=if\>'
				break
			endif
			let l:p = l:pp
			" out of the body of an else: on from its if
			if s:code(l:p) =~# '^\s*else\>'
				let l:p = s:ifof(l:p)
			endif
			let l:pe = s:prevcode(l:p)
			let l:pp = s:stmtstart(l:pe)
		endwhile
	endif
	return l:ind
endfunction

let &cpo = s:cpo_save
unlet s:cpo_save
