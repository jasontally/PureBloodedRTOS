/* QEMU k230 (Kendryte C908) RTOS firmware linker script.
   The K230 boot ROM jumps to 0x08000000 in DDR RAM; this ELF is loaded there as QEMU's
   -bios firmware so the RTOS starts directly in M-mode without OpenSBI or a DTB. The
   default 2 GiB DDR window is 0x00000000..0x7fffffff; this script uses the first 128 MiB
   starting at the reset target for code, data, bss, heap, and a 64 KiB bootstrap stack. */
OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY {
  RAM (rwx) : ORIGIN = 0x08000000, LENGTH = 128M
}

SECTIONS {
  .text : ALIGN(4) {
    KEEP(*(.text.init))
    *(.text .text.*)
  } > RAM

  .rodata : ALIGN(4) {
    *(.srodata .srodata.*)
    *(.rodata .rodata.*)
  } > RAM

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

  .tohost : ALIGN(8) {
    KEEP(*(.tohost))
  } > RAM

  . = ALIGN(16);
  __blood_heap_start = .;
  PROVIDE(__stack_size = 64K);
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
  __blood_heap_end = __stack_top - __stack_size;
  ASSERT(__blood_heap_start <= __blood_heap_end, "no heap space between .tohost and stack")

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
  }
}
