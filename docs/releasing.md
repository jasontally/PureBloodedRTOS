# Releasing PureBloodedRTOS

Status: normative. This file defines the stage gates for alpha, beta, and
production releases. The current `c6-alpha-20270101` release is an **alpha**
release.

## Stage gates

| Stage | Required before cutting |
|---|---|
| Alpha | `blood check`, `blood test`, `blood lint`, target builds, hardware validation on each supported board, and recorded architecture reviews. |
| Beta | All alpha gates plus a `tear` fuzzing campaign on every untrusted boundary parser, with zero open crashes, traps, out-of-memory failures, or hangs. |
| Release | All beta gates rerun on the release candidate, including an extended `tear` soak, with evidence attached to the release notes. |

## Fuzz gate (beta entry)

Before the first beta release, and before any release after a new parser or
wire format is added, run [tear](https://github.com/anomalyco/tear) against
every untrusted boundary and record the campaign.

Minimum targets (add new parsers to this list when introduced):

- Network/crypto: `net.ccmp_open_data`, `net.ccmp_seal_data`, `net.ccmp_aad`,
  `net.aes_ccm*`, DHCPv4 and DHCPv6, ARP, IPv4, IPv6, ICMP/ICMPv6, UDP, TCP,
  DNS (`net.parse_dns_a_reply`), 6LoWPAN, Thread MLE/network-data TLVs, and
  IEEE 802.15.4 security frames.
- Radio: BLE LL/SMP/L2CAP/GATT parsers, Wi-Fi management/data frame parsers,
  CCMP/GTK key paths, and over-air DHCP/DNS/ARP/TCP inputs.
- Media and console: MP3 and FLAC decoders, UART command parser, and compact
  GUI text-input paths.

Each campaign must record, in a dated report at
`docs/reviews/fuzz-beta-YYYYMMDD.md` or `docs/reviews/fuzz-release-YYYYMMDD.md`:

- source commit SHA, Blood toolchain revision, and `tear` revision;
- exact invocation and seed/corpus for each target, and run duration or
  iteration count;
- pass criteria: no crashes, traps, OOM, or hangs, and no new unbounded
  memory use;
- every finding: fixed with a regression unit test, or explicitly deferred
  with owner, GitHub issue, and a deletion/retry trigger;
- the release checklist entry confirming the report is attached.

Re-run a target whenever its parser, frame layout, or crypto/key handling
changes. The beta campaign must cover every target above; the release
campaign reruns the same targets on the release candidate with an extended
soak and attaches the report to the GitHub release.

## Tracking

- The active beta fuzz gate is tracked as GitHub issue
  [#1](https://github.com/jasontally/PureBloodedRTOS/issues/1), labelled
  `release-gate` in the beta milestone.
- Every beta/release PR and release notes entry must include:
  `Fuzz gate: docs/reviews/fuzz-<stage>-<date>.md` (or a link to the issue
  while the gate is still open).
- Do not cut beta or release while a `release-gate` fuzz issue is open.
