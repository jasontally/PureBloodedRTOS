/* QEMU opentitan (RV32 Ibex) linker script.
   QEMU resets to 0x20000400 in the 1 MiB flash at 0x20000000; code/rodata stay in flash.
   The 128 KiB SRAM at 0x10000000 holds data, bss, heap, and a 16 KiB bootstrap stack. */
OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY {
  FLASH (rx) : ORIGIN = 0x20000400, LENGTH = 0xFFC00
  RAM (rwx)  : ORIGIN = 0x10000000, LENGTH = 128K
}

SECTIONS {
  .text : ALIGN(4) {
    KEEP(*(.text.init))
    *(.text .text.*)
    *(.iram1 .iram1.*)
    *(.iram1.text .iram1.text.*)
  } > FLASH

  .rodata : ALIGN(4) {
    *(.srodata .srodata.*)
    *(.rodata .rodata.*)
  } > FLASH

  .tdata : ALIGN(8) {
    __tdata_start = .;
    *(.tdata .tdata.*)
    __tdata_end = .;
  } > RAM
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
  } > RAM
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
  PROVIDE(__stack_size = 16K);
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
  __blood_heap_end = __stack_top - __stack_size;
  ASSERT(__bss_end <= __blood_heap_end, "opentitan SRAM overflow (bss + 16 KiB stack > 128 KiB)")

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
  }
}
