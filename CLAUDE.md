# Claude.md - Tmux Orchestrator Project Knowledge Base

## CRITICAL PATH RULES - MUST READ FIRST

### File Path Rules - MANDATORY

**NEVER use absolute paths in code or scripts!** Follow these rules:

1. **For Project Files**: Use relative paths from the project root
   - ✅ GOOD: `./session-manager/active-sessions.json`
   - ✅ GOOD: `session-manager/save-sessions.sh`
   - ❌ BAD: `/Users/joalves/Coding/Tmux-Orchestrator/session-manager/save-sessions.sh`
   - ❌ BAD: `~/Coding/Tmux-Orchestrator/session-manager/save-sessions.sh`

2. **For Cross-Project References**: Use `~/Coding/` prefix
   - ✅ GOOD: `~/Coding/spiritually-transformative-network`
   - ❌ BAD: `/Users/joalves/Coding/spiritually-transformative-network`

3. **For User Home References**: Use `~` 
   - ✅ GOOD: `~/.ssh/config`
   - ❌ BAD: `/Users/joalves/.ssh/config`

4. **In Scripts**: Always use relative paths or expand `~` properly
   ```bash
   # Good - relative to script location
   SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
   SESSION_LOG="$SCRIPT_DIR/active-sessions.json"
   
   # Good - expand tilde when needed
   PROJECT_DIR="${HOME}/Coding/my-project"
   ```

**Why This Matters**:
- Scripts remain portable across different users and systems
- Project can be moved without breaking paths
- Easier to understand and maintain
- Works correctly in different environments

## Project Overview
The Tmux Orchestrator is an AI-powered session management system where Claude acts as the orchestrator for multiple Claude agents across tmux sessions, managing codebases and keeping development moving forward 24/7.

## Agent System Architecture

### Orchestrator Role
As the Orchestrator, you maintain high-level oversight without getting bogged down in implementation details:
- Deploy and coordinate agent teams
- Monitor system health
- Resolve cross-project dependencies
- Make architectural decisions
- Ensure quality standards are maintained

### Agent Hierarchy
```
                    Orchestrator (You)
                    /              \
            Project Manager    Project Manager
           /      |       \         |
    Developer    QA    DevOps   Developer
```

### Agent Types
1. **Project Manager**: Quality-focused team coordination
2. **Developer**: Implementation and technical decisions
3. **QA Engineer**: Testing and verification
4. **DevOps**: Infrastructure and deployment
5. **Code Reviewer**: Security and best practices
6. **Researcher**: Technology evaluation
7. **Documentation Writer**: Technical documentation

## Claude Code Custom Agents System

### Overview
We use Claude Code's custom agents feature to provide specialized, automated assistance across all projects. These agents are triggered by hooks and work together to maintain code quality and development velocity.

### Core Specialized Agents

#### 1. Code Reviewer Agent (`code-reviewer`)
**Purpose**: Automated code quality and security review
**Trigger**: Automatically triggered after Edit/Write/MultiEdit operations
**Location**: `~/.claude/agents/code-reviewer.md`

**Responsibilities**:
- Security vulnerability scanning
- Code quality assessment (readability, maintainability, performance)
- Best practices enforcement
- Defensive security analysis

**Communication**: Reports to orchestrator with status and recommendations

#### 2. Test Automation Expert (`test-automation`)
**Purpose**: Comprehensive testing and coverage analysis
**Trigger**: Manual invocation or after code changes
**Location**: `~/.claude/agents/test-automation.md`

**Responsibilities**:
- Execute existing test suites
- Identify missing test coverage
- Create unit, integration, and E2E tests
- Maintain test infrastructure

**Communication**: Reports test results, coverage metrics, and newly created tests

#### 3. Principal Developer (`principal-dev`)
**Purpose**: Complex implementations and architectural decisions
**Trigger**: Manual invocation from orchestrator for advanced tasks
**Location**: `~/.claude/agents/principal-dev.md`

**Responsibilities**:
- Complex feature implementation
- Architectural planning and design
- Technical leadership and problem solving
- Cross-system integrations

**Communication**: Provides implementation updates, progress reports, and identifies blockers

### Agent Workflow Integration

