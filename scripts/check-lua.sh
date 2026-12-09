#!/usr/bin/env sh
set -eu

compiler="${LUA_COMPILER:-luac5.1}"
command -v "$compiler" >/dev/null 2>&1 || {
    echo "Missing Lua compiler: $compiler" >&2
    exit 2
}

find mods tests -type f -name '*.lua' ! -path 'mods/mobkit/behaviors2override.lua' -exec sh -c '
    compiler="$1"
    shift
    for file do
        "$compiler" -p "$file" || exit 1
    done
' sh "$compiler" {} +

echo "Lua syntax: OK"
