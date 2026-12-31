# Architecture review 23 — Blood 0.0.29 migration

Reviewer: `opencode-go/claude-haiku-5-5#low` (fresh session). Verdict: **APPROVE WITH NOTES**.

Files/ranges read:
- `platform/net/thread_net_device.blood` 583-672 (commit `0073417` diff).
- `package.lock` and `workspace.blood` (commits `ff1b6b2`, `5e2387d`, `0073417`).
- 0.0.29 skill file and `std.sig` entries for `std.os.into_raw`, `std.os.from_raw`, `std.os.Fd.virtual`, `std.os.BorrowedFd.virtual_id`.

Findings:
- Note, `platform/net/thread_net_device.blood:586-587`: the `ThreadNet` doc block was detached above the new helper. Fixed in commit `80d0c5a` by moving `thread_net_fd_raw` above the layer doc block.
- Note, `platform/net/thread_net_device.blood:598`: `raw.to_u32()` wrapped negative ids. Fixed in commit `80d0c5a` by rejecting `raw < 0` with `EBADF`.
- Note, `platform/net/thread_net_device.blood:664`: `std.os.into_raw` on a virtual fd consumes ownership and is side-effect free (`std/os.blood` returns the stored raw value). No action needed.

Verification: `blood check` ok, `blood lint` 0 findings, `blood test` 466/466; device builds for ESP32-S3 blooddemo and ESP32-C6 DeviceVerify + AdaptiveDemo; ThreadNet targeted test 2/2.
