# nvim-dotfiles

My Neovim config, built on [NvChad](https://nvchad.com). Made for Python, JavaScript/React and C/C++, with a JetBrains-style git window, Visual Studio colors and a transparent background that follows the terminal.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/99brutyan/nvim-dotfiles/main/install.sh | bash
```

Or read it first:

```sh
git clone https://github.com/99brutyan/nvim-dotfiles.git
cd nvim-dotfiles
./install.sh
```

The script installs the system packages (pacman, apt, dnf or Homebrew), the config, all plugins, language servers, formatters and syntax colors. An existing `~/.config/nvim` is renamed to `nvim.old-<date>`, not deleted. Use `./install.sh --no-packages` to leave system packages alone.

**Needs:** Neovim 0.12 or newer and a [Nerd Font](https://www.nerdfonts.com). [Kitty](https://sw.kovidgoyal.net/kitty/) is recommended: it draws the branch lines in the git history, and the blur comes from it.

## Features

- **Searchable cheatsheet**: type what you want to do in plain words, typos included
- **Git history** with branch graph, changed files and every changed block with the exact words marked
- **Go to definition** with `gd`; on the definition itself it lists every place that uses it
- **Completion and error checking** for Python, JavaScript, TypeScript, HTML, CSS, C and C++
- **Format on save**; for Python, JavaScript and TypeScript only in projects with their own style rules
- **Debugger** for C and C++
- File tree, project search, floating terminals, sessions, lazygit

## Keys

Press `Space` `?` to search all of them. The most useful ones:

| Key | Action |
| --- | --- |
| `Space` `?` | Search all keys |
| `Space` `f` `f` / `Space` `f` `w` | Find a file / text in the project |
| `Ctrl+n` | File tree |
| `Tab` / `Space` `x` | Next open file / close file |
| `gd` / `Ctrl+o` | Go to definition or usages / go back |
| `K` | Show documentation |
| `Space` `r` `a` | Rename everywhere |
| `Space` `t` `t` | List all errors |
| `s` | Jump anywhere on screen |
| `Space` `g` `l` | Git history |
| `Space` `g` `g` | lazygit: commit, push, pull |
| `Space` `g` `d` | My uncommitted changes |
| `F7` / `Shift+F7` | Next / previous change |
| `Alt+i` | Floating terminal |
| `F5` / `Space` `d` `b` | Start debugging / breakpoint |

## Kitty

The background is transparent, so color and blur come from `kitty.conf`:

```conf
background            #121826
background_opacity    0.50
background_blur       32
cursor_trail          1
```

## Structure

```
init.lua              start
install.sh            installer
lua/
  chadrc.lua          theme and statusline
  mappings.lua        keys
  cheatsheet.lua      searchable list of keys
  definition.lua      gd
  setup.lua           list of language tools, :SetupTools
  git/                git history window
  configs/            language servers, code colors
  plugins/            code, editor, git, debug
```

## Customize

- **Colors of code:** `lua/configs/vscolors.lua`; **git window:** `lua/git/ui.lua`. After changing theme colors run `:lua require("base46").load_all_highlights()`.
- **More languages:** add syntax colors in `lua/plugins/code.lua`, the server in `lua/configs/lspconfig.lua` and its tool in `lua/setup.lua`, then run `:SetupTools`.
- **Turn format on save off or on:** `:FormatToggle`
