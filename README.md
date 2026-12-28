<div align = "center">

<h1><a href="https://github.com/2kabhishek/git-sync">git-sync</a></h1>

<a href="https://github.com/2KAbhishek/git-sync/blob/main/LICENSE">
<img alt="License" src="https://img.shields.io/github/license/2kabhishek/git-sync?style=flat&color=eee&label="> </a>

<a href="https://github.com/2KAbhishek/git-sync/graphs/contributors">
<img alt="People" src="https://img.shields.io/github/contributors/2kabhishek/git-sync?style=flat&color=ffaaf2&label=People"> </a>

<a href="https://github.com/2KAbhishek/git-sync/stargazers">
<img alt="Stars" src="https://img.shields.io/github/stars/2kabhishek/git-sync?style=flat&color=98c379&label=Stars"></a>

<a href="https://github.com/2KAbhishek/git-sync/network/members">
<img alt="Forks" src="https://img.shields.io/github/forks/2kabhishek/git-sync?style=flat&color=66a8e0&label=Forks"> </a>

<a href="https://github.com/2KAbhishek/git-sync/watchers">
<img alt="Watches" src="https://img.shields.io/github/watchers/2kabhishek/git-sync?style=flat&color=f5d08b&label=Watches"> </a>

<a href="https://github.com/2KAbhishek/git-sync/pulse">
<img alt="Last Updated" src="https://img.shields.io/github/last-commit/2kabhishek/git-sync?style=flat&color=e06c75&label="> </a>

<h3>Hassle Free Git Syncing 🐙🔄</h3>

</div>

git-sync is a simple tool that silently syncs all your git repos.

If you have a bunch of git repos to maintain and switch devices often, a lot of time is wasted on syncing those repos.

This is as simple as running `git-sync`

## ✨ Features

- **Fast & Parallelized**: Concurrently syncs multiple repositories in parallel
- **Wildcard / Batch Syncing**: Sync entire directories with `~/Projects/*`
- **Per-Repository Modes**: Configure individual repos for `pull-only`, `push-only`, or full `sync`
- **Directional CLI Flags**: Force `--pull` or `--push` across all repositories on demand
- **Quiet Mode**: Run silently (`-q`) in the background via cron or terminal hooks
- **Safe Rebasing**: Aborts and restores clean repo state if merge conflicts occur

## Setup

### ⚡ Configuration

Config file located at: `~/.config/git-sync.conf`

```text
# Full sync (pull & push)
~/Projects/dots2k

# Wildcard batch: discovers all git repositories in directory
~/Projects/2KAbhishek/*

# Pull only (e.g. reference or upstream repos)
pull: ~/Reference/linux
# or suffix syntax:
~/Docs/wiki | pull

# Push only (e.g. automated backups or log repos)
push: ~/Backups/vault
# or suffix syntax:
~/Backups/notes | push
```

### 🚀 Installation

#### 🍺 Homebrew (macOS arm64 & Linux)

```bash
brew install 2KAbhishek/tap/git-sync
```

#### 🛠️ From Source

```bash
git clone https://github.com/2kabhishek/git-sync
cd git-sync

# Automated setup
./setup.sh

# Or manual symlink
ln -sfnv "$PWD/git-sync.sh" ~/.local/bin/git-sync
```

### 💻 Usage

```bash
# Sync all repositories according to config modes
git-sync

# Pull only across all repositories
git-sync -p
git-sync --pull

# Push only across all repositories
git-sync -P
git-sync --push

# Silent mode (no output, ideal for cron jobs)
git-sync -q
git-sync --quiet

# Open configuration file in $EDITOR
git-sync config
git-sync -c

# Show help & options
git-sync --help
```

##  Behind The Code

### 🌈 Inspiration

Maintaining all of the repos I have was becoming a major hassle, faced some issues too, needed a tool to do this quietly.

### 💡 Challenges/Learnings

- I learned about using `IFS` for reading data for files
- Used `case` for command line flags in bash

### 🧰 Tooling

- [Macfiles](https://github.com/2kabhishek/Macfiles) — Dev Environment
- [nvim2k](https://github.com/2kabhishek/nvim2k) — Personalized Editor

### 🔍 More Info

- [entry](https://github.com/2kabhishek/entry) — Make daily entries
- [committer](https://github.com/2kabhishek/committer) — Easy commits and backups

<hr>

<div align="center">

<strong>⭐ hit the star button if you found this useful ⭐</strong><br>

<a href="https://github.com/2KAbhishek/git-sync">Source</a>
| <a href="https://2kabhishek.github.io/blog" target="_blank">Blog </a>
| <a href="https://twitter.com/2kabhishek" target="_blank">Twitter </a>
| <a href="https://linkedin.com/in/2kabhishek" target="_blank">LinkedIn </a>
| <a href="https://2kabhishek.github.io/links" target="_blank">More Links </a>
| <a href="https://2kabhishek.github.io/projects" target="_blank">Other Projects </a>

</div>

