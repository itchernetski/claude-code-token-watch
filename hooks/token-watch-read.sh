#!/bin/bash
# Warns when the same file is read 3+ times in the current session.
# Input: hook JSON on stdin with .session_id and .tool_input.file_path
set -e
INPUT=$(cat)
SID=$(echo "$INPUT" | jq -r '.session_id // "unknown"')
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')
[ -z "$FILE" ] && exit 0
DIR="/tmp/claude-token-watch/$SID"
mkdir -p "$DIR"
LOG="$DIR/reads.log"
touch "$LOG"
echo "$FILE" >> "$LOG"
TOTAL=$(grep -Fx "$FILE" "$LOG" | wc -l | tr -d ' ')
if [ "$TOTAL" -ge 3 ]; then
  BASE=$(basename "$FILE")
  jq -n --arg msg "💸 Файл $BASE читается ${TOTAL}-й раз в этой сессии. Подумай: может, держать структуру в контексте и редактировать через Edit без повторного Read?" '{systemMessage: $msg}'
fi
exit 0
