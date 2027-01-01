This is the PureBloodedRTOS monorepo: a Blood workspace with the RTOS kernel, platform packages, chip support, BSP, and apps.

## Layout and ownership

- `rtos/` — package `purebloodedrtos`: portable kernel, shared port `port/common.blood`, per-chip facts.
- `platform/{soc,runtime,drivers,boot}/` — platform packages. Contracts and shared runtime live here; no board/app/kernel code.
- `chips/<chip>/` — chip support: live bindings, chip `soc` maps, driver implementations, boot/linker glue, radio/PHY. No board or app code.
- `bsp/` — `bsp/bsp` generic board services, `bsp/components/*` reusable device components, `bsp/boards/*` board packages. A board package depends on `bsp`, components, and one chip package.
- `apps/` — `blood-esp32-demo` (`blood` + `core` packages), `PureBloodedDeviceVerify`, `PureBloodedAdaptiveDemo`. Apps are workspace consumers and integration tests.

Do not edit files under `.blood/` or `target/`.

## Project rules

- Pure Blood only: no C, assembly, generated C/assembly, or FFI to other languages in firmware/stack packages. Use `std`, `pkg/`, Blood target primitives (`std.hw`, `std.target`, `std.port`, `@section`).
- Kernel is optional: `platform` and `chips` never depend on `rtos`; apps depend on `rtos` only when they need preemptive tasks.
- Keep chip-specific code in `chips/<chip>/`; keep board-specific code in `bsp/boards/<board>/`; do not duplicate another chip's or board's code when a shared package fits.
- Workspace members are listed in `workspace.blood`; dependencies between packages are local `Dep { name: "package" }`. Do not add Git URL/path pins for packages inside this repo.
- Multiple sessions may share this repo. Never run `git add -A`, `git reset`, `git clean`, or rewrite shared root files. Stage only your package paths; pull/rebase before pushing.
- Record architecture reviews in the relevant package's `docs/reviews/arch-review-N.md`; run `blood check`, `blood lint`, and `blood test` at the end.
- Release stage gates and the `tear` fuzz requirement for beta/release live in `docs/releasing.md`; do not cut beta or release without its evidence.

## Target builds

- Host checks use Blood `0.0.29`.
- ESP32-S3 device builds need the fork compiler branch `pureblooded-target` (`esp32s3` target).
- ESP32-C6 device builds need the fork compiler branch `riscv-port` (`riscv32imac` / `riscv32imafc` targets).
- Build the fork compiler and sealed std store as described in `platform/README.md`; no released compiler has these targets/primitives yet.

## Device and board rules

- After every flash: watch `/dev/cu.usbmodem*` for 60 s with no process holding the port open; it must stay present. Then capture 15 s serial and require exactly one boot banner, continuous frame/log lines, and no `rst:`, panic, WDT, or backtrace lines.
- On a loop, capture evidence first (reset reason, panic/backtrace, port up/down, muted test). Reflashing alone is not a root-cause fix.
- Use one serial reader at a time. Opening USB-Serial-JTAG can reset the board.
- Never leave a test, tone, or diagnostic image on the board; reflash the final artifact and verify its path/hash.
- `purebloodedrtos.spawn` `stack_depth` is in 32-bit words, not bytes. Keep the demo game task at 4096 and audio at 2048 unless measured high-water marks say otherwise. Put large buffers in PSRAM/static memory.
- Never block or retry in task-time logging on USB-Serial-JTAG; write while the FIFO accepts bytes, then drop the rest.
