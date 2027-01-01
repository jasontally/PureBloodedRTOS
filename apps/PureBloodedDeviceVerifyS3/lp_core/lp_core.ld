OUTPUT_ARCH(riscv)
ENTRY(_start)
/* ULP-RISC-V address space starts at 0; HP maps these bytes at 0x5000_0000. */
/* Link window 0x4000 lets the standard riscv32 runtime place its unused
   8 KiB port-block .bss (NOLOAD, never touched by this program); real ULP
   memory is 0x2000 bytes, and the used image/stack/marker stay below 0x1F08. */
MEMORY { lp (rwx) : ORIGIN = 0x0, LENGTH = 0x4000 }
SECTIONS {
  __global_pointer$ = ORIGIN(lp) + 0x800;
  .text : ALIGN(4) {
    KEEP(*(.text.init))
    *(.text .text.*)
    *(.literal .literal.*)
    *(.rodata .rodata.*)
    *(.srodata .srodata.*)
    *(.vectors .vectors.*)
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
  __lp_image_end = .;
  ASSERT(__lp_image_end <= ORIGIN(lp) + 0x1F00, "lp image overlaps shared marker/stack")
  .bss (NOLOAD) : ALIGN(8) {
    *(.sbss .sbss.*)
    *(.bss .bss.*)
    *(COMMON)
    . = ALIGN(16);
  } > lp
  /* The unused std runtime port block sits in .bss; its addresses exceed the
     8 KiB S3 ULP RTC slow memory. No globals are used, so tell startup to skip
     BSS zeroing by making the range empty. */
  __bss_start = 0;
  __bss_end = 0;
  __stack_top = ORIGIN(lp) + 0x1F00;
  __blood_heap_start = __stack_top;
  __blood_heap_end = __stack_top;
  /DISCARD/ : { *(.eh_frame*) *(.note*) *(.comment*) }
}
