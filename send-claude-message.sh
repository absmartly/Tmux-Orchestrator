#!/bin/bash

# Send message to Claude agent in tmux window
# Usage: send-claude-message.sh <session:window> <message>

if [ $# -lt 2 ]; then
    echo "Usage: $0 <session:window> <message>"
    echo "Example: $0 agentic-seek:3 'Hello Claude!'"
    exit 1
fi

WINDOW="$1"
shift  # Remove first argument, rest is the message
MESSAGE="$*"

# Send the message as literal text to avoid quote issues
tmux send-keys -t "$WINDOW" -l "$MESSAGE"

# Wait 0.5 seconds for UI to register
sleep 0.5

# Send Enter to submit
tmux send-keys -t "$WINDOW" Enter

# Double-check that Enter was sent
sleep 0.5
LAST_LINE=$(tmux capture-pane -t "$WINDOW" -p | tail -1 | tr -d '[:space:]')
MESSAGE_END=$(echo "$MESSAGE" | tail -c 20 | tr -d '[:space:]')
if [[ "$LAST_LINE" == *"$MESSAGE_END"* ]]; then
    echo "Warning: Message might not have been submitted. Sending Enter again..."
    tmux send-keys -t "$WINDOW" Enter
fi

echo "Message sent to $WINDOW: $MESSAGE"