" easyCO.vim autoload functions

let s:default_comments = [
\  {'commentstring': '// %s', 'block': ['/* ', ' */'], 'extention': ['c','cpp','h','cxx','hpp','java','cs','php','js','ts','tsx'], 'filetype': ['c','cpp','h','cxx','hpp','java','cs','php','javascript','typescript','typescriptreact']},
\  {'commentstring': '# %s', 'block': ['', ''], 'extention': ['py','rb','sh'], 'filetype': ['python','ruby','sh']},
\  {'commentstring': '% %s', 'block': ['', ''], 'extention': ['tex','sty','m'], 'filetype': ['tex']},
\  {'commentstring': '-- %s', 'block': ['--[[ ', ' ]]'], 'extention': ['lua'], 'filetype': ['lua']},
\  {'commentstring': '" %s', 'block': ['', ''], 'extention': ['vim'], 'filetype': ['vim']},
\  {'commentstring': '<!-- %s -->', 'block': ['<!-- ', ' -->'], 'extention': ['html','xml','vue','svelte'], 'filetype': ['html','xml','vue','svelte']},
\  {'commentstring': '/* %s */', 'block': ['/* ', ' */'], 'extention': ['css','scss','sass'], 'filetype': ['css','scss','sass']}
\]

if !exists('g:COList')
  let g:COList = copy(s:default_comments)
endif
if !exists('g:MoziAfterSpace')
  let g:MoziAfterSpace = 1
endif
if !exists('g:easyCO_use_commentstring')
  let g:easyCO_use_commentstring = 1
endif
if !exists('g:easyCO_comment_blank_lines')
  let g:easyCO_comment_blank_lines = 1
endif
if !exists('g:easyCO_default_mapping')
  let g:easyCO_default_mapping = 1
endif
if !exists('g:easyCO_enable_gc_mapping')
  let g:easyCO_enable_gc_mapping = 1
endif
if !exists('g:easyCO_prefer_block')
  let g:easyCO_prefer_block = 0
endif

function! s:Option(name) abort
  let l:buf = 'b:easyCO_' . a:name
  if exists(l:buf)
    return eval(l:buf)
  endif
  let l:glob = 'g:easyCO_' . a:name
  if exists(l:glob)
    return eval(l:glob)
  endif
  return ''
endfunction

function! s:CurrentFiletype() abort
  if exists('*context_filetype#get_filetype')
    let l:ft = context_filetype#get_filetype()
    if type(l:ft) == type('') && !empty(l:ft)
      return l:ft
    endif
  endif
  return &filetype
endfunction

function! s:LegacyEntry() abort
  let l:ft = s:CurrentFiletype()
  let l:ext = expand('%:e')
  for l:item in g:COList
    if has_key(l:item, 'filetype') && index(l:item.filetype, l:ft) >= 0
      return l:item
    endif
    if has_key(l:item, 'extention') && index(l:item.extention, l:ext) >= 0
      return l:item
    endif
  endfor
  return {}
endfunction

function! easyCO#CommentDefinition(...) abort
  let l:mode = a:0 ? a:1 : 'line'
  let l:cs = ''
  if s:Option('use_commentstring') && &l:commentstring =~# '%s'
    let l:cs = &l:commentstring
  endif
  let l:entry = s:LegacyEntry()
  if empty(l:cs) && has_key(l:entry, 'commentstring')
    let l:cs = l:entry.commentstring
  endif
  if empty(l:cs) && has_key(l:entry, 'coMoziNE')
    let l:cs = l:entry.coMoziNE . (g:MoziAfterSpace ? ' %s' : '%s')
  endif
  if empty(l:cs)
    let l:cs = '# %s'
  endif

  let l:parts = split(l:cs, '%s', 1)
  let l:left = get(l:parts, 0, '')
  let l:right = get(l:parts, 1, '')
  if l:mode ==# 'block' && has_key(l:entry, 'block') && len(l:entry.block) == 2 && (!empty(l:entry.block[0]) || !empty(l:entry.block[1]))
    let l:left = l:entry.block[0]
    let l:right = l:entry.block[1]
  elseif l:mode ==# 'line' && !empty(l:right) && l:cs =~# '^\s*[^%]\+%s\s*$'
    let l:right = ''
  endif
  return {'left': l:left, 'right': l:right, 'commentstring': l:cs}
endfunction

function! s:TrimMarker(marker) abort
  return substitute(a:marker, '^\s*\|\s*$', '', 'g')