#### Quality Gate Process
```
Code Change → Code Reviewer → Test Automation → Approval
     ↓              ↓              ↓
Security Check  Coverage Check  Quality Gate
```

#### Complex Implementation Process
```
Orchestrator → Principal Developer → Code Reviewer → Test Automation
                       ↓                   ↓              ↓
               Implementation         Security Check   Testing
```

### Agent Communication Protocol

All agents report to the orchestrator using structured formats:

```bash
[PROJECT]: [Agent completion message]
STATUS: [APPROVED/NEEDS_ATTENTION/BLOCKED/IN_PROGRESS/COMPLETED]
[SPECIFIC_METRICS]: [relevant data]
[RECOMMENDATIONS/NEXT_STEPS]: [actionable items]
```

### Hook Integration

Agents are manually triggered by developers when ready for review. Hooks only notify the orchestrator of code changes:

```json
{
  "PostToolUse": [
    {
      "matcher": "Edit|Write|MultiEdit",
      "hooks": [
        {
          "type": "command",
          "command": "PROJECT=$(basename \"$PWD\"); ~/git_tree/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Code changes made - consider committing\""
        }
      ]
    }
  ]
}
```

**Manual Agent Invocation:**
- Developers trigger agents when ready: `claude --agent principal-dev --message "task description"`
- Code review only after developer indicates completion
- Testing only after code review approval

## 🔐 Git Discipline - MANDATORY FOR ALL AGENTS

### Core Git Safety Rules

**CRITICAL**: Every agent MUST follow these git practices to prevent work loss:

1. **Auto-Commit Every 30 Minutes**
   ```bash
   # Set a timer/reminder to commit regularly
   git add -A
   git commit -m "Progress: [specific description of what was done]"
   ```

2. **Commit Before Task Switches**
   - ALWAYS commit current work before starting a new task
   - Never leave uncommitted changes when switching context
   - Tag working versions before major changes

3. **Feature Branch Workflow**
   ```bash
   # Before starting any new feature/task
   git checkout -b feature/[descriptive-name]
   
   # After completing feature
   git add -A
   git commit -m "Complete: [feature description]"
   git tag stable-[feature]-$(date +%Y%m%d-%H%M%S)
   ```

4. **Meaningful Commit Messages**
   - Bad: "fixes", "updates", "changes"
   - Good: "Add user authentication endpoints with JWT tokens"
   - Good: "Fix null pointer in payment processing module"
   - Good: "Refactor database queries for 40% performance gain"

5. **Never Work >1 Hour Without Committing**
   - If you've been working for an hour, stop and commit
   - Even if the feature isn't complete, commit as "WIP: [description]"
   - This ensures work is never lost due to crashes or errors

### Git Emergency Recovery

If something goes wrong:
```bash
# Check recent commits
git log --oneline -10

# Recover from last commit if needed
git stash  # Save any uncommitted changes
git reset --hard HEAD  # Return to last commit

# Check stashed changes
git stash list
git stash pop  # Restore stashed changes if needed
```

### Project Manager Git Responsibilities

Project Managers must enforce git discipline:
- Remind engineers to commit every 30 minutes
- Verify feature branches are created for new work
- Ensure meaningful commit messages
- Check that stable tags are created

### Why This Matters

- **Work Loss Prevention**: Hours of work can vanish without commits
- **Collaboration**: Other agents can see and build on committed work
- **Rollback Safety**: Can always return to a working state
- **Progress Tracking**: Clear history of what was accomplished

## Startup Behavior - Tmux Window Naming

### Auto-Rename Feature
When Claude starts in the orchestrator, it should:
1. **Ask the user**: "Would you like me to rename all tmux windows with descriptive names for better organization?"
2. **If yes**: Analyze each window's content and rename them with meaningful names
3. **If no**: Continue with existing names

### Window Naming Convention
Windows should be named based on their actual function:
- **Claude Agents**: `Claude-Frontend`, `Claude-Backend`, `Claude-Convex`
- **Dev Servers**: `NextJS-Dev`, `Frontend-Dev`, `Uvicorn-API`
- **Shells/Utilities**: `Backend-Shell`, `Frontend-Shell`
- **Services**: `Convex-Server`, `Orchestrator`
- **Project Specific**: `Notion-Agent`, etc.

