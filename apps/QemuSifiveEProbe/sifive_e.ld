/* QEMU sifive_e (RV32 E31) linker script.
   QEMU maps XIP at 0x20000000..0x3fffffff and its mask ROM jumps to 0x20400000; only 16 KiB
   DTIM RAM exists at 0x80000000. Code/rodata stay in flash (2 MiB budget starting at the
   reset target); .data/.tdata are copied from flash LMA to DTIM by the runtime _start, and
   task stacks and heap share the remaining DTIM. */
OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY {
  FLASH (rx) : ORIGIN = 0x20400000, LENGTH = 2M
  RAM (rwx)  : ORIGIN = 0x80000000, LENGTH = 16K
}

SECTIONS {
  .text : ALIGN(4) {
    KEEP(*(.text.init))
    *(.text .text.*)
  } > FLASH

  .rodata : ALIGN(4) {
    *(.srodata .srodata.*)
    *(.rodata .rodata.*)
  } > FLASH

  .tdata : ALIGN(8) {
    __tdata_start = .;
    *(.tdata .tdata.*)
    __tdata_end = .;
  } > RAM AT > FLASH
  __tdata_load = LOADADDR(.tdata);

  .tbss (NOLOAD) : ALIGN(8) {
    __tbss_start = .;
    *(.tbss .tbss.*)
    *(.tcommon)
    __tbss_end = .;
  } > RAM

  .data : ALIGN(8) {
    __data_start = .;
    *(.data .data.*)
    . = ALIGN(4);
    __global_pointer$ = . + 0x800;
    *(.sdata .sdata.*)
    . = ALIGN(8);
    __data_end = .;
  } > RAM AT > FLASH
  __data_load = LOADADDR(.data);

  .bss (NOLOAD) : ALIGN(8) {
    __bss_start = .;
    *(.sbss .sbss.*)
    *(.bss .bss.*)
    *(COMMON)
    . = ALIGN(16);
    __bss_end = .;
  } > RAM

  . = ALIGN(16);
  __blood_heap_start = .;
  PROVIDE(__stack_size = 2304);
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
  __blood_heap_end = __stack_top - __stack_size;
  ASSERT(__bss_end <= __blood_heap_end, "sifive_e DTIM overflow (bss + stack > 16 KiB)")
  ASSERT(__blood_heap_end - __blood_heap_start >= 4096, "sifive_e DTIM heap below 4 KiB for task stacks")

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
  }
}