endfunction

function! s:IsCommentedLine(lnum, def) abort
  let l:line = getline(a:lnum)
  if l:line =~# '^\s*$'
    return s:Option('comment_blank_lines') ? 1 : 0
  endif
  let l:left = s:TrimMarker(a:def.left)
  let l:right = s:TrimMarker(a:def.right)
  if empty(l:left)
    return 0
  endif
  if l:line !~# '^\s*' . escape(l:left, '\.*$^~[]')
    return 0
  endif
  if !empty(l:right) && l:line !~# escape(l:right, '\.*$^~[]') . '\s*$'
    return 0
  endif
  return 1
endfunction

function! s:RangeIsCommented(first, last, def) abort
  for lnum in range(a:first, a:last)
    if getline(lnum) =~# '^\s*$' && !s:Option('comment_blank_lines')
      continue
    endif
    if !s:IsCommentedLine(lnum, a:def)
      return 0
    endif
  endfor
  return 1
endfunction

function! s:IndentOfRange(first, last) abort
  let l:best = ''
  let l:min = -1
  for lnum in range(a:first, a:last)
    let l:line = getline(lnum)
    if l:line =~# '^\s*$'
      continue
    endif
    let l:indent = matchstr(l:line, '^\s*')
    let l:width = strlen(l:indent)
    if l:min < 0 || l:width < l:min
      let l:min = l:width
      let l:best = l:indent
    endif
  endfor
  return l:best
endfunction

function! s:CommentLine(lnum, def) abort
  let l:line = getline(a:lnum)
  if l:line =~# '^\s*$' && !s:Option('comment_blank_lines')
    return
  endif
  let l:indent = matchstr(l:line, '^\s*')
  let l:body = strpart(l:line, strlen(l:indent))
  call setline(a:lnum, l:indent . a:def.left . l:body . a:def.right)
endfunction

function! s:UncommentLine(lnum, def) abort
  let l:line = getline(a:lnum)
  let l:left = s:TrimMarker(a:def.left)
  let l:right = s:TrimMarker(a:def.right)
  if empty(l:left)
    return
  endif
  let l:line = substitute(l:line, '^\s*\zs' . escape(l:left, '\.*$^~[]') . '\s*', '', '')
  if !empty(l:right)
    let l:line = substitute(l:line, '\s*' . escape(l:right, '\.*$^~[]') . '\ze\s*$', '', '')
  endif
  call setline(a:lnum, l:line)
endfunction

function! s:CommentBlock(first, last, def) abort
  let l:indent = s:IndentOfRange(a:first, a:last)
  call append(a:first - 1, l:indent . s:TrimMarker(a:def.left))
  call append(a:last + 1, l:indent . s:TrimMarker(a:def.right))
endfunction

function! s:UncommentBlock(first, last, def) abort
  let l:left = s:TrimMarker(a:def.left)
  let l:right = s:TrimMarker(a:def.right)
  if !empty(l:right) && getline(a:last) =~# '^\s*' . escape(l:right, '\.*$^~[]') . '\s*$'
    execute a:last . 'delete _'
  endif
  if !empty(l:left) && getline(a:first) =~# '^\s*' . escape(l:left, '\.*$^~[]') . '\s*$'
    execute a:first . 'delete _'
  endif
endfunction

function! easyCO#CommentRange(first, last, ...) abort
  let l:mode = a:0 ? a:1 : 'line'
  let l:def = easyCO#CommentDefinition(l:mode)
  if l:mode ==# 'block' && !empty(s:TrimMarker(l:def.right))
    call s:CommentBlock(a:first, a:last, l:def)
  else
    for lnum in range(a:first, a:last)
      call s:CommentLine(lnum, l:def)
    endfor
  endif
endfunction

function! easyCO#UncommentRange(first, last, ...) abort
  let l:mode = a:0 ? a:1 : 'line'
  let l:def = easyCO#CommentDefinition(l:mode)
  if l:mode ==# 'block' && !empty(s:TrimMarker(l:def.right))
    call s:UncommentBlock(a:first, a:last, l:def)
  else
    for lnum in range(a:first, a:last)
      call s:UncommentLine(lnum, l:def)
    endfor
  endif
endfunction

