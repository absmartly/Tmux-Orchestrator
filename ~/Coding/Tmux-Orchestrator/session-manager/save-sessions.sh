#!/bin/bash

# Save current tmux session state for recovery after crashes
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SESSION_LOG="$SCRIPT_DIR/active-sessions.json"
TIMESTAMP=$(date -Iseconds)

echo "Logging tmux sessions at $TIMESTAMP"

# Create session data
cat > "$SESSION_LOG" << EOF
{
  "timestamp": "$TIMESTAMP",
  "sessions": [
EOF

# Get all sessions except 'orc' (orchestrator)
SESSIONS=$(tmux list-sessions -F "#{session_name}" 2>/dev/null | grep -v "^orc$" || true)

if [ -n "$SESSIONS" ]; then
  FIRST=true
  while IFS= read -r session; do
    if [ "$FIRST" = true ]; then
      FIRST=false
    else
      echo "    ," >> "$SESSION_LOG"
    fi
    
    # Get session working directory
    WORK_DIR=$(tmux display-message -t "$session" -p "#{pane_current_path}" 2>/dev/null || echo "")
    # Convert absolute path to relative if it's in ~/Coding
    WORK_DIR="${WORK_DIR/#$HOME\/Coding/\~\/Coding}"
    WORK_DIR="${WORK_DIR/#$HOME/\~}"
    
    # Get window count
    WINDOWS=$(tmux list-windows -t "$session" -F "#{window_name}" 2>/dev/null | wc -l | tr -d ' ')
    
    # Get window names
    WINDOW_NAMES=$(tmux list-windows -t "$session" -F "#{window_name}" 2>/dev/null | tr '\n' ',' | sed 's/,$//')
    
    cat >> "$SESSION_LOG" << EOF
    {
      "name": "$session",
      "working_dir": "$WORK_DIR",
      "window_count": $WINDOWS,
      "windows": ["${WINDOW_NAMES//,/\", \"}"],
      "status": "active"
    }
EOF
  done <<< "$SESSIONS"
fi

cat >> "$SESSION_LOG" << EOF
  ]
}
EOF

echo "Session state saved to session-manager/active-sessions.json"