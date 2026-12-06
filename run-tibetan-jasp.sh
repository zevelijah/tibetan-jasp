#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
app="$repo_root/build/Desktop/JASP"
user_root="$repo_root/build/preview-user"

if [[ ! -x "$app" ]]; then
	echo "JASP executable not found or not executable: $app" >&2
	echo "Build it first with: cmake --build build --target JASP" >&2
	exit 1
fi

mkdir -p "$user_root/config" "$user_root/data" "$user_root/cache"

export XDG_CONFIG_HOME="$user_root/config"
export XDG_DATA_HOME="$user_root/data"
export XDG_CACHE_HOME="$user_root/cache"

exec "$app" "$@"
