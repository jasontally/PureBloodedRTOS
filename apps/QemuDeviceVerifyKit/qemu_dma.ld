/* QEMU virt / sifive_u DeviceVerify linker script with a reserved 64 KiB DMA window
   at 0x81000000..0x81010000, after code/data/bss and before the heap. Keeping the
   window near the start of RAM avoids a 126 MiB ELF load segment that would leave
   no room for QEMU's default 128 MiB DTB placement with -kernel. */
OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY {
  RAM (rwx) : ORIGIN = 0x80000000, LENGTH = 128M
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

  ASSERT(__bss_end <= 0x81000000, "bss reaches the QEMU DMA window")
  . = 0x81010000;
  __blood_heap_start = .;
  PROVIDE(__stack_size = 64K);
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
  __blood_heap_end = __stack_top - __stack_size;

  .qemu_dma 0x81000000 (NOLOAD) : ALIGN(4096) {
    . = . + 0x10000;
  } > RAM

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
  }
}
