#!/bin/bash
# Warns when 3+ WebFetch calls happen in one session.
# Hint to delegate browsing to a general-purpose agent.
set -e
INPUT=$(cat)
SID=$(echo "$INPUT" | jq -r '.session_id // "unknown"')
URL=$(echo "$INPUT" | jq -r '.tool_input.url // ""')
[ -z "$URL" ] && exit 0
DIR="/tmp/claude-token-watch/$SID"
mkdir -p "$DIR"
LOG="$DIR/webfetch.log"
echo "$URL" >> "$LOG"
COUNT=$(wc -l < "$LOG" | tr -d ' ')
if [ "$COUNT" -ge 3 ]; then
  jq -n --arg n "$COUNT" '{systemMessage: ("💸 \($n)-й WebFetch в этой сессии. Страницы целиком оседают в контексте. Делегируй в general-purpose агента: «сходи в эти URL и верни таблицу с нужными полями».")}'
fi
exit 0
