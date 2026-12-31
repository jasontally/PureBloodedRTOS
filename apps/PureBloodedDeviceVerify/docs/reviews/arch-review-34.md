# Architecture review 34: wire pure-Blood MP3 PCM decoder into DeviceVerify

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5^low`) reviewed
`apps/PureBloodedDeviceVerify/main.blood` changes: verify task stack_depth
raised 4096u32 -> 16384u32 words (64 KiB, because decoder needs ~30 KiB stack);
boot self-test after mp3=1 calls audio.decode_mp3_to_pcm(sweep_mp3()) checking
len 46080, pcm[1650]==1, pcm[40000] range, logging mp3_pcm=1 len=46080 us=...;
run_tone decodes MP3 sweep while muted, then unmute/volume50/amp on, plays
chunks of 510 stereo frames duplicating mono sample, always restores amp off,
volume0, mute. Verdict APPROVE WITH NOTES, no blocker/high/medium.

Verified: spawn stack_depth words *4 -> 65536 bytes, within MAX_STACK_BYTES;
decode before amp ensures no sound before amp on; every exit path restores
mute+volume0+amp off; play chunk bounds n<=510 -> samples index <=1019; None
decode sets ok false and still restores; run_tone only called from .Tone
dispatch. Low notes recorded: boot len= log printed constant 46080 (flag
checks real p.len()), partial last chunk replays stale tail up to 10 ms
(existing chunking pattern), heap peak not independently measured. The stack
fix was confirmed by hardware: previous 16 KiB verify stack hung during
decoder; 64 KiB completes full decode in 4.47 s on C6 soft-float.

Hardware evidence `docs/reviews/c6-mp3-tone-evidence.txt`: image sha256
bc391f562eb5998eed667be5e691d60ef30f78e9d5bf969c3ea4c16fd41ee047 flashed at
0x100000; 60 s port gate passed; boot capture bytes=2448 shows mp3=1 and
mp3_pcm=1 len=46080 us=4470673 plus all prior checks; UART TONE tap logs
`tone runs=2 ok=1 silent_restored=1` with ack us=5747016; Mac microphone
recording (/tmp/tone_rec.wav 8 s 48 kHz mono) shows sweep-band energy peaks at
100 Hz and 250 Hz during playback. Check/lint 0; root 411 passed.
