# Vendored Blood packages

Unmodified copies from https://github.com/anomalyco/blood at tag `v0.0.22` (commit `0d07ddcf8972`). MIT, see
`LICENSE`. **Do not edit.** `VENDORED` lists them. Add one with `just vendor NAME`, and check them all with
`just vendor --verify`.

They are here because `ui` cannot be built on Linux as a downloaded dependency:
https://github.com/anomalyco/blood/issues/229. Once that is fixed, delete this folder and use
`source: .Blood` instead. To change Blood's version, edit `tag` and `commit` in `tools/vendor.sh`.
