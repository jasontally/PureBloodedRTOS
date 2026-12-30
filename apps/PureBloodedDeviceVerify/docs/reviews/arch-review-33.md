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

Hardware: final 414042 image flashed after board replug, 60 s gate passed,
boot capture bytes=2424 shows ble_ll=1/ble_mac_tx=1 and all prior checks;
Mac central discovered PUREBLOOD-C6 during the adv-listen loop and the device
logged events=200 scans=0 other=1 connect_req=0 (no CONNECT_IND). Evidence in
docs/reviews/c6-ble-adv-evidence.txt. Check/lint 0; DeviceVerify 16 tests; root
405 passed.
