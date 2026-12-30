/* ESP32-S3 application linker script (DROM/IROM flash + internal IRAM/DRAM).
   Layout is coordinated with linker/bootloader.ld:
     bootloader: IRAM 0x40378000..0x403A5000 / DRAM 0x3FC88000..0x3FCB5000
     app:        code 0x403A5000..0x403B9000 (physical 0x3FCB5000..0x3FCC9000)
                 reserved DMA heap window 0x3FCC9000..0x3FCCA000 (4 KiB)
                 data/bss 0x3FCCA000.., stack top 0x3FCE9000 (32 KiB stack)
     flash:      DROM 0x3C000020 (rodata), IROM 0x42000020 (flash text)
   ESP32-S3 has separate instruction/data buses: low 32 KiB (0x40370000..0x40378000)
   is the ICache data array; code/vectors live above it in IRAM; rodata/data/bss/stack
   live in the data-accessible DRAM alias (0x3FC8xxxx); mapped flash segments are
   aligned by the image wrapper to their 64 KiB MMU page offset.
   Board layouts may override this with --linker-script. */
OUTPUT_ARCH(xtensa)
ENTRY(_start)

MEMORY {
  IRAM (rx)  : ORIGIN = 0x403A5000, LENGTH = 0x14000
  DRAM (rw)  : ORIGIN = 0x3FCB5000, LENGTH = 0x34000
  DROM (r)   : ORIGIN = 0x3C000020, LENGTH = 0x70000
  IROM (rx)  : ORIGIN = 0x42000020, LENGTH = 0x50000
}

SECTIONS {
  .iram1.vectors : ALIGN(1024) {
    KEEP(*(.iram1.vectors))
  } > IRAM

  .text : ALIGN(4) {
    *(.literal.init)
    KEEP(*(.text.init))
    *(.literal .literal.*)
    *(.iram1 .iram1.*)
    *(.iram1.text .iram1.text.*)
    *(.text .text.*)
  } > IRAM

  _iram_start = ORIGIN(IRAM);
  _iram_end = .;
  ASSERT(_iram_end <= ORIGIN(IRAM) + LENGTH(IRAM), "app IRAM overflow / overlap with DMA window")

  /* Reserve physical D/IRAM bytes used by code above the app DRAM origin, then
     skip the fixed 4 KiB internal-DRAM DMA heap window at 0x3FCC9000..0x3FCCA000. */
  .dram0.dummy (NOLOAD) : {
    . = ORIGIN(DRAM) + ((_iram_end > ORIGIN(IRAM)) ? (_iram_end - ORIGIN(IRAM)) : 0);
    . = 0x3FCCA000;
  } > DRAM

  __dma_heap_start = 0x3FCC9000;
  __dma_heap_end = 0x3FCCA000;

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

  .bss (NOLOAD) : ALIGN(8) {
    __bss_start = .;
    *(.sbss .sbss.*)
    *(.bss .bss.*)
    *(COMMON)
    . = ALIGN(16);
    __bss_end = .;
  } > DRAM

  . = ALIGN(16);
  PROVIDE(__stack_size = 32K);
  __stack_top = ORIGIN(DRAM) + LENGTH(DRAM);
  __blood_heap_start = .;
  __blood_heap_end = __stack_top - __stack_size;
  ASSERT(__bss_end <= __stack_top - __stack_size, "app stack overlaps .bss")

  /* Flash-mapped read-only data and optional flash code. The ESP image wrapper
     pads the image so each mapped segment's load address matches its flash
     file offset modulo 64 KiB (the MMU page size). */
  .drom.rodata : ALIGN(4) {
    *(.srodata .srodata.*)
    *(.rodata .rodata.*)
  } > DROM

  .irom.text : ALIGN(4) {
    *(.literal.irom* .literal.flash*)
    *(.irom.text .irom.text.*)
    *(.flash.text .flash.text.*)
    *(.irom .irom.*)
  } > IROM

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
  }
}
