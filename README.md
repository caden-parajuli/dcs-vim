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

Syntax colors are taken from Vim's highlight groups, rather than custom defined values.

## Implementation Details

This works by using an evaluator for a small subset of Emacs Lisp. If you have
[LPeg](https://www.inf.puc-rio.br/~roberto/lpeg/) installed and accessible from
Vim (this is always the case for Neovim 0.10+) then this will be used automatically
to accelerate the Lisp parsing. If it is not installed, a hand-written parser
is used.
