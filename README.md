# dotfiles

configs and other shit.
 
## Install

```sh
git clone git@github.com:haitheredavid/dotfiles.git ~/projects/dotfiles
brew bundle --file ~/projects/dotfiles/Brewfile   # or DEPENDENCIES.md
~/projects/dotfiles/install.sh
~/projects/dotfiles/install-local.sh              # links to local checkouts (herdr plugins); skips missing ones
```
App replaced symlink with plain file → adopt back:

```sh
stow -d ~/projects/dotfiles -t ~ --no-folding --adopt claude omp herdr && git -C ~/projects/dotfiles diff
```

## Linux

`linux/setup.sh` is the Linux counterpart of the Brewfile + `install.sh`, for Ubuntu 24.04. It installs apt packages, plus helix, fzf, gh, bun, node, terraform and the aws CLI through mise, then runs `install.sh` and clones the oh-my-zsh prompt and line-editing addons. Run it as your user (it uses sudo for apt); it's idempotent. `.zshrc` only defines tool aliases (`tf`, `mux`, `oc`, the app shortcuts…) and the terraform/tmuxinator plugins where their tool is installed, so a machine without one has no dead alias.

`linux/Dockerfile` builds an image with all of it (copies this checkout, uncommitted changes included, to `~/dotfiles`).

```sh
docker build -f linux/Dockerfile -t dotfiles . && docker run --rm -it dotfiles
linux/check.sh   # build + check a login zsh loads cleanly and finds its tools
```

## Agent skills

Third-party skills aren't vendored. `agents/.agents/.skill-lock.json` (stowed to `~/.agents/.skill-lock.json`) records each one's GitHub source; `install.sh` runs `npx skills add` for any missing from `~/.agents/skills` (omp, codex, …) or `~/.claude/skills`. Add one with `npx skills add <owner/repo> -g -a codex claude-code -s <name>`, which also updates the lock; commit that. Own skills stay tracked in `claude/.claude/skills`.

## GitHub identities

`identities.conf` maps directory trees to a gh account, one `<dir> <gh user> [gitconfig]` per line; work trees go in the gitignored `identities.local.conf` (same format). `install.sh` writes each tree's `.envrc` (`GH_TOKEN` from `gh auth token -u <user>`, so `gh` and HTTPS git use that account under it) and runs `direnv allow`. The optional gitconfig (e.g. `~/.gitconfig-personal`, stowed from `git/`) is added to `~/.gitconfig` as an `includeIf "gitdir:<dir>/"`, so commits there use its name and email; `~/.gitconfig` itself isn't stowed. Every account needs `gh auth login` first. A repo with its own `.envrc` under a mapped tree needs `source_up` to keep the token.

## Theme

dark-tundra everywhere, accent soft burnt orange `#B87048` (brighter `#D4915E` for cursor, active labels, git status). Transparent backgrounds over ghostty `background-opacity 0.82`.

## Claude subscription

Default, planning, and review roles use `claude-bridge/claude-opus-5-5` through the installed `omp-agent-sdk-bridge` plugin. Planning and review retain high thinking effort. Log in through Claude Code (`claude`, then `/login`), not OMP's native Anthropic provider.

`omp/.omp/agent/claude-bridge.json` enforces subscription-only billing and disables Extra Usage. Credentials stay in Claude Code, outside dotfiles. Restart OMP after changing model roles; the native `anthropic/…` provider is separate and is not selected by these roles.

The bridge forwards only part of OMP's prompt and drops chisle's ruleset block, so `install.sh` links chisle's `SKILL.md` to `~/.omp/agent/APPEND_SYSTEM.md`, which the bridge does forward. `/chisle off` no longer removes those rules; delete the link instead.

## Keys

- tmux / herdr prefix `C-a`; `=` / `-` split, `hjkl` move, `HJKL` resize
- herdr: `prefix+f` sessionizer, `cmd+k` herdr-bar, `prefix+alt+r` reload omz in idle panes, `prefix+x x` close workspace, `prefix+x w` close pane
- tmux floats: `C-8` note, `C-9` omp, `C-0` shell
- helix: `space+m` mdview preview, `C-y` yazi
