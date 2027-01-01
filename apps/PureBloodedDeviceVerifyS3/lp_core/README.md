# S3 ULP-RISC-V self-test program

Tiny Blood program linked at ULP-RISC-V code offset 0 (the ESP32-S3 HP core
loads it at RTC slow memory `0x5000_0000`). It clears the COCPU monitor/reset
state, writes magic `0x53C0B007` to ULP offset `0x1F00` (HP `0x5000_1F00`) and
increments the shared counter at ULP offset `0x1F04` (HP `0x5000_1F04`).

The standard riscv32 runtime's `.bss` is larger than S3's 8 KiB ULP RAM and its
startup `c.jal __blood_riscv_vectors_install` (`csrw mtvec`) traps on the ULP
core. `lp_core.ld` therefore keeps the used image/stack below 0x1F00 and skips
BSS zeroing, and the generated binary needs the 2-byte instruction at offset
0x10 changed from `c.jal` to `c.nop` (`01 00`).

Build from this directory (host paths use Homebrew LLVM and the session temp
directory; substitute your own `TMPDIR`):

```sh
TMPDIR="${TMPDIR:-/tmp}"
BLOOD_CC=/opt/homebrew/opt/llvm/bin/clang \
BLOOD_LD=/opt/homebrew/bin/ld.lld \
BLOOD_LIBLLVM=/opt/homebrew/opt/llvm/lib/libLLVM.dylib \
blood build --target riscv32imac --linker-script lp_core.ld \
  -o "$TMPDIR/lp_core_s3.elf"
/opt/homebrew/opt/llvm/bin/llvm-objcopy -O binary "$TMPDIR/lp_core_s3.elf" "$TMPDIR/lp_core_s3.bin"
# Verify the startup call is c.jal (bytes 0d 2c) then replace it with c.nop.
xxd -s 16 -l 2 "$TMPDIR/lp_core_s3.bin"   # 0d2c before patch
printf '\001\000' | dd of="$TMPDIR/lp_core_s3.bin" bs=1 seek=16 conv=notrunc
xxd -s 16 -l 2 "$TMPDIR/lp_core_s3.bin"   # 0100 after patch
```

Then regenerate `../lp_core_image.blood` as little-endian `u32` words. HP resets
the ULP core via RTC_CNTL before every start (see `chips/esp32s3/lp_core.blood`),
because RTC state survives external resets.
