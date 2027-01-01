/* QEMU milkv-duo (Sophgo CV1800B, T-Head C906) linker script.
   RAM is 64 MiB at 0x80000000; the boot ROM at 0x04400000 jumps to the ELF entry
   0x80000000. Code/data/bss/heap and a 64 KiB bootstrap stack stay in the 64 MiB window. */
OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY {
  RAM (rwx) : ORIGIN = 0x80000000, LENGTH = 64M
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
  ASSERT(__bss_end <= __blood_heap_end, "milkv-duo RAM overflow (bss + 64 KiB stack > 64 MiB)")

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
  }
}
