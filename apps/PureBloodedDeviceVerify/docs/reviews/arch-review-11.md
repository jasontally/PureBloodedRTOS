# Architecture review 11: UART touch harness and renderer fast paths

Fresh Haiku 5.5 reviews (`opencode-go/claude-haiku-5-5#low`):

1. UART harness initial review: CHANGES REQUESTED.
   - High: uart_parse_num accumulated unbounded digits, so a long numeric field
     could overflow u64 and trap. Fixed by capping accumulation at 65535 and
     returning ok=false.
   - Medium: wrap on to_i32/to_u32 allowed out-of-range coordinates/down after
     wrap. Fixed by the same bound check before conversion.
   - Medium: overlong line reset line_len but buffered the tail as a new
     command. Fixed with a `discarding` flag that drops bytes until LF.
   - Low: down>1 check now defensive; parser tests extended for overflow/wrap,
     S/H trailing spaces.
2. UART fix re-review: APPROVE WITH NOTES. No blocker/high/medium findings.
   Verified bounded accumulation (v <= 655359), discard-until-LF behavior, and
   extended tests.
3. Render fast paths review: APPROVE WITH NOTES. No blocker/high/medium
   findings. Noted medium process request for clipping test; added render test
   "row fast paths clip fill rect and scaled glyph at right edge", re-reviewed
   in the delta review with no blocker/high findings.

Changes:
- `main.blood`: UartCommand/parser (`T x y down`, `P x y`, `S`, `H`),
  nonblocking USB-Serial-JTAG RX line loop with discard on overlong input,
  `handle_uart_command` over the same step/dispatch/state machine plus
  safe_draw, acks with `us` (first byte to ack) and `draw_us` (redraw).
- `render.blood`: fill_rect writes byte pairs directly; draw_char_row/
  draw_text_at skip rows outside glyph vertical span and compute the glyph row
  directly; render_row uses fill_rect for background; clipping test.
- `package.blood`/lock: pins BSP 0844442a0b64a8bbcc5b836f113a176b09d406c9
  and ESP32-C6 eaba61a77ef802a481be47c27ab4404f934059c9 (USB serial RX).
- `README.md`: document UART protocol, measured timings, GDMA display, FLAC.

Evidence:
- Host gates: test 11/11 passed; check ok; lint 0 findings.
- riscv32imac build ok; flashed C6 verification image.
- UART hardware: H/S/P/T commands work; status us~16-31; full redraw
  draw_us~151000 (151 ms, down from ~226 ms before renderer fast paths);
  MIC tap us~186000 includes capture; overflow/wrap lines return err bad_cmd;
  60-byte line returns err line_long then next command executes; no panic.
- UART-driven Wi-Fi setup verified: P 95 211 opens WIFI SETUP, NEXT/ADD update
  picker/SSID; camera frame shows WIFI SETUP and controls; S screen=2.
- 60 s gate: bytes=2171, panic=0, port present, boot self-tests ok,
  silent=1, flac_sweep=1, UART tap ack observed.
