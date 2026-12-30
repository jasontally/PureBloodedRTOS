# Architecture review 1: MPEG-1 Layer III frame header, side info, and summary

Fresh Claude Haiku 5.5 sessions (`opencode-go/claude-haiku-5-5#low`) reviewed
new `platform/audio/mp3.blood` (253 lines), `platform/audio/package.blood`,
generated `apps/PureBloodedDeviceVerify/sweep_mp3.blood` header/function/tests,
workspace/package dependency wiring, and DeviceVerify boot `mp3` log.

Initial verdict CHANGES REQUESTED:
- HIGH: side-info `scfsi` is 4 bits per channel (4 mono, 8 stereo), but the
  code skipped 0 mono / 4 stereo, shifting granule fields by 4 bits.
- MEDIUM: the only test used an all-zero side-info frame, so it could not
  detect the offset bug.
- LOW: granule bounds check ran after the 59-bit reads.
- LOW: no ID3v2 footer-flag (0x10) test.

Fixes: `pos = base + 9 + private_bits + 4*channels`; bounds check
`pos + 59 <= base + side_info_len*8` at start of each granule/channel; test
adds non-zero mono frame expecting p23=291, big_values=21, global_gain=200,
block_type=0, total_big_values=21; ID3 footer test expects offset 30 and None
at 29. Fresh re-review verdict APPROVE WITH NOTES: all HIGH/MEDIUM/LOW fixes
verified, mono layout 9+5+4+2*59=136 bits (17 bytes), stereo 9+3+8+4*59=256
bits (32 bytes); remaining LOW note: stereo non-zero side-info frame has no
test yet (stereo path not relied on; sweep asset is mono). No open high/medium.

Hardware evidence apps/PureBloodedDeviceVerify/docs/reviews/c6-mp3-evidence.txt:
image sha256 7c726a2c74d30acc230720f5c6791626f7916166e59f4346be6168b5f15e3b04
flashed at 0x100000; 60 s port gate passed; capture bytes=2485 shows
loopback=1 netlink=1 ipv6=1 lowpan=1 tcp=1 dhcp=1 slaac=1 dhcp6=1 mp3=1,
phy_init=1 ... ble_mac_tx=1 silent=1 flac_sweep=1, no panic/WDT/backtrace.

Ceiling: this is header/side-info/summary parsing only. Huffman, requantization,
stereo processing, and IMDCT/synthesis to PCM are not implemented yet, so the
FLAC decoder remains the only audio decode path on device.
