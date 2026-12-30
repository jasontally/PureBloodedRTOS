# Architecture review 121: C6 set_rx_gain_cal_iq_new buffer constant fix

Fresh Claude Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`) of changed
region `phy_rxiq_cal.blood` lines 1-75 against c6-rxiq-cal-evidence.txt lines
1-90 (verbatim 0x01000100 store at 0x82-0x8a). Verdict APPROVE, no findings.
Fix: initial DCO buffer halfwords of 0x01000100 are 0x0100/0x0100 (little
endian), not 0x0100/0x0001; line changed to `[256i16, 256i16]` and doc lines
14-15 updated. Rest of file unchanged; prior full file approved in
arch-review-116. Tests: blood check ok, lint 0, 141 passed.
