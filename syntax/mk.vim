" Vim syntax file
" Language:	mk(1), the build tool of Plan 9, Inferno and InferNode
" Maintainer:	The InferNode project (infernode.io)
" Recipes may be sh or rc, so in them only mk's variables, quoted strings
" and comments are coloured (as Limbo for VS Code's grammar does).

if exists('b:current_syntax')
	finish
endif
let s:cpo_save = &cpo
set cpo&vim

syn keyword	mkTodo		contained TODO FIXME XXX BUG NOTE
syn match	mkComment	"#.*$" contains=mkTodo,@Spell

" variables: $name, ${name}, ${name:A%B=C%D}, mk's own
syn match	mkVariable	"\$\h\w*"
syn match	mkVariable	"\${\h\w*}"
syn match	mkSubstVar	"\${\h\w*:[^}]*}"
syn match	mkSpecial	"\$\(alltarget\|newprereq\|newmember\|nproc\|pid\|prereq\|stem\d\=\|target\|NPROC\|MKFLAGS\|MKARGS\)\>"
syn match	mkSpecial	"\${\(alltarget\|newprereq\|newmember\|nproc\|pid\|prereq\|stem\d\=\|target\|NPROC\|MKFLAGS\|MKARGS\)}"
syn region	mkBackquote	matchgroup=mkBackquoteDelim start="`{" end="}" contains=mkVariable,mkSubstVar,mkSpecial,mkString
syn match	mkPattern	"[%&]"
syn match	mkContinue	"\\$"

" <file, <|command
syn match	mkInclude	"^<|\=.*$" contains=mkVariable,mkSubstVar,mkSpecial

" NAME=value, NAME=attrs=value
syn match	mkAssign	"^\h\w*\ze\s*=" nextgroup=mkAssignOp
syn match	mkAssignOp	contained "\s*=\(\a*=\)\="

" targets:attributes: prerequisites
syn match	mkTarget	"^[^ \t#=<][^=:]*\ze:" contains=mkVariable,mkSubstVar,mkSpecial,mkPattern nextgroup=mkRuleColon
syn match	mkRuleColon	contained ":\(\a\+:\)\=" contains=mkAttr
syn match	mkAttr		contained "\a\+"

" a line that begins with a blank is a recipe's
syn region	mkRecipe	start="^[ \t]" end="$" contains=mkVariable,mkSubstVar,mkSpecial,mkString,mkRecipeComment
syn match	mkString	contained "'[^']*'"
syn match	mkString	contained "\"\(\\.\|[^\"\\]\)*\""
syn match	mkRecipeComment	contained "\(^\|\s\)\zs#.*$"

hi def link mkTodo		Todo
hi def link mkComment		Comment
hi def link mkRecipeComment	Comment
hi def link mkVariable		Identifier
hi def link mkSubstVar		Identifier
hi def link mkSpecial		Special
hi def link mkBackquoteDelim	PreProc
hi def link mkPattern		Operator
hi def link mkContinue		SpecialChar
hi def link mkInclude		Include
hi def link mkAssign		Identifier
hi def link mkAssignOp		Operator
hi def link mkTarget		Function
hi def link mkRuleColon		Delimiter
hi def link mkAttr		StorageClass
hi def link mkString		String

let b:current_syntax = 'mk'
let &cpo = s:cpo_save
unlet s:cpo_save
