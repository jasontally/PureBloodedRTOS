# PureBloodedRTOS

A clean-room, pure-Blood re-implementation of the FreeRTOS kernel behavior.

## Goal

Reproduce the functionality of the FreeRTOS kernel used today in ESP-IDF
(V10.5.1, ESP-IDF SMP modified): tasks, scheduler, queues, semaphores, mutexes,
event groups, stream/message buffers, timers, task notifications, critical
sections, tick/timer services, and the ESP32-S3 port behavior.

Everything in this repository is pure Blood. There are no C, assembly, or
other-language sources and no FFI to other languages. Behavior follows the
reference unless a Blood rule requires a difference; each difference is
documented in `docs/differences.md`.

## Status

Implemented and tested in pure Blood against the reference behavior:

- Kernel scheduler core: task create/static create, priority scheduling,
  time slicing, SMP affinity/per-core current/dual-core rules, delay and
  delay-until, tick increment and overflow delayed lists, suspend/resume,
  suspend-all/resume-all with pended ticks, delete/termination cleanup,
  priorities and mutex priority inheritance, task notifications, critical
  nesting, hooks, task tags, TLS pointers/deletion callbacks, stack metadata,
  task info/system state, idle-step cleanup, sleep-mode status.
- Lists: intrusive-index equivalent of `list.c` (sorted/end insert, O(1)
  remove, round-robin next-entry iteration).
- Queues/semaphores/mutexes: typed copy queues with back/front/overwrite,
  send/receive/peek, ISR variants, semaphore/counting/recursive mutex
  semantics, mutex holder tracking, priority inheritance and timeout
  disinheritance, reset, queue registry names/numbers/types, queue sets.
- Event groups: all FreeRTOS wait/set/clear/sync/delete behavior including the
  event-list control-bit encoding.
- Stream and message buffers: ring buffer, trigger levels, partial sends,
  message framing/4-byte length prefix, blocking send/receive with timeouts,
  reset, ISR variants, completion notifications.
- Software timers: timer properties, command queue, active/overflow timer
  lists, one-shot and auto-reload, backlog catch-up, start/reset/stop/change
  period/delete, ISR commands, pending function calls, daemon task creation.
- ESP32-S3 port contract and compiler/stdlib gap analysis in `docs/gaps.md`.
  The hardware context-switch/interrupt path is not claimed complete; it
  requires pure-Blood compiler primitives and no C/assembly/FFI shim.

## Documentation

- `docs/architecture.md` - layers, ownership model, scheduling and blocking
  design.
- `docs/freertos-inventory.md` - detailed behavior inventory of the reference
  kernel, ESP-IDF additions, ESP32-S3 port, and test corpus.
- `docs/differences.md` - every deliberate difference and why Blood requires
  it.
- `docs/gaps.md` - exact compiler/stdlib capabilities needed for the ESP32-S3
  port.
- `docs/api-map.md` - FreeRTOS API to Blood method mapping.
- `docs/test-plan.md` - upstream/ESP-IDF test mapping and coverage plan.

## Build and test

Requires Blood 0.0.23. This is a library package; run from the repo root:

```sh
blood check
blood lint
blood test
blood build
```

## Reference

- ESP-IDF's bundled FreeRTOS kernel: `~/esp/esp-idf/components/freertos/FreeRTOS-Kernel`
- ESP-IDF FreeRTOS wrapper and test apps: `~/esp/esp-idf/components/freertos`
- Blood language: `~/blood` and `~/.blood/default/share/skill/SKILL.md`
