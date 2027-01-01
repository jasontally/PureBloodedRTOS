# Architecture review 26 — QEMU DeviceVerify, Blood demo, wired Ethernet

Reviewers: `opencode-go/claude-haiku-5-5#low` (fresh sessions in seven chunks).
Initial commit reviewed: `c1c396e`; fixes reviewed in `0305e61` and the final
working-tree follow-ups. Final verdicts: **APPROVE** (compiler time helpers,
fixed net/NIC/UART/DeviceVerify/demo pieces) and **APPROVE WITH NOTES** on the
unchanged/final chunks; no blocker, high, or medium findings remain open.

Chunks and initial verdicts:
- Compiler time helpers (`a462ecfef`): APPROVE WITH NOTES; fixed in `724029a49`
  (canonical timebase table, fail closed on ESP32-C6), re-review APPROVE; recorded
  in compiler `docs/reviews/arch-review-30.md`.
- `platform/net/nic.blood` + `eth.blood` 1–340: APPROVE WITH NOTES (payload
  slice safety confirmed against `parse_ethernet`/`parse_ipv4`; nested 1536-byte
  send buffers → DeviceVerify task raised to 6144 stack words; DHCP ACK now
  requires matching server-id; DNS reviewed in next chunk).
- `platform/net/eth.blood` 341–end + re-review of 100–480 (DNS): APPROVE WITH
  NOTES (added `toff <= end`, `uack == also_seq`, ping `end <= len` and DNS
  `uoff <= end` guards; stage documented as progress marker; follow-up APPROVE).
- `chips/qemu` console/mmio/time/random/README + probe-kit refactor: CHANGES
  REQUESTED (OpenTitan RX tested STATUS bit 4 RXIDLE instead of bit 1 RXFULL;
  fixed; `Console.Uart.write_line` now CRLF; re-review APPROVE WITH NOTES).
- `chips/qemu/net.blood` virtio-net/GEM: APPROVE WITH NOTES then re-review
  APPROVE WITH NOTES (16-bit inflight wrap fixed; RX length bounds and fences
  added; virtio reset fails closed; GEM MDIO WTN=2 and bounded NSR.IDLE checks
  with fail-closed timeout; fence moved between GEM word0/word1; final follow-up
  APPROVE).
- `apps/QemuDeviceVerifyKit` + thin apps: APPROVE WITH NOTES then CHANGES
  REQUESTED (port overflow accepted `N 65540` as 6554; fixed to fail closed;
  stack comment corrected; parse trailing junk rejected; missing machine root
  prints visible error; root set before start; follow-up APPROVE).
- `apps/QemuDemoKit` + thin apps + docs: APPROVE WITH NOTES (P trailing bytes
  rejected; dt clamped before `*256`; dead timer removed; P_FPS reset comment
  added; follow-up APPROVE; reset command not requested and README does not
  claim it). Docs updated for packages, QEMU tables, network plan, stack map.

Author verification after final fixes: `blood check` ok; `blood lint` 0
findings; full `blood test` 541/541; `blood test rtos` 91/91; compiler
riscv32/riscv64 tests 6/6 (5 executed, 1 cached); all 11 QEMU probes pass
(virt64 single 22/22 + SMP 5/5, virt32 imac/imafc 22/22, sifive_u 22/22 + SMP
5/5, sifive_e 10/10, microchip 22/22, spike 21/21, opentitan 22/22, k230 22/22,
milkv-duo 22/22, server-ref 21/21, tt-atlantis 21/21, xiangshan 21/21); QEMU
virt RV64/RV32 virtio-net and sifive_u GEM DeviceVerify reach `stage=40` with
`dhcp=1 netif=1 arp=1 ping=1 dnsq=1 tcp=1 http=1`; QEMU virt RV32/RV64 and
sifive_u demos render ANSI frames and accept `T`/`P`/`H`/`X` (long press enters
`mode=1`). No blocker/high/medium findings open.
