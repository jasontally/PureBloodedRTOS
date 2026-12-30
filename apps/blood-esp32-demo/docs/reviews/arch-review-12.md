# Architecture review 12: low-memory background-cache bypass

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Low notes: the new
equivalence test covers only one frame pair (later frames/mode changes not
compared); `bg_b` uses `[]` literal without a comment. Performance of
re-rendering the sky each frame must be measured on C6.

Changes:
- `core/demo.blood`: `frame_impl` accepts a `bg` slice shorter than
  `BG_WORDS` as "no cache"; it re-renders `render_bg_part` for both parts each
  frame instead of saving/restoring. Full `bg` (S3) keeps the cache path
  unchanged. Added test comparing frame hash and framebuffer words between a
  cached 24120-word `bg` and an empty `bg` after part 0 + part 1.

Evidence:
- Workspace `blood-dev test --frozen`: 17/17 passed.
- `blood-dev check`: ok; `blood-dev lint`: 0 findings.
