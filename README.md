## Requirements

<!-- todo: deterime required minor version -->
For Neovim, version 0.10 or later is required.

For Vim, version 8.2.0775 or later is required, and your Vim must have
Lua support. To check for this, try `:lua print(_VERSION)`. If this does not work,
verify the output of `vim --version` contains `+lua`. If it does not, then your
Vim was not compiled with Lua support.
If it contains `+lua/dyn`, see [here](https://vi.stackexchange.com/questions/13017/how-to-use-lua-in-vim)

## Installation

...

This plugin requires Vim's built-in `filetype` plugin. You can enable this by adding `:filetype plugin on` to your `vimrc` (to see if this is needed, check `:filetype`).

## Differences from Emacs dcs-mode

The main difference is that the quickfix list is used for errors, rather than another buffer.
This allows standard Vim commands such as `cnext` and `cprev` to be used, rather than a custom solution.
However, error messages are no longer separated into a brief message and details;
these are combined into one message in the quickfix list since the quickfix list cannot display multiline messages.
Additionally, using the quickfix list to navigate between errors does not change the highlighting
of the focused error like it does in the Emacs mode.

Default syntax colors are taken from Vim's highlight groups, rather than hardcoded values
(with the exception of navigation, which has no analog in Vim), but they can be changed.
For example, to use the Emacs mode's default colors, put the following in your vimrc:

```vim
let g:dcs_comment_color = "#a0522d"
let g:dcs_keyword_color = "#32cd32"
let g:dcs_error_color = "#ffa500"
let g:dcs_navigation_color = "#cdcd00"
```

## Implementation Details

This works by using an evaluator for a subset of Emacs Lisp, with
mappings from relevant Emacs functions to Lua functions.
