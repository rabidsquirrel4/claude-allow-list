SHELL     := /bin/bash
ALLOW_DIR := allow
ASK_DIR   := ask
DENY_DIR  := deny

CLAUDE_OUTPUT  := settings.json
OPENCODE_OUTPUT := opencode.json

SOURCES := $(wildcard $(ALLOW_DIR)/*.jsonc $(ASK_DIR)/*.jsonc $(DENY_DIR)/*.jsonc)

# Strip // comment lines from every rule file
STRIP_COMMENTS = sed '/^[[:space:]]*\/\//d' $(SOURCES)

.PHONY: all build claude opencode clean help
.DELETE_ON_ERROR:

## all: clean and regenerate all agent configs
all: clean claude opencode

## build: regenerate any out-of-date agent configs
build: claude opencode

## claude: merge all allow, ask and deny lists into settings.json
claude: $(CLAUDE_OUTPUT)

$(CLAUDE_OUTPUT): $(SOURCES)
	@echo "Merging $(words $(SOURCES)) rule files → $(CLAUDE_OUTPUT)"
	@$(STRIP_COMMENTS) \
	| jq -s 'def rules($$k): map(.permissions[$$k] // []) | add // [] | unique; {permissions: {allow: rules("allow"), ask: rules("ask"), deny: rules("deny")}}' \
	> $(CLAUDE_OUTPUT)
	@echo "Done → $(CLAUDE_OUTPUT)"

## opencode: merge all allow, ask and deny lists into opencode.json
opencode: $(OPENCODE_OUTPUT)

$(OPENCODE_OUTPUT): $(SOURCES) opencode.jq
	@echo "Merging $(words $(SOURCES)) rule files → $(OPENCODE_OUTPUT)"
	@$(STRIP_COMMENTS) | jq -s -f opencode.jq > $(OPENCODE_OUTPUT)
	@echo "Done → $(OPENCODE_OUTPUT)"

## clean: remove all generated configs
clean:
	@rm -f $(CLAUDE_OUTPUT) $(OPENCODE_OUTPUT)
	@echo "Removed $(CLAUDE_OUTPUT) $(OPENCODE_OUTPUT)"

## help: show available targets
help:
	@grep -E '^##' Makefile | sed 's/## /  /'
