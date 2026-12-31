# Architecture review 146: C6 Wi-Fi MAC RX ring driver and PHY channel helper

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of
`chips/esp32c6/wifi.blood` 1-114, `phy_set_chan.blood` 1-65,
`phy_bb_init.blood` 255-271, and `chips/esp32c6/linker/esp32c6.ld` 95-107.

Verdict: APPROVE WITH NOTES. No blocker/high findings.

Notes and resolutions:
- Medium (wifi.blood stored length bound): reviewer asked to confirm whether
  stored length includes FCS. E264 / openwifi `radio_rx` bound uses
  `RX_HEAD + (air_len - 4) <= stored`, so stored length covers the 104-byte
  header plus payload without FCS (rounded up to 4). Added comment naming the
  measured bound; logic unchanged.
- Medium (wifi.blood descriptor/buffer read ordering): added `soc.reg_fence()`
  after reading completed descriptor word0 and after resetting the descriptor
  to EMPTY.
- Low (unused TX constants): removed TX_LIST/TX_LEN/INT_RAW/INT_CLEAR/TX_DONE
  constants from wifi.blood; they return with the TX implementation.
- Low (phy_chan_input doc range): caller supplies channel 1..14; scan uses
  1..13; no runtime guard added because all callers are internal constants.
- Low (phy_bb_init `c6_phy_reg_init` return discarded): pre-existing behavior
  kept in this change.
- Low (linker comment): comment now says top 112 KiB = 64 KiB stack + three
  16 KiB DMA windows.
- Info: local reassignment without `let mut` is required by Blood v0.0.26.

Author validation: check ok, lint 0 findings, 423 tests passed. Hardware image
`bf919a1c4ae0c79abea477eddc02042f7c0518676f8f542f5e76f216e9f786f1`; 60 s gate
passed; boot capture green; passive scan over air received beacons on channel 1
(`ok=1 backend=c6-mac-rx frames=2 ssid=ATT357`).
