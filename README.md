# easyCO.vim

easyCO.vim is a small Vim comment plugin.  The original `<Space>` mappings are kept, while newer `gc` style mappings and more robust comment detection are also available.

## Installation

If you are using vim-plug:

```vim
Plug 'pacificbelt30/easyCO.vim'
```

`context_filetype.vim` is still supported for embedded filetype detection, but easyCO.vim now prefers Vim's standard `commentstring` option when it is available.  This means filetype plugins, user `setlocal commentstring=...` settings, and Neovim Treesitter/context-commentstring integrations can provide better comment definitions without editing easyCO.vim itself.

```vim
Plug 'Shougo/context_filetype.vim'
```

## Usage

The existing key bindings are unchanged:

| Mapping | Description |
| --- | --- |
| `<Space>f` | Toggle line comments on the current line or selected range. |
| `<Space>F` | Uncomment the current line or selected range. |
| `<Space><Space>f{motion}` | Comment the motion range as an operator. |
| `<Space><Space>F{motion}` | Uncomment the motion range as an operator. |

Additional mappings are available by default:

| Mapping | Description |
| --- | --- |
| `gcc` | Toggle the current line. Supports counts such as `3gcc`. |
| `gc{motion}` | Toggle the motion range, for example `gcip`. |
| Visual `gc` | Toggle the selected range. |
| `gbc` | Toggle the current line/range using a block comment when one is known. |
| `gb{motion}` | Toggle the motion range using a block comment when one is known. |
| Visual `gb` | Toggle the selected range using a block comment when one is known. |

Commands:

| Command | Description |
| --- | --- |
| `:CommentOut` / `:EasyCOComment` | Comment the specified range. |
| `:UnCommentOut` / `:EasyCOUncomment` | Uncomment the specified range. |
| `:SCO` / `:EasyCOToggle` | Toggle the specified range. If every non-ignored line is already commented, the range is uncommented. |
| `:EasyCOBlockToggle` | Toggle a block comment around the specified range when block markers are available. |

## Configuration

```vim
" Prefer &commentstring over the built-in fallback table. Default: 1
let g:easyCO_use_commentstring = 1

" Comment blank lines inside a range. Default: 1
let g:easyCO_comment_blank_lines = 1

" Keep old <Space> mappings. Set to 0 to define only <Plug> mappings. Default: 1
let g:easyCO_default_mapping = 1

" Enable gcc/gc/gb mappings. Default: 1
let g:easyCO_enable_gc_mapping = 1

" Use block comments for :SCO/<Space>f when possible. Default: 0
let g:easyCO_prefer_block = 0
```

Buffer-local overrides are supported with the same names prefixed by `b:easyCO_`, for example:

```vim
let b:easyCO_comment_blank_lines = 0
```

You can also keep using `g:COList` for fallback definitions.  New entries may use `commentstring` and optional `block` keys:

```vim
let g:COList += [
\ {'filetype': ['myft'], 'extention': ['my'], 'commentstring': '// %s', 'block': ['/* ', ' */']}
\]
```

## Notes on comment detection

* Line comments are inserted after existing indentation.
* Tabs and spaces are both treated as indentation.
* Range toggling now checks the entire range: if all relevant lines are already commented, it uncomments them; otherwise it comments the range.
* Block comments are used by `gb`, `gbc`, and `:EasyCOBlockToggle`.  If no block marker is known, easyCO.vim falls back to line comments.
* If `repeat.vim` is installed, easyCO.vim registers its toggle mapping for repeat support.

## Copyright

See `LICENSE`.
