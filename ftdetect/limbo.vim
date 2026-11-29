" Limbo, the Inferno shell and mk, as an InferNode or Inferno tree is
" written in. From the InferNode project (infernode.io).

" Limbo sources
autocmd BufNewFile,BufRead *.b setfiletype limbo

" .m is Objective-C's, MATLAB's and others' too: Limbo when its text is
" a module interface (Name: module) or a module (implement Name;)
function! s:LimboM() abort
	for l:line in getline(1, 300)
		if l:line =~# '^\s*implement\s\+\h\w*\s*;' || l:line =~# '^\s*\h\w*\s*:\s*module\>'
			set filetype=limbo
			return
		endif
	endfor
endfunction
autocmd BufNewFile,BufRead *.m call s:LimboM()

" mk(1)'s files
autocmd BufNewFile,BufRead mkfile,mkfile-*,mkfile.*,mkconfig,*/mkfiles/mk* setfiletype mk

" The Inferno shell: #!/dis/sh, or a .sh, or a file with no #! line and
" no extension that Vim took for sh or nothing (lib/sh/profile), whose
" text is Inferno's rather than a POSIX shell's
function! s:InfernoSh() abort
	let l:first = getline(1)
	if l:first =~# '^#!'
		if l:first =~# '^#!\s*/dis/sh\(\.dis\)\=\(\s\|$\)'
			set filetype=infernosh
		endif
		return
	endif
	if expand('%:e') !=# 'sh' && !(expand('%:e') ==# '' && &filetype =~# '^\(sh\)\=$')
		return
	endif
	let l:text = join(getline(1, 400), "\n")
	let l:inferno = 3 * s:Count(l:text, '\(^\|\n\)\s*load\s\+std\>')
		\ + s:Count(l:text, '\(^\|[\n;{&|]\)\s*\(if\|while\)\s*{')
		\ + s:Count(l:text, '\(^\|[\n;{&|]\)\s*for\s\+\w\+\s\+in\>[^\n]*{')
		\ + s:Count(l:text, '\(^\|[\n;{&|]\)\s*\(sub\)\=fn\s\+[[:alnum:]_.-]\+\s*{')
		\ + s:Count(l:text, '[<>]\[\d\+\(=\d*\)\=\]')
		\ + s:Count(l:text, '\$#\w')
		\ + s:Count(l:text, '{\s*\~\s')
	let l:posix = 2 * s:Count(l:text, '\(^\|[\n;&| \t]\)\(then\|fi\|done\|esac\|elif\)\>')
		\ + s:Count(l:text, '\$(') + s:Count(l:text, '\[\[') + s:Count(l:text, ';;')
		\ + 2 * s:Count(l:text, '\(^\|\n\)\s*\(function\s\+\)\=[[:alnum:]_-]\+\s*()\s*{')
	if l:inferno > 0 && l:inferno > l:posix
		set filetype=infernosh
	endif
endfunction
function! s:Count(text, pat) abort
	let l:n = 0
	let l:at = match(a:text, a:pat)
	while l:at >= 0
		let l:n += 1
		let l:at = match(a:text, a:pat, l:at + 1)
	endwhile
	return l:n
endfunction
autocmd BufNewFile,BufRead * call s:InfernoSh()
