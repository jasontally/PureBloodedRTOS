# Architecture review 9: full-duplex stop_rx keeps TX clocks alive

Fresh Haiku 5.5 reviewer (`opencode-go/claude-haiku-5-5#low`) read:
- `i2s.blood` 1-85 and 350-540 (changed stop_rx and constants).

Verdict: APPROVE WITH NOTES.
- Root cause: microphone capture calls `start_rx`/`stop_rx`; `stop_rx` unconditionally cleared `RX_CONF START`. Full-duplex TX uses the RX module's shared BCK/WS clocks, so after the boot MIC self-test all later tones were silent.
- Fix: `stop_rx` reads `TX_CONF START`; only clears `RX_CONF START` when TX is idle. GDMA IN link stop and interrupt clear run in both cases.
- Low `i2s.blood` 465-466: stale comment saying stop_rx clears RX_START; fixed in same change to describe TX-active exception.
- Low `i2s.blood` 494-505: no host fake-register test for TX-active branch; accepted, hardware-verified.

Hardware re-test after fix: two 2046-sample microphone captures both succeeded, then Mac microphone captured the 800 Hz tone (RMS -14.9 dB, peak 0 dB; 800/1600 Hz energy 171.5/375.9). Host gates: test 12/12, check ok, lint 0.
