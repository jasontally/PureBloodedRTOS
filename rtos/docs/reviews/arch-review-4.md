# Architecture review 4 — idle stack match and FromISR interrupt masking

Reviewer: `opencode-go/claude-haiku-5-5#low` (independent review subagent).
Scope: `types.blood` 80-105, `port/esp32s3.blood` 820-850, 1090-1170, 1270-1315, 1370-1515, `docs/port.md` 60-78/145-165, `docs/gaps.md` 82-92.

## Verdict: APPROVE WITH NOTES (no open findings)

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| Medium (pre-review audit) | `types.blood` `Config.min_stack_size` | Default idle stack was 256 words (1024 bytes); ESP-IDF `CONFIG_FREERTOS_IDLE_TASK_STACKSIZE=1536` (384 words). | Changed default to 384 words; updated stack budget docs (probe6 total 19,456 bytes). |
| Medium (pre-review audit) | `port/esp32s3.blood` `*_from_isr` wrappers | Calling an ISR-only wrapper from task context could take the kernel lock with interrupts enabled and deadlock against the same-core tick ISR. | All 8 FromISR wrappers mask local interrupts with `std.port.interrupt_save()` before `port_lock()` and restore after releasing the lock / requesting a switch. Documented as misuse guard, not a supported task-context mode. |

Reviewer confirmed all 8 wrappers (`resume_from_isr`, `queue_send_from_isr`, `queue_receive_from_isr`, `queue_give_from_isr`, `event_set_bits_from_isr`, `stream_send_from_isr`, `stream_receive_from_isr`, `notify_task_from_isr`) restore before returning and no other FromISR API was missed.

## Not changed (recorded gaps)

- Stack high-water marks are still not measured because the port has no stack base exposed by `std.port.context_create`; task stacks remain sized to fit the 32 KiB heap.
- One global kernel spinlock remains; measure tick jitter before changing the lock design.

## Finish gate at approval

Run from `/Users/jtally/blood/PureBloodedRTOS`:

- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev test .` -> 78 passed
- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev check .` -> ok
- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev lint .` -> 0 findings
