#!/bin/sh
# Claude Code hook (PreToolUse): blocks every tool call whose target contains a vault path. Exit code 2 = blocked.
# One pattern per line, upper and lower case do not matter. Examples: macOS /Volumes/NAME and the name of the disk image,
# Windows V:\ and /v/ for the drive letter V, Linux the mount point.
patterns='{{VAULT_PATTERN_1}}
{{VAULT_PATTERN_2}}'

input=$(cat)
# For files that are written, only the path counts, so that Claude can still document the rules
case "$input" in
  *'"tool_name":"Write"'* | *'"tool_name": "Write"'* | *'"tool_name":"Edit"'* | *'"tool_name": "Edit"'*)
    input=$(printf '%s' "$input" | grep -oE '"file_path": *"([^"\\]|\\.)*"') ;;
esac
input=$(printf '%s' "$input" | sed 's/\\\\/\\/g')   # JSON writes \ as \\

if printf '%s' "$input" | grep -qiF -e "$patterns"; then
  echo "BLOCKED: the restricted data are not accessible to Claude." >&2
  exit 2
fi
exit 0
