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

while IFS= read -r repo_path || [[ -n "$repo_path" ]]; do
    # Trim leading and trailing whitespace
    repo_path="${repo_path#"${repo_path%%[![:space:]]*}"}"
    repo_path="${repo_path%"${repo_path##*[![:space:]]}"}"

    # Skip empty lines and comments
    [[ -z "$repo_path" || "$repo_path" == \#* ]] && continue

    # Safe path expansion (~, $HOME, ${HOME})
    repo_path="${repo_path/#\~/$HOME}"
    repo_path="${repo_path/#\$HOME/$HOME}"
    repo_path="${repo_path/#\$\{HOME\}/$HOME}"

    if [[ ! -d "$repo_path/.git" ]]; then
        echo "Warning: '$repo_path' is not a valid git repository. Skipping." >&2
        continue
    fi

    (
        cd "$repo_path" || exit 1
        if git pull --rebase --autostash >/dev/null 2>&1; then
            git push >/dev/null 2>&1
        else
            git rebase --abort >/dev/null 2>&1 || true
        fi
    ) &
done <"$config_file"

wait