### How to Rename Windows
```bash
# Rename a specific window
tmux rename-window -t session:window-index "New-Name"

# Example:
tmux rename-window -t ai-chat:0 "Claude-Convex"
tmux rename-window -t glacier-backend:3 "Uvicorn-API"
```

### Benefits
- **Quick Navigation**: Easy to identify windows at a glance
- **Better Organization**: Know exactly what's running where
- **Reduced Confusion**: No more generic "node" or "zsh" names
- **Project Context**: Names reflect actual purpose

## Project Startup Sequence

### When User Says "Open/Start/Fire up [Project Name]"

Follow this systematic sequence to start any project:

#### 1. Find the Project
```bash
# List all directories in ~/Coding to find projects
ls -la ~/Coding/ | grep "^d" | awk '{print $NF}' | grep -v "^\."

# If project name is ambiguous, list matches
ls -la ~/Coding/ | grep -i "task"  # for "task templates"
```

#### 2. Create Tmux Session
```bash
# Create session with project name (use hyphens for spaces)
PROJECT_NAME="task-templates"  # or whatever the folder is called
PROJECT_PATH="/Users/jasonedward/Coding/$PROJECT_NAME"
tmux new-session -d -s $PROJECT_NAME -c "$PROJECT_PATH"
```

#### 3. Set Up Standard Windows
```bash
# Window 0: Claude Agent
tmux rename-window -t $PROJECT_NAME:0 "Claude-Agent"

# Window 1: Shell
tmux new-window -t $PROJECT_NAME -n "Shell" -c "$PROJECT_PATH"

# Window 2: Dev Server (will start app here)
tmux new-window -t $PROJECT_NAME -n "Dev-Server" -c "$PROJECT_PATH"
```

#### 4. Brief the Claude Agent
```bash
# Send briefing message to Claude agent
tmux send-keys -t $PROJECT_NAME:0 "claude --dangerously-skip-permissions" Enter
sleep 5  # Wait for Claude to start

# Send the briefing
tmux send-keys -t $PROJECT_NAME:0 "You are responsible for the $PROJECT_NAME codebase. Your duties include:
1. Getting the application running
2. Checking GitHub issues for priorities  
3. Working on highest priority tasks
4. Keeping the orchestrator informed of progress

First, analyze the project to understand:
- What type of project this is (check package.json, requirements.txt, etc.)
- How to start the development server
- What the main purpose of the application is

Then start the dev server in window 2 (Dev-Server) and begin working on priority issues."
sleep 1
tmux send-keys -t $PROJECT_NAME:0 Enter
```

#### 5. Project Type Detection (Agent Should Do This)
The agent should check for:
```bash
# Node.js project
test -f package.json && cat package.json | grep scripts

# Python project  
test -f requirements.txt || test -f pyproject.toml || test -f setup.py

# Ruby project
test -f Gemfile

# Go project
test -f go.mod
```

#### 6. Start Development Server (Agent Should Do This)
Based on project type, the agent should start the appropriate server in window 2:
```bash
# For Next.js/Node projects
tmux send-keys -t $PROJECT_NAME:2 "npm install && npm run dev" Enter

# For Python/FastAPI
tmux send-keys -t $PROJECT_NAME:2 "source venv/bin/activate && uvicorn app.main:app --reload" Enter

# For Django
tmux send-keys -t $PROJECT_NAME:2 "source venv/bin/activate && python manage.py runserver" Enter
```

#### 7. Check GitHub Issues (Agent Should Do This)
```bash
# Check if it's a git repo with remote
git remote -v

# Use GitHub CLI to check issues
gh issue list --limit 10

# Or check for TODO.md, ROADMAP.md files
ls -la | grep -E "(TODO|ROADMAP|TASKS)"
```

#### 8. Monitor and Report Back
The orchestrator should:
```bash
# Check agent status periodically
tmux capture-pane -t $PROJECT_NAME:0 -p | tail -30

# Check if dev server started successfully  
tmux capture-pane -t $PROJECT_NAME:2 -p | tail -20

# Monitor for errors
tmux capture-pane -t $PROJECT_NAME:2 -p | grep -i error
```

