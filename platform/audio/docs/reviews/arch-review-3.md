# Architecture review 3: MPEG-1 Layer III stereo/IMDCT/synthesis and PCM decode

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`platform/audio/mp3_pcm.blood` (~622 lines) in two chunks (lines 1-360 and
351-end), `platform/audio/mp3.blood` mode_ext addition, and
`apps/PureBloodedDeviceVerify/sweep_mp3.blood` tests, against minimp3 (CC0).

Part 1 verdict APPROVE WITH NOTES: PAN, midside, intensity top-band/process,
reorder, antialias, dct3_9, imdct36, idct3, imdct12/short, imdct_gr,
change_sign and DCT-II start match minimp3. Low notes: unused other_sfc
parameter (MPEG-2 only), benign prev>=0 guard, reorder scratch size contract.

Part 2 initial verdict APPROVE WITH NOTES: Medium n_long_bands 32k shift not
present (MPEG-1-only: HDR_GET_MY_SAMPLE_RATE is 6/7/8 never 2 so shift is 0;
comment added); Medium ID3v1 TAG/truncated trailing frame aborted whole decode
(now break cleanly at TAG, parse_header None, or truncated frame). Also found
and fixed two real bugs during cross-check: reorder src advance was 2*len but
minimp3 total advance is 3*len (inner len + outer 2*len); mono granule 1 used
fi.g2 instead of fi.g1 in finish_channel (now nch==1 uses g0/g1, stereo
g0/g1/g2/g3). Fresh re-review verdict APPROVE WITH NOTES: fixes verified
against minimp3; no blocker/high/medium; low note mid-stream corrupt header
truncates rather than resync (documented ceiling). Verified scale_pcm,
synth_pair, synth zlin indices/negative relative offset, window/output order,
qmf mono/stereo update, reservoir save/restore, maindata offsets, channel
scfsi/huffman limit, stereo dispatch, test expectations 46080 samples and
sum abs 79.6-79.7M. Validation: check ok, lint0, root 411 passed; target image
unchanged 7f08ccef503ba50aa91c7d7a7109ae472fe839e277cb2c1cf529d671a81ea3d5
(decoder not yet wired into DeviceVerify playback; stripped from image).
Ceiling: host-tested mono sweep + synthetic stereo side-info parser test;
stereo full PCM not exercised on a stereo asset yet. Final image including the
decoder module sha256 239b33cdfed27d0a2fba50da220fff077b67df2af5084500ed53fdfb0c63cb5f
was flashed; 60 s gate passed; boot capture bytes=2494 shows all prior checks
(see apps/PureBloodedDeviceVerify/docs/reviews/c6-mp3-pcm-build-evidence.txt).
