# Architecture review 3: odd panel height guard

Fresh Haiku 5.5 reviewer (`opencode-go/claude-haiku-5-5#low`) read:
- `main.blood` 1-94, `README.md` 1-39.

Verdict: APPROVE WITH NOTES.
- Odd heights now rejected before drawing, closing the prior low finding that
  the last row could be skipped.
- Low `main.blood` 24/29/82: exit codes not documented in README; accepted,
  messages are printed on failure.
- Note: BoardError catch list duplication is pre-existing; no new copy added.
- Note: BSP `Display.draw_rows` exclusive end verified in board ownership.

Checks with fork `blood-dev`: test 4/4 passed, check ok, lint 0.
