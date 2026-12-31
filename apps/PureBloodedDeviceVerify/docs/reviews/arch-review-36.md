# Architecture review 36: BLE LL control PDU codecs

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`ble_ll.blood` lines 200-341 additions (LL opcode constants, LlVersionInd,
LlLength, little-endian helpers, build/parse LL_VERSION_IND, FEATURE_RSP,
LENGTH_REQ/RSP, TERMINATE_IND, single-byte START/PAUSE_ENC ops, tests).
Verdict APPROVE WITH NOTES, no blocker/high/medium.

Verified opcodes and PDU layouts: VERSION_IND 6 bytes (opcode, version,
company LE16, subversion LE16), FEATURE_RSP 9 bytes, LENGTH_REQ/RSP 9 bytes
(max_rx_octets/time, max_tx_octets/time LE16; accepts only 0x14/0x15),
TERMINATE_IND 2 bytes, single-byte ops only 0x05/0x06/0x0A/0x0B; bounds
checks before every write/read; test values 251=0xFB, 2120=0x0848, rejects
short version/length input, wrong opcode. Low notes: doc comment says requests
but also builds responses; builders lack short-buffer negative tests; length
octet/time ranges not validated (codec only). These codecs are not yet wired
to the radio/LL connection loop.

Validation: check ok, lint0, DeviceVerify 20 tests passed, root 413 passed;
target image hash unchanged c58401c7546a5e5a2938d3b3cc8b138928a36037993ac7224936a49ab70b8d3f
(unused codecs stripped; no reflash needed).
