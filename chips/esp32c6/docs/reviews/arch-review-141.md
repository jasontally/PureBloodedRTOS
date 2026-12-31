# Architecture review 141: allow flash text on later 64 KiB pages

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed the
`chips/esp32c6/linker/esp32c6.ld` diff: header comment updated and ASSERT
changed from exact `ADDR(.flash.text) == 0x42010020` to
`(ADDR(.flash.text) & 0xFFFF) == 0x20`, allowing text on page 1 or later after
rodata grows past 64 KiB. Verdict APPROVE WITH NOTES, no blocker/high/medium.
Low note: header comment line wrap. Info: ALIGN(0x10000)+0x20 always lands on
64 KiB page+0x20; NOLOAD pad adds no image bytes; flash MEMORY bounds still
limit total; still two flash segments.

Hardware evidence: with MP3 decoder wired into boot (rodata 73348 bytes),
linker laid out .flash.pad 57468 bytes and .flash.text at 0x42020020; image
sha256 78da20eed10498363dd870fc66d0abd98214f696f5e2650979b2faaa357f5e4d was
flashed and booted stock ESP-IDF C6 bootloader (segment 4 paddr 0x120020
vaddr 0x42020020) through all prior self-tests to mp3=1 before the slow
decoder call. Clean current build hash unchanged
239b33cdfed27d0a2fba50da220fff077b67df2af5084500ed53fdfb0c63cb5f because
rodata currently fits page 1.
