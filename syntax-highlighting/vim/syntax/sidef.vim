" Vim syntax file for Sidef (https://github.com/trizen/sidef)
scriptencoding utf-8
if exists("b:current_syntax") | finish | endif
syn case match
syn sync fromstart

syn match sidefOperator "//=\?\|[-+*/%=<>!&|^~?:÷\\]"

" /regex/ only where a term is expected, closing on the same line
syn match sidefRegex "\%(\%(^\|[=(,\[{!&|?:;~]\)\s*\)\@<=/\%([/*= \t]\)\@!\%(\\.\|[^/\\]\)\+/[a-z]*"

syn keyword sidefKeyword if elsif else unless while until for foreach given when case default loop do return next break continue try catch gather take with orwith goto include import and or not in is
syn keyword sidefDeclare var global local del has const define static
syn keyword sidefDeclare func method class module struct subset enum nextgroup=sidefDefName skipwhite
syn match sidefDefName "\h\w*\%(::\h\w*\)*!\?" contained
syn keyword sidefBuiltin say print read defined die warn eval assert assert_eq assert_ne
syn keyword sidefConstant true false nil null Inf NaN Infi NaNi self ARGV ARGF ENV STDIN STDOUT STDERR DATA __FILE__ __LINE__ __DATE__ __TIME__
syn keyword sidefType File FileHandle Dir DirHandle Arr Array Pair Vec Vector Matrix Enumerator Hash Set Bag Str String Num Number Poly Polynomial PolyMod PolynomialMod Frac Fraction Mod Gauss Quadratic Quaternion Range RangeStr RangeString RangeNum RangeNumber Complex Math Pipe Ref Socket SocketHandle Bool Sys Sig Regex Regexp Time Date Perl Sidef Object Parser Block Backtick Lazy LazyMethod NamedParam

" starts at the dot, so `x.print` isn't a keyword
syn match sidefMethod "\.\@<!\.\h\w*!\?"
syn match sidefSymbol "\%([[:alnum:]_:)\]]\)\@<!:\h\w*"
syn match sidefVariable "\$\%(\d\+\|\h\w*\|\^\u\+\|[.?$|!\"\\@%~/&'`:;,<>()\[\]]\)"
syn match sidefNumber "\<\d[0-9_]*\%(\.\d[0-9_]*\)\?\%([eE][+-]\?\d\+\)\?[if]\?\>"
syn match sidefNumber "\<0\%([xX]\x\+\|[bB][01_]\+\|[oO]\o\+\)\>"

syn match sidefEscape "\\." contained
" legacy form: escaped quotes inside #{...}
syn match sidefString +\\"\%(\\[^"]\|[^\\"]\)*\\"+
syn region sidefBraces matchgroup=sidefNestDelim start="{" end="}" contained transparent contains=TOP
syn region sidefInterp matchgroup=sidefDelimiter start="#{" end="}" contained contains=TOP

syn region sidefString start=+"+ skip=+\\.+ end=+"+ contains=sidefEscape,sidefInterp
syn region sidefString start=+'+ skip=+\\.+ end=+'+ contains=sidefEscape
syn region sidefString start=+`+ skip=+\\.+ end=+`+ contains=sidefEscape,sidefInterp
syn region sidefString start="[“„]" end="[”“]" contains=sidefEscape,sidefInterp
syn region sidefString start="[‘‚]" end="[’‘]" contains=sidefEscape

" %q(...) %w[...] %Q{...} %f<...> and %r{...}
syn region sidefNestP matchgroup=sidefNestDelim start="(" end=")" contained transparent contains=sidefEscape,sidefNestP
syn region sidefNestS matchgroup=sidefNestDelim start="\[" end="\]" contained transparent contains=sidefEscape,sidefNestS
syn region sidefNestC matchgroup=sidefNestDelim start="{" end="}" contained transparent contains=sidefEscape,sidefNestC
syn region sidefNestA matchgroup=sidefNestDelim start="<" end=">" contained transparent contains=sidefEscape,sidefNestA
syn region sidefString matchgroup=sidefString start="%\%(perl\|Perl\|\a\)\?(" end=")" contains=sidefEscape,sidefNestP
syn region sidefString matchgroup=sidefString start="%\%(perl\|Perl\|\a\)\[" end="\]" contains=sidefEscape,sidefNestS
syn region sidefString matchgroup=sidefString start="%\%(perl\|Perl\|\a\){" end="}" contains=sidefEscape,sidefNestC
syn region sidefString matchgroup=sidefString start="%\%(perl\|Perl\|\a\)<" end=">" contains=sidefEscape,sidefNestA
syn region sidefString matchgroup=sidefString start=+%\%(perl\|Perl\|\a\)\z(["'|/!`]\)+ skip=+\\.+ end=+\z1+ contains=sidefEscape
syn region sidefString matchgroup=sidefString start="%\a«" end="»" contains=sidefEscape

" %Q interpolates
syn region sidefString matchgroup=sidefString start="%Q(" end=")" contains=sidefEscape,sidefInterp,sidefNestP
syn region sidefString matchgroup=sidefString start="%Q\[" end="\]" contains=sidefEscape,sidefInterp,sidefNestS
syn region sidefString matchgroup=sidefString start="%Q{" end="}" contains=sidefEscape,sidefInterp,sidefNestC
syn region sidefString matchgroup=sidefString start="%Q<" end=">" contains=sidefEscape,sidefInterp,sidefNestA

syn region sidefString start=+<<[-~]\z(\w\+\)+ end=+^\s*\z1$+ contains=sidefInterp
syn region sidefString start=+<<[-~]\?"\z(\w\+\)"+ end=+^\s*\z1$+ contains=sidefInterp
syn region sidefString start=+<<[-~]\?'\z(\w\+\)'+ end=+^\s*\z1$+

syn match sidefComment "#.*$" contains=sidefTodo,@Spell
syn region sidefComment start="/\*" end="\*/" contains=sidefTodo,@Spell
syn region sidefComment matchgroup=sidefComment start="#`(" end=")" contains=sidefNestP
syn region sidefComment start="^__\%(END\|DATA\)__\>" end="\%$"
syn keyword sidefTodo TODO FIXME XXX NOTE contained

hi def link sidefKeyword Statement
hi def link sidefDeclare Keyword
hi def link sidefDefName Function
hi def link sidefMethod Function
hi def link sidefBuiltin Function
hi def link sidefConstant Constant
hi def link sidefSymbol Constant
hi def link sidefType Type
hi def link sidefVariable Identifier
hi def link sidefNumber Number
hi def link sidefString String
hi def link sidefRegex Special
hi def link sidefEscape SpecialChar
hi def link sidefDelimiter Delimiter
hi def link sidefOperator Operator
hi def link sidefComment Comment
hi def link sidefTodo Todo
let b:current_syntax = "sidef"
