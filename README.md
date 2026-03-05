# dcs-vim

A Vim/Neovim plugin for [DCS](https://gitlab.com/astump97/dcs). It uses a small interpreter
for a subset of Emacs lisp to speak to DCS just like the Emacs mode.

## Requirements

For Neovim, version 0.10 or later is required.

For Vim, version 8.2.1054 or later is required, and your Vim must have
Lua support. To check for this, try `:lua print(_VERSION)`. If this does not work,
verify the output of `vim --version` contains `+lua`. If it does not, then your
Vim was not compiled with Lua support.
If it contains `+lua/dyn`, see [here](https://vi.stackexchange.com/questions/13017/how-to-use-lua-in-vim)


## Installation

### Neovim

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
    "caden-parajuli/dcs-vim",
    config = function()
        require('dcs').setup{
            -- Settings
        }
    end
}
```

### Vim

```sh
git clone https://github.com/caden-parajuli/dcs-vim.git ~/.vim/pack/vendor/start/dcs-vim
```

This plugin requires Vim's built-in `filetype` plugin. You can enable this by adding `:filetype plugin on` to your `vimrc`.


## Configuration

Configuration uses global variables with a `dcs_` prefix. The minimal configuration is:

```vim
let g:dcs_backend = "/path/to/dcs"
let g:dcs_root_list = ["/path/to/Stdlib"]
```

The `dcs_log` and `dcs_use_indexing` variables control logging (default off) and path indexing (default on),
respectively. The `dcs_debug` variable is for debugging the Vim plugin itself.

Neovim users can alternatively pass these variables to the `setup` function, without the `dcs_` prefix.
For example,

```lua
require('dcs').setup{
    backend = "/path/to/dcs",
    root_list = { "/path/to/Stdlib" },
}
```

### Colors

To use colors that are closer to the Emacs mode's default, put either of the following in your vimrc:

```vim
let g:dcs_comment_color = "grey"
let g:dcs_keyword_color = "green"
let g:dcs_error_color = "red"
let g:dcs_navigation_color = "yellow"
```

```vim
hi DcsComment guifg=grey ctermfg=grey
hi DcsKeyword guifg=green ctermfg=green
hi DcsError guifg=red ctermfg=red
hi DcsNavigationFocus guifg=yellow ctermfg=yellow
```

### Keybinds

Keybinds are set using `<Plug>` bindings. The default keybinds are shown below:

Key             | Mapping                    | Description                                      |
----------------|----------------------------|--------------------------------------------------|
`<localleader>cl` | `<Plug>DcsStructEdit`        | Toggle struct edit mode                      |
`<localleader>q`  | `<Plug>DcsFreeEdit`          | Switch to free edit mode                     |
`<localleader>1`  | `<CMD>only<CR>`              | Delete other windows                         |
`<localleader>z`  | `<Plug>DcsStartProcess`      | Restart dcs process                          |
`<localleader>e`  | `<CMD>copen<CR>`             | Open quickfix list                           |
`<localleader>i`  | `<Plug>DcsTypeInfo`          | Show type info under cursor                  |
`<localleader>v`  | `<Plug>DcsEval`              | Evaluate ε-expression under cursor           |
`<localleader>.`  | `<Plug>DcsLookupSym`         | Jump to symbol definition                    |
`<localleader>s`  | `<Plug>DcsNextAnchorStart`   | Show next extent anchored at start position  |
`<localleader>d`  | `<Plug>DcsNextAnchorEnd`     | Show next extent anchored at end position    |
`<localleader>c`  | `<Plug>DcsClearNavigation`   | Clear navigation focus                       |
`<localleader>r`  | `<Plug>DcsReenterStructEdit` | Tell backend to enter struct edit mode again |
`<localleader>D`  | `<Plug>DcsDumpInternal`      | Tell backend to dump its state               |

If any of the `<Plug>` mappings are bound, the default mapping will not be enabled.
For example, to use `C-c C-l` to enter struct edit mode instead, you can add the following to your vimrc:

```vim
map <buffer> <C-c><C-l> <Plug>DcsStructEdit
```

Note that defining mappings in `~/.vim/ftplugin/dcs.vim` will not overwrite the
default mappings, since this file is loaded after the default dcs filetype
setup. If you don't want to define global mappings (although `<Plug>` ensures
they are only triggered in dcs files) you can do so with an autocommand:

```vim
function! s:DcsRemaps()
    map <buffer> <C-c><C-l> <Plug>DcsStructEdit
endfunction

autocmd FileType dcs call s:DcsRemaps()
```

## Differences from Emacs dcs-mode

The main difference is that the quickfix list is used for errors, rather than
another buffer. This allows standard Vim commands such as `cnext` and `cprev`
to be used, rather than a custom solution. However, error messages are no
longer separated into a brief message and details; these are combined into one
message in the quickfix list since the quickfix list cannot display multiline
messages. Additionally, using the quickfix list to navigate between errors does
not change the highlighting of the focused error like it does in the Emacs
mode.

Default syntax colors are taken from Vim's highlight groups, rather than
hardcoded values (with the exception of navigation, which has no analog in
Vim), but they can be changed, as shown above.
