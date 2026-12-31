# Architecture review 35: stereo MP3 sweep host test and boot self-test

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed new
`apps/PureBloodedDeviceVerify/stereo_sweep.blood` (~321 lines; embedded
4,244-byte CC0 stereo-sweep.mp3, test), `assets/stereo-sweep.LICENSE`, and the
`main.blood` boot addition (`mp3_stereo=1 us=...`). Verdict APPROVE WITH NOTES;
medium threshold-units item resolved by evidence: the C reference printed
Goertzel magnitudes |X| = 9.337e6 (L 1 kHz) and 9.335e6 (R 4 kHz); the Blood
test evaluates power |X|^2, so expected values are ~8.72e13 and >1e13 threshold
and >100x cross-channel ratio hold; both host test and device boot check passed.
Low notes: sum-abs bounds rest on reference run; legal wording standard for
encoder output; generator command not in repo (ffmpeg lavfi sine 1000/4000 Hz,
amerge, libmp3lame 128k stereo 48k, command used to generate asset).

Verified: byte count 4244, ID3v2 20-byte offset, Goertzel coefficients
1.982890/1.732051, recurrence/window 4800 frames, L/R interleave indexing
pcm[2i]/pcm[2i+1], test reference sample bounds (L3000=507, R3000=-1946,
L8000=-3087, R8000=-1945), boot self-test len25344 and sample bounds, CC0-1.0
license statement.

Hardware evidence: image sha256
c58401c7546a5e5a2938d3b3cc8b138928a36037993ac7224936a49ab70b8d3f flashed at
0x100000; 60 s port gate passed; boot capture bytes=2478 shows mp3=1,
mp3_pcm=1 len=46080 us=4471484, mp3_stereo=1 us=1787696, ble_ll=1,
silent=1/flac_sweep=1, no panic/WDT/backtrace. Check/lint 0; root 412 passed.
