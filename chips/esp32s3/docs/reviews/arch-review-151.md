# Architecture review 151 — ESP32-S3 Wi-Fi MAC register foundation and pointer probe

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: skill SKILL.md 1-216 (EOF); chips/esp32s3/wifi.blood 1-128 (EOF).

## Verdict: APPROVE WITH NOTES

- Verified register offsets/masks from esp-open-radio S3 facts (+0x088 RX_BASE, +0x08c RX_NEXT, +0x090 RX_LAST, +0xc00 bit4 latch), SYSCON MAC reset bit2, visibility, and mock latch test.
- LOW notes fixed: single WIFI_MOCK_OLD_BASE constant; mock ignore-latch path added asserting probe false; restore best-effort documented. S3_SYSCON_WIFI_RST_EN_REG resolves from radio.blood (host gate compiles). Hardware gap documented: probe returns false (wifi_ptr=0) because MAC power/clock init sequence is not yet ported; file is not wired into DeviceVerify output. No blocker/high/medium findings in the code; hardware enable remains open work.

Gate verified in isolated worktree: check ok, 670 passed, 0 lint findings.
