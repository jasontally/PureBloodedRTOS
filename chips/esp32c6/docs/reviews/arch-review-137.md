# Architecture review 137: C6 connectable advertising chain listen

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed new
`c6_ble_adv_listen`, `c6_ble_adva_matches`, `c6_ble_set_adv_gap`,
`c6_ble_radio_stop`, chain constants, and the DeviceVerify `ble_try_connectable`
connectable ADV_IND loop. Source references: esp-open-radio gen2.c adv_channel
(MIT) and docs/chips/esp32c6.md Table 4-5/Table 6-4.

Review history: initial CHANGES REQUESTED on clear order and missing stop on
TX timeout; fixed. Re-review CHANGES REQUESTED on an unsupported extra
post-SCAN_RSP RX window (no AdvA check, restart race, no spec basis, ignored
TX result); removed. Final simplification removed scan-response arming
entirely (no chain 0x07, no rsp buffer), so no automatic reply can be sent to
any received packet and no response TX race exists; SCAN_REQ is observed and
reported but not answered (documented ceiling). Fresh re-review verdict
APPROVE WITH NOTES: chain 0x0B TX then auto RX via Disabled bit; all timeout
paths bounded and stop radio; AdvA RX bytes 8..13 vs TX bytes 2..7; type5
len34 AdvA match -> ConnectInd; no false ConnectInd; app signature matches.
Low notes recorded: stale comment on c6_ble_set_adv_gap mentioning scan
response; no MMIO-free unit test for AdvA compare; CRC_GOOD clear timing and
choosing chain bit3 RX start are hardware-verified only.

Hardware history: image d636ba03... flashed, 60 s gate passed; Mac
CoreBluetooth central discovered PUREBLOOD-C6 (`found name=PUREBLOOD-C6
rssi=-34`) during the adv-listen loop and C6 captured/answered a real SCAN_REQ
(`scans=1`, `connect_req=0`). Final simplified image
41404215809ebd13ce3a368828df4a351432447bae14c6792adb6c8fa67752de was flashed
after board replug; 60 s port gate passed; boot capture bytes=2424 shows
ble_mac_tx=1 ble_ll=1 and all prior checks, no panic/WDT/backtrace; Mac central
discovered PUREBLOOD-C6 (rssi=-20) during the connectable loop with events=200,
scans=0/other=1, connect_req=0. CONNECT_IND capture, connection scheduling,
GATT, and SMP pairing remain unimplemented; PAIR never sets Paired.

## Addendum: RX END-only wait refinement

Fresh Haiku 5.5 reviewed the follow-up diff in `c6_ble_adv_listen`: clear
ADDRESS/END/CRC_GOOD after TX END, wait Disabled, then wait RX END only
(matching c6_ble_rx_one; ADDRESS no longer required). Verdict APPROVE WITH
NOTES: no stale events before RX, bounded timeout + radio_stop on all paths,
valid-packet classification unchanged; low notes: lost-packet timing ceiling
if work is added between TX END and clears, and bad-CRC frames with no ADDRESS
now report BadCrc instead of NoPacket. Hardware image 7f08ccef503ba50aa91c7d7a7109ae472fe839e277cb2c1cf529d671a81ea3d5 flashed,
60 s gate passed, boot capture bytes=2421 shows ble_mac_tx=1 ble_ll=1 and all
prior checks; PAIR runs captured bad=1/other=1 packets with connect_req=0.
Evidence: apps/PureBloodedDeviceVerify/docs/reviews/c6-ble-adv-rx-evidence.txt.
