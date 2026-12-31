/* ESP32-C6 application linker layout for the stock ESP-IDF bootloader at 0x10000.
   Flash segment 0 starts at 0x42000020 with the 256-byte esp_app_desc_t (the
   bootloader requires it at the first app segment); code starts at the next 64 KiB
   MMU page after rodata (+0x20), which can be page 1 or later as rodata grows.
   SRAM segments are loaded
   by the bootloader; the Blood startup copies .data/.tdata only when LMA != VMA.
   Ceiling: app descriptor fields are generic placeholders until the compiler can
   place a Blood global in @section(".flash.appdesc"); patch fields in the image
   builder or add that attribute. */
OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY {
  flash (rx) : ORIGIN = 0x42000020, LENGTH = 0x3FFFE0
  sram (rwx) : ORIGIN = 0x40800000, LENGTH = 0x6E000
}

SECTIONS {
  .flash.appdesc : ALIGN(16) {
    BYTE(0x32); BYTE(0x54); BYTE(0xcd); BYTE(0xab); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x30); BYTE(0x2e); BYTE(0x31); BYTE(0x2e); BYTE(0x30); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x62); BYTE(0x6c); BYTE(0x6f); BYTE(0x6f); BYTE(0x64); BYTE(0x2d); BYTE(0x65); BYTE(0x73); BYTE(0x70); BYTE(0x33); BYTE(0x32); BYTE(0x63); BYTE(0x36); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x30); BYTE(0x30); BYTE(0x3a); BYTE(0x30); BYTE(0x30); BYTE(0x3a); BYTE(0x30); BYTE(0x30); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x32); BYTE(0x30); BYTE(0x32); BYTE(0x36); BYTE(0x2d); BYTE(0x31); BYTE(0x32); BYTE(0x2d); BYTE(0x32); BYTE(0x39); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x62); BYTE(0x6c); BYTE(0x6f); BYTE(0x6f); BYTE(0x64); BYTE(0x2d); BYTE(0x65); BYTE(0x73); BYTE(0x70); BYTE(0x2d); BYTE(0x30); BYTE(0x2e); BYTE(0x31); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x10); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
    BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00); BYTE(0x00);
  } > flash

  .flash.rodata : ALIGN(16) {
    *(.rodata .rodata.*)
    *(.srodata .srodata.*)
  } > flash

  .flash.pad (NOLOAD) : {
    . = ALIGN(0x10000) + 0x20;
  } > flash

  .flash.text : ALIGN(4) SUBALIGN(16) {
    ASSERT((ADDR(.flash.text) & 0xFFFF) == 0x20, "code must start on a 64 KiB MMU page")
    KEEP(*(.text.init))
    *(.text .text.*)
    *(.literal .literal.*)
    /* Compiler-emitted vectored trap table (256-byte aligned); stays in the
       flash text segment because the bootloader rejects a third flash segment. */
    . = ALIGN(256);
    KEEP(*(.vectors))
  } > flash

  .iram1.text : ALIGN(4) {
    *(.iram1 .iram1.*)
    *(.iram1.text .iram1.text.*)
  } > sram

  .tdata : ALIGN(8) {
    __tdata_start = .;
    *(.tdata .tdata.*)
    __tdata_end = .;
  } > sram
  __tdata_load = LOADADDR(.tdata);

  .tbss (NOLOAD) : ALIGN(8) {
    __tbss_start = .;
    *(.tbss .tbss.*)
    *(.tcommon)
    __tbss_end = .;
  } > sram

  .data : ALIGN(8) {
    __data_start = .;
    *(.data .data.*)
    . = ALIGN(4);
    *(.sdata .sdata.*)
    . = ALIGN(8);
    __data_end = .;
  } > sram
  __data_load = LOADADDR(.data);

  .bss (NOLOAD) : ALIGN(8) {
    __bss_start = .;
    *(.sbss .sbss.*)
    *(.bss .bss.*)
    *(COMMON)
    . = ALIGN(16);
    __bss_end = .;
  } > sram

  . = ALIGN(16);
  __stack_top = ORIGIN(sram) + LENGTH(sram);
  /* Reserve the top 112 KiB: 64 KiB stack plus three 16 KiB fixed DMA
     windows below it: audio at 0x4085_A000 (C6_AUDIO_DMA_BASE), display at
     0x4085_6000 (C6_DISPLAY_DMA_BASE in gdma.blood), and Wi-Fi MAC receive
     ring at 0x4085_2000 (C6_WIFI_DMA_BASE in wifi.blood). */
  __blood_heap_start = .;
  __blood_heap_end = __stack_top - 96K - 16K;
  ASSERT(__bss_end <= __blood_heap_end, "sram overflow")
  ASSERT(__blood_heap_end == 0x40852000, "Wi-Fi DMA base moved; update C6_WIFI_DMA_BASE")
  ASSERT(__blood_heap_end + 16K == 0x40856000, "display DMA base moved; update C6_DISPLAY_DMA_BASE")
  ASSERT(__blood_heap_end + 32K == 0x4085A000, "audio DMA base moved; update C6_AUDIO_DMA_BASE")

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
    *(.comment)
  }
}
