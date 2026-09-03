#!/usr/bin/env bash
set -e

current_dir="${BASH_SOURCE[0]%/*}"
[[ "$current_dir" == "${BASH_SOURCE[0]}" || "$current_dir" == "." ]] && current_dir="$PWD"

for cmd in git; do
    command -v "$cmd" &>/dev/null || echo "Warning: '$cmd' is not installed."
done

config_file="$HOME/.config/git-sync.conf"
if [[ ! -f "$config_file" ]]; then
    mkdir -p "$(dirname "$config_file")"
    cat <<'EOF' > "$config_file"
# List git repository paths to sync automatically (one per line)
#
# Examples:
# ~/Projects/my-repo           # Full sync (pull & push)
# ~/Projects/2KAbhishek/*      # Wildcard: sync all repos under directory
# pull: ~/Reference/linux      # Pull only
# push: ~/Backups/vault        # Push only
# ~/Docs/wiki | pull           # Suffix mode syntax
EOF
fi

mkdir -p "$HOME/.local/bin"
ln -sfnv "$current_dir/git-sync.sh" "$HOME/.local/bin/git-sync"

echo "git-sync setup completed successfully!"
