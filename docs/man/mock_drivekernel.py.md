<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

# mock_drivekernel.py(1)

`mock_drivekernel.py(1)` · CCN Drive Tiny manual · Commands and scripts · `mock_drivekernel.py(1)`

## NAME

**mock_drivekernel.py** — a stand-in DriveKernel for tests

## SYNOPSIS

```
python3 tests/mock_drivekernel.py <store folder> [port]
```

## DESCRIPTION

Serves `mode=ping` and `mode=put` on `127.0.0.1:<port>` (8765) like DriveKernel: customer `test-customer` with key `test-key`, the same checks, files written under the store folder, the address returned, `/` escaped as `\/` like the Cloud.

## SOURCE

`tests/mock_drivekernel.py`.

## SEE ALSO

test_macos_uploader.sh(1)

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
