# Awesome Claude Allow List

A curated, ready-to-use collection of Claude Code permission rules for commands that are safe to run without manual approval.

## The Problem

Claude Code asks for your approval before running every bash command. This is a sensible default — but in practice, most commands Claude runs during a typical developer or DevOps session are completely safe: inspecting logs, querying Kubernetes, checking git history, listing cloud resources, reading package metadata.

Approving each of these individually is constant friction. Over time you accumulate a long tail of one-off approvals scattered across multiple `settings.json` files with no structure or rationale behind them.

**This repo solves that.** It provides a single, well-organized `settings.json` you can drop into your Claude config and immediately stop being prompted for hundreds of commands that have no business requiring approval.

## What "Safe" Means Here

Commands in this list are safe in the sense that **they do not modify system state** — they read, inspect, list, describe, diff, or validate. They do not create, delete, update, apply, or execute.

The exceptions are the allow files ending in `-not-read-only.jsonc`. These hold everyday commands that do change the repo or run project code, such as `git checkout -b` and `pytest`. Move them out of `allow/` if you want a strictly read-only list.

That said, you are still giving an AI permission to run these commands autonomously. You should:

- Understand that Claude decides *when* and *why* to run them, not just *whether* it can
- Review the allow files and remove any categories irrelevant to your environment
- Not treat this list as a substitute for understanding what Claude is doing in your session

## Coverage

Rules live in four folders:

- `allow/`: 11 files, 519 unique rules that run without a prompt.
- `ask/`: 4 files, 10 rules that always prompt.
- `deny/`: 3 files, 18 rules that are always blocked.
- `not-included-allow/`: 9 files, 692 allow rules that `make build` ignores. Move a file into `allow/` to include it.

If a command matches more than one list, deny wins over ask, and ask wins over allow.

### Allow rules (`allow/` and `not-included-allow/`)

| File | Coverage |
|---|---|
| `ansible.jsonc` | ansible-playbook (--check/--syntax-check only), ansible-doc, ansible-inventory, ansible-lint |
| `aws.jsonc` | AWS CLI read-only — EC2, EKS, ECS, S3, IAM, Lambda, RDS, CloudWatch, Route53, and more |
| `azure.jsonc` | Azure CLI read-only — VMs, AKS, Networking, Storage, RBAC, Key Vault, Monitor, and more |
| `database-clis.jsonc` | psql, mysqladmin, redis-cli (safe commands), pg_isready, Kafka inspection |
| `docker.jsonc` | Docker inspect, logs, ps, stats, compose config, swarm inspection |
| `gcloud.jsonc` | GCP CLI read-only — GCE, GKE, Cloud Run, IAM, SQL, Storage, DNS, Logging, and more |
| `gh.jsonc` | GitHub CLI — PRs, issues, runs, workflows, releases, search, secrets list |
| `git.jsonc` | Comprehensive read-only git — log, diff, blame, stash list, for-each-ref, reflog show, and more |
| `git-not-read-only.jsonc` | **Not read-only:** git checkout -b, git mv |
| `hpc-ml.jsonc` | Slurm (squeue, sacct, sinfo, scontrol show), nvidia-smi, Hugging Face `hf auth whoami` |
| `kubectl.jsonc` | Kubernetes get/describe/logs/top/diff + Helm list/get/show/template/lint |
| `lang-package-management.jsonc` | pip, npm, yarn, cargo, go, mvn, gradle, gem, composer, and more — query only |
| `observability.jsonc` | promtool, amtool, logcli, otelcol, grafana-cli, vector, fluent-bit |
| `os-package-management.jsonc` | apt, dnf, yum, pacman, brew, apk, snap, flatpak — query only |
| `python-not-read-only.jsonc` | **Not read-only:** pytest, python -m pytest |
| `shell-readonly.jsonc` | Core Unix utilities — awk, cat, grep, jq, diff, stat, lsof, ss, man, openssl, git (read-only), code counters (cloc, scc, tokei), etc. |
| `systemd.jsonc` | systemctl (read-only, including `--user` status/list-units), journalctl, systemd-analyze, timedatectl, resolvectl |
| `terraform.jsonc` | Terraform, OpenTofu, and Terragrunt — plan, validate, show, output, state list |
| `vault.jsonc` | HashiCorp Vault — read, list, kv get, policy/auth/secrets inspection |
| `version-managers.jsonc` | nvm, pyenv, rbenv, asdf, mise, rustup, volta, fnm — list/show only |

### Ask rules (`ask/`)

| File | Coverage |
|---|---|
| `filesystem.jsonc` | rm -rf |
| `git.jsonc` | git push, git reset --hard, git clean |
| `hpc-ml.jsonc` | Slurm scancel, Hugging Face uploads and repo create/delete |
| `project-data.jsonc` | Edits inside the project's `data/` and `checkpoints/` folders |

### Deny rules (`deny/`)

| File | Coverage |
|---|---|
| `filesystem.jsonc` | rm -rf on root, home or any absolute path, chmod 777, chown -R, mkfs, dd to devices |
| `remote-code-execution.jsonc` | curl/wget piped into a shell, eval |
| `secrets.jsonc` | Reading `.env` files, SSH keys and the Hugging Face token |

## Usage

**Build the merged configs:**

```bash
make build
```

This strips JSONC comments and merges all files in `allow/`, `ask/` and `deny/` into `settings.json` (Claude Code) and `opencode.json` (opencode, converted by `opencode.jq`). To build only one of them, run `make claude` or `make opencode`. Building requires `make` and `jq`.

**Add to your Claude config:**

Copy the generated `settings.json` to one of these locations. This overwrites any settings file already there.

Project-level (affects only this repo):

```bash
cp settings.json .claude/settings.json
```

User-level (affects all projects):

```bash
cp settings.json ~/.claude/settings.json
```

> **File rules that start with a single `/` only work at project level.** Claude Code resolves them relative to where the settings file lives, so in `~/.claude/settings.json` the `.env`, `data/` and `checkpoints/` rules apply to `~/.claude/` and not to your projects.

Or merge manually into an existing settings file — the output contains only `permissions.allow`, `permissions.ask` and `permissions.deny` arrays, which you can append to your current rules.

**Rebuild after changes:**

```bash
make clean && make build
```

## Customization

Each rule file is independent. To exclude a category (e.g. you don't use Azure), simply don't use those rules — the Makefile picks up all `*.jsonc` files in `allow/`, `ask/` and `deny/`, so you can move any allow file you don't need into `not-included-allow/`, or delete any ask or deny file, before building. After moving or deleting files, run `make all` to force a full rebuild.

To add your own rules, create a new `.jsonc` file in `allow/`, `ask/` or `deny/` following the same format and run `make build`. The key inside the file (`allow`, `ask` or `deny`) decides which list its rules go to, so it should match the folder. The opencode conversion supports `Bash`, `Read` and `Edit` rules and stops with an error on any other type.

## Contributing

PRs welcome for new categories, additional commands within existing categories, or corrections to commands that are misclassified as safe.
