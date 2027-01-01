/* World Flip ESP32-S3 flash-XIP linker layout.
   IRAM: low 32 KiB 0x40370000..0x40378000 is the ICache data array; vectors,
   startup and PSRAM init run at 0x40378000..0x4037C000, aliasing DRAM
   0x3FC88000..0x3FC8C000 (reserved by .dram.iam_alias).
   DRAM: internal framebuffer 0x3FC8C000..0x3FCCB480 (.fb_sram, 259200 bytes),
   DMA window 0x3FCCB480..0x3FCCD480 (8192 bytes, holds the 6 KiB I2S ring and
   display descriptors), rodata/data/bss from 0x3FCCD480, 20 KiB main stack
   reserve at the top (task stacks come from the static heap), flash .irom.text
   at 0x42000020. */
OUTPUT_ARCH(xtensa)
ENTRY(_start)
MEMORY { IRAM (rx) : ORIGIN = 0x40378000, LENGTH = 0x4000 IROM (rx) : ORIGIN = 0x42000020, LENGTH = 0x50000 DRAM (rw) : ORIGIN = 0x3FC88000, LENGTH = 0x67000 }
SECTIONS {
  .iram1.vectors : ALIGN(1024) { KEEP(*(.iram1.vectors)) } > IRAM
  .iram.init : ALIGN(4) { *(.literal.init) KEEP(*(.text.init)) } > IRAM
  .iram1.text : ALIGN(4) { *(.literal.iram1* .literal.iram1.* .literal.__blood_xtensa_xip_boot) *(.iram1.text .iram1.text.*) *(.iram1 .iram1.*) } > IRAM
  _iram_end = .;
  .irom.text : ALIGN(4) { *(.literal .literal.* .text .text.*) } > IROM
  /* IRAM at 0x40378000 aliases DRAM from 0x3FC88000; reserve 16 KiB for it. */
  .dram.iam_alias (NOLOAD) : { . = ORIGIN(DRAM); . = . + 0x4000; } > DRAM
  .fb_sram (NOLOAD) : { . = 0x3FC8C000; . = . + 259200; } > DRAM
  .dma_window (NOLOAD) : { . = 0x3FCCB480; . = . + 8192; } > DRAM
  .dram.high (NOLOAD) : { . = 0x3FCCD480; } > DRAM
  .rodata : ALIGN(4) { *(.srodata .srodata.*) *(.rodata .rodata.*) } > DRAM
  .tdata : ALIGN(8) { __tdata_start = .; *(.tdata .tdata.*) __tdata_end = .; } > DRAM
  __tdata_load = LOADADDR(.tdata);
  .tbss (NOLOAD) : ALIGN(8) { __tbss_start = .; *(.tbss .tbss.*) *(.tcommon) __tbss_end = .; } > DRAM
  .data : ALIGN(8) { __data_start = .; *(.data .data.*) *(.dram1 .dram1.*) . = ALIGN(4); *(.sdata .sdata.*) . = ALIGN(8); __data_end = .; } > DRAM
  __data_load = LOADADDR(.data);
  .bss (NOLOAD) : ALIGN(8) { __bss_start = .; *(.sbss .sbss.*) *(.bss .bss.*) *(COMMON) . = ALIGN(16); __bss_end = .; } > DRAM
  . = ALIGN(16);
  PROVIDE(__stack_size = 20K); __stack_top = ORIGIN(DRAM) + LENGTH(DRAM);
  __blood_heap_start = .; __blood_heap_end = __stack_top - __stack_size;
  ASSERT(_iram_end <= ORIGIN(IRAM) + LENGTH(IRAM), "IRAM overflow")
  ASSERT(__bss_end <= __stack_top - __stack_size, "stack overlaps .bss")
  /DISCARD/ : { *(.eh_frame .eh_frame.*) *(.note.GNU-stack) }
}
