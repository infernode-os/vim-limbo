" Vim filetype plugin
" Language:	mk
" Maintainer:	The InferNode project (infernode.io)

if exists('b:did_ftplugin')
	finish
endif
let b:did_ftplugin = 1
setlocal commentstring=#\ %s comments=:#
setlocal formatoptions-=t formatoptions+=croql
compiler mk
let b:undo_ftplugin = 'setlocal commentstring< comments< formatoptions< makeprg< errorformat<'
