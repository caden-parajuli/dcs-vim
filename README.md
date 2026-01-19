## Installation

## Differences from Emacs dcs-mode

The main difference is that the quickfix list is used for errors, rather than another buffer.
This allows standard Vim commands such as `cnext` and `cprev` to be used, rather than a custom solution.
However, error messages are no longer separated into a brief message and details;
these are combined into one message in the quickfix list since the quickfix list cannot display multiline messages.

Syntax colors are taken from Vim's highlight groups, rather than custom defined values.

## Requirements

<!-- todo: deterime required minor version -->
For Neovim, version 0.10 or later is required.

For Vim, 8.2.0775 or later is required (including Vim 9+), and your Vim must be
compiled wih lua support. To check for this, verify the output of `vim --version`
includes `+lua`.

## Implementation Details

This works by using an evaluator for a small subset of Emacs Lisp. If you have
[LPeg](https://www.inf.puc-rio.br/~roberto/lpeg/) installed and accessible from
Vim (this is always the case for Neovim 0.10+) then this will be used automatically
to accelerate the Lisp parsing. If it is not installed, a hand-written parser
is used.
