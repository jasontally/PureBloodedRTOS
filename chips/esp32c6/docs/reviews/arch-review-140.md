# Architecture review 140: BLE connection-event state machine

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`chips/esp32c6/ble.blood` lines 485-558 (BleConnState, init, plan, done, test)
against esp-open-radio `/private/tmp/eor/components/blecore/gen2.c` (whole
file) and `include/blecore_conn.h` fields.

Initial verdict CHANGES REQUESTED: reviewer could not locate gen2.c; medium
findings counter+1 overflow trap and latency/timeout stored unused. Fixes:
counter uses wrapping_add(1u16) matching C uint16 wrap; init doc scopes module
to timing/channels only and states latency/timeout stored for later supervision
and hop masked without range validation. Fresh re-review verdict APPROVE WITH
NOTES, no open first two findings; low note that C ctrl.c owns supervision
while this module only does timing/channels.

Cross-checked: init entry=end+1250*(1+winoffset), anchor=CONNECT_IND end,
unmapped0/counter0; plan uses CSA1+h widening open; done heard anchor=
addr_event-40, next entry=(heard?anchor:entry)+1250*interval, missed keeps
anchor, counter/unmapped advance once; test values 1003750, open1003448,
heard anchor1000500 entry1030500 ch14 open1030182, missed entry1060500 ch21.
Validation: check ok, lint0, root 408 passed; target image unchanged
7f08ccef503ba50aa91c7d7a7109ae472fe839e277cb2c1cf529d671a81ea3d5 (unused
helpers stripped; no reflash). Not yet wired to radio/connection event loop.
