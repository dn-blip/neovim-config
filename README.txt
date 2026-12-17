====================================================================
                          neovim-config
====================================================================
ABOUT
  This repository holds specifically my configuration for Neovim 0.12+.
  I should add my dotfiles to it too, shouldn't I?

DEPENDENCIES
  - rg (ripgrep),
  - Python 3 (aim for 3.1x),
  - tree-sitter-cli,
  - git,

  Please install these yourself.

INSTALL
  Simply clone the repository into your neovim config
  directory, after installing the necessary tools, and run
  neovim.

OVERVIEW
  I do have a fair amount of custom mappings set up.. You should consult the
  `init.lua` before using.

  Plugins (in no particular order, subject to change):
  - mini.nvim, leap.nvim, conform.nvim,
  - oil.nvim, mason.nvim, tree-sitter-manager.nvim,
  - nvim-lint,

CREDITS
  Some of the code comes from dotfiles I've seen around. To name a few:

  https://github.com/Rosh404/dotfiles/
  https://github.com/hrbtk/dotfiles/blob/main/.config/nvim-minimal/init.lua
  https://github.com/gabrielchoong/dotfiles/

  I did copy-paste right off the READMEs and help files for
  various plugins, and other snippets on the Neovim subreddit and help pages.
