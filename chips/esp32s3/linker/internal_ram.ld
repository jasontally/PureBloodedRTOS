/* ESP32-S3 internal-SRAM linker script for standalone Blood probe images.
   ESP32-S3 has separate instruction and data buses: the runtime reserves the low
   32 KiB (0x40370000..0x40378000) for the ICache data array; executable sections
   live in D/IRAM (0x40378000..0x403CB700), and rodata/data/bss/stack live in the
   data-accessible DRAM alias (0x3FC88000..0x3FCDB700). IRAM code shares physical
   D/IRAM with DRAM, so a dummy advances DRAM past the overlapping code bytes.
   Board flash/bootloader layouts can override this with
   `blood build --target esp32s3 --linker-script PATH`; a bootloader layout must
   keep the bootloader disjoint from app .Load segment destinations and place
   its own .iram1.vectors in IRAM. */
OUTPUT_ARCH(xtensa)
ENTRY(_start)

MEMORY {
  IRAM (rx)  : ORIGIN = 0x40378000, LENGTH = 0x68000
  DRAM (rw)  : ORIGIN = 0x3FC88000, LENGTH = 0x68000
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

  /* Reserve the physical D/IRAM bytes used by IRAM code. */
  .dram.dummy (NOLOAD) : {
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
  PROVIDE(__stack_size = 32K);
  __stack_top = ORIGIN(DRAM) + LENGTH(DRAM);
  __blood_heap_start = .;
  __blood_heap_end = __stack_top - __stack_size;
  ASSERT(_iram_end <= ORIGIN(IRAM) + LENGTH(IRAM), "IRAM overflow")
  ASSERT(__bss_end <= __stack_top - __stack_size, "stack overlaps .bss")

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
  }
}
