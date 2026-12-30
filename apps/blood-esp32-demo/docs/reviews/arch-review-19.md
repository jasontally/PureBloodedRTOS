# Architecture review 19: adaptive Low-detail water strip reuse

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. `core/demo.blood:3418-3545` (render_water): APPROVE WITH NOTES. No
   blocker/high/medium findings. Verified bounds (max index 64799), copy
   offsets (0/180/360/540 from -720), wrote_prev gating when py advances, and
   hash low-half consistency. Notes: intentional Low-tier change freezes odd
   strips across frames; detail_level mapping defined outside range.
2. `core/demo.blood:4800-4822` (new test): APPROVE WITH NOTES. No
   blocker/high/medium findings. Note: test is a smoke check (both hashes
   non-zero and different) and does not verify Low pixel correctness beyond
   differing output; accepted, golden/per-strip check can be added if needed.

Changes:
- `core/demo.blood`: low detail (detail_level raw >= 2, C6 tier) copies each
  odd 4-row water strip from the previous strip instead of recomputing,
  halving vertical water resolution and render cost; High/Medium unchanged.
- Added host test rendering High and Low frames and asserting different,
  non-zero hashes.

Evidence:
- `blood-dev-new test --frozen`: 18/18 passed; check ok; lint 0 findings.
