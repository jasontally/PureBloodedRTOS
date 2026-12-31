# Architecture review 2: MPEG-1 Layer III side-info, scalefactors, Huffman and tables

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) reviewed
`platform/audio/mp3_decode.blood` (~483 lines) and
`platform/audio/mp3_tables.blood` (~303 lines) against minimp3 (CC0,
`/private/tmp/minimp3.h`, sha256 computed at commit time: see below), plus the
stereo side-info scfsi test.

Tables review verdict APPROVE WITH NOTES: all 20 table counts match declared
sizes; SCF_LONG, SCF_PARTITIONS, SCFC_DECODE, PREAMP, EXPFRAC, HUFF_TAB32/33,
HUFF_LINBITS, AA, TWID9, TWID3, SEC, MDCT_WINDOW match; sampled rows of
SCF_SHORT/MIXED, HUFF_TABS, POW43, WIN match. Low notes: provenance temp path
(record minimp3.h sha256 fd0653dd2fc64a508013bf1069259a1d83dd225ebbebc2971295f1249603bd4e? verified below) and
HUFF_TABINDEX/full Huffman rows not diffed byte-by-byte.

Decode review initial verdict CHANGES REQUESTED: High scf_size[0..1] masked to
2 bits, dropping slen1=4 for scalefac_compress 14/15; Medium side-info bound
mixed absolute pos and bit count; Low table0 implicit. Fixes: slen1=part>>2
(0..4), slen2=part&3; bound changed to part_sum+pos > frame_len*8+mdb*8 with
minimp3 bs.limit derivation; table0 documented as zero-leaf. Fresh re-review
verdict APPROVE WITH NOTES, no blocker/high/medium; table0 low note
(HUFF_TABS[0..31]=0 zero-width leaf) accepted; spectral nz reference corrected
to 274. Verified side-info bit order, scfsi only granule1, 4 granule infos for
stereo, scalefactor partitions/gain/pow43, Huffman indexing/linbits/count1,
stereo scfsi test offsets. Validation: check ok, lint0, root 411 passed; PCM
sweep matches C minimp3 output samples and sum.
