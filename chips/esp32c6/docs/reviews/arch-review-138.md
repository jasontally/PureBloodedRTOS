# Architecture review 138: BLE CSA1 and SCA ppm scheduling helpers

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`chips/esp32c6/ble.blood` lines 385-428 against esp-open-radio
components/blecore/include/blecore_llq.h ll_sca_ppm and ll_csa1 (MIT).
Verdict APPROVE WITH NOTES, no blocker/high/medium.

Verified: c6_ble_sca_ppm maps 0..7 to 500,250,150,100,75,50,30,20 ppm with
&7 mask; c6_ble_csa1 computes (unmapped+hop)%37, builds used[37] from 37-bit
map bit k/8 k%8, returns unmapped when n=0 or channel enabled, else
used[unmapped%n]; tuple returns (new_unmapped, channel). Hand-checked worked
examples hop7 all channels -> 7,14,21,28,35,5 and {00,FE,FF,FF,1F} -> 16,14.
Low notes: redundant &0xFF at line 410; no explicit empty-map test; top 3 bits
of chmap byte4 intentionally ignored.

Validation: check ok, lint0, root 406 passed; target rebuild hash unchanged
7f08ccef503ba50aa91c7d7a7109ae472fe839e277cb2c1cf529d671a81ea3d5 (unused
helpers stripped; no reflash needed). These helpers are connection-event
scheduling groundwork and are not yet wired to connection state.
