#!/usr/bin/env zsh
set -euo pipefail

# Setup Wizard — Initialize a new project from this template
# Usage: ./setup.zsh

SCRIPT_DIR="$(cd "$(dirname "${0}")" && pwd)"
CLAUDE_FILE="$SCRIPT_DIR/CLAUDE.md"

BOLD='\033[1m' GREEN='\033[0;32m' CYAN='\033[0;36m' NC='\033[0m'

print "${BOLD}Project Setup Wizard${NC}"
print ""

# Check if already configured
if ! grep -q '{{' "$CLAUDE_FILE" 2>/dev/null; then
  print "${GREEN}Project already configured (no placeholders found in CLAUDE.md).${NC}"
  print "To reconfigure, re-add {{PLACEHOLDER}} values to CLAUDE.md."
  exit 0
fi

print "This will launch Claude to walk you through project setup."
print "Claude will:"
print "  1. Ask about your project (name, description, goals)"
print "  2. Help you choose a tech stack"
print "  3. Configure CLAUDE.md with your choices"
print "  4. Create framework-specific skills"
print "  5. Generate initial tasks in TASKS.md"
print ""

# Check for claude CLI
if ! command -v claude &>/dev/null; then
  print "Error: 'claude' CLI not found. Install from https://claude.ai/claude-code"
  exit 1
fi

print "${CYAN}Launching Claude for setup...${NC}"
print ""

claude "Read agents/SOFTWARE-ARCHITECT.md and agents/PRODUCT-DESIGNER.md. \
CLAUDE.md has placeholder values that need to be filled in. \
Walk me through the setup wizard: \
1) Ask me about my project (name, what it does, who it's for) \
2) Help me choose the right tech stack for my use case \
3) Fill in CLAUDE.md with concrete values \
4) Create framework skills in .claude/skills/ \
5) Write PRD.md with my requirements \
6) Generate initial tasks in TASKS.md \
Keep it conversational — ask one question at a time."