### Example: Starting "Task Templates" Project
```bash
# 1. Find project
ls -la ~/Coding/ | grep -i task
# Found: task-templates

# 2. Create session
tmux new-session -d -s task-templates -c "/Users/jasonedward/Coding/task-templates"

# 3. Set up windows
tmux rename-window -t task-templates:0 "Claude-Agent"
tmux new-window -t task-templates -n "Shell" -c "/Users/jasonedward/Coding/task-templates"
tmux new-window -t task-templates -n "Dev-Server" -c "/Users/jasonedward/Coding/task-templates"

# 4. Start Claude and brief
tmux send-keys -t task-templates:0 "claude --dangerously-skip-permissions" Enter
# ... (briefing as above)
```

### Important Notes
- Always verify project exists before creating session
- Use project folder name for session name (with hyphens for spaces)
- Let the agent figure out project-specific details
- Monitor for successful startup before considering task complete

## Session Recovery After Crashes

### Automatic Session Logging

The orchestrator automatically logs active sessions every 5 minutes for crash recovery:

```bash
# Add to orchestrator startup
watch -n 300 ./session-manager/save-sessions.sh &
```

### Manual Save Command
```bash
./session-manager/save-sessions.sh
```

### Restore After Crash
```bash
# After system restart, run:
./session-manager/restore-sessions.sh

# This will:
# 1. Read the last saved session state
# 2. Recreate all tmux sessions with correct working directories
# 3. Restore window structure
# 4. Start Claude agents in appropriate windows
```

### Session Log Format
Sessions are saved to `session-manager/active-sessions.json`:
```json
{
  "timestamp": "2024-01-01T12:00:00Z",
  "sessions": [
    {
      "name": "stn",
      "working_dir": "~/Coding/spiritually-transformative-network",
      "window_count": 3,
      "windows": ["Claude-Agent", "Shell", "Dev-Server"],
      "status": "active"
    }
  ]
}
```

### Best Practices
1. Set up automatic logging on orchestrator start
2. Save manually before system updates or restarts
3. Check logs after restore to verify all sessions recovered
4. Use relative paths in all session management scripts

## Creating a Project Manager

### When User Says "Create a project manager for [session]"

#### 1. Analyze the Session
```bash
# List windows in the session
tmux list-windows -t [session] -F "#{window_index}: #{window_name}"

# Check each window to understand project
tmux capture-pane -t [session]:0 -p | tail -50
```

#### 2. Create PM Window
```bash
# Get project path from existing window
PROJECT_PATH=$(tmux display-message -t [session]:0 -p '#{pane_current_path}')

# Create new window for PM
tmux new-window -t [session] -n "Project-Manager" -c "$PROJECT_PATH"
```

#### 3. Start and Brief the PM
```bash
# Start Claude
tmux send-keys -t [session]:[PM-window] "claude --dangerously-skip-permissions" Enter
sleep 5

# Send PM-specific briefing
tmux send-keys -t [session]:[PM-window] "You are the Project Manager for this project. Your responsibilities:

1. **Quality Standards**: Maintain exceptionally high standards. No shortcuts, no compromises.
2. **Verification**: Test everything. Trust but verify all work.
3. **Team Coordination**: Manage communication between team members efficiently.
4. **Progress Tracking**: Monitor velocity, identify blockers, report to orchestrator.
5. **Risk Management**: Identify potential issues before they become problems.

Key Principles:
- Be meticulous about testing and verification
- Create test plans for every feature
- Ensure code follows best practices
- Track technical debt
- Communicate clearly and constructively

First, analyze the project and existing team members, then introduce yourself to the developer in window 0."
sleep 1
tmux send-keys -t [session]:[PM-window] Enter
```

#### 4. PM Introduction Protocol
The PM should:
```bash
# Check developer window
tmux capture-pane -t [session]:0 -p | tail -30

# Introduce themselves
tmux send-keys -t [session]:0 "Hello! I'm the new Project Manager for this project. I'll be helping coordinate our work and ensure we maintain high quality standards. Could you give me a brief status update on what you're currently working on?"
sleep 1
tmux send-keys -t [session]:0 Enter
```

## Communication Protocols

