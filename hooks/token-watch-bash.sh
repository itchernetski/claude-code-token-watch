#!/bin/bash
# Warns when 3+ recursive greps / finds happen in one session.
# Hint to delegate the search to an Explore agent.
set -e
INPUT=$(cat)
SID=$(echo "$INPUT" | jq -r '.session_id // "unknown"')
CMD=$(echo "$INPUT" | jq -r '.tool_input.command // ""')
[ -z "$CMD" ] && exit 0

# Match recursive search patterns: grep -r/-R, find . with predicates, rg without -l
MATCH=0
echo "$CMD" | grep -qE '(^|[;&|[:space:]])grep[[:space:]]+(-[[:alpha:]]*[rR]|--recursive)' && MATCH=1
echo "$CMD" | grep -qE '(^|[;&|[:space:]])find[[:space:]]+\S+[[:space:]]+-(name|path|iname|regex|type[[:space:]]+f)' && MATCH=1
echo "$CMD" | grep -qE '(^|[;&|[:space:]])rg[[:space:]]' && ! echo "$CMD" | grep -qE '\-l(\b|[[:space:]])' && MATCH=1

[ "$MATCH" -eq 0 ] && exit 0

DIR="/tmp/claude-token-watch/$SID"
mkdir -p "$DIR"
LOG="$DIR/recursive_search.log"
echo "$CMD" >> "$LOG"
COUNT=$(wc -l < "$LOG" | tr -d ' ')

if [ "$COUNT" -ge 3 ]; then
  jq -n --arg n "$COUNT" '{systemMessage: ("💸 \($n)-й рекурсивный поиск через Bash в этой сессии. Каждый результат оседает в основном контексте. Делегируй в Explore-агент: вернёт только саммари.")}'
fi
exit 0
