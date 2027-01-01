# Architecture review 36 — ESP32-S3 PHY read_pll_cap and ram_write_pll_cap

Reviewer: fresh Claude Haiku 5.5 session (`opencode-go/claude-haiku-5-5#low`).

Files read: chips/esp32s3/phy_rfpll.blood 1-127 (full); skill SKILL.md 1-216.

## Verdict: APPROVE WITH NOTES

- LOW scope notes only: radio.phy_i2c_field and s3_phy_i2c_write_reg/write_reg_mask/mock bit constants are defined in previously reviewed files outside this chunk. Verified by host tests and prior reviews (radio phy_i2c field; S3 write_reg_mask bit placement test reg2==0x10).
- Verified read_pll_cap combines reg5 low byte with reg7 bit2 as bit8 masked to u16; write_pll_cap writes reg1 low byte and reg2 bit4 from cap bit8 preserving other bits; busy timeouts return None/false; mock read/write data at bits16..23.

Gate: check ok, 508 passed, 0 lint findings. New S3 image c0183934dce4ea246fdbce92118fceac014774809e897071674ca303f5fe967e flashed and hardware-verified: boot board=s3 devices=31 touch_id=181 button=1 imu=0 amp_off=1 i2s48=1 screen=360x360 psram=1 pages=128 lp_core=1 lp_counter=1288 mp3=1 pcm=46080 silent=1; UART R ack radio ok=1 powered=1 iso_off=1 clocks=1 bt_resets_off=1 pwc=0 iso=128 clk=4294764479 rst=0 mac=132:199:187:96:42:56 i2c=1 i2c_r=1 reg=0 i2c_rw=1 phy_regs=15.
