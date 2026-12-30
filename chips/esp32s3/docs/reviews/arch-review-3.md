# Architecture review 3 — CPU 240 MHz bring-up and copy/fill helpers

Reviewer: `opencode-go/claude-haiku-5-5#low` (session `ses_d4e85fbd8ffes3Q1vSSScnnK9h`)
Commit reviewed: `49cdfd0` (diff vs `20b2f41`: `clock.blood`, `copy.blood`, tests, docs).

Verdict: **no blocker or high findings**.

Gate at review time: `blood check` ok, `blood test` 19/19 passed, `blood lint`
0 findings.

## Findings and resolution

| Severity | Location | Finding | Resolution |
|---|---|---|---|
| Medium | `copy.blood` byte RMW paths | `copy_bytes`/`fill_bytes` rewrite whole words, which is unsafe for FIFO/read-to-clear/write-only MMIO windows. | Documented file/API contract: `copy_words`/`fill_words` are MMIO-word-safe; byte helpers are RAM-only. Added non-overlap `requires` to `copy_words` and `copy_bytes`. |
| Medium | `clock.blood` BBPLL/DBias constants | Values needed verification against ESP-IDF and emitted I2C words were not tested. | Verified `0x6B/0x50/0x08/DR1=0/DR3=0/0x73/DBIAS=3` and DBias 28 against ESP-IDF `clk_tree_ll.h`/`rtc_init.c`; tightened host mock to emulate calibration and assert all 9 analog-I2C write words. |
| Medium | `clock.blood` `RTC_CNTL_DATE_REG` | S3 `SLAVE_PD` location needed confirmation. | Confirmed in ESP-IDF `soc/esp32s3/register/soc/rtc_cntl_reg.h`: date reg offset `0x1FC`, `SLAVE_PD` bits 18:13; added comment. |
| Low | `clock.blood` failure state | Partial analog/PLL writes on failure were not stated. | Documented that source mux does not switch but prior analog/PLL/DBias writes are not rolled back. |
| Low | `clock.blood` `bbpll_active` heuristic | Meaning of `SPI_MEM_CORE_CLK_SEL != 0` should be confirmed. | Confirmed in `spi_mem_struct.h` (PLL-derived MSPI core clock); documented heuristic. |
| Low | `copy.blood` overlap | Non-overlap was documented but not enforced. | Added `requires` non-overlap contracts. |

Gate after fixes: `blood check` ok, `blood test` 19/19 passed, `blood lint`
0 findings.
