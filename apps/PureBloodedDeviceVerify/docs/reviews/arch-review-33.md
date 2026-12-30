# Architecture review 33: DeviceVerify connectable advertising / CONNECT_IND listen

Reviewed with `chips/esp32c6/docs/reviews/arch-review-137.md` by fresh Claude
Haiku 5.5: `main.blood` ble_try_connectable builds ADV_IND with static-random
TxAdd (0x40), runs up to 200 advertising events across channels 37/38/39 with
c6_ble_adv_listen (200k/20k poll budgets), counts ScanReq/TxFailed/NoPacket/
Other/BadCrc, reads 36 RX bytes on ConnectInd and validates with
parse_connect_ind (ble_ll.blood), logs init address/access/interval/timeout/
hop/sca, and never sets Paired (pairs stays 0; PAIR logs ok=0 connect_req=N).
Verdict APPROVE WITH NOTES, no blocker/high/medium; final simplification
removed SCAN_RSP arming and the rsp buffer.

Hardware: d636 image central discovery + SCAN_REQ capture as recorded in
arch-review-137; final 414042 image flash blocked by board not entering
download mode. Check/lint 0; DeviceVerify 16 tests; root 405 passed.
