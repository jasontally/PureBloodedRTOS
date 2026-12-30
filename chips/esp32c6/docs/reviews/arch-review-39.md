# Architecture review 39: C6 modem/PHY power and clock enable

Fresh Haiku 5.5 review (`opencode-go/claude-haiku-5-5#low`):
APPROVE WITH NOTES. No blocker/high/medium findings. Notes: CLK_CONF/
CLK_CONF_FORCE_ON/MEM_CONF are intentional full overwrites with documented
bring-up values (all LP modem clocks/memories forced on); address test covers
3 of 14 constants, remaining offsets verified against ESP-IDF C6
pmu_reg.h/modem_syscon_reg.h/modem_lpcon_reg.h and hardware probe; offsets not
cited to TRM in file. Bit arithmetic checked.

Changes:
- `modem_clock.blood`: PMU/SYSCON/LPCON register constants and
  `c6_modem_phy_enable`: PMU HP active bbpll/bb_i2c/bias/xtal enables, active
  ICG func/apb all open, IMM modem ICG update; MODEM_SYSCON clk_conf1 all
  WiFi/BT/FE branches on + force_on; MODEM_LPCON I2C master clock select,
  LP modem clocks on/forced, force power-up modem memories; fence.

Evidence:
- `blood-dev-new test --frozen`: 47/47 passed; check ok; lint 0 findings.
- Hardware probe: before enable, writes to 0x600A0900/0x600A2008 stayed
  masked; after c6_modem_phy_enable + c6_bt_bb_v2_init readbacks are
  bb2008=33576568 bb200c=429564200 bb2014=786448 bb2018=370157578
  bb2888=361934, no panic.
