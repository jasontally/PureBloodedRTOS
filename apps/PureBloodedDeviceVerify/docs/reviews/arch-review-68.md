# Architecture review 68: WPA3-SAE P-256 primitives

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of new
`apps/PureBloodedDeviceVerify/wpa3_sae.blood`, public P-256 helpers added to
`apps/PureBloodedDeviceVerify/ble_sc_p256.blood`, and `blood-lint.json` affine
entries for move-only SAE structs. Scope is primitives only; Wi-Fi connect
wiring is not included yet. Algorithm reference: hostap `src/common/sae.c`
hunting-and-pecking on P-256 (group 19), SHA-256 PRF, P-256 sqrt, commit
scalar/element, shared key, KCK/PMK/PMKID, confirm hashes, SAE auth frame
build/parse, and `WPA3_RSNE`.

Verdict: CHANGES REQUESTED (one Medium), then resolved:
- Medium: `sae_process_peer` now rejects a reflected peer commit equal to our
  own scalar and element; unit test added.
- Low: commit/confirm parsers check `len <= frame.len()` before indexing.
- Low: removed dead zero/one byte checks; scalar word checks reject 0/1 in
  commit generation.
- Reviewer note: their local gate used the official toolchain without the
  fork target std, so load refused; author gate with
  `/tmp/blood-dev-v29-final` + `/tmp/stdstore-v29-final`: check ok,
  478 passed, 0 lint findings.

Unit vectors are from an independent Python P-256 SAE reference (PWE, commit,
peer commit, KCK/PMK/PMKID, own/peer confirm, commit/confirm frame roundtrip).
Ceiling documented: P-256 arithmetic is not constant-time and
hunting-and-pecking stops at the first valid PWE; upgrade before exposing
long-term secrets. Hardware WPA3 connect validation is still pending main
connect integration against the temporary S3 WPA3 AP.
