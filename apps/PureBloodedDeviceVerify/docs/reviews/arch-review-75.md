# Architecture review 75 — C6 BLE peripheral-initiated pairing (SMP Security Request)

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: ble_ll.blood 1-25; main.blood 590-640; README.md 30-80; skill SKILL.md 1-120.

## Verdict: APPROVE WITH NOTES

- LOW main.blood:616-618 — a failed `l2cap_wrap` for the optional Security Request set permanent `smp_err`. Fixed: removed the fatal assignment; `sec_sent` remains false so a later event retries, with a comment noting the 256-byte txq cannot fail the wrap.
- INFO ble_ll.blood:2-4 — header comment still said LL scheduling/pairing were future stages. Fixed: comment now says the codecs are used by the C6 DeviceVerify pairing path (MAC scheduling, LL, SMP, GATT).
- INFO main.blood:605-615 — gate and queue fields correct; `txq_stage_after=0` leaves stage unchanged.
- INFO README.md:42-50 — matches code (10 events, SC no bonding/MITM, macOS not validated).
- Scope note: reviewer did not read the full SMP RX path or definitions of sc_active/txq_pending; race-safety is supported by hardware runs in both directions (central-initiated and peripheral-initiated `paired=1 err=0`).

No open findings. Hardware final image:
- Peripheral-initiated (S3 NimBLE central skipped its own initiate, logged `Waiting for peripheral security request`): C6 `ble conn events=600 heard=63 missed=537 tx=63 new=63 sn=0 nesn=1 rx_llid=3 rx_len=6 ll=6 ll_op=2 smp=4 smp_code=13 drop=0 stage=9 paired=1 err=0`; `ble pair ok=1 backend=adv-listen connect_req=1 pairs=1`; S3 `encryption change event; status=0`, `Service discovery complete; status=0`, `VERIFY read value status=0 len=4`, `VERIFY write value status=0 attr_handle=15`, `VERIFY read status status=0 len=1`.
- Central-initiated (same code path, earlier run): paired stage=9 paired=1 err=0; S3 GATT verify read/write/status all status=0.
- macOS CoreBluetooth connected and triggered a Pairing Request after the Security Request but timed out mid-pairing in this shell environment; documented as not validated.
- Final images restored: C6 boot `ble_mac_tx=1 thread_attach=1`; S3 boot `psram=1 pages=128`, `mp3=1 pcm=46080`, `silent=1`.

Gate: blood check ok, 484 tests passed, 0 lint findings, riscv32imac build ok.
