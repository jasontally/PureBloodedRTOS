# Architecture review 69: README pre-alpha and rebasing warning

Fresh Claude Haiku 5.5 (`opencode-go/claude-haiku-5-5#low`) review of the
README.md change adding a pre-alpha warning matching the upstream Blood
project: active pre-alpha development, frequent rebases onto newer Blood
versions, breaking changes including ABI/interface changes, possible
replacement by future Blood stdlib/first-party packages, and pinning
revisions.

Verdict: APPROVE WITH NOTES. No blocker/high findings.

Low notes addressed: warning now says "upstream Blood" to distinguish from
the jasontally/blood fork link above it, and names where pins live
(`workspace.blood` toolchain version and `package.lock`).
