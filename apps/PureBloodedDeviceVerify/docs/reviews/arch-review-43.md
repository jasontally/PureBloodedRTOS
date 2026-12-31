# Architecture review 43: pure-Blood ATT/GATT server database and PDU handler

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviews of
`apps/PureBloodedDeviceVerify/ble_gatt.blood` (file split into lines 1-280 and
281-522 for context limits; pure host-tested protocol/database module, BLE
loop wiring pending).

Final verdicts: APPROVE WITH NOTES (both halves). No blocker/high findings open.

Review rounds and resolutions:
- Round 1 CHANGES REQUESTED:
  - High Write Command sent ATT errors: fixed to return 0 on all command paths.
  - High MTU response echoed client value: fixed response carries server RX MTU
    0xF7 (247), effective min stored in db.mtu.
  - Medium Read/Blob could exceed rsp.len: clamped to min(mtu-1, rsp.len-1).
  - Medium Read By Type leaked non-readable attrs: returns READ_NOT_PERMITTED.
  - Medium short rsp guard dropped responses: guard only on req bounds, error
    needs 5 bytes, payload capped by rsp.len; MTU checks rsp.len>=3 first.
  - Low fw string "0.1.0", dead test code removed, names clarified, tests added.
- Round 2 CHANGES REQUESTED:
  - Medium Read By Type/Group accepted 128-bit length 21 as 16-bit: require
    req_len == 7 else INVALID_PDU; tests added.
  - Medium Read By Type wrote header before first-item fit check: check
    2+pair <= cap/rsp.len before header else INVALID_ATTRIBUTE_LEN; test added.
  - Low tiny rsp <2 guard; unknown command opcode bit6 returns 0.
- Round 3 CHANGES REQUESTED:
  - Medium characteristic property byte used permission constants (Broadcast
    instead of Read; CCCD triggered by WriteWithoutResponse): added spec
    GATT_PROP_* bits (READ=0x02, WRITE=0x08, NOTIFY=0x10, BROADCAST=0x01),
    separated props from GATT_PERM_*, CCCD only for GATT_PROP_NOTIFY; props/CCCD
    test added.
  - Note MTU response length check moved before mutating db.mtu.
- Round 4 APPROVE WITH NOTES:
  - Medium item_len u8 truncation risk: added pair <= 255 guard in Read By Type.
  - Medium CCCD test did not tie CCCDs to Notify declarations: now counts
    Notify declarations and asserts notify_count == cccd_count.
  - Low notes accepted: table-full Option ignored in add_characteristic (default
    DB uses 19/24 slots); doc says rsp should be >=5 for errors while guard is 2
    with att_error safely returning 0 on short buffers; service UUID values are
    always 2 bytes today; short buffer tiny-MTU test covered.

Author validation: `blood check .` ok, `blood lint .` 0 findings, `blood test .`
434 passed. Hardware BLE GATT wiring/peer test pending (S3 test peer remains
unresponsive).
