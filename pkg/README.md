# Vendored Blood packages

Unmodified copies of `ui`, `abi` and `verify` from https://github.com/anomalyco/blood at tag `v0.0.22`
(commit `0d07ddcf8972`). MIT, see `LICENSE`. **Do not edit.**

They are here because `ui` cannot be built on Linux as a downloaded dependency:
https://github.com/anomalyco/blood/issues/229. Once that is fixed, delete this folder and use
`source: .Blood` instead. When changing Blood's version, replace these with the matching tag.
