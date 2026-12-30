# Architecture review 30: embedded MP3 sweep summary self-test at boot

Reviewed with `platform/audio/docs/reviews/arch-review-1.md` by fresh Claude
Haiku 5.5: `main.blood` lines 636-643 where `audio.summarize_mp3(sweep_mp3())`
validates 40 frames, 15380 bytes, 48000 Hz mono and logs `mp3=1/0`; plus
`sweep_mp3.blood` generated const array/function/test headers (middle bytes
not read; first/last bytes and lengths cross-checked). Verdict CHANGES
REQUESTED then APPROVE WITH NOTES after side-info scfsi and test fixes; no open
high/medium. Log only, no control-flow change.

Hardware evidence `docs/reviews/c6-mp3-evidence.txt`: image sha256
7c726a2c74d30acc230720f5c6791626f7916166e59f4346be6168b5f15e3b04 flashed at
0x100000; 60 s port gate passed; capture shows mp3=1 plus all prior checks.
