OUTPUT_ARCH(riscv)
ENTRY(_start)
MEMORY { lp (rwx) : ORIGIN = 0x50000000, LENGTH = 0x3F00 }
SECTIONS {
  __global_pointer$ = ORIGIN(lp) + 0x800;
  .text : ALIGN(4) {
    KEEP(*(.text.init))
    *(.text .text.*)
    *(.literal .literal.*)
    *(.rodata .rodata.*)
    *(.srodata .srodata.*)
  } > lp
  .tdata : ALIGN(8) {
    __tdata_start = .;
    *(.tdata .tdata.*)
    __tdata_end = .;
  } > lp
  __tdata_load = LOADADDR(.tdata);
  .tbss (NOLOAD) : ALIGN(8) {
    __tbss_start = .;
    *(.tbss .tbss.*)
    *(.tcommon)
    __tbss_end = .;
  } > lp
  .data : ALIGN(8) {
    __data_start = .;
    *(.data .data.*)
    . = ALIGN(4);
    *(.sdata .sdata.*)
    . = ALIGN(8);
    __data_end = .;
  } > lp
  __data_load = LOADADDR(.data);
  .bss (NOLOAD) : ALIGN(8) {
    __bss_start = .;
    *(.sbss .sbss.*)
    *(.bss .bss.*)
    *(COMMON)
    . = ALIGN(16);
    __bss_end = .;
  } > lp
  __stack_top = ORIGIN(lp) + LENGTH(lp);
  __blood_heap_start = .;
  __blood_heap_end = __stack_top;
  ASSERT(__bss_end <= __stack_top, "lp overflow")
  /DISCARD/ : { *(.eh_frame*) *(.note*) *(.comment*) }
}
