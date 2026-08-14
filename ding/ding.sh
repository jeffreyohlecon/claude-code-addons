#!/bin/bash
# Audible signal that a backgrounded Claude Code tab wants attention,
# followed by the session's context size spoken as "<N> K", so you hear
# how much it has burned without switching to it.
#
# arg1: "input" = blocked on you (question, plan approval, permission)
#       "done"  = turn finished, ready for the next prompt
#
# Never blocks the tool call: exits 0 even if everything below fails,
# since exit code 2 from a PreToolUse hook would refuse the tool.
#
# Env override:
#   DING_SILENT=1   sound only, no speech

PAYLOAD=$(cat 2>/dev/null)

case "${1:-input}" in
  done) SOUND=/System/Library/Sounds/Submarine.aiff ;;
  *)    SOUND=/System/Library/Sounds/Glass.aiff ;;
esac
afplay "$SOUND" >/dev/null 2>&1

[ -n "$DING_SILENT" ] && exit 0
command -v jq >/dev/null 2>&1 || exit 0

TRANSCRIPT=$(printf '%s' "$PAYLOAD" | jq -r '.transcript_path // empty' 2>/dev/null)
[ -r "$TRANSCRIPT" ] || exit 0

# Context is the whole request: fresh input, both cache legs, and the
# reply. Subagents run their own separate context, so their records must
# not be mistaken for the main loop's.
USED=$(tail -500 "$TRANSCRIPT" 2>/dev/null | jq -s -r '
  [ .[]
    | select(.type == "assistant" and ((.isSidechain // false) | not))
    | .message.usage
    | ((.input_tokens // 0) + (.cache_creation_input_tokens // 0)
       + (.cache_read_input_tokens // 0) + (.output_tokens // 0))
  ] | last // empty' 2>/dev/null)

case "$USED" in ''|*[!0-9]*) exit 0 ;; esac

# Raw count rather than a percentage: the transcript's model string does
# not carry the context window size, so any denominator here would be a
# guess.
#
# Spoken house-number style for fewer syllables: 112 as "one twelve",
# not "one hundred twelve". Handing say the digit groups as separate
# tokens is what suppresses the "hundred".
K=$(( USED / 1000 ))
H=$(( K / 100 ))
R=$(( K % 100 ))
SUFFIX=" K"
if   [ "$K" -ge 1000 ]; then PHRASE="$(( K / 1000 )) million"; SUFFIX=""
elif [ "$K" -lt 100 ];  then PHRASE="$K"
elif [ "$R" -eq 0 ];    then PHRASE="$H hundred"
elif [ "$R" -lt 10 ];   then PHRASE="$H oh $R"
else                         PHRASE="$H $R"
fi

say "${PHRASE}${SUFFIX}" >/dev/null 2>&1
exit 0
