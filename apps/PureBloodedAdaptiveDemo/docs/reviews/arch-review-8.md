# Architecture review 8: adaptive fixed-point panel scaling

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. Full `main.blood` (1-313): APPROVE WITH NOTES. No blocker/high/medium
   findings. Low notes: unused MAX_ROW_WORDS constant; missing h > 448 panel
   upper bound; per-pixel Q16 mapping costs ~36-45 ms/frame (136-153 ms vs
   ~100 ms before, accepted; hoist column table if budget matters).
2. Delta re-review (lines 1-22, 180-198): APPROVE WITH NOTES. No
   blocker/high/medium findings; unused constant removed, h > 448 check added;
   DMA fit math/FB word format consistent with core.

Changes:
- `main.blood`: Fit/fit_for(w,h) computes centered square min(w,h) and Q16
  step=(360<<16)/dst; fill_display_words nearest-neighbor scales core
  framebuffer rows into panel words with black borders; fit_touch_x/y inverse
  mapping for touch_step; panel validation accepts even 200..448 dimensions;
  row_words max 224 and row_bytes dynamic; boot logs `fit=<dst> off=<x>,<y>`.

Evidence:
- Host gates: test 2/2 passed; check ok; lint 0 findings.
- Camera: demo shown scaled to full 368-pixel panel width, vertically centered
  (off 0,40), no side borders.
- Serial: fit=368 off=0,40 detail=2; frames ~136-153 ms (was ~93-111 ms with
  1:1 mapping), hashes unchanged for same frames.
- 60 s gate: bytes=3129 panic=0 port_present=True, reached frame 400.
