#!/usr/bin/env bash
# PreToolUse hook: deny Edit/Write on a symlink. These tools replace the link
# with a regular file; the edit must go to the link's real target instead.
path=$(jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')
[ -n "$path" ] && [ -L "$path" ] || exit 0
echo "Blocked: $path is a symlink; editing it would replace the link with a copy. Edit the target instead: $(readlink -f "$path")" >&2
exit 2
