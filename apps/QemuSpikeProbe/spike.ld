/* QEMU spike (RV64) linker script.
   QEMU spike has 128 MiB RAM at 0x80000000, CLINT at 0x02000000, and no PLIC or MMIO UART.
   Its HTIF device is located from the ELF 8-byte `tohost`/`fromhost` symbols (emitted by the
   RV64 runtime in a `.tohost` section); this script places that 16-byte section at
   0x80080000, which the probe kit also uses as its fixed HTIF address. Heap starts after the
   tohost page and the 64 KiB bootstrap stack stays at the top of RAM. */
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

  ASSERT(__bss_end <= 0x80080000, "spike .bss overlaps the .tohost page at 0x80080000")

  .tohost 0x80080000 : ALIGN(8) {
    KEEP(*(.tohost))
  } > RAM
  ASSERT(tohost == 0x80080000 && fromhost == 0x80080008, "spike tohost/fromhost symbols must match kit SPIKE_TOHOST")

  . = ALIGN(16);
  __blood_heap_start = .;
  PROVIDE(__stack_size = 64K);
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
  __blood_heap_end = __stack_top - __stack_size;

  /DISCARD/ : {
    *(.eh_frame .eh_frame.*)
    *(.note.GNU-stack)
  }
}