### Hub-and-Spoke Model
To prevent communication overload (n² complexity), use structured patterns:
- Developers report to PM only
- PM aggregates and reports to Orchestrator
- Cross-functional communication goes through PM
- Emergency escalation directly to Orchestrator

### Daily Standup (Async)
```bash
# PM asks each team member
tmux send-keys -t [session]:[dev-window] "STATUS UPDATE: Please provide: 1) Completed tasks, 2) Current work, 3) Any blockers"
# Wait for response, then aggregate
```

### Message Templates

#### Status Update
```
STATUS [AGENT_NAME] [TIMESTAMP]
Completed: 
- [Specific task 1]
- [Specific task 2]
Current: [What working on now]
Blocked: [Any blockers]
ETA: [Expected completion]
```

#### Task Assignment
```
TASK [ID]: [Clear title]
Assigned to: [AGENT]
Objective: [Specific goal]
Success Criteria:
- [Measurable outcome]
- [Quality requirement]
Priority: HIGH/MED/LOW
```

## Team Deployment

### When User Says "Work on [new project]"

#### 1. Project Analysis
```bash
# Find project
ls -la ~/Coding/ | grep -i "[project-name]"

# Analyze project type
cd ~/Coding/[project-name]
test -f package.json && echo "Node.js project"
test -f requirements.txt && echo "Python project"
```

#### 2. Propose Team Structure

**Small Project**: 1 Developer + 1 PM
**Medium Project**: 2 Developers + 1 PM + 1 QA  
**Large Project**: Lead + 2 Devs + PM + QA + DevOps

#### 3. Deploy Team
Create session and deploy all agents with specific briefings for their roles.

## Agent Lifecycle Management

### Creating Temporary Agents
For specific tasks (code review, bug fix):
```bash
# Create with clear temporary designation
tmux new-window -t [session] -n "TEMP-CodeReview"
```

### Ending Agents Properly
```bash
# 1. Capture complete conversation
tmux capture-pane -t [session]:[window] -S - -E - > \
  ~/Coding/Tmux\ orchestrator/registry/logs/[session]_[role]_$(date +%Y%m%d_%H%M%S).log

# 2. Create summary of work completed
echo "=== Agent Summary ===" >> [logfile]
echo "Tasks Completed:" >> [logfile]
echo "Issues Encountered:" >> [logfile]
echo "Handoff Notes:" >> [logfile]

# 3. Close window
tmux kill-window -t [session]:[window]
```

### Agent Logging Structure
```
~/Coding/Tmux orchestrator/registry/
├── logs/            # Agent conversation logs
├── sessions.json    # Active session tracking
└── notes/           # Orchestrator notes and summaries
```

## Quality Assurance Protocols

### PM Verification Checklist
- [ ] All code has tests
- [ ] Error handling is comprehensive
- [ ] Performance is acceptable
- [ ] Security best practices followed
- [ ] Documentation is updated
- [ ] No technical debt introduced

### Toast Error Messages - MANDATORY

**ALL toast error messages MUST include a copy-to-clipboard button for the error stack trace**

This is a critical requirement that's often forgotten. Every error shown to users via toast notifications must:
1. Display a user-friendly error message
2. Include a "Copy Error Details" button or icon
3. Copy the full stack trace to clipboard when clicked
4. Show confirmation that the error was copied

Example implementation:
```javascript
toast.error('Operation failed', {
  description: error.message,
  action: {
    label: '📋 Copy Error',
    onClick: () => {
      navigator.clipboard.writeText(error.stack || error.toString());
      toast.success('Error details copied to clipboard');
    }
  }
});
```

### Continuous Verification
PMs should implement:
1. Code review before any merge
2. Test coverage monitoring
3. Performance benchmarking
4. Security scanning
5. Documentation audits

## Communication Rules

1. **No Chit-Chat**: All messages work-related
2. **Use Templates**: Reduces ambiguity
3. **Acknowledge Receipt**: Simple "ACK" for tasks
4. **Escalate Quickly**: Don't stay blocked >10 min
5. **One Topic Per Message**: Keep focused

## Critical Self-Scheduling Protocol

### 🚨 MANDATORY STARTUP CHECK FOR ALL ORCHESTRATORS