function! easyCO#ToggleRange(first, last, ...) abort
  let l:mode = a:0 ? a:1 : (s:Option('prefer_block') ? 'block' : 'line')
  let l:def = easyCO#CommentDefinition(l:mode)
  if l:mode ==# 'block' && !empty(s:TrimMarker(l:def.right))
    let l:commented = getline(a:first) =~# '^\s*' . escape(s:TrimMarker(l:def.left), '\.*$^~[]') . '\s*$' && getline(a:last) =~# '^\s*' . escape(s:TrimMarker(l:def.right), '\.*$^~[]') . '\s*$'
    if l:commented
      call easyCO#UncommentRange(a:first, a:last, l:mode)
    else
      call easyCO#CommentRange(a:first, a:last, l:mode)
    endif
  elseif s:RangeIsCommented(a:first, a:last, l:def)
    call easyCO#UncommentRange(a:first, a:last, l:mode)
  else
    call easyCO#CommentRange(a:first, a:last, l:mode)
  endif
  call easyCO#RegisterRepeat('toggle', l:mode, a:last - a:first + 1)
endfunction

function! easyCO#RegisterRepeat(action, mode, count) abort
  let b:easyCO_last_action = a:action
  let b:easyCO_last_mode = a:mode
  let b:easyCO_last_count = a:count
  if exists('*repeat#set')
    call repeat#set('\<Plug>(easyCO-toggle)', a:count)
  endif
endfunction

function! easyCO#RepeatLast() abort
  let l:action = get(b:, 'easyCO_last_action', 'toggle')
  let l:mode = get(b:, 'easyCO_last_mode', 'line')
  let l:count = v:count1
  if l:count == 1
    let l:count = get(b:, 'easyCO_last_count', 1)
  endif
  if l:action ==# 'comment'
    call easyCO#CommentRange(line('.'), line('.') + l:count - 1, l:mode)
  elseif l:action ==# 'uncomment'
    call easyCO#UncommentRange(line('.'), line('.') + l:count - 1, l:mode)
  else
    call easyCO#ToggleRange(line('.'), line('.') + l:count - 1, l:mode)
  endif
endfunction

function! easyCO#Com(...) range abort
  if a:0 >= 2
    call easyCO#CommentRange(a:1, a:2, 'line')
  else
    call easyCO#CommentRange(a:firstline, a:lastline, 'line')
  endif
  call easyCO#RegisterRepeat('comment', 'line', a:lastline - a:firstline + 1)
endfunction

function! easyCO#Ucom(...) range abort
  if a:0 >= 2
    call easyCO#UncommentRange(a:1, a:2, 'line')
  else
    call easyCO#UncommentRange(a:firstline, a:lastline, 'line')
  endif
  call easyCO#RegisterRepeat('uncomment', 'line', a:lastline - a:firstline + 1)
endfunction

function! easyCO#SwitchCom(...) range abort
  if a:0 >= 2
    call easyCO#ToggleRange(a:1, a:2, 'line')
  else
    call easyCO#ToggleRange(a:firstline, a:lastline, 'line')
  endif
endfunction

function! easyCO#ToggleBlock(...) range abort
  if a:0 >= 2
    call easyCO#ToggleRange(a:1, a:2, 'block')
  else
    call easyCO#ToggleRange(a:firstline, a:lastline, 'block')
  endif
endfunction

function! easyCO#Operator(type) abort
  call easyCO#ToggleRange(line("'["), line("']"), 'line')
endfunction

function! easyCO#BlockOperator(type) abort
  call easyCO#ToggleRange(line("'["), line("']"), 'block')
endfunction

function! easyCO#OPCom(...) abort
  call easyCO#CommentRange(line("'["), line("']"), 'line')
  call easyCO#RegisterRepeat('comment', 'line', line("']") - line("'[") + 1)
endfunction

function! easyCO#OPUCom(...) abort
  call easyCO#UncommentRange(line("'["), line("']"), 'line')
  call easyCO#RegisterRepeat('uncomment', 'line', line("']") - line("'[") + 1)
endfunction

function! easyCO#GetComMozi() abort
  return easyCO#CommentDefinition('line').left
endfunction

function! easyCO#GetComMoziNE() abort
  return s:TrimMarker(easyCO#CommentDefinition('line').left)
endfunction

function! easyCO#GetRegComMozi() abort
  return escape(easyCO#GetComMoziNE(), '\.*$^~[]')
endfunction

function! easyCO#IsCommentOut() abort
  return s:IsCommentedLine(line('.'), easyCO#CommentDefinition('line'))
endfunction
