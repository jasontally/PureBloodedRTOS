# Architecture review 27 — QEMU shakti_c probe, DeviceVerify, and Blood demo

Reviewers: `opencode-go/claude-haiku-5-5#low` (fresh sessions, three chunks:
UART/app code, apps/docs, plus compiler machine review recorded in compiler
`docs/reviews/arch-review-31.md`). Verdicts on commit `848242b`: **APPROVE WITH
NOTES** on all three chunks. Follow-ups: UART header verification **APPROVE**,
apps/docs fixes **APPROVE**, compiler docs rewrap noted in arch-review-31.

Files/ranges read:
- `chips/qemu/uart.blood` 1-70, 95-190, 250-285; QEMU `shakti_uart.c` 25-130
  and `shakti_uart.h` (`SHAKTI_UART_*` defines).
- `git show 848242b` for `apps/QemuRiscvProbeKit/main.blood`,
  `apps/QemuDeviceVerifyKit/kit.blood`, `apps/QemuDemoKit/demo.blood`,
  `chips/qemu/README.md`, `README.md`, `workspace.blood`,
  `docs/qemu-riscv-platforms.md`, `docs/stack.md`, `rtos/README.md`,
  `rtos/docs/port.md`.
- `apps/QemuShaktiCProbe/`, `apps/QemuShaktiCDeviceVerify/`,
  `apps/QemuShaktiCBloodDemo/` (all files); `apps/QemuDeviceVerifyKit/README.md`;
  `apps/QemuDemoKit/README.md`.

Findings and resolution:
- Low/process (UART reviewer): asked to verify Shakti UART offsets/bits against
  QEMU header; follow-up read `shakti_uart.h` and confirmed base `0x00011300`,
  TX `+0x04`, RX `+0x08`, STATUS `+0x0C`, INT_EN `+0x18`, TX_FULL bit 1,
  RX_NOT_EMPTY bit 2. **APPROVE**, no changes needed.
- Low: `chips/qemu/uart.blood` module doc did not list Shakti UART. Fixed.
- Low: `apps/QemuDemoKit/README.md` shakti command was prose and omitted
  `-nographic`; rewrote as a code block with `-nographic -monitor none`.
- Low: `apps/QemuDeviceVerifyKit/README.md` intro did not mention shakti_c;
  added UART-only shakti entry; added explicit `-monitor none` command to
  `apps/QemuShaktiCDeviceVerify/README.md`; rewrapped
  `apps/QemuShaktiCBloodDemo/README.md`.
- Note: historical `rtos/docs/reviews/arch-review-25.md` still says shakti_c not
  planned; left unchanged as a historical record; active docs now say rank 12
  Done with QEMU deprecation/no-wired-NIC honesty.
- None: probe boot `-bios` at `0x80000000`, PLIC SKIP honesty, thin wrappers,
  machine/demo naming, package counts (49 packages, 120 deps), and other
  machine branches unchanged.

Author verification after fixes: `blood check` ok; `blood lint` 0 findings;
full `blood test` 548/548; `blood test rtos` 91/91; compiler riscv32/riscv64
tests 6/6; all 16 QEMU probe runs across 12 machines pass (virt64 single 22/22 +
SMP 5/5, virt32 imac/imafc 22/22, sifive_u 22/22 + SMP 5/5, sifive_e 10/10,
microchip 22/22, spike 21/21, opentitan 22/22, k230 22/22, milkv-duo 22/22,
server-ref 21/21, tt-atlantis 21/21, xiangshan 21/21, shakti_c 21/21 with PLIC
skip); shakti_c UART DeviceVerify reaches READY and accepts S/R/N with
`eth nic=0 stage=1`; shakti_c demo renders and accepts `P`/`X`; virt/sifive
demos still render. No blocker/high/medium findings open.
