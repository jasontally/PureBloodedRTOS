# Architecture review 18: PHY digital register backup primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
First pass APPROVE WITH NOTES; medium finding: short-buffer path returned
0x12 (same as successful base-only backup). Fixed by returning distinct local
code C6_PHY_DIG_BACKUP_SHORT_BUF=0x10; table test now pins all 18 entries.
Follow-up review resolved medium/low findings and returned APPROVE WITH NOTES
(remaining low: no fake-MMIO wrapper test for save/restore/extra branch).

Changes:
- `rf.blood`: C6_PHY_DIG_BACKUP_REGS (18 MMIO register addresses recovered
  from libphy.a phy_feature.o), optional extra registers 0x600A8060/0x600A807C
  gated by 0x600A9814 bit 2; c6_phy_dig_reg_backup(save, mut buf) saves/
  restores 18 or 20 values, returns 0x10/0x12/0x14; result helper and full
  table test.

Evidence:
- `blood-dev-new test --frozen`: 27/27 passed; check ok; lint 0 findings.
