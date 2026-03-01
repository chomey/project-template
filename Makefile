.PHONY: setup plan build parallel schedule stats review status

setup:
	./setup.zsh

plan:
	claude "Read agents/PRODUCT-DESIGNER.md and follow its instructions"
	claude "Read agents/SOFTWARE-ARCHITECT.md and follow its instructions"

build:
	./ralph.zsh $(or $(N),10)

parallel:
	./ralph-parallel.zsh --max $(or $(P),3)

schedule:
	./ralph-schedule.zsh

stats:
	./ralph-stats.zsh

review:
	claude "Read agents/CODE-REVIEWER.md and review the recent changes"

status:
	@echo "Tasks:"
	@grep -c '^\- \[x\]' TASKS.md 2>/dev/null || echo 0
	@echo "/ $$(grep -c '^\- \[' TASKS.md 2>/dev/null || echo 0) complete"
	@echo ""
	@grep '^\- \[ \]' TASKS.md | head -5
