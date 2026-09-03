#!/usr/bin/env bash

config_file="$HOME/.config/git-sync.conf"

case "$1" in
    "config" | "c" | "--config" | "-c")
        ${EDITOR:-vim} "$config_file"
        exit 0
        ;;
esac

if [ ! -f "$config_file" ]; then
    echo "Config file $config_file not found."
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
                echo "Warning: Directory '$base_dir' not found. Skipping wildcard." >&2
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
                echo "Warning: '$path' is not a valid git repository. Skipping." >&2
            fi
        fi
    done <"$config"
}

load_repos "$config_file"

for item in "${REPOS[@]}"; do
    IFS='|' read -r repo_path repo_mode <<< "$item"
    (
        cd "$repo_path" || exit 1
        if [[ "$repo_mode" == "sync" || "$repo_mode" == "pull" ]]; then
            if ! git pull --rebase --autostash >/dev/null 2>&1; then
                git rebase --abort >/dev/null 2>&1 || true
            fi
        fi
        if [[ "$repo_mode" == "sync" || "$repo_mode" == "push" ]]; then
            git push >/dev/null 2>&1 || true
        fi
    ) &
done

wait
