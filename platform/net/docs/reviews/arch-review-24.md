# Architecture review 24 — Thread promotion parent state and Detached docs

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict:
**APPROVE WITH NOTES**.

Files/ranges read:
- `platform/net/thread_net.blood` 1-456 (whole file).

Findings:
- Finding 1 satisfied: `thread_become_router` (line 125) and
  `thread_become_leader` (line 140) clear `parent_ext` to `[0u8; 8]` along
  with `has_parent` and `parent_rloc16`, matching `thread_detach` (103-111).
  `ThreadState` (22-30) has no other parent-only field.
- Finding 2 consistent: doc comments (113-115, 129-131) say any role including
  Detached is accepted and only `rloc16` is validated; checks (119, 133) match.
- Regression test (398-424) attaches a child with nonzero `parent_ext`, then
  checks `has_parent == false`, `parent_rloc16 == 0`, and
  `parent_ext == [0u8; 8]` after Router and Leader promotion, plus Detached
  to Router/Leader behavior.
- No blocker, high, or medium findings.
- Low, 116-117 and 395-397: Sanguine-TL attribution wording cannot be verified
  from the repo. Kept as required by the task instructions.

Author validation (stock Blood 0.0.29, temporary copy of `platform/net` because
the full workspace needs the fork compiler for unrelated target apps):
`blood test -k 'Thread config, addresses' thread_net.blood`,
`blood test -k 'Thread promotion clears' thread_net.blood`, and
`blood test -k 'Thread MLE lowpan' thread_net.blood` each passed 1/1;
`blood check thread_net.blood` ok; `blood lint thread_net.blood` 0 findings.
The external Sanguine-TL model checks were not re-run.
