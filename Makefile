SHELL     := /bin/bash
ALLOW_DIR := allow

CLAUDE_OUTPUT  := settings.json
OPENCODE_OUTPUT := opencode.json

.PHONY: all build claude opencode clean help FORCE

## all: clean and regenerate all agent configs
all: clean claude opencode

## build: merge all allow lists into settings.json
build: claude

## claude: merge all allow lists into settings.json
claude: $(CLAUDE_OUTPUT)

$(CLAUDE_OUTPUT): FORCE
	@echo "Merging allow files → $(CLAUDE_OUTPUT)"
	@set -o pipefail; \
	find "$(ALLOW_DIR)" -maxdepth 1 -type f -name '*.jsonc' -print0 \
	| sort -z \
	| while IFS= read -r -d '' f; do \
		sed '/^[[:space:]]*\/\//d' "$$f"; \
	done \
	| jq -s 'map(.permissions.allow) | add | unique | {"permissions": {"allow": .}}' \
	> $(CLAUDE_OUTPUT)
	@echo "Done → $(CLAUDE_OUTPUT)"

## opencode: merge all allow lists into opencode.json
opencode: $(OPENCODE_OUTPUT)

$(OPENCODE_OUTPUT): FORCE
	@echo "Merging allow files → $(OPENCODE_OUTPUT)"
	@set -o pipefail; \
	find "$(ALLOW_DIR)" -maxdepth 1 -type f -name '*.jsonc' -print0 \
	| sort -z \
	| while IFS= read -r -d '' f; do \
		sed '/^[[:space:]]*\/\//d' "$$f"; \
	done \
	| jq -s 'map(.permissions.allow) | add | unique | map(ltrimstr("Bash(") | rtrimstr(":*)") | {(. + "*"): "allow"}) | add | {"*": "ask"} + . | {"permission": {"bash": .}}' \
	> $(OPENCODE_OUTPUT)
	@echo "Done → $(OPENCODE_OUTPUT)"

## clean: remove all generated configs
clean:
	@rm -f $(CLAUDE_OUTPUT) $(OPENCODE_OUTPUT)
	@echo "Removed $(CLAUDE_OUTPUT) $(OPENCODE_OUTPUT)"

FORCE:

## help: show available targets
help:
	@grep -E '^##' Makefile | sed 's/## /  /'
