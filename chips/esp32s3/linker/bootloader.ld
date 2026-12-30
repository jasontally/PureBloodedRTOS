/* ESP32-S3 second-stage bootloader linker script for esp32s3.bootloader_main.
   Uses the low internal-RAM split, disjoint from linker/app.ld:
     bootloader IRAM/DRAM physical: 0x3FC88000..0x3FCB5000 (alias 0x40378000..0x403A5000)
     bootloader stack top: 0x3FCB5000 (16 KiB stack)
   Application ITAM code and DRAM data start at 0x403A5000 / 0x3FCB5000 in app.ld.
   Executable sections (.iram1.vectors/.literal/.text) use the IRAM alias; data,
   rodata, bss and stack use the data-accessible DRAM alias. A no-load dummy
   advances DRAM past the physical bytes shared with IRAM code. */
OUTPUT_ARCH(xtensa)
ENTRY(_start)

MEMORY {
  IRAM (rx) : ORIGIN = 0x40378000, LENGTH = 0x2D000
  DRAM (rw) : ORIGIN = 0x3FC88000, LENGTH = 0x2D000
}

SECTIONS {
  .iram1.vectors : ALIGN(1024) {
    KEEP(*(.iram1.vectors))
  } > IRAM

  .text : ALIGN(4) {
    *(.literal.init)
    KEEP(*(.text.init))
    *(.literal .literal.*)
    *(.text .text.*)
    *(.iram1 .iram1.*)
    *(.iram1.text .iram1.text.*)
  } > IRAM

  _iram_start = ORIGIN(IRAM);
  _iram_end = .;
  ASSERT(_iram_end <= ORIGIN(IRAM) + LENGTH(IRAM), "bootloader IRAM overflow")

  .dram0.dummy (NOLOAD) : {
    . = ORIGIN(DRAM) + ((_iram_end > ORIGIN(IRAM)) ? (_iram_end - ORIGIN(IRAM)) : 0);
  } > DRAM

  .rodata : ALIGN(4) {
    *(.srodata .srodata.*)
    *(.rodata .rodata.*)
  } > DRAM

  .tdata : ALIGN(8) {
    __tdata_start = .;
    *(.tdata .tdata.*)
    __tdata_end = .;
  } > DRAM
  __tdata_load = LOADADDR(.tdata);

  .tbss (NOLOAD) : ALIGN(8) {
    __tbss_start = .;
    *(.tbss .tbss.*)
    *(.tcommon)
    __tbss_end = .;
  } > DRAM

  .data : ALIGN(8) {
    __data_start = .;
    *(.data .data.*)
    *(.dram1 .dram1.*)
    . = ALIGN(4);
    *(.sdata .sdata.*)
    . = ALIGN(8);
    __data_end = .;
  } > DRAM
  __data_load = LOADADDR(.data);

  .bss (NOLOAD) : ALIGN(8) {
    __bss_start = .;
    *(.sbss .sbss.*)
    *(.bss .bss.*)
    *(COMMON)
    . = ALIGN(16);
    __bss_end = .;
  } > DRAM

  . = ALIGN(16);
  PROVIDE(__stack_size = 16K);
  __stack_top = ORIGIN(DRAM) + LENGTH(DRAM);
  __blood_heap_start = .;
  __blood_heap_end = __stack_top - __stack_size;
  ASSERT(__bss_end <= __stack_top - __stack_size, "bootloader stack overlaps .bss")

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
  }
}
