#!/usr/bin/env bash
set -e

config_file="$HOME/.config/git-sync.conf"
CLI_MODE=""
QUIET=false
MAX_PARALLEL=${GIT_SYNC_PARALLEL:-8}

display_help() {
    cat << 'EOF'
git-sync: Hassle-free automated Git repository syncing 🐙🔄

Usage:
  git-sync [options]
  git-sync config

Options:
  -p, --pull      Pull only (skip pushing)
  -P, --push      Push only (skip pulling)
  -q, --quiet     Silent mode (no terminal output, ideal for cron)
  -c, --config    Open configuration file in $EDITOR
  -h, --help      Show this help message

Configuration format (~/.config/git-sync.conf):
  ~/Projects/dots2k             # Full sync (pull & push)
  ~/Projects/2KAbhishek/*       # Wildcard: sync all repos in directory
  pull: ~/Reference/linux       # Pull only
  push: ~/Backups/vault         # Push only
  ~/Docs/wiki | pull            # Suffix mode syntax
EOF
}

# Parse CLI arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        "config" | "c" | "--config" | "-c")
            ${EDITOR:-vim} "$config_file"
            exit 0
            ;;
        "-p" | "--pull")
            CLI_MODE="pull"
            shift
            ;;
        "-P" | "--push")
            CLI_MODE="push"
            shift
            ;;
        "-q" | "--quiet")
            QUIET=true
            shift
            ;;
        "-h" | "--help")
            display_help
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            echo "Run 'git-sync --help' for usage." >&2
            exit 1
            ;;
    esac
done

if [ ! -f "$config_file" ]; then
    echo "Config file $config_file not found." >&2
    exit 1
fi

load_repos() {
    local config="$1"
    REPOS=()
    declare -A repo_index

    while IFS= read -r line || [[ -n "$line" ]]; do
        # Trim leading and trailing whitespace
        line="${line#"${line%%[![:space:]]*}"}"
        line="${line%"${line##*[![:space:]]}"}"

        # Skip empty lines and comments
        [[ -z "$line" || "$line" == \#* ]] && continue

        local mode="sync"
        local path="$line"

        # Mode prefix (e.g. "pull: path" or "pull path")
        if [[ "$path" =~ ^(pull|push):[[:space:]]*(.*)$ ]]; then
            mode="${BASH_REMATCH[1]}"
            path="${BASH_REMATCH[2]}"
        elif [[ "$path" =~ ^(pull|push)[[:space:]]+(.*)$ ]]; then
            mode="${BASH_REMATCH[1]}"
            path="${BASH_REMATCH[2]}"
        # Mode suffix (e.g. "path | pull" or "path:pull")
        elif [[ "$path" =~ ^(.*)[[:space:]]*\|[[:space:]]*(pull|push)$ ]]; then
            path="${BASH_REMATCH[1]}"
            mode="${BASH_REMATCH[2]}"
        elif [[ "$path" =~ ^(.*):(pull|push)$ ]]; then
            path="${BASH_REMATCH[1]}"
            mode="${BASH_REMATCH[2]}"
        fi

        # Clean and expand path
        path="${path#"${path%%[![:space:]]*}"}"
        path="${path%"${path##*[![:space:]]}"}"
        path="${path/#\~/$HOME}"
        path="${path/#\$HOME/$HOME}"
        path="${path/#\$\{HOME\}/$HOME}"

        # Wildcard directory matching (e.g. ~/Projects/*)
        if [[ "$path" == *\/\* || "$path" == *\* ]]; then
            local base_dir="${path%\*}"
            base_dir="${base_dir%/}"
            if [[ -d "$base_dir" ]]; then
                for sub in "$base_dir"/*; do
                    if [[ -d "$sub/.git" && -z "${repo_index[$sub]:-}" ]]; then
                        repo_index["$sub"]="${#REPOS[@]}"
                        REPOS+=("$sub|$mode")
                    fi
                done
            else
                [[ "$QUIET" != true ]] && echo "Warning: Directory '$base_dir' not found. Skipping wildcard." >&2
            fi
        else
            if [[ -d "$path/.git" ]]; then
                if [[ -n "${repo_index[$path]:-}" ]]; then
                    local idx="${repo_index[$path]}"
                    REPOS[idx]="$path|$mode"
                else
                    repo_index["$path"]="${#REPOS[@]}"
                    REPOS+=("$path|$mode")
                fi
            else
                [[ "$QUIET" != true ]] && echo "Warning: '$path' is not a valid git repository. Skipping." >&2
            fi
        fi
    done <"$config"
}

sync_repo() {
    local repo="$1"
    local mode="$2"
    local name="${repo##*/}"

    (
        cd "$repo" || exit 1
        local pulled=false
        local pushed=false
        local err=""

        if [[ "$mode" == "sync" || "$mode" == "pull" ]]; then
            if ! git pull --rebase --autostash >/dev/null 2>&1; then
                git rebase --abort >/dev/null 2>&1 || true
                err="pull failed (rebase aborted)"
            else
                pulled=true
            fi
        fi

        if [[ -z "$err" && ("$mode" == "sync" || "$mode" == "push") ]]; then
            if ! git push >/dev/null 2>&1; then
                err="push failed"
            else
                pushed=true
            fi
        fi

        if [[ "$QUIET" != true ]]; then
            if [[ -n "$err" ]]; then
                printf "\033[31m✗\033[0m %-25s \033[31m(%s)\033[0m\n" "$name" "$err"
            elif [[ "$pulled" == true && "$pushed" == true ]]; then
                printf "\033[32m✓\033[0m %-25s \033[32m(synced)\033[0m\n" "$name"
            elif [[ "$pulled" == true ]]; then
                printf "\033[36m↓\033[0m %-25s \033[36m(pulled)\033[0m\n" "$name"
            elif [[ "$pushed" == true ]]; then
                printf "\033[33m↑\033[0m %-25s \033[33m(pushed)\033[0m\n" "$name"
            fi
        fi
    )
}

