#!/bin/bash

# Restore tmux sessions after a crash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SESSION_LOG="$SCRIPT_DIR/active-sessions.json"

if [ ! -f "$SESSION_LOG" ]; then
  echo "No session log found at session-manager/active-sessions.json"
  exit 1
fi

echo "Restoring sessions from last saved state..."

# Parse JSON and restore sessions
# Using python for JSON parsing (available on all macOS systems)
python3 << EOF
import json
import os
import subprocess

with open("$SESSION_LOG", 'r') as f:
    data = json.load(f)

print(f"Restoring sessions from {data['timestamp']}")

for session in data['sessions']:
    name = session['name']
    work_dir = session['working_dir'].replace('~', os.path.expanduser('~'))
    
    # Check if session already exists
    result = subprocess.run(['tmux', 'has-session', '-t', name], capture_output=True)
    if result.returncode == 0:
        print(f"Session {name} already exists, skipping...")
        continue
    
    print(f"Restoring session: {name}")
    
    # Create session
    subprocess.run(['tmux', 'new-session', '-d', '-s', name, '-c', work_dir])
    
    # Rename first window
    if len(session['windows']) > 0:
        subprocess.run(['tmux', 'rename-window', '-t', f'{name}:0', session['windows'][0]])
    
    # Create additional windows
    for i, window_name in enumerate(session['windows'][1:], 1):
        subprocess.run(['tmux', 'new-window', '-t', name, '-n', window_name, '-c', work_dir])
    
    # Start Claude in first window (Claude-Agent)
    if 'Claude-Agent' in session['windows']:
        subprocess.run(['tmux', 'send-keys', '-t', f'{name}:0', 'claude --dangerously-skip-permissions -c', 'Enter'])
    
    print(f"  ✓ Restored with {session['window_count']} windows")

print("\nAll sessions restored! Use 'tmux ls' to see them.")
EOF