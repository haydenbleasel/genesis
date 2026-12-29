# Genesis

Personal macOS bootstrap script. `init.sh` sources every file in `lib/` and calls their functions in order from `main`. There is no build step, test suite, or CI.

## Git

- Commit directly to `main`. Never create branches or pull requests.
- Use short, imperative commit subjects with no prefix, like `Disable hot corners` or `Update Brewfile`.

## Where things go

| Change | File |
| --- | --- |
| Homebrew formulae, casks, fonts, Mac App Store apps | `Brewfile` |
| Global npm packages | `lib/npm.sh` |
| VS Code extensions | `lib/vscode.sh` |
| macOS `defaults` | `lib/defaults.sh` |
| Dock apps and their order | `lib/dock.sh` |
| Node.js and nvm versions | `lib/nvm.sh` |
| Git config | `lib/git.sh` |
| Aliases, `PATH`, shell options | `lib/zshrc.sh` |
| Manual steps that can't be automated | `lib/postflight.sh` |

- Keep lists alphabetical within their section, except the Dock, where order is the layout.
- For a new step, add `lib/<name>.sh` with a single entry function, then source and call it in `init.sh`. Order matters: Homebrew comes before anything it installs (`dockutil`, `code`), and nvm comes before npm.
- Update `README.md` when a step is added, removed, or changes behavior. It links to the lists, so routine list edits don't need a README change.

## Script rules

- **Safe to rerun.** Every step must give the same result on a second run. Check before installing, and never append to a file without first removing what a previous run wrote.
- **Keep going on failure.** `init.sh` runs with `set -euo pipefail`, so an unguarded failure aborts everything after it. Wrap anything that can reasonably fail in `if ! ...; then echo "...; continuing"; fi`, and say what was skipped and why.
- **Bash 3.2.** A fresh Mac only has the system bash, so no associative arrays, `mapfile`, `${var,,}`, or `&>>`. Expanding an empty array under `set -u` is also an error there.
- **macOS tools.** `sed`, `awk`, and `grep` are the BSD versions. Don't rely on GNU flags.
- Quote expansions as `"${var}"`, declare function variables `local`, and comment the reason for anything non-obvious.
- No secrets or personal identity (name, email, keys). Sign-ins belong in `lib/postflight.sh`.

### `lib/zshrc.sh`

- Genesis owns only the block between `# >>> genesis >>>` and `# <<< genesis <<<`. Everything else in `~/.zshrc` belongs to the user, apart from adding `git` to the Oh My Zsh `plugins` array.
- The block is an unquoted heredoc, so escape `$` as `\$` for anything that should be evaluated by zsh later.
- Write through the existing file with `replace_file_contents`. Don't `mv` over it, which would break symlinked dotfiles.

## Checking changes

Don't run `init.sh` to test a change. It upgrades every Homebrew package, resets the Dock, and edits `~/.zshrc` on the real machine. The same goes for calling individual `configure_*` or `install_*` functions, unless asked.

Check syntax with the system bash:

```bash
for f in init.sh lib/*.sh; do /bin/bash -n "$f" || echo "FAILED: $f"; done
```

Run `shellcheck init.sh lib/*.sh` too if it's installed (it isn't in the Brewfile).

`lib/zshrc.sh` can be tested safely against a throwaway home directory. Run it twice to confirm the second run changes nothing:

```bash
tmp="$(mktemp -d)"
for i in 1 2; do
  HOME="$tmp" /bin/bash -c 'set -euo pipefail; source lib/zshrc.sh; configure_zshrc'
  cp "$tmp/.zshrc" "$tmp/run$i"
done
diff "$tmp/run1" "$tmp/run2" && zsh -n "$tmp/.zshrc" && echo OK
```
