#\!/bin/bash

# Main recovery script to run after system crash
echo "=== Tmux Orchestrator Recovery Script ==="
echo "Recovering from crash..."

# First, restore tmux sessions
if [ -f "./session-manager/active-sessions.json" ]; then
    echo "Found session log, restoring sessions..."
    ./session-manager/restore-sessions.sh
else
    echo "No session log found. Starting fresh."
fi

# Create orchestrator session if it doesn't exist
if \! tmux has-session -t orc 2>/dev/null; then
    echo "Creating orchestrator session..."
    tmux new-session -d -s orc -c "$(pwd)"
    tmux rename-window -t orc:0 "Orchestrator"
fi

# Set up automatic session logging
echo "Setting up automatic session logging (every 5 minutes)..."
tmux send-keys -t orc:0 "cd ~/Coding/Tmux-Orchestrator && watch -n 300 ./session-manager/save-sessions.sh > /dev/null 2>&1 &" Enter

echo ""
echo "Recovery complete\! To attach to orchestrator:"
echo "  tmux attach -t orc"
echo ""
echo "Active sessions:"
tmux ls 2>/dev/null || echo "No sessions found"
