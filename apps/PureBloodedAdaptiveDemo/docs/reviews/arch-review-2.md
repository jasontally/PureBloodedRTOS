# Architecture review 2: adaptive demo audio wiring and board dependency update

Reviewer: fresh Haiku 5.5 session (opencode-go/claude-haiku-5-5#low).

Files read: `main.blood` 1-91, `package.blood` 1-15, `README.md` 1-33.
Verdict: APPROVE WITH NOTES.

Resolved:
- Low `README.md`: width-cap failure wording changed to "after board init".
- Noted pre-existing duplicate `BoardError` catch list in `main.blood`; left
  unchanged (no new copy added; shared helper would be an unrequested refactor).
- BSP audio defaults (volume 0, amplifier off) verified in BSP review 6 and on
  hardware audio probe.

Checks on Blood 0.0.26 fork: `blood-dev test` 4/4, `check` ok, `lint` 0;
`pkg lock` 9 verified dependencies. C6 audio probe: board init ok, tx_ok=1,
cap1=cap2=1 full 2046-sample microphone captures, silent by default.
