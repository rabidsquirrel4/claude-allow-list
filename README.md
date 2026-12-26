# Awesome Claude Allow List

A curated, ready-to-use collection of Claude Code permission rules for commands that are safe to run without manual approval.

## The Problem

Claude Code asks for your approval before running every bash command. This is a sensible default — but in practice, most commands Claude runs during a typical developer or DevOps session are completely safe: inspecting logs, querying Kubernetes, checking git history, listing cloud resources, reading package metadata.

Approving each of these individually is constant friction. Over time you accumulate a long tail of one-off approvals scattered across multiple `settings.json` files with no structure or rationale behind them.

**This repo solves that.** It provides a single, well-organized `settings.json` you can drop into your Claude config and immediately stop being prompted for hundreds of commands that have no business requiring approval.

## What "Safe" Means Here

Commands in this list are safe in the sense that **they do not modify system state** — they read, inspect, list, describe, diff, or validate. They do not create, delete, update, apply, or execute.

That said, you are still giving an AI permission to run these commands autonomously. You should:

- Understand that Claude decides *when* and *why* to run them, not just *whether* it can
- Review the allow files and remove any categories irrelevant to your environment
- Not treat this list as a substitute for understanding what Claude is doing in your session

## Coverage

18 allow files, 1,207 unique rules, split across two folders:

- `allow/`: 9 files, 515 unique rules. `make build` includes these.
- `not-included-allow/`: 9 files, 692 rules. `make build` ignores these; move a file into `allow/` to include it.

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
| `hpc-ml.jsonc` | Slurm (squeue, sacct, sinfo, scontrol show), nvidia-smi, Hugging Face `hf auth whoami` |
| `kubectl.jsonc` | Kubernetes get/describe/logs/top/diff + Helm list/get/show/template/lint |
| `lang-package-management.jsonc` | pip, npm, yarn, cargo, go, mvn, gradle, gem, composer, and more — query only |
| `observability.jsonc` | promtool, amtool, logcli, otelcol, grafana-cli, vector, fluent-bit |
| `os-package-management.jsonc` | apt, dnf, yum, pacman, brew, apk, snap, flatpak — query only |
| `shell-readonly.jsonc` | Core Unix utilities — awk, cat, grep, jq, diff, stat, lsof, ss, man, openssl, git (read-only), code counters (cloc, scc, tokei), etc. |
| `systemd.jsonc` | systemctl (read-only, including `--user` status/list-units), journalctl, systemd-analyze, timedatectl, resolvectl |
| `terraform.jsonc` | Terraform, OpenTofu, and Terragrunt — plan, validate, show, output, state list |
| `vault.jsonc` | HashiCorp Vault — read, list, kv get, policy/auth/secrets inspection |
| `version-managers.jsonc` | nvm, pyenv, rbenv, asdf, mise, rustup, volta, fnm — list/show only |

## Usage

**Build the merged configs:**

```bash
make build
```

This strips JSONC comments and merges all allow files into `settings.json` (Claude Code) and `opencode.json` (opencode). To build only one of them, run `make claude` or `make opencode`. Building requires `make` and `jq`.

**Add to your Claude config:**

Copy the generated `settings.json` into your Claude project settings:

```bash
# Project-level (affects only this repo)
cp settings.json .claude/settings.json

# User-level (affects all projects)
cp settings.json ~/.claude/settings.json
```

Or merge manually into an existing settings file — the output contains only a `permissions.allow` array, which you can append to your current rules.

**Rebuild after changes:**

```bash
make clean && make build
```

## Customization

Each allow file is independent. To exclude a category (e.g. you don't use Azure), simply don't use those rules — the Makefile picks up all `*.jsonc` files in `allow/`, so you can move any file you don't need into `not-included-allow/` before building.

To add your own rules, create a new `.jsonc` file in `allow/` following the same format and run `make build`.

## Contributing

PRs welcome for new categories, additional commands within existing categories, or corrections to commands that are misclassified as safe.
