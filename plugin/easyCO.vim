" easyCO.vim plugin entrypoint
if exists('g:loaded_easyCOvim')
  finish
endif
let g:loaded_easyCOvim = 1

command! -range -nargs=0 CommentOut <line1>,<line2>call easyCO#Com()
command! -range -nargs=0 UnCommentOut <line1>,<line2>call easyCO#Ucom()
command! -range -nargs=0 SCO <line1>,<line2>call easyCO#SwitchCom()
command! -range -nargs=0 EasyCOComment <line1>,<line2>call easyCO#Com()
command! -range -nargs=0 EasyCOUncomment <line1>,<line2>call easyCO#Ucom()
command! -range -nargs=0 EasyCOToggle <line1>,<line2>call easyCO#SwitchCom()
command! -range -nargs=0 EasyCOBlockToggle <line1>,<line2>call easyCO#ToggleBlock()

nnoremap <silent> <Plug>(easyCO-toggle) :<C-U>call easyCO#ToggleRange(line('.'), line('.') + v:count1 - 1, 'line')<CR>
vnoremap <silent> <Plug>(easyCO-toggle) :SCO<CR>
nnoremap <silent> <Plug>(easyCO-comment) :<C-U>call easyCO#CommentRange(line('.'), line('.') + v:count1 - 1, 'line')<CR>
vnoremap <silent> <Plug>(easyCO-comment) :CommentOut<CR>
nnoremap <silent> <Plug>(easyCO-uncomment) :<C-U>call easyCO#UncommentRange(line('.'), line('.') + v:count1 - 1, 'line')<CR>
vnoremap <silent> <Plug>(easyCO-uncomment) :UnCommentOut<CR>
nnoremap <silent> <Plug>(easyCO-block-toggle) :<C-U>call easyCO#ToggleRange(line('.'), line('.') + v:count1 - 1, 'block')<CR>
vnoremap <silent> <Plug>(easyCO-block-toggle) :EasyCOBlockToggle<CR>
nnoremap <silent> <Plug>(easyCO-operator) :set opfunc=easyCO#Operator<CR>g@
nnoremap <silent> <Plug>(easyCO-block-operator) :set opfunc=easyCO#BlockOperator<CR>g@

if get(g:, 'easyCO_default_mapping', 1)
  nnoremap <silent> <Space>F :<C-U>call easyCO#UncommentRange(line('.'), line('.') + v:count1 - 1, 'line')<CR>
  vnoremap <Space>F :UnCommentOut<CR>
  nnoremap <silent> <Space>f :<C-U>call easyCO#ToggleRange(line('.'), line('.') + v:count1 - 1, 'line')<CR>
  vnoremap <Space>f :SCO<CR>
  nnoremap <silent> <Space><Space>f :set opfunc=easyCO#OPCom<CR>g@
  nnoremap <silent> <Space><Space>F :set opfunc=easyCO#OPUCom<CR>g@
endif

if get(g:, 'easyCO_enable_gc_mapping', 1)
  nmap gcc <Plug>(easyCO-toggle)
  nmap gc <Plug>(easyCO-operator)
  xmap gc <Plug>(easyCO-toggle)
  nmap gbc <Plug>(easyCO-block-toggle)
  nmap gb <Plug>(easyCO-block-operator)
  xmap gb <Plug>(easyCO-block-toggle)
endif
