.PHONY: setup plan build review status

# Initialize project from template
setup:
	./setup.zsh

# Run planning agents
plan:
	claude "Read agents/PRODUCT-DESIGNER.md and follow its instructions"
	claude "Read agents/SOFTWARE-ARCHITECT.md and follow its instructions"

# Run Ralph Loop (default 10 tasks)
build:
	./ralph.zsh $(or $(N),10)

# Run code review
review:
	claude "Read agents/CODE-REVIEWER.md and review the recent changes"

# Show task progress
status:
	@echo "Tasks:"
	@grep -c '^\- \[x\]' TASKS.md 2>/dev/null || echo 0
	@echo "/ $$(grep -c '^\- \[' TASKS.md 2>/dev/null || echo 0) complete"
	@echo ""
	@grep '^\- \[ \]' TASKS.md | head -5
