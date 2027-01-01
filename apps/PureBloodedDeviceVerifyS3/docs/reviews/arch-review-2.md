# Architecture review 2 — S3 DeviceVerify microphone and tone checks

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`), chunk B.

Files read: main.blood 1-473, package.blood, linker.ld, README.md, skill SKILL.md.

## Verdict: APPROVE WITH NOTES

- LOW main.blood:378 — `amp_off failed` ends verify_task, not boot. Accepted: boot keeps amplifier off and the task exits without drawing; no silent=true claim.
- LOW linker.ld:18 — 16 KiB `.audio_dma` window is referenced by board audio constants (`AUDIO_DMA_TX_BASE`/`RX_BASE`) rather than a linker section; reservation is required and documented.
- LOW linker.ld:28 — 24 KiB main stack vs chip default 32 KiB is intentional to preserve task heap; header comment documents the layout.
- LOW main.blood:150,338,417 — 4096-word stack relies on hardware validation; repeated mic/tone runs passed without overflow symptoms.
- LOW README.md:42 — build example uses `/tmp`; no code impact.

No blocker, high, medium, or open findings.
