# Architecture review 9 — circular continuous I2S TX DMA ring

Reviewer: `opencode-go/claude-haiku-5-5#low` (independent review subagents, two rounds).
Scope: `drivers/dma.blood` 1-65, `drivers/i2s.blood` 1-155, 310-390, 560-590, `drivers/drivers_tests.blood` 680-747, `drivers/docs/interface.md` 143-240.

## Verdict: APPROVE WITH NOTES (no open findings)

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| Medium | `drivers/i2s.blood` `start_ring_tx` / `i2s_tx_ring` | GDMA OUT_LINK embeds only the low 20 bits of the descriptor address; descriptor lists outside internal DRAM would be silently truncated. | `i2s_ring_ok` requires `soc.is_dram(desc_addr)` and `desc_addr + count*12 <= soc.DRAM_HIGH`; tests reject PSRAM and IRAM descriptor addresses and a list crossing `DRAM_HIGH`. `soc.is_dram` checks both bounds (`DRAM_LOW..DRAM_HIGH`). |
| Low | `drivers/i2s.blood` PSRAM ring | Docs said PSRAM rings require 64-byte-aligned slots, but validation checked only 4-byte alignment. | For `soc.is_extram(data_addr)`, `i2s_ring_ok` requires `data_addr % 64 == 0` and `buf_bytes % 64 == 0`; internal SRAM keeps 4-byte alignment. Tests cover PSRAM misalignment and 1028-byte slot rejection plus internal 4-byte accept. Docs updated. |
| Low | `drivers/drivers_tests.blood:744` | Reviewer did not read the `CONF_START` definition in the initial chunk. | Confirmed `CONF_START = 1u32 << 2u32` at `drivers/i2s.blood:126`. |

## Parity with ESP-IDF

Matches old IDF continuous I2S DMA structure: `dma_desc_num = 6`, every descriptor `eof=1` + `owner=1`, last descriptor links back to slot 0, GDMA starts once, and `GDMA_OUT_EOF_DES_ADDR` reports the completed descriptor. The driver installs no interrupt; the caller polls `tx_ring_eof_slot` with a yield between checks. Ring data may be in PSRAM when 64-byte aligned; the caller performs the DCache writeback before GDMA reads a refilled slot.

## Finish gate at approval

- `BLOOD_STD_STORE=/tmp/stdstore-pureblooded /tmp/blood-dev test drivers` -> 14 passed
- `check drivers` -> ok; `lint drivers` -> 0 findings