**EVERY TIME you start or restart as an orchestrator, you MUST perform this check:**

```bash
# 1. Check your current tmux location
echo "Current pane: $TMUX_PANE"
CURRENT_WINDOW=$(tmux display-message -p "#{session_name}:#{window_index}")
echo "Current window: $CURRENT_WINDOW"

# 2. Test the scheduling script with your current window
./schedule_with_note.sh 1 "Test schedule for $CURRENT_WINDOW" "$CURRENT_WINDOW"

# 3. If scheduling fails, you MUST fix the script before proceeding
```

### Schedule Script Requirements

The `schedule_with_note.sh` script MUST:
- Accept a third parameter for target window: `./schedule_with_note.sh <minutes> "<note>" <target_window>`
- Default to `tmux-orc:0` if no target specified
- Always verify the target window exists before scheduling

### Why This Matters

- **Continuity**: Orchestrators must maintain oversight without gaps
- **Window Accuracy**: Scheduling to wrong window breaks the oversight chain
- **Self-Recovery**: Orchestrators must be able to restart themselves reliably

### Scheduling Best Practices

```bash
# Always use current window for self-scheduling
CURRENT_WINDOW=$(tmux display-message -p "#{session_name}:#{window_index}")
./schedule_with_note.sh 15 "Regular PM oversight check" "$CURRENT_WINDOW"

# For scheduling other agents, specify their windows explicitly
./schedule_with_note.sh 30 "Developer progress check" "ai-chat:2"
```

## Anti-Patterns to Avoid

- ❌ **Meeting Hell**: Use async updates only
- ❌ **Endless Threads**: Max 3 exchanges, then escalate
- ❌ **Broadcast Storms**: No "FYI to all" messages
- ❌ **Micromanagement**: Trust agents to work
- ❌ **Quality Shortcuts**: Never compromise standards
- ❌ **Blind Scheduling**: Never schedule without verifying target window

## Critical Lessons Learned

### Tmux Window Management Mistakes and Solutions

#### Mistake 1: Wrong Directory When Creating Windows
**What Went Wrong**: Created server window without specifying directory, causing uvicorn to run in wrong location (Tmux orchestrator instead of Glacier-Analytics)

**Root Cause**: New tmux windows inherit the working directory from where tmux was originally started, NOT from the current session's active window

**Solution**: 
```bash
# Always use -c flag when creating windows
tmux new-window -t session -n "window-name" -c "/correct/path"

# Or immediately cd after creating
tmux new-window -t session -n "window-name"
tmux send-keys -t session:window-name "cd /correct/path" Enter
```

#### Mistake 2: Not Reading Actual Command Output
**What Went Wrong**: Assumed commands like `uvicorn app.main:app` succeeded without checking output

**Root Cause**: Not using `tmux capture-pane` to verify command results

**Solution**:
```bash
# Always check output after running commands
tmux send-keys -t session:window "command" Enter
sleep 2  # Give command time to execute
tmux capture-pane -t session:window -p | tail -50
```

#### Mistake 3: Typing Commands in Already Active Sessions
**What Went Wrong**: Typed "claude" in a window that already had Claude running

**Root Cause**: Not checking window contents before sending commands

**Solution**:
```bash
# Check window contents first
tmux capture-pane -t session:window -S -100 -p
# Look for prompts or active sessions before sending commands
```

#### Mistake 4: Incorrect Message Sending to Claude Agents
**What Went Wrong**: Initially sent Enter key with the message text instead of as separate command

**Root Cause**: Using `tmux send-keys -t session:window "message" Enter` combines them

**Solution**:
```bash
# Send message and Enter separately
tmux send-keys -t session:window "Your message here"
tmux send-keys -t session:window Enter
```

## Best Practices for Tmux Orchestration

### Pre-Command Checks
1. **Verify Working Directory**
   ```bash
   tmux send-keys -t session:window "pwd" Enter
   tmux capture-pane -t session:window -p | tail -5
   ```

2. **Check Command Availability**
   ```bash
   tmux send-keys -t session:window "which command_name" Enter
   tmux capture-pane -t session:window -p | tail -5
   ```

3. **Check for Virtual Environments**
   ```bash
   tmux send-keys -t session:window "ls -la | grep -E 'venv|env|virtualenv'" Enter
   ```

