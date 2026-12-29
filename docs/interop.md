# Windows interop layer

One small tested layer in `src/platform/interop/` for every COM, WinRT, handle,
UTF-16 and error call in Blood. Code above it never writes raw pointer math.

## Rules that make it safe

- **One error.** `WinError` keeps `source` (`.HResult`, `.Win32`, `.NtStatus`),
  the raw 32-bit `code`, the `call` name and a short `text`. Check with
  `check_hresult(code, call)`, `last_error_checked(ok, call)` or
  `last_error_text(call)`. Never drop a failed code.
- **One COM owner.** `ComPtr` is linear: `ComPtr.release(move p)` or
  `ComPtr.query(p, iid)` is the only way it leaves scope, so success, error and
  early-return paths release exactly once and use-after-release is a compile
  error. `ComOps` owns vtable reads and calls; `ComPtr.query` returns a new
  interface; `ComOps.call_out_ptr` / `call_arg_out_ptr` / `call_out_u32` /
  `call0` / `call1` / `call_arg_out_u32` wrap typed vtable slots and return
  `Result<_, WinError>`.
- **UTF-16 without loss.** `Wide` stores exact `u16` units. Embedded NUL is
  refused everywhere (`WideError.EmbeddedNul`); unpaired surrogates stay intact
  for NTFS names and round-trip through WTF-8 (`wide_to_wtf8(w)` /
  `wide_from_wtf8(bytes)`); `Wide.to_str(w)` is strict and
  `wide_to_str_lossy(w)` is display-only. `wide_win_path(w)`
  adds `\\?\` / `\\?\UNC\` at 260 units; `wide_extended_path(w)` always does.
- **Apartments.** `enter_apartment(.Sta)` initializes COM on the current thread;
  `enter_apartment(.Mta)` initializes WinRT. `require_apartment` fails with
  `RPC_E_WRONG_THREAD` (code, expected call, current apartment in the text) when
  called from the wrong one. `run_in_apartment(.Sta, { ... })` runs a worker
  with a message queue; `.Mta` runs a WinRT-ready worker. `IFileOperation` and
  shell UI work must run on STA. Tests swap `FakeApartmentRuntime` to prove
  wrong-apartment calls fail before touching FFI.
- **Owners.** `UniqueHandle` (`CloseHandle`), `OwnedWindow` (`DestroyWindow`),
  `OwnedGdi` (`DeleteObject`/`DeleteDC`/`DestroyIcon` by `GdiKind`),
  `OwnedGlobal` (`GlobalAlloc`/`GlobalFree` plus lock/unlock), `OwnedEvent`
  (`CreateEventW`/`CloseHandle`, signal with `OwnedEvent.signal`) and
  `SyncHandle` (copyable non-zero reference) are linear or validated.
  `MonitorHandle` is a validated system-owned HMONITOR. Every owner can only be
  closed/freed once.
- **WinRT.** `HString` is linear (`from_text`, `to_str`, `take_str`, `release`).
  `winrt_activate_factory(class, iid)` and `winrt_activate_instance` need MTA;
  `winrt_get_hstring_property` and `winrt_uri_absolute_uri` read string
  properties. `winrt_await(move op, timeout_ms, shutdown)` attaches a completion
  delegate, waits on its event, closes only after completion (WinRT forbids
  Close while pending), cancels on shutdown or timeout and returns
  `AwaitOutcome` (`.Completed`, `.Canceled`, `.TimedOut`, `.Shutdown`). The
  delegate owns the event handle and closes it on its final Release. A
  `shutdown` is an `OwnedEvent.handle(e)` passed as `Option<SyncHandle>`.

## Copyable example (MTA worker: activate, property, async wait)

```blood
namespace bloodtoys

fn read_uri_on_mta() -> Result<str, WinError> needs {
    ApartmentRuntime, ComOps, WinRtOps
} {
    let uri = winrt_create_uri("https://example.com/a")?
    let text_res = winrt_uri_absolute_uri(uri)
    let _ = ComPtr.release(move uri)
    text_res
}

pub fn read_example_uri() -> Result<str, WinError> needs {
    ApartmentRuntime, MsgPump, ComOps, WinRtOps, std.tasks.Tasks
} {
    // The worker returns the job value (here itself a Result) or an apartment error.
    match run_in_apartment(.Mta, { => read_uri_on_mta() }) {
        .Ok(inner) => inner,
        .Err(e) => .Err(e),
    }
}
```

For a shell object (STA worker with a message queue), keep the COM owner
inside the worker and return only plain data across the thread boundary:

```blood
fn shell_link_smoke_worker() -> bool needs { ApartmentRuntime, ComOps } {
    match create_shell_link() {
        .Ok(link) => {
            let _ = ComPtr.release(move link)
            true
        }
        .Err(_) => false,
    }
}

pub fn shell_link_smoke() -> bool needs {
    ApartmentRuntime, MsgPump, ComOps, std.tasks.Tasks, std.sys.Stdio
} {
    match run_in_apartment(.Sta, { => shell_link_smoke_worker() }) {
        .Ok(ok) => ok,
        .Err(e) => {
            std.sys.Stdio.eprintln(win_error_text(e))
            false
        }
    }
}
```

To await an async WinRT operation, get the raw `IAsyncOperation*` from the
factory (slot `STORAGE_FOLDER_GET_FOLDER_FROM_PATH_ASYNC_SLOT`, as in
`interop_mta_job` in `src/platform/interop/selftest.blood`), adopt it with
`ComPtr.adopt`, then call `winrt_await(move op, timeout_ms, shutdown)`.
`shutdown` is an `OwnedEvent.handle(event)` passed as `Option<SyncHandle>`.

## Root wiring

The layers are stateless and shareable; only the program root opens
`std.Unsafe` and provides the FFI services:

```blood
provide { std.Unsafe } {
    provide {
        MemoryLive, LiveComOps, Vt, Ole, LiveApartmentRuntime, WinRt,
        LiveMsgPump, WinMsgLoop, LiveWinRtOps, WinRtSync, WinRtCbSymbols,
        LiveShellApi, Shell32, WinErrorApi, LiveHandleApi, WinHandles,
        LiveLastError, LiveErrorText,
    } {
        // call code that needs ComOps / WinRtOps / ShellApi / HandleApi
    }
}
```

Tests use the same fake vtable objects (`test_support_tests.blood`) with
`LiveComOps` on macOS and Windows; no Windows call runs off Windows. Windows CI
runs `BloodToys.exe --selftest`, which proves shell link creation/release,
WinRT property + async completion, known-folder read, message loop, handle
owners and 100,000 COM create/release rounds with flat handles/memory.

## Notes and limits

- Do not call `IFileOperation` from MTA; it only works on STA.
- Test fakes report every failed operation through `WinError`; production `Live`
  layers read `GetLastError` immediately after a failing call and use
  `FormatMessageW` text with a built-in fallback table.
- For DLLs that can be absent on Windows N/LTSC, list
  `-Wl,/DELAYLOAD:<name>.dll` in `package.blood` and check the load error.
- `ComPtr.query` uses `IUnknown::QueryInterface`; `IAsyncInfo` is queried from
  an async operation with `IID_IASYNC_INFO` (its own QI interface: Id 6, Status
  7, ErrorCode 8, Cancel 9, Close 10; on the `IAsyncOperation<T>` vtable itself
  `put_Completed` is slot 6, get_Completed 7, GetResults 8). Close is only
  legal after completion.
