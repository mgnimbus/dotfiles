# Neovim

Terminal editor. You're a VSCode-primary user, so we're keeping nvim minimal —
it exists for git commit messages, `kubectl edit`, quick edits inside SSH
sessions, and as `$EDITOR`.

## When you'll touch nvim
- `git commit` (no `-m`) — opens nvim
- `kubectl edit deployment/loki-write` — opens nvim
- `crontab -e`, `visudo`, etc.
- SSH'd into a server with no VSCode

For everything else, `vi=code` (your existing alias) opens VSCode.

## Bare-essentials cheat sheet

| Keys | Action |
| ---- | ------ |
| `i` | Insert mode |
| `Esc` | Normal mode |
| `:w` | Save |
| `:q` | Quit |
| `:wq` or `ZZ` | Save + quit |
| `:q!` | Quit without saving |
| `dd` | Delete line |
| `yy` | Yank (copy) line |
| `p` | Paste after |
| `u` | Undo |
| `Ctrl-r` | Redo |
| `/<text>` | Search forward (`n`/`N` next/prev) |
| `gg` / `G` | Top / bottom of file |
| `:%s/old/new/g` | Find-replace all |

## Minimal config (optional)

If you want to make nvim slightly nicer for the brief moments you use it,
drop this in `~/.config/nvim/init.lua`:

```lua
vim.opt.number         = true
vim.opt.relativenumber = true
vim.opt.expandtab      = true
vim.opt.tabstop        = 2
vim.opt.shiftwidth     = 2
vim.opt.smartindent    = true
vim.opt.ignorecase     = true
vim.opt.smartcase      = true
vim.opt.termguicolors  = true
vim.opt.scrolloff      = 8
vim.opt.signcolumn     = "yes"
vim.opt.clipboard      = "unnamedplus"   -- yank to system clipboard

vim.g.mapleader = " "
vim.keymap.set("n", "<leader>w", ":w<CR>")
vim.keymap.set("n", "<leader>q", ":q<CR>")
```

This is intentionally tiny — no plugins, no LSP, no tree-sitter setup. If you
ever want a real nvim setup, **kickstart.nvim** (<https://github.com/nvim-lua/kickstart.nvim>)
is the recommended starting point. But for your workflow, the above is plenty.

## Tips
- **Don't fight it.** When `git commit` opens nvim, type `i`, write the
  message, `Esc`, `:wq`. That's the whole loop.
- **Avoid plugins** unless something's actively hurting. Each plugin has a
  maintenance cost.
- **Set `EDITOR=nvim`** (already done) so tools auto-launch nvim, not vi/vim.

## When to consider a real nvim config
- You start SSH'ing into servers daily for ops work.
- You want LSP/completion in environments where VSCode can't run.
- You're traveling and want a portable IDE-class editor.

Until then: keep it tiny.