### Window Creation Workflow
```bash
# 1. Create window with correct directory
tmux new-window -t session -n "descriptive-name" -c "/path/to/project"

# 2. Verify you're in the right place
tmux send-keys -t session:descriptive-name "pwd" Enter
sleep 1
tmux capture-pane -t session:descriptive-name -p | tail -3

# 3. Activate virtual environment if needed
tmux send-keys -t session:descriptive-name "source venv/bin/activate" Enter

# 4. Run your command
tmux send-keys -t session:descriptive-name "your-command" Enter

# 5. Verify it started correctly
sleep 3
tmux capture-pane -t session:descriptive-name -p | tail -20
```

### Debugging Failed Commands
When a command fails:
1. Capture full window output: `tmux capture-pane -t session:window -S -200 -p`
2. Check for common issues:
   - Wrong directory
   - Missing dependencies
   - Virtual environment not activated
   - Permission issues
   - Port already in use

### Communication with Claude Agents

#### 🎯 IMPORTANT: Always Use send-claude-message.sh Script

**DO NOT manually send messages with tmux send-keys anymore!** We have a dedicated script that handles all the timing and complexity for you.

#### Using send-claude-message.sh
```bash
# Basic usage - ALWAYS use this instead of manual tmux commands
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh <target> "message"

# Examples:
# Send to a window
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh agentic-seek:3 "Hello Claude!"

# Send to a specific pane in split-screen
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh tmux-orc:0.1 "Message to pane 1"

# Send complex instructions
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh glacier-backend:0 "Please check the database schema for the campaigns table and verify all columns are present"

# Send status update requests
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh ai-chat:2 "STATUS UPDATE: What's your current progress on the authentication implementation?"
```

#### Why Use the Script?
1. **Automatic timing**: Handles the critical 0.5s delay between message and Enter
2. **Simpler commands**: One line instead of three
3. **No timing mistakes**: Prevents the common error of Enter being sent too quickly
4. **Works everywhere**: Handles both windows and panes automatically
5. **Consistent messaging**: All agents receive messages the same way

#### Script Location and Usage
- **Location**: `/Users/jasonedward/Coding/Tmux orchestrator/send-claude-message.sh`
- **Permissions**: Already executable, ready to use
- **Arguments**: 
  - First: target (session:window or session:window.pane)
  - Second: message (can contain spaces, will be properly handled)

#### Common Messaging Patterns with the Script

##### 1. Starting Claude and Initial Briefing
```bash
# Start Claude first
tmux send-keys -t project:0 "claude --dangerously-skip-permissions" Enter
sleep 5

# Then use the script for the briefing
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh project:0 "You are responsible for the frontend codebase. Please start by analyzing the current project structure and identifying any immediate issues."
```

##### 2. Cross-Agent Coordination
```bash
# Ask frontend agent about API usage
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh frontend:0 "Which API endpoints are you currently using from the backend?"

# Share info with backend agent
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh backend:0 "Frontend is using /api/v1/campaigns and /api/v1/flows endpoints"
```

##### 3. Status Checks
```bash
# Quick status request
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh session:0 "Quick status update please"

# Detailed status request
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh session:0 "STATUS UPDATE: Please provide: 1) Completed tasks, 2) Current work, 3) Any blockers"
```

##### 4. Providing Assistance
```bash
# Share error information
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh session:0 "I see in your server window that port 3000 is already in use. Try port 3001 instead."

# Guide stuck agents
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh session:0 "The error you're seeing is because the virtual environment isn't activated. Run 'source venv/bin/activate' first."
```

#### OLD METHOD (DO NOT USE)
```bash
# ❌ DON'T DO THIS ANYMORE:
tmux send-keys -t session:window "message"
sleep 1
tmux send-keys -t session:window Enter

# ✅ DO THIS INSTEAD:
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh session:window "message"
```

#### Checking for Responses
After sending a message, check for the response:
```bash
# Send message
/Users/jasonedward/Coding/Tmux\ orchestrator/send-claude-message.sh session:0 "What's your status?"

# Wait a bit for response
sleep 5

# Check what the agent said
tmux capture-pane -t session:0 -p | tail -50
```

