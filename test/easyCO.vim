set nocompatible
set runtimepath^=.
runtime plugin/easyCO.vim

function! s:Reset(lines, ft, commentstring) abort
  enew!
  call setline(1, a:lines)
  execute 'setlocal filetype=' . a:ft
  let &l:commentstring = a:commentstring
endfunction

function! s:AssertLines(expected) abort
  call assert_equal(a:expected, getline(1, '$'))
endfunction

call s:Reset(['one', '  two'], 'python', '# %s')
1,2call easyCO#SwitchCom()
call s:AssertLines(['# one', '  # two'])
1,2call easyCO#SwitchCom()
call s:AssertLines(['one', '  two'])

call s:Reset(["\tone", ''], 'python', '# %s')
1,2call easyCO#Com()
call s:AssertLines(["\t# one", '# '])
1,2call easyCO#Ucom()
call s:AssertLines(["\tone", ''])

call s:Reset(['body'], 'css', '/* %s */')
1call easyCO#ToggleBlock()
call s:AssertLines(['/*', 'body', '*/'])
1,3call easyCO#ToggleBlock()
call s:AssertLines(['body'])

call s:Reset(['one', 'two', 'three'], 'javascript', '// %s')
normal 2gcc
call s:AssertLines(['// one', '// two', 'three'])

if len(v:errors)
  cquit
endif
quit
