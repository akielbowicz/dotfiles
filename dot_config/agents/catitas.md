# catitas — research corpus & CLI

Multi-provider AI-chat research pipeline. Tool repo:
`~/para/areas/dev/gh/ak/catitas` (uv project, `catitas/justfile`). Corpus
exposed at `~/cotorreo` (symlink; also `catitas/data` inside the repo).
Canonical location map: `pinky where corpus` / `pinky where catitas`.

## Querying from any project (one hop, offline)

The ledger (`index.json`) knows every conversation — no provider network
needed. Prefixes resolve through `data/index.json` (exact id, then unique
case-insensitive prefix); ambiguous prefixes exit 1 listing candidates.

```sh
catitas search "quantum tunneling"          # conversation-shaped FTS (--provider P --since D)
catitas show <conv_id-prefix> --head 50     # path + content
catitas locate <conv_id-prefix>             # path + ledger row
catitas convs                               # 10 most recent (by remote ts)
```

First `search` builds the FTS index at `data/index/` (tens of seconds
once; derived/regenerable). `rg --follow -l "<term>" <view-dir>/` still
works over materialized views. Never `rg`-guess paths under
`cotorreo/raw/_conversations` directly — use the verbs.

## Corpus layers (what may be edited)

| Layer | Rule |
|-------|------|
| `raw/` | **Immutable evidence** — never edit/rename/delete; hourly systemd timer syncs through the same tree (hold `~/.local/state/catitas/hourly-sync.lock` for long manual ops) |
| `distilled/` | Derived, regenerable (`classification-<tag>.json`, `threads-<tag>.json`, `overview.md`) |
| `synthesized/` | Hand/agent-written topic reports |
| `views/` | Materialized trees — regenerable, disposable: rebuild, don't repair; each view dir has its own `AGENTS.md` contract |

## Conventions agents get wrong

- **Date truth**: use ledger sidecar `ts` (remote conversation time from
  per-provider listers). NEVER select by transcript mtimes (download time)
  or ledger `updated_at` (sync wall-clock).
- **Secrets**: `data/tokens.json` = live session cookies — gitignored;
  never print/paste/commit. Regenerate: `uv run catitas extract-creds`.
- **Regenerate pipeline**: `just classify <since>` → `catitas threads
  <since>` → `catitas view threads <since>` (from `catitas/`).
- **Synthesis** is delegated via skill:
  `.agents/skills/catitas-synthesis/SKILL.md`.
- **Tests**: `just test` / `just test-offline` in `catitas/` (hermetic,
  never run pytest with keys loaded).
- **Known provider quirks**: qwen bearer tokens expire fast; claude free
  accounts 403 on old project convs; meta is 403.
- **Commits** (tool repo): atomic, split by concern, explicit paths, no
  AI attribution.

Repo-level contract (findability recipes, views, provider quirks):
`~/para/areas/dev/gh/ak/catitas/AGENTS.md`; standing in the corpus:
`~/cotorreo/AGENTS.md`.
