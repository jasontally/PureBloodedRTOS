# Architecture review 29 — ESP32-S3 PHY register safe probe

Reviewer: fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`), two parallel chunks (A lines 1-350, B lines 351-697 + main/README).

Files read: chips/esp32s3/phy_i2c.blood 1-697; apps/PureBloodedDeviceVerifyS3/main.blood 340-395; README.md 1-104; skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW chunk A: comment bit29 reads zero rests on hardware result. Accepted with hardware evidence phy_regs=15.
- INFO chunk A: probe briefly powers PHY analog rails and restores; must not run while PHY active. Caller note; read/restore-only doc added.
- LOW chunk B: rw_probe has no mock test for restore-after-failed-write. Accepted low; hardware probe verified restore path; rw_probe pre-existing.
- LOW chunk B: README did not document phy_regs mask. Fixed: added paragraph explaining 4-bit mask (on/off/ana/opt) and bit29 reserved readback.
- INFO README PHY not ported wording updated to note R probe touches registers read/restore only.

Verified chunk A: SYSCON bit1 original read, set/check/clear/check/restore; open_i2c_xpd writes 0xF8000000/0x80, checks defined ANA_CONF 0xD8000000 bits and OPTIONS0 bit7, restores originals, fence; 4-bit mask mapping. Chunk B: UART R order/format matches README; hardware no panic.

Hardware S3 image SHA-256 fa8c152ca56f1ccb369c0d3b3834d19330ed86e671f01efab92ccf5859adb392: boot board=s3 ... psram=1 pages=128 lp_core=1 ... mp3=1 pcm=46080 silent=1; UART R `ack radio ok=1 powered=1 iso_off=1 clocks=1 bt_resets_off=1 pwc=0 iso=128 clk=4294764479 rst=0 mac=132:199:187:96:42:56 i2c=1 i2c_r=1 reg=0 i2c_rw=1 phy_regs=15`. Gate: check ok, 497 passed, 0 lint findings.
