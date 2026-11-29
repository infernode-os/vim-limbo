# vim-limbo

[Limbo](https://infernode.io), the Inferno® shell and mk for Vim and
Neovim, from the InferNode project. The same languages as
[vscode-limbo](https://github.com/infernode-os/vscode-limbo), for those who
edit in Vim.

- **Limbo** (`.b`, and `.m` when it is a module interface: Vim's own
  detection keeps Objective-C's and MATLAB's): highlighting that follows
  the native compiler's lexer (its keywords, `16r1F` radix numbers,
  `` `raw strings` ``, escapes, with a bad one marked); indenting as the
  Inferno trees are written (`case`, `alt` and `pick` arms at the level
  of their block, one-statement bodies of `if` and `for`, conditions
  carried over lines; `gg=G` changes under 3% of the tree's lines),
  `gf` and `[i` on `include "sys.m"` through the tree's `module/`, and
  `:make` checking the file with the tree's native `limbo` (`-e -w`, its
  errors and warnings in the quickfix list, nothing written).
- **The Inferno shell** (sh(1), sh-std(1)): `#!/dis/sh` scripts, and
  `.sh` or extensionless files whose text is Inferno's and not a POSIX
  shell's (`lib/sh/profile`). `'quotes'` with `''`, `${hd $list}`,
  `` `{cmd} ``, `>[2=1]`, `fn`, `load std`.
- **mk** (mk(1)): `mkfile`, `mkfile-*`, `mkconfig`, `mkfiles/mk*`, with
  `:make` running `mk install` in the file's directory with the tree's
  tools on `PATH`.

## Install

With Vim's packages:

```bash
git clone https://github.com/infernode-os/vim-limbo ~/.vim/pack/infernode/start/vim-limbo
```

Neovim:

```bash
git clone https://github.com/infernode-os/vim-limbo ~/.local/share/nvim/site/pack/infernode/start/vim-limbo
```

Or with a plugin manager, `infernode-os/vim-limbo`. `filetype plugin
indent on` and `syntax on` (Neovim's defaults) are needed.

## The tree

The tree is `g:limbo_root`, else `$ROOT`, else the nearest directory
above the file with `module/sys.m`. The compiler is `g:limbo_compiler`,
else the tree's own (`Linux/amd64/bin/limbo`, `MacOSX/arm64/bin/limbo`,
...), else `limbo` on `PATH`. Build it in the tree with `./makemk.sh`,
then `mk install` in `lib9 libbio libmath libmp libsec limbo`. The hosted
`dis/limbo.dis` is never used (it marks what it compiles as needing the
JIT).

## Tests

```bash
INFERNODE=/path/to/infernode sh test/run.sh
```

runs under Vim and Neovim (whichever are installed): detection, the
highlight group of each kind of token, the compiler's messages, every
Limbo, mk and shell file of the tree loaded with none ending inside an
open region, and `:make` with the tree's limbo. Without `INFERNODE` the
tree's part is skipped.

## Releasing

Actions > Release > Run workflow, with the version (`0.1.1`): every test
runs on main and, if they pass, the commit is tagged `v<version>`. Plugin managers take the repository and its tags.
Every night the tests also run against InferNode's master, and an issue
labelled `canary` stays open while they fail there.

## Notices

Inferno® Operating System, originally by Bell Labs (Lucent), then Vita
Nuova Holdings. InferNode is a fork of it by infernode-os.

Inferno and Limbo are registered trademarks of Vita Nuova Holdings
Limited in the USA and other countries. They are used here only to name
the language these files support. This is not made or endorsed by Vita
Nuova. InferNode™ and its logo are trademarks of Peter Finn.

MIT licensed. See [LICENSE](LICENSE).
