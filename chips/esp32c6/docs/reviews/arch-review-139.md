# Architecture review 139: BLE connection-event timing helpers

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed appended
timing helpers in `chips/esp32c6/ble.blood` against esp-open-radio gen2.c
widening/conn_start/conn_end/event (MIT). Initial verdict APPROVE WITH NOTES;
medium wiring note: upd_pending bool did not encode instant check. Fixed by
renaming to upd_at_instant and documenting caller owns (counter+1)==upd_instant
and separate 1250*upd_winsize window update; added negative-delta widening
test. Fresh re-review verdict APPROVE, no open findings.

Verified: widening 300 + delta*(sca_ppm+500)/1e6 with delta<=0 guard returning
300 (intentional divergence from C unsigned wrap); conn_open entry-widening;
first entry end+1250*(1+WinOffset); next entry (heard?anchor:entry)+
1250*(interval + upd_at_instant?upd_winoffset:0); anchor addr_event-40;
constants LEAD 300, US_AA 40, UNIT 1250, OWN_PPM 500. Test arithmetic checked:
first entries 1003750/1001250, widening 302/open 1003448, negative delta 300,
next missed 1033750, heard 1030500, update 1034250, anchor 1000000.

Validation: check ok, lint0, root 407 passed; target image stays
7f08ccef503ba50aa91c7d7a7109ae472fe839e277cb2c1cf529d671a81ea3d5 (unused
helpers stripped; no reflash). Not yet wired to driver/connection state.
