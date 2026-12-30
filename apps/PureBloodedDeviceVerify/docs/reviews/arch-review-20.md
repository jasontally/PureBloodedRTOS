# Architecture review 20: full C6 PHY bring-up in DeviceVerify

Fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`) reviewed
`main.blood` lines 1-82 and 620-645 against `phy_register_chip.blood` signature
lines 60-119 and `phy_cal_data.blood` lines 60-104. Verdict APPROVE WITH NOTES;
no blocker/high/medium.

Verified: linker path comment now `chips/esp32c6/linker/esp32c6.ld`; call
signature/types match `c6_phy_register_chipv7_phy`; `c6_systimer_init()` runs
before `ble_delay_us` uses SYSTIMER; mode-1 zero-cal check writes first12 from
version 345 + mac8 and compares invsum against zero stored word; flags offset
0xA4 matches state setter; cal indices in bounds; boot order
modem_enable -> full_phy_init -> bt_bb_v2_init -> BB readbacks -> ble_mac_tx_adv.

Notes: low path check for zero cal if invsum==0 (sum==0xFFFFFFFF): for
mac8=[C6,0,0,0,0,06,0,0] and version 345 the only nonzero words are
0x159 + 0xC6 + 0x600 = 0x81F, inv=0xFFFFF7E0 != 0, so check returns 1 and mode
1 takes the mode=2 full calibration + backup path. Stack high-water not
measured; 440-byte cal buffer and register locals fit in 16 KiB task stack by
inspection.

Changes:
- `apps/PureBloodedDeviceVerify/main.blood`: `full_phy_init` helper (systimer
  init, 440-byte zero cal, placeholder mac8 matching BLE public address,
  register_chipv7_phy mode 1 xtal 40 MHz max_polls 100000, log status/flags/
  cal bytes) and boot call after modem_phy_enable before bt_bb_v2_init; stale
  linker path comment fixed.

Hardware evidence (after fixing the C6 libphy pwdet slot overrides in
arch-review-136): flashed `/tmp/deviceverify.bin` at 0x100000 on
/dev/cu.usbmodem3101 (sha256
06a13d79ad0b65987fb746fe8f5258f053e8fe43f01cc7d04e9d51a6bde09796); boot serial
shows phy_init=1 status=1 flags=26269352 cal0=89 cal1=1, bt_bb_init=1
bb2008=234881024 bb2018=370157578, ble_mac_tx=1, silent=1, flac_sweep=1,
lp_core=1, no panic/WDT/backtrace; 60 s reboot gate port remained present.
Over-air BLE/Wi-Fi capture still pending (no external sniffer).

Evidence: `blood check apps/PureBloodedDeviceVerify` ok; `blood lint` 0
findings; host tests 13 passed; riscv32imac target build with blood-dev-new10 +
linker script ok (`/tmp/deviceverify.elf`), esptool elf2image ok
(`/tmp/deviceverify.bin`).
