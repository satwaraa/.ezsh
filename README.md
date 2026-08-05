# .ezsh

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Shell: zsh](https://img.shields.io/badge/Shell-zsh-89e051.svg)](https://www.zsh.org/)
[![Platform: macOS | Linux](https://img.shields.io/badge/Platform-macOS%20%7C%20Linux-lightgrey.svg)]()

A modular collection of zsh functions, aliases and background services for day-to-day
development — git shortcuts, project runners, compilers, remote SSH/VS Code helpers,
PostgreSQL scaffolding, and macOS network automation.

Everything is a plain `.sh` file under [functions/](functions/). `load.sh` sources them all
at shell startup, skipping files that don't apply to your OS. Adding a new command means
dropping in a file — there is no registry to update.

> **Pick your branch:** `main` for macOS, `linuxSupport` for Linux. See
> [Installation](#installation).

---

## Table of contents

- [Requirements](#requirements)
- [Installation](#installation)
- [How loading works](#how-loading-works)
- [Configuration](#configuration)
- [Command reference](#command-reference)
  - [Git](#git)
  - [Project runners & build](#project-runners--build)
  - [Compilers](#compilers)
  - [Editors & navigation](#editors--navigation)
  - [Files, disk & processes](#files-disk--processes)
  - [Batch execution](#batch-execution)
  - [Python](#python)
  - [Database](#database)
  - [Remote / SSH / Docker](#remote--ssh--docker)
  - [Electron](#electron)
  - [macOS only](#macos-only)
- [Alias reference](#alias-reference)
- [macOS background services](#macos-background-services)
- [Project structure](#project-structure)
- [Adding your own function](#adding-your-own-function)
- [Personalizing hardcoded values](#personalizing-hardcoded-values)
- [Known issues](#known-issues)
- [Troubleshooting](#troubleshooting)
- [Security notes](#security-notes)
- [Contributing](#contributing)
- [License](#license)

---

## Requirements

**Core**

- `zsh` — the loader and several functions use zsh-specific syntax (`read -rA`, `local -a`)
- `git`
- macOS or Linux (macOS-only functions are skipped automatically on Linux)

**Per-function dependencies.** Nothing is bundled; a function simply fails if its tool is
missing. Install only what you use.

| Tool | Needed by |
| --- | --- |
| [`exa`](https://github.com/ogham/exa) | `lt`, and the `l` / `la` / `ll` / `ls` aliases |
| [`zoxide`](https://github.com/ajeetdsouza/zoxide) (`z`) | `c`, `ce`, `nv` |
| `bun` / `bunx` | `prettify`, `tsc1`, `asarapp`, `run`, and the `prisma` / `expo` / `t` / `ts` aliases |
| [`uv`](https://github.com/astral-sh/uv) | `pins`, and the `pyvenv` / `pyreq` / `upyreq` aliases |
| `jq` | `code-remote`, `tsc1`, `run` |
| [`gum`](https://github.com/charmbracelet/gum) | `code-remote` (host picker), `run` (project picker) |
| `pm2` | `ptog`, `run` on `ecosystem.config.*` |
| `code` / `code-insiders` | `c`, `ce`, `mcode`, `code-remote`, `codeoracle` |
| `nvim` | `nv` |
| `adb` | `logAndroid` |
| `eas-cli` | `buildThisBitch` |
| `alembic` | `revision`, `upgrade_head` |
| `lsof` | `aquireport`, `create_tunnel` |
| GNU `parallel` | `recur -p` (optional — falls back to background jobs) |
| `gcc` / `g++` / `javac` | `gccc`, `gcpp`, `jc` |
| `go` / `cargo` / `php` / `composer` / `turbo` | `run`, per detected project type |
| `tree`, `rsync` | `tree` and `rcp` aliases |

---

## Installation

Two things to get right before you start:

- **The clone must land at `~/.ezsh`.** `load.sh`, the LaunchAgents and several functions
  reference that path directly.
- **Pick the branch for your platform.**

| Platform | Branch | What you get |
| --- | --- | --- |
| macOS | `main` | The baseline set of functions |
| Linux | `linuxSupport` | Everything in `main`, plus Linux-friendly fixes and extra functions |

Both branches carry the identical directory layout, and both ship `functions/mac/` — the
macOS-only helpers are gated at load time by `uname`, not by branch. `linuxSupport` adds
`lt`, `logAndroid`, `buildThisBitch`, `aquireport` and `c` / `ce` / `nv`, teaches `run` to
detect `Cargo.toml`, and stops the `pkill` alias from shadowing the system `pkill` binary.
Nothing in it is macOS-hostile, so it also works fine on a Mac if you want the newer
functions.

### Step 1 — clone the right branch

**macOS**

```bash
git clone -b main https://github.com/satwaraa/.ezsh.git ~/.ezsh
```

**Linux**

```bash
git clone -b linuxSupport https://github.com/satwaraa/.ezsh.git ~/.ezsh
```

**Either, detected automatically** — handy for a dotfiles bootstrap script:

```bash
[ "$(uname)" = "Darwin" ] && EZSH_BRANCH=main || EZSH_BRANCH=linuxSupport
git clone -b "$EZSH_BRANCH" https://github.com/satwaraa/.ezsh.git ~/.ezsh
```

### Step 2 — wire it into your shell

```bash
echo 'source ~/.ezsh/load.sh' >> ~/.zshrc
```

There is also an `install.sh` that appends the same line after a confirmation prompt, but
it currently fails under zsh — see [Known issues](#known-issues). The `echo` above is the
reliable path.

### Step 3 — create your config files

```bash
cp ~/.ezsh/.env.example    ~/.ezsh/.env
cp ~/.ezsh/.config.example ~/.ezsh/.config
chmod 600 ~/.ezsh/.env
```

Both files are optional — `load.sh` sources them only if present, and every function that
reads them has a fallback default. They are also gitignored, so your credentials never end
up in a commit.

### Step 4 — reload

```bash
source ~/.zshrc     # or, once loaded: reload
```

Verify with `which run` or `which gcm` — both should print a function body rather than
`not found`.

### Switching or updating branches later

Because the two branches carry the same file layout, moving between them is an ordinary
`git switch` in place — no reinstall, no `~/.zshrc` change:

```bash
cd ~/.ezsh
git fetch origin
git switch linuxSupport     # or: main
reload
```

To pull updates on the branch you're already on:

```bash
cd ~/.ezsh && git pull && reload
```

If `git switch` complains about local modifications, stash them first (`git stash`) — a
clone of this repo is also your live config, so uncommitted edits are your own tweaks.

---

## How loading works

[load.sh](load.sh) runs on every new shell and does three things:

1. Sources `~/.ezsh/.env` if it exists (secrets and per-machine settings).
2. Sources `~/.ezsh/.config` if it exists (which background services are enabled).
3. Walks `~/.ezsh/functions/` recursively and sources every `*.sh` file.

**Platform gating.** Directory names decide portability. Files under a `mac/` directory are
skipped unless `uname` reports `Darwin`; files under a `windows/` directory are skipped
unless the shell reports Cygwin/MinGW/MSYS. Everything else loads everywhere. That's why
`functions/mac/` exists as its own tree and why a Linux shell simply never sees `bright`,
`wifiname` or `lpu`.

Each file is sourced with errors suppressed (`2>/dev/null || true`), so one broken script
cannot stop your shell from starting. The flip side: syntax errors fail silently. If a
function you expect isn't there, source the file directly to see the error:

```bash
source ~/.ezsh/functions/path/to/file.sh
```

`load.sh` also sets `OS_TYPE` (the raw `uname` value), which a few functions branch on —
`gcpp`, for example, uses Homebrew's `g++-14` on macOS and plain `g++` elsewhere.

---

## Configuration

### `.env` — secrets and machine settings

Copy from [.env.example](.env.example). Sourced into your shell, so anything here is a real
environment variable.

| Variable | Used by | Notes |
| --- | --- | --- |
| `DOCKER_TLS_VERIFY`, `DOCKER_CERT_PATH`, `DOCKER_HOST` | Docker CLI, `removeremote` | The exports in `functions/docker/remote.sh` are commented out by default; uncomment them to auto-connect to a remote daemon |
| `PGUSER`, `PGPASSWORD`, `PGHOST`, `PGPORT`, `PGDATABASE` | `psql` and friends | Re-exported by `functions/psql/defaults.sh` |
| `POWERLEVEL9K_TRANSIENT_PROMPT`, `POWERLEVEL10K_TRANSIENT_PROMPT` | Powerlevel10k theme | Optional |
| `DNS_SERVER_ADDRESS` | `dnsmanage`, dynamic DNS service | Falls back to `8.8.8.8` |
| `WIFI_NAMES_EXACT` | dynamic DNS service | Comma-separated SSIDs, exact match |
| `WIFI_NAMES_SUBSTRING` | dynamic DNS service | Comma-separated SSID fragments |
| `LPU_USERNAME`, `LPU_PASSWORD` | `lpu`, auto-login service | Required for portal login |
| `LPU_PORTAL_URL`, `LPU_PORTAL_REFERER`, `LPU_PORTAL_ORIGIN`, `LPU_SERVER` | `lpu` | All have built-in defaults |
| `LPU_WIFI_NAMES_EXACT`, `LPU_WIFI_NAMES_SUBSTRING` | auto-login service | Default to `LPU` and `LPU,lpu` |
| `LPU_VERBOSE` | `lpu` | `true`/`1` for debug output on stderr |
| `LPU_OUTPUT_PASSWORD` | `lpu` | `true`/`1` prints the password in debug logs — insecure, leave unset |

### `.config` — service switches

Copy from [.config.example](.config.example). Every background service is **off by
default**; each one exits silently unless its own script name appears in this list.

```bash
# comma-separated, no spaces
ENABLED_SERVICES="dynamic_dns_service,lpu_auto_login"
```

| Value | Effect |
| --- | --- |
| `dynamic_dns_service` | Switch DNS servers based on the connected Wi‑Fi network |
| `lpu_auto_login` | Auto-authenticate against the LPU captive portal |

---

## Command reference

### Git

Beyond the ~50 short git aliases (see [Alias reference](#alias-reference)), these are real
functions with logic:

| Command | What it does |
| --- | --- |
| `gcm` | Checkout `master` if it exists, otherwise `main` |
| `gcd` | Checkout `dev`; prints `dev branch not found` instead of erroring |
| `gpo <branch>` | `git pull origin <branch>` |
| `gitrefresh` | `git fetch -p`, then `git branch -d` every local branch whose remote tracking branch is gone. Uses `-d`, so unmerged work is never deleted |
| `gitnuke` | **Destructive.** Force-deletes (`-D`) every local branch except `main`, `dev` and the current one. Unmerged commits are lost |
| `gdiff [git-diff-args] [--except <path>...]` | A diff that also shows untracked files, each rendered via `git diff --no-index` under a `# Untracked:` header. Skips lock files, `.DS_Store`, swap files and editor backups automatically. Paths after `--except` are excluded from both tracked and untracked output |

```bash
gdiff                                   # working tree + untracked files
gdiff --staged                          # staged changes only
gdiff --except dist docs/generated.md   # skip specific paths
```

### Project runners & build

| Command | What it does |
| --- | --- |
| `run [file]` | Detects the project type in the current directory and starts it. With a file argument, runs that file directly |
| `buildThisBitch <profile>` | Local Android EAS build. Wipes and recreates `~/eas_tmp`, `~/eas_work`, `~/eas_cache` first, then points EAS at them — a workaround for builds that fill up the system temp dir |
| `logAndroid` | Clears logcat, then tails it filtered to `ReactNative` and `ReactNativeJS` only |
| `ptog` | Toggle pm2: stops everything if anything is online, otherwise starts all |
| `prettify [dir]` | `bunx prettier --write` over `js,jsx,ts,tsx,json` in the current dir or the given one |
| `prettierconfig` | Write an opinionated `.prettierrc` (4-space tabs, double quotes, semicolons, 90 cols, trailing commas) |
| `tsc1 <file>` | Type-check one TypeScript file against the project tsconfig by generating a temp config with `include` narrowed to that file. **Note:** the project root is hardcoded — see [Personalizing hardcoded values](#personalizing-hardcoded-values) |

`run`'s detection order, when called with no argument:

1. `ecosystem.config.{js,cjs,mjs}` → if other project files also exist, `gum` prompts you to
   choose; otherwise `pm2 start`
2. `composer.json` → first of `serve` / `start` / `dev`, else `php artisan serve`, else
   `php -S localhost:9999`
3. `package.json` → `turbo run build` when `turbo.json` is present, otherwise `bun dev` or
   `bun start`
4. `turbo.json` → `turbo run build`
5. `go.mod` → `go run ./main.go`, or the first `main.go` found under `cmd/`
6. `Cargo.toml` → `cargo run`

With a file argument it dispatches on extension: `.ts` → `ts-node`, `.js/.cjs/.mjs` →
`node`, `.go` → `go run`, `.php` → `php -S localhost:9999`, and `package.json` /
`composer.json` / `ecosystem.config.*` route into the matching branch above.

### Compilers

Each of these compiles, runs, and deletes the build artifact — throwaway single-file
workflows. The extension is optional.

| Command | Equivalent |
| --- | --- |
| `gccc <file>` | `gcc -o f f.c && ./f && rm f` |
| `gcpp <file>` | `g++ -std=c++11 -o f f.cpp && ./f && rm f` (Homebrew `g++-14` on macOS) |
| `jc <file>` | `javac f.java && java f && rm f.class` |

```bash
gcpp solution        # or: gcpp solution.cpp
```

### Editors & navigation

The first three jump with `zoxide`, so the argument is a fuzzy directory query, not a path.

| Command | What it does |
| --- | --- |
| `c <query>` | `z` to the directory, then `code .` |
| `ce <query>` | Same, then closes the terminal (`exit`). Handles zoxide's "already in the only match" case |
| `nv <query>` | `z` to the directory, then `nvim .` |
| `mcode <dir>...` | Open each argument in its own new VS Code window (`code -n`) |
| `lt [options]` | Directory tree via `exa`, with `node_modules`, `.git`, `dist`, `build`, `__pycache__`, `.venv` and `vendor` pruned |

`lt` options: `--nofiles` (directories only), `--all` / `--dotfiles` (include hidden),
`--ignore <name>...` or `--ignore {a,b,c}` (extra patterns), `-h` / `--help`.

```bash
lt --nofiles
lt --all --ignore {coverage,tmp,cache}
```

### Files, disk & processes

| Command | What it does |
| --- | --- |
| `checksize [dir]` | Top-level disk usage, largest first. Defaults to `$HOME` |
| `aquireport <port>` | `kill -9` whatever is listening on that port |
| `compare_folders <a> <b>` | Compares the two trees by relative file path and writes the differences into `./output/<folder>/{extra,missing}/`, preserving structure, while printing a summary |

### Batch execution

`recur` runs one command across many directories — the workhorse for monorepos and
directories full of sibling repos.

```bash
recur [flags] -- <command ...>
```

| Flag | Effect |
| --- | --- |
| `-p`, `--parallel` | Run concurrently (GNU `parallel` if installed, else background jobs) |
| `-j N`, `--jobs N` | Cap parallel jobs (requires GNU `parallel`) |
| `-r`, `--recursive` | Descend into nested directories, not just immediate children |
| `--max-depth N` | Limit recursion depth |
| `--exclude <pattern>` | Add an exclusion (repeatable) |
| `-n`, `--dry-run` | Show what would run without running it |
| `-L`, `--list` | With `-n`, list target directories only |
| `-x`, `--expand` | With `-n`, show the fully expanded per-directory commands |
| `-v`, `--verbose` | Print a header per directory as it runs |
| `-f`, `--force` | Skip the confirmation prompt for destructive commands |
| `-h`, `--help` | Usage |

Excluded by default: `.git`, `node_modules`, `.venv`, `.env`, `.envs`, `.env.d`, `dist`,
`build`, `target`, `.cache`, `.mypy_cache`, `.pytest_cache`, `.terraform`, `.idea`,
`.vscode`.

Commands containing shell metacharacters, pipes or globs are run through `eval`; simple
argument lists are executed directly. A recursive `rm` prompts for confirmation unless
`-f` is passed. Failures don't abort the run — every failing directory is listed at the
end and the exit status is non-zero.

```bash
recur -n -L -- git status                 # which directories would be touched
recur -- git pull --rebase                # update every repo in this directory
recur -p -j 4 -- bun install              # 4 at a time
recur -r --max-depth 2 -- git gc --quiet
```

### Python

| Command | What it does |
| --- | --- |
| `pins <package>` | `uv pip install <package>`, then rewrite `requirements.txt` from the resulting env |
| `revision "<message>"` | `alembic revision --autogenerate -m "<message>" && alembic upgrade head` |
| `upgrade_head` | `alembic upgrade head` |

See also the `pyvenv`, `activate`, `pyreq`, `upyreq` and `p` aliases.

### Database

Both of these **print SQL to stdout** rather than executing it — review it, then pipe it
into `psql` yourself.

| Command | What it does |
| --- | --- |
| `psql_setup [-u user -p pass -d db [-c connstring]]` | Emits `CREATE USER` / `CREATE DATABASE` / `GRANT`, and prints the resulting connection string to stderr. With no flags it prompts interactively (password input is hidden) |
| `psql_teardown -u user -d db` | Emits `DROP DATABASE IF EXISTS` / `DROP USER IF EXISTS` |

```bash
psql_setup -u appuser -p secret -d appdb | psql
```

### Remote / SSH / Docker

| Command | What it does |
| --- | --- |
| `code-remote [-H host] [-f folder] [-l] [-h]` | Open VS Code against an SSH remote. With no arguments, lists the hosts from `~/.ssh/config` in a `gum` picker. Remembers the last host and each host's folder in `~/.ezsh/.temp/.code-remote-config.json`. Aliased to `coder` |
| `codeoracle [dir]` | Open a fixed remote host in VS Code. Host and default directory are hardcoded — see [Personalizing hardcoded values](#personalizing-hardcoded-values) |
| `create_tunnel <name> <remote_port> <host_port>` | Background SSH port-forward with a named control socket under `~/.ssh/sockets/`. Refuses to start if the local port is busy, and shows the command for confirmation first |
| `kill_tunnel <name>` | Tear down a tunnel via `ssh -O exit` and remove its socket |
| `removeremote` | Unset every `DOCKER_*` variable in the current shell, reverting to the local daemon |

Set `execWithoutConfirmation=true` to skip the tunnel confirmation prompts. `create_tunnel`
and `kill_tunnel` both default to the SSH host alias `oracle`.

### Electron

| Command | What it does |
| --- | --- |
| `asarapp -f <name>.app` | Extract `<name>.app/Contents/Resources/app.asar` into `<name>_asar/` |
| `asarapp -i <name>_asar` | Pack the directory back into the app, first saving a timestamped `app_backup_<ts>.asar` beside the original |

### macOS only

Loaded only when `uname` is `Darwin`.

| Command | What it does |
| --- | --- |
| `wifiname` | Current SSID, via `ipconfig getsummary en0` with an `airport` fallback |
| `bright` | Remap the F1/F2-style brightness keys with `hidutil` |
| `chromeswipe` | Toggle Chrome's two-finger swipe navigation |
| `cleardock` | Empty the Dock's persistent apps and restart it |
| `disablekeyhold` | Disable press-and-hold accent popups so key repeat works everywhere |
| `touchidsudo` | Append `pam_tid.so` to `/etc/pam.d/sudo` so `sudo` accepts Touch ID |
| `dnsmanage [interface] [matched] [dns]` | Set the interface's DNS to `$DNS_SERVER_ADDRESS` when `matched` is `true`, otherwise clear it back to DHCP. Idempotent, and logs to `~/.ezsh/logs/dynamic_dns.log` |
| `lpu [login\|logout\|status]` | LPU captive-portal client, defaulting to `login`. Checks `generate_204` first and no-ops if already online. Reads `LPU_USERNAME` / `LPU_PASSWORD` from `.env`; on an ambiguous response it saves the HTML to `/tmp/lpu_login_response_$$.html` |
| `launchagenthandler <subcommand>` | Manage this repo's LaunchAgents — see below |

`touchidsudo` edits a system PAM file. Take a backup of `/etc/pam.d/sudo` first; a
malformed entry there can lock you out of `sudo`.

---

## Alias reference

Defined in [functions/common/alias.sh](functions/common/alias.sh).

**Navigation** — `..`, `...`, `....`, `.2`, `.3`, `.4`, `.5`, `ws` (→ `~/Workspace`),
`h` (history), `j` (jobs), `reload` (re-source `~/.zshrc`)

**Listing** — `l`, `la`, `ll`, `ls` (all `exa`-based), `tree` (`tree --gitignore`)

**Git** — `g`, `ga`, `gaa`, `gap`, `gb`, `gba`, `gbd`, `gc`, `gca`, `gcan`, `gcmmsg`, `gcl`,
`gco`, `gcb`, `gd`, `gds`, `gf`, `gfa`, `gl`, `glog`, `glola`, `gp`, `gpf`, `gpl`, `grv`,
`grs`, `grss`, `gs`, `gsh`, `gst`, `gstp`, `gstl`, `gsw`, `gswc`, `gtags`

Plus a few composites: `gunstage` (unstage), `gignored` / `guntracked` (list files),
`gwip` (stage everything and commit `wip`), `gunwip` (undo that commit, only if the last
message is exactly `wip`).

**Python** — `python` → `python3`, `pyvenv` (`uv venv` + activate), `activate`,
`pyreq` (install from `requirements.txt`), `upyreq` (freeze to it), `p` (venv + install + run)

**JS/tooling** — `prisma`, `prismaup` (generate + `db push --accept-data-loss`), `expo`,
`t` (`ts-node`), `ts` (`tsx`), `nx` (`pnpm nx`), `icode` (`code-insiders`), `coder`
(`code-remote`)

**Docker** — `dps`, `dpa`, `dimgs`, `dsts`, `dcd` (compose down), `dcud` (up detached),
`dcubd` (up, build, detached)

**Misc** — `rcp` (`rsync -avhztP`), `storageSense` (top 10 largest paths, needs sudo),
`balatro`

Also set, in [functions/common/](functions/common/): zsh history is deduplicated and shared
across sessions (`HIST_IGNORE_ALL_DUPS`, `INC_APPEND_HISTORY`, `SHARE_HISTORY`), and arrow
keys are bound to history/character movement.

---

## macOS background services

Two LaunchAgents live in [services/mac/wifi/](services/mac/wifi/). Both trigger on Wi‑Fi
changes via `WatchPaths` on the system network preference plists, and both exit immediately
unless enabled in `.config` — installing an agent is not enough to activate it.

| Service | Behavior |
| --- | --- |
| `dynamic_dns_service` | Reads the current SSID, matches it against `WIFI_NAMES_EXACT` / `WIFI_NAMES_SUBSTRING`, and sets DNS to `$DNS_SERVER_ADDRESS` on a match or clears it to DHCP otherwise |
| `lpu_auto_login` | On an LPU network, checks `lpu status` and runs `lpu login` if captive, then verifies the result |

Install and manage them with `launchagenthandler`, which copies each plist to
`~/Library/LaunchAgents/com.ezsh.<name>.plist` and loads it:

```bash
launchagenthandler loadall          # install and load every service
launchagenthandler load <name>      # a single service
launchagenthandler unload <name>
launchagenthandler unloadall        # unload and delete all com.ezsh.* agents
launchagenthandler list             # every plist in ~/Library/LaunchAgents
launchagenthandler active           # currently loaded agents
```

`launchagenthandler` expects `services/mac/<name>/<name>.plist`, whereas the two shipped
plists live in `services/mac/wifi/`. Either move them into matching per-service directories
or install manually:

```bash
cp services/mac/wifi/lpu_auto_login.plist ~/Library/LaunchAgents/com.ezsh.lpu.autologin.plist
launchctl load ~/Library/LaunchAgents/com.ezsh.lpu.autologin.plist
```

Logs land in `~/.ezsh/logs/` (gitignored):

```bash
tail -f ~/.ezsh/logs/dynamic_dns.log
tail -f ~/.ezsh/logs/lpu_auto_login.log
tail -f ~/.ezsh/logs/*_stderr.log
```

**Before enabling either service, edit the plists.** Both hardcode
`/Users/neohbz/...` in `ProgramArguments`, `StandardOutPath` and `StandardErrorPath`;
replace that with your own home directory.

---

## Project structure

```
.ezsh/
├── functions/
│   ├── common/          # aliases, exports, keybindings
│   ├── git/             # gcd gcm gpo gdiff gitrefresh gitnuke
│   ├── code/            # code-remote
│   ├── compiler/        # gccc gcpp jc
│   ├── tsc/             # tsc1
│   ├── psql/            # psql_setup psql_teardown, PG defaults
│   ├── docker/          # removeremote
│   ├── ssh/             # tunnels, codeoracle
│   ├── mac/             # Darwin-only: wifi, DNS, dock, brightness, LPU portal
│   └── *.sh             # cross-platform: run, recur, lt, editor, prettify, ...
├── services/
│   └── mac/wifi/        # LaunchAgent plists + their driver scripts
├── logs/                # service logs (gitignored, created on demand)
├── load.sh              # sourced from ~/.zshrc
├── install.sh           # appends the source line to ~/.zshrc
├── .env.example         # copy to .env
└── .config.example      # copy to .config
```

---

## Adding your own function

1. Create a file under `functions/`. Grouping is by directory and purely cosmetic — except
   for `mac/` and `windows/`, which control platform gating.
2. Define a function (or an alias) in it. One concern per file keeps things greppable.
3. `reload`.

```bash
cat > ~/.ezsh/functions/hello.sh <<'EOF'
hello() {
  echo "hello, ${1:-world}"
}
EOF
reload
hello there
```

Conventions worth following, based on what's already here:

- Validate arguments and `return 1` with a usage line rather than failing halfway
- Read configuration as `${VAR:-default}` so the function works without a `.env`
- Put anything platform-specific in `functions/mac/` (or branch on `$OS_TYPE`)
- Guard destructive operations behind a confirmation prompt, with a `--force` escape hatch
- Keep secrets in `.env`, never in a function

---

## Personalizing hardcoded values

This repo started as one person's dotfiles, and a few paths are still specific to that
machine. Change these before using the affected commands:

| Location | Hardcoded value |
| --- | --- |
| [functions/tsc/tsc1.sh](functions/tsc/tsc1.sh) | `project_root` points at `~/Workspace/manifest_unified_prisma/manifest-mobile-app` |
| [functions/ssh/codeoracle.sh](functions/ssh/codeoracle.sh) | SSH target `codex@satwaraa`, base dir `/home/codex/mount` |
| [functions/ssh/tunnel.sh](functions/ssh/tunnel.sh) | `remote_host="oracle"` in both `create_tunnel` and `kill_tunnel` |
| [services/mac/wifi/](services/mac/wifi/) | Absolute `/Users/neohbz/` paths in both plists |
| [functions/common/alias.sh](functions/common/alias.sh) | `ws` → `~/Workspace`, `balatro` → a Steam path |
| [functions/code/code-remote.sh](functions/code/code-remote.sh) | `default_base_dir="/home"` |

---

## Known issues

- **`install.sh` fails under zsh.** It uses `read -p "prompt" var`, but in zsh `-p` means
  "read from the coprocess", so the call errors with `no coprocess` and the script reports
  `Operation cancelled by user` without writing anything. Append the source line manually,
  or change that line to `read "confirm?Confirm adding this line? (y/n): "`.
- **`launchagenthandler` and the shipped plists disagree on layout** — see
  [macOS background services](#macos-background-services).
- **`code-remote`'s config keys contain a literal tab** (`last_host` followed by a tab), a
  typo that is self-consistent within the function, so `-l` works but the JSON looks odd if
  you inspect it by hand.
- **`lt`'s default ignore list has a stray comma**, producing a `.venv,` pattern instead of
  `.venv`. Harmless, but `.venv` isn't actually pruned.
- **`gcpp` pins `g++-14`** at the Apple-Silicon Homebrew prefix (`/opt/homebrew/bin`) on
  macOS. Intel Macs and other GCC versions need an edit.

---

## Troubleshooting

**Functions aren't defined after opening a shell**

```bash
grep -n 'load.sh' ~/.zshrc          # is the loader wired up?
source ~/.ezsh/load.sh              # load it by hand
which run                           # is a specific function present?
```

**One specific function is missing.** `load.sh` swallows errors, so source the file
directly to see what's wrong:

```bash
source ~/.ezsh/functions/path/to/file.sh
```

**A macOS function is missing on macOS.** Confirm the OS check passes:

```bash
uname                                # must print Darwin
```

**A service isn't firing**

```bash
grep ENABLED_SERVICES ~/.ezsh/.config       # must list the script's own name
launchagenthandler active                   # is the agent loaded?
tail -20 ~/.ezsh/logs/*_stderr.log          # usually a bad path in the plist
```

**Environment variables are empty**

```bash
ls -l ~/.ezsh/.env                  # does it exist?
source ~/.ezsh/.env && echo "$PGHOST"
```

**A `.env` edit hasn't taken effect.** `.env` is read at shell startup only. Run `reload`;
LaunchAgents, by contrast, re-read it on every trigger.

---

## Security notes

- `.env` and `.config` are gitignored. Keep it that way — `.env` holds portal and database
  credentials.
- `chmod 600 ~/.ezsh/.env`.
- Leave `LPU_OUTPUT_PASSWORD` unset. Setting it writes your password into debug output.
- `gitnuke` force-deletes branches and `aquireport` sends `SIGKILL`; neither asks first.
- `touchidsudo` modifies `/etc/pam.d/sudo`. Back it up before running.
- `prismaup` runs `db push --accept-data-loss`. Not for anything you care about.

---

## Contributing

1. Fork and branch: `git checkout -b feature/my-function`
2. Follow the conventions in [Adding your own function](#adding-your-own-function)
3. Test in a fresh shell (`zsh -l`) so you catch load-order problems
4. Document the command in this README's reference tables
5. Open a pull request

---

## License

MIT.

## Credits

Originally written by **NeoHBz** — [@NeoHBz](https://github.com/NeoHBz) —
at [NeoHBz/.ezsh](https://github.com/NeoHBz/.ezsh).

This fork is maintained by **satwaraa** — [@satwaraa](https://github.com/satwaraa) — and is
where the `linuxSupport` branch lives.

Issues and feature requests: <https://github.com/satwaraa/.ezsh/issues>
