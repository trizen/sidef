autocmd BufRead,BufNewFile *.sf setfiletype sidef
autocmd BufRead,BufNewFile * if getline(1) =~# '^#!.*\<sidef\>' | setfiletype sidef | endif