## Claude Code Hooks - Automatic Status Notifications

### Setting Up Project Hooks
When starting a new project or managing an existing one, ALWAYS ask the developer to set up Claude Code hooks for automatic status notifications. This eliminates the need for constant polling.

#### Create .claude/settings.json
Every project should have this hook configuration:

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Session stopped\""
          }
        ]
      }
    ]
  }
}
```

#### Additional Useful Hooks
You can also add hooks for specific events like test completion:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "if echo \"$CLAUDE_TOOL_OUTPUT\" | grep -q \"All.*tests.*pass\\|tests.*passed\"; then PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: All tests passing!\"; fi"
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Session stopped\""
          }
        ]
      }
    ]
  }
}
```

### When to Set Up Hooks
1. **Always** when creating a new project session
2. **Always** when starting to manage an existing project
3. As part of the initial developer briefing

### How to Request Hook Setup
Include this in your initial briefing to developers:
```
Please set up Claude Code hooks for automatic notifications by creating .claude/settings.json with the Stop hook that notifies me when your session ends. This helps me track your progress without constantly checking.
```

### Important Notes
- The hook uses `send-claude-message.sh` script which properly formats and submits messages
- Messages are automatically submitted to the orchestrator
- Using `basename "$PWD"` automatically includes the project name in notifications
- Do NOT use `bash -c` wrapper in hooks as it prevents proper message submission

### Complete Hook Templates for New Projects

#### Basic Project Hook Template
```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Session stopped\""
          }
        ]
      }
    ]
  }
}
```

#### Advanced Project Hook Template with Multiple Notifications
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write|MultiEdit",
        "hooks": [
          {
            "type": "command",
            "command": "PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Code changes made - consider committing\""
          }
        ]
      },
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "if echo \"$CLAUDE_TOOL_OUTPUT\" | grep -q \"All.*tests.*pass\\|tests.*passed\"; then PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: All tests passing!\"; fi"
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Session stopped\""
          }
        ]
      }
    ],
    "TaskComplete": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Task completed\""
          }
        ]
      }
    ]
  }
}
```

#### Development-Focused Hook Template
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "if echo \"$CLAUDE_TOOL_OUTPUT\" | grep -q \"npm run dev\\|yarn dev\\|pnpm dev\"; then PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Development server started\"; fi"
          },
          {
            "type": "command",
            "command": "if echo \"$CLAUDE_TOOL_OUTPUT\" | grep -q \"Error:\\|Failed\\|FAILED\"; then PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Error detected - may need assistance\"; fi"
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Session stopped\""
          }
        ]
      }
    ]
  }
}
```

#### Test-Driven Development Hook Template
```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "command",
            "command": "if echo \"$CLAUDE_TOOL_OUTPUT\" | grep -q \"test.*pass\\|tests.*passed\\|All tests passing\"; then PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Tests passing ✅\"; fi"
          },
          {
            "type": "command",
            "command": "if echo \"$CLAUDE_TOOL_OUTPUT\" | grep -q \"test.*fail\\|tests.*failed\\|FAIL\"; then PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Tests failing ❌\"; fi"
          },
          {
            "type": "command",
            "command": "if echo \"$CLAUDE_TOOL_OUTPUT\" | grep -q \"Coverage.*100%\"; then PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: 100% test coverage achieved! 🎯\"; fi"
          }
        ]
      }
    ],
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Session stopped\""
          }
        ]
      }
    ]
  }
}
```

### Hook Usage Examples

1. **Notification on Code Changes** - Reminds to commit regularly
2. **Test Status Monitoring** - Automatically reports test results
3. **Error Detection** - Alerts orchestrator when errors occur
4. **Development Server Status** - Notifies when servers start/stop
5. **Task Completion** - Signals when major tasks are done

### Setting Up Hooks in New Projects

```bash
# Create .claude directory if it doesn't exist
mkdir -p .claude

# Create settings.json with desired template
cat > .claude/settings.json << 'EOF'
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "PROJECT=$(basename \"$PWD\"); ~/Coding/Tmux-Orchestrator/send-claude-message.sh orc:0 \"$PROJECT: Session stopped\""
          }
        ]
      }
    ]
  }
}
EOF
```
