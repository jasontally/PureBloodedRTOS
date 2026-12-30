# Architecture review 25: BT BB MAC idle primitive

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: added r1 low
nibble failing case (0x10) and r3 upper-bit passing case (0x9). Reviewer could
not inspect bt_bb_v2.o disassembly; predicate taken from author recovery.

Changes:
- `rf.blood`: first libbtbb.a (bt_bb_v2.o) translation: STATUS0..3 registers
  and bbmac_idle_for_swrst predicate/wrapper; literal tests for every condition.

Evidence:
- `blood-dev-new test --frozen`: 34/34 passed; check ok; lint 0 findings.
