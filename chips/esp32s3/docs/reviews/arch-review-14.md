# Architecture review 14 — ESP32-S3 eFuse factory MAC reader

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/efuse.blood 1-49 (full); apps/PureBloodedDeviceVerifyS3/main.blood 348-385; apps/PureBloodedDeviceVerifyS3/README.md 1-94; AGENTS.md; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW efuse.blood:3-5 — header said little-endian byte order but decode is network/big-endian octets. Fixed: comment now states network (big-endian) octet order matching IDF.
- INFO efuse.blood:18 — MAC_1 mask applied twice; harmless, accepted.

Verified: register addresses 0x60007044/0x60007048; decode m0=hi>>8, m1=hi&FF, m2..m5=lo bytes big-endian; multicast bit is hi bit8; blank/all-ones rejections; UART R decimal output; README limits.

Hardware: S3 UART R `ack radio ok=1 powered=1 iso_off=1 clocks=1 bt_resets_off=1 pwc=0 iso=128 clk=4294764479 rst=0 mac=132:199:187:96:42:56` matches esptool `read_mac` `84:c7:bb:60:2a:38`. Gate: check ok, 494 passed, 0 lint findings. No PHY/MAC/controller yet.
