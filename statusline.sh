#!/bin/bash
# Claude Code statusline: model name, total used tokens, and usage percentage.

input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name')
window_size=$(echo "$input" | jq -r '.context_window.context_window_size // empty')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
used_tokens=$(echo "$input" | jq -r '.context_window.total_input_tokens // empty')

# Format token counts as exact numbers with thousands separators, e.g. "180,412".
format_tokens() {
  local n="$1"
  if [ -z "$n" ]; then
    echo ""
    return
  fi
  awk -v n="$n" 'BEGIN {
    s = sprintf("%.0f", n)
    while (length(s) > 3) {
      out = "," substr(s, length(s) - 2) out
      s = substr(s, 1, length(s) - 3)
    }
    print s out
  }'
}

used_fmt=$(format_tokens "$used_tokens")

context_str=""
if [ -n "$used_tokens" ]; then
  # Compute the share from the exact token count; the reported used_percentage
  # is already rounded to whole percent. awk, not bash printf: bash printf
  # parses floats per LC_NUMERIC and rejects period-separated values under a
  # comma-decimal locale.
  if [ -n "$window_size" ]; then
    pct_fmt=$(awk -v t="$used_tokens" -v w="$window_size" 'BEGIN { printf("%.1f", w > 0 ? 100 * t / w : 0) }')
  else
    pct_fmt=$(awk -v p="$used_pct" 'BEGIN { printf "%.1f", p }')
  fi
  context_str=$(printf "%s (%s%% used)" "$used_fmt" "$pct_fmt")
elif [ -n "$window_size" ]; then
  context_str="$(format_tokens "$window_size")"
fi

# Dim colors, since the statusline is rendered dimmed by the terminal.
DIM='\033[2m'
CYAN='\033[2;36m'
RESET='\033[0m'

if [ -n "$context_str" ]; then
  printf "${CYAN}%s${RESET} ${DIM}| %s${RESET}\n" "$model" "$context_str"
else
  printf "${CYAN}%s${RESET}\n" "$model"
fi