load_repos "$config_file"

if [[ ${#REPOS[@]} -eq 0 ]]; then
    [[ "$QUIET" != true ]] && echo "No repositories to sync."
    exit 0
fi

if [[ "$QUIET" != true ]]; then
    mode_desc="Syncing"
    [[ "$CLI_MODE" == "pull" ]] && mode_desc="Pulling"
    [[ "$CLI_MODE" == "push" ]] && mode_desc="Pushing"
    echo -e "\033[32;1m🔄 git-sync:\033[0m $mode_desc ${#REPOS[@]} repositories ($MAX_PARALLEL parallel)..."
fi

start_time=$(date +%s%N 2>/dev/null || date +%s)

for item in "${REPOS[@]}"; do
    IFS='|' read -r repo_path repo_mode <<< "$item"
    target_mode="${CLI_MODE:-$repo_mode}"

    # Limit concurrency
    while (( $(jobs -r -p 2>/dev/null | wc -l) >= MAX_PARALLEL )); do
        sleep 0.05
    done

    sync_repo "$repo_path" "$target_mode" &
done

wait

if [[ "$QUIET" != true ]]; then
    end_time=$(date +%s%N 2>/dev/null || date +%s)
    elapsed=""
    if [[ ${#start_time} -gt 10 && ${#end_time} -gt 10 ]]; then
        elapsed=$(echo "scale=2; ($end_time - $start_time) / 1000000000" | bc 2>/dev/null || echo "")
    fi
    if [[ -n "$elapsed" ]]; then
        echo -e "\n\033[32;1m✨ Complete!\033[0m Processed ${#REPOS[@]} repositories in ${elapsed}s."
    else
        echo -e "\n\033[32;1m✨ Complete!\033[0m Processed ${#REPOS[@]} repositories."
    fi
fi
