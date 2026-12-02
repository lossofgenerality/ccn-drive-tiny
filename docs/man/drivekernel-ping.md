<img src="../ccn-brand-stacked.png" alt="Computational Classnotes" width="180">

<div class="manhead"><span>DRIVEKERNEL-PING(7)</span><span>CCN Drive Tiny Manual</span><span>DRIVEKERNEL-PING(7)</span></div>

## NAME

**DriveKernel mode=ping** — say whether DriveKernel is live

## SYNOPSIS

```
POST https://www.wolframcloud.com/obj/ccn/DriveKernel   mode=ping
GET  https://www.wolframcloud.com/obj/ccn/DriveKernel?mode=ping
```

## DESCRIPTION

No key, no account. DriveKernel answers with its name and version. Used to check a release (runbook stage B) and that the kernel is reachable from outside.

## ARGUMENTS

- **`mode`**: the string `ping`.

## RETURN VALUE

JSON: `{"ok":true, "service":"DriveKernel", "version":"1.0a2"}`.

## EXAMPLES

```
curl -s -X POST https://www.wolframcloud.com/obj/ccn/DriveKernel --data-urlencode mode=ping
```
In Wolfram: `URLRead[HTTPRequest["https://www.wolframcloud.com/obj/ccn/DriveKernel", <|"Method" -> "POST", "Body" -> {"mode" -> "ping"}|>]]["Body"]`

## SOURCE

`ff_drivekernel.nb` cell 1 (in `noor/ccn-drive-tiny/`); code in `kernel/drivekernel-code.md`, section 1 (GitHub ccn-drive-tiny).

## SEE ALSO

[drivekernel-put(7)](drivekernel-put.md), [driveHandle(3W)](driveHandle.md), [driveKernel(3W)](driveKernel.md)

<div class="manfoot"><span>CCN Drive Tiny 1.0a2</span><span>2 December 2026</span><span>DRIVEKERNEL-PING(7)</span></div>

---
© Computational Classnotes · CC BY-NC-SA 4.0 · CCN Drive Tiny 1.0a2 · 2 December 2026
