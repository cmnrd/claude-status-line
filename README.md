# claude-status-line

A minimal status line for [Claude Code](https://code.claude.com/docs/en/statusline) that shows the current model and how much of the context window is in use:

```
Opus 5.5 | 180,412 (18.0% used)
```

The text is printed in dim colors so it doesn't compete with the conversation.

## Requirements

- `bash`
- `jq`
- `awk`

## Setup

1. Clone the repository:

   ```sh
   git clone https://github.com/cmnrd/claude-status-line.git ~/claude-status-line
   ```

2. Add this to your `~/.claude/settings.json`, adjusting the path if you cloned it somewhere else:

   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "bash ~/claude-status-line/statusline.sh"
     }
   }
   ```

The status line appears in your next Claude Code session. Run `git pull` in the clone to get updates.
