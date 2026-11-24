<!-- WAI:START --># Workflow Tools

This project uses **wai** to track the *why* behind decisions — research,
reasoning, and design choices that shaped the code. Run `wai status` first
to orient yourself.

Detected workflow tools:
- **wai** — research, reasoning, and design decisions
- **beads** — issue tracking (tasks, bugs, dependencies). CLI command: **`bd`** (not `beads`)

> **CRITICAL**: Apply TDD and Tidy First throughout — not just when writing code:
> - **Planning/task creation**: each ticket should map to a red→green→refactor cycle; refactoring tasks must be separate tickets from feature tasks.
> - **Design**: define the test shape (inputs/outputs) before designing the implementation.
> - **Implementation**: write the failing test first, then make it pass, then tidy in a separate commit.

> **When beginning research or creating a ticket**: run `wai search "<topic>"` to check for existing patterns before writing new content.

## Quick Start

1. `wai sync` — ensure agent tools are projected
2. `wai status` — see active projects, phase, and suggestions
3. `bd ready` — find available work items

When context reaches ~40%: stop and tell the user — responses degrade past
this point. Recommend `wai close` then `/clear` to resume cleanly.
Do NOT skip `wai close` — it enables resume detection.

## Available Pipelines

| Pipeline | When to Use | Start |
|----------|-------------|-------|
| epic-orchestrator | Executing one ready child issue of an epic via subagent orchestration instead of inline implementation | `wai pipeline start epic-orchestrator --topic=<topic>` |
| tdd-ro5 | Autonomous feature, bugfix, or refactor work where tests and review must gate progress | `wai pipeline start tdd-ro5 --topic=<topic>` |

> Pipeline steps may have gates that enforce artifact creation, review coverage, and oracle checks before advancement. Run `wai pipeline gates <name>` for details.
> **Before any edit**: run `wai pipeline current --json`; if a run is active for this project, resume it (`wai pipeline next`) rather than starting ad-hoc work.

## Autonomous Work Policy

Proceed without routine confirmation when the next step is clear.
Do not ask to continue, fix, or commit — just do it.

**Stop and ask** only when:
- Conflicting requirements or ambiguous intent
- Destructive actions (data loss, force-push, drop table)
- Credentials, secrets, or external services not yet authorized
- Unresolved test failures after two attempts
- Push, deploy, or release — always get explicit authorization
- Context approaching 40% — recommend `wai close` then `/clear`

## Detailed Instructions

Full workflow reference — session lifecycle, capturing work, command cheat
sheets, cross-tool sync, and PARA structure — lives in **`.wai/AGENTS.md`**.
Read it at the start of your first session or when you need detailed guidance.

Keep this managed block so `wai init` can refresh the instructions.


<!-- provenance: generator=wai version=0.13.2 source=WAI sha=7a7d1a84 -->
<!-- WAI:END -->

## Global Agent Instructions

- **tdd-ro5 default**: any non-trivial implementation task (feature, bugfix, refactor) in a repo
  with wai pipelines runs inside `wai pipeline start tdd-ro5 --topic="<task>"` — start it before
  the first production edit, or resume the active run (`wai pipeline current --json` → `wai pipeline next`).
  Skip only for trivial typo/format changes; note the skip in one line. RED (failing test) precedes production edits.
- Prefer `just` commands over custom shell scripts — check `just --global-justfile --list` first
- All notes in `.org` format (org-mode syntax)
- Dotfiles managed with chezmoi — source at `~/para/areas/dev/gh/ak/dotfiles`
- **beads tracked-export invariant**: in every repo, `.beads/issues.jsonl` must be the source of truth (`no-db: true` in `.beads/config.yaml`), git-tracked, and fresh. After any `bd` issue change: `bd export -o .beads/issues.jsonl && git add -f .beads/issues.jsonl && git commit` (the global `~/.gitignore` excludes `.beads/` — a plain `git add` silently no-ops). `ddl doctor` flags violations (`ddl.repo.beads-export`); `ddl init --gates` re-wires it idempotently.

## Details

Full workflows and references in `~/.config/agents/`:

| File | Contents |
|------|----------|
| [`~/.config/agents/chezmoi.md`](~/.config/agents/chezmoi.md) | Dotfiles management, tracked files, chezmoi commands |
| [`~/.config/agents/note-taking.md`](~/.config/agents/note-taking.md) | `just` note commands, repo locations, agent-friendly sync |
| [`~/.config/agents/stream-journaling.md`](~/.config/agents/stream-journaling.md) | Stream journaling methodology and role |
| [`~/.config/agents/canticos.md`](~/.config/agents/canticos.md) | Personal CLI tools from `~/para/areas/dev/gh/charly/canticos` (terapia, ci-usage, …) |

## Personal CLI tools (canticos)

- **terapia** — typed query CLI (nushell) over Pi agent sessions: `terapia list|tools|errors|stats|raw`. Use it INSTEAD of writing bespoke python/heredoc parsers over `~/.pi/agent/sessions`; output is JSON, incremental mtime-keyed cache in `~/.cache/terapia`.
  - Useful for post-mortems: `terapia errors --all --group-by class`, `terapia tools <session-id-prefix> --errors-only`.
  - Tests: `python3 ~/para/areas/dev/gh/charly/canticos/tests/test_terapia.py`

## Context discipline

- Each distinct task gets its own session — do not chain unrelated work in one session
- Summarize tool outputs longer than 50 lines before continuing; never dump full output into context
- When reading files >200 lines, read only the relevant section
- If a tool call fails 2× in a row, stop and report rather than retry
- Research subagents return a ≤500-token summary, not raw findings, into the parent context

<!-- WAI:REFLECT:REF:START -->
## Accumulated Project Patterns

Project-specific conventions, gotchas, and architecture notes live in
`.wai/resources/reflections/`. Run `wai search "<topic>"` to retrieve relevant
context before starting research or creating tickets.

> **Before research or ticket creation**: always run `wai search "<topic>"` to
> check for known patterns. Do not rediscover what is already documented.


<!-- provenance: generator=wai version=0.13.2 source=WAI:REFLECT:REF sha=73879972 -->
<!-- WAI:REFLECT:REF:END -->
