" Vim filetype plugin
" Language:	Limbo
" Maintainer:	The InferNode project (infernode.io)

if exists('b:did_ftplugin')
	finish
endif
let b:did_ftplugin = 1

setlocal commentstring=#\ %s comments=:#
setlocal formatoptions-=t formatoptions+=croql
setlocal suffixesadd=.b,.m
setlocal include=^\\s*include\\s*\"
" include "x.m" is looked for beside the file, then in the tree's module/
let s:root = limbo#root()
if s:root !=# ''
	execute 'setlocal path^=' . escape(s:root . '/module', ' \|')
endif
setlocal path^=.
compiler limbo

let b:undo_ftplugin = 'setlocal commentstring< comments< formatoptions< suffixesadd< include< path< makeprg< errorformat<'
