# PureBloodedRTOS

A clean-room, pure-Blood re-implementation of the FreeRTOS kernel behavior.

## Goal

Reproduce the functionality of the FreeRTOS kernel used today (tasks, scheduler,
queues, semaphores, mutexes, event groups, stream buffers, timers, task
notifications, critical sections, tick/timer services, and the ESP32-S3 port)
in pure Blood. No C, assembly, or other-language sources, and no FFIs to other
languages.

Copy FreeRTOS functionality and API semantics exactly unless doing so conflicts
with Blood's language rules, ownership model, or project standards. Where a
difference is unavoidable, document it and why. Aim to run the behavior FreeRTOS
tests exercise; use upstream/ESP-IDF tests as the behavioral reference rather
than inventing a shortcut API.

## Reference

- ESP-IDF's bundled FreeRTOS kernel: `~/esp/esp-idf/components/freertos/FreeRTOS-Kernel`
- ESP-IDF FreeRTOS wrapper and test apps: `~/esp/esp-idf/components/freertos`
- Blood language: `~/blood` and `~/.blood/default/share/skill/SKILL.md`

## Status

New project; design and implementation in progress.
