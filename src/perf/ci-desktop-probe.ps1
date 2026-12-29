param(
    [string]$Exe = ".\BloodToys.exe",
    [string]$OutDir = ".",
    [int]$HiddenSeconds = 60,
    [string]$Monitor = "primary"
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

$OutDir = (Resolve-Path -LiteralPath $OutDir).Path
$Exe = (Resolve-Path -LiteralPath $Exe).Path
$probeJson = Join-Path $OutDir "probe.json"
$result = [ordered]@{
    skipped = $false
    reason = ""
    timestampUtc = (Get-Date).ToUniversalTime().ToString("o")
    exe = $Exe
    pid = 0
    sessionId = (Get-Process -Id $PID).SessionId
    userInteractive = [Environment]::UserInteractive
    started = $false
    hiddenSeconds = $HiddenSeconds
    targetMonitor = $Monitor
    monitorBounds = $null
    fallbackUsed = $false
    screenshots = @()
    cpuMs = 0
    cpuMsHiddenDelta = 0
    privateWorkingSetBytes = 0
    privateWorkingSetMB = 0.0
    workingSetBytes = 0
    handles = 0
    gdiObjects = 0
    baseline = $null
    after = $null
    panelVisibleAfterHotkey = $false
    panelForegroundAfterHotkey = $false
    panelHiddenAfterEsc = $false
    panelVisibleAfterEscCount = -1
    error = ""
}

function Write-Probe {
    $result | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $probeJson -Encoding UTF8
}

$nativeSource = @'
using System;
using System.Runtime.InteropServices;

public static class BloodProbeNative
{
    [StructLayout(LayoutKind.Sequential)]
    public struct KEYBDINPUT
    {
        public ushort wVk;
        public ushort wScan;
        public uint dwFlags;
        public uint time;
        public IntPtr dwExtraInfo;
    }

    [StructLayout(LayoutKind.Explicit, Size = 40)]
    public struct INPUT
    {
        [FieldOffset(0)] public uint type;
        [FieldOffset(8)] public KEYBDINPUT ki;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct FILETIME
    {
        public uint dwLowDateTime;
        public uint dwHighDateTime;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct PROCESS_MEMORY_COUNTERS_EX
    {
        public uint cb;
        public uint PageFaultCount;
        public UIntPtr PeakWorkingSetSize;
        public UIntPtr WorkingSetSize;
        public UIntPtr QuotaPeakPagedPoolUsage;
        public UIntPtr QuotaPagedPoolUsage;
        public UIntPtr QuotaPeakNonPagedPoolUsage;
        public UIntPtr QuotaNonPagedPoolUsage;
        public UIntPtr PagefileUsage;
        public UIntPtr PeakPagefileUsage;
        public UIntPtr PrivateUsage;
    }

    [DllImport("user32.dll", SetLastError = true)]
    public static extern uint SendInput(uint nInputs, INPUT[] pInputs, int cbSize);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr OpenInputDesktop(uint dwFlags, bool fInherit, uint dwDesiredAccess);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool CloseDesktop(IntPtr hDesktop);

    [DllImport("user32.dll")]
    public static extern int GetSystemMetrics(int nIndex);

    [DllImport("user32.dll")]
    public static extern bool SetCursorPos(int x, int y);

    public delegate bool EnumWindowsProc(IntPtr hwnd, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowsProc callback, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern bool IsWindowVisible(IntPtr hwnd);

    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hwnd, out uint pid);

    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();

    public static int VisibleWindowsForPid(uint targetPid)
    {
        int count = 0;
        EnumWindows(delegate(IntPtr hwnd, IntPtr lParam)
        {
            uint pid = 0;
            GetWindowThreadProcessId(hwnd, out pid);
            if (pid == targetPid && IsWindowVisible(hwnd)) { count++; }
            return true;
        }, IntPtr.Zero);
        return count;
    }

    public static uint ForegroundPid()
    {
        IntPtr hwnd = GetForegroundWindow();
        if (hwnd == IntPtr.Zero) { return 0u; }
        uint pid = 0;
        GetWindowThreadProcessId(hwnd, out pid);
        return pid;
    }

    [DllImport("user32.dll")]
    public static extern uint GetGuiResources(IntPtr hProcess, uint uiFlags);

    [DllImport("kernel32.dll")]
    public static extern bool GetProcessTimes(IntPtr hProcess, out FILETIME creation, out FILETIME exit, out FILETIME kernel, out FILETIME user);

    [DllImport("kernel32.dll")]
    public static extern bool GetProcessHandleCount(IntPtr hProcess, out uint count);

    [DllImport("psapi.dll")]
    public static extern bool GetProcessMemoryInfo(IntPtr hProcess, ref PROCESS_MEMORY_COUNTERS_EX counters, uint cb);

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern IntPtr OpenProcess(uint access, bool inherit, int pid);

    [DllImport("kernel32.dll")]
    public static extern bool CloseHandle(IntPtr handle);

    public static bool KeyVk(ushort vk, bool down)
    {
        INPUT[] inputs = new INPUT[1];
        inputs[0].type = 1;
        inputs[0].ki.wVk = vk;
        inputs[0].ki.wScan = 0;
        inputs[0].ki.dwFlags = down ? 0u : 2u;
        inputs[0].ki.time = 0;
        inputs[0].ki.dwExtraInfo = IntPtr.Zero;
        return SendInput(1, inputs, Marshal.SizeOf(typeof(INPUT))) == 1u;
    }

    public static bool KeyUnicode(char ch, bool down)
    {
        INPUT[] inputs = new INPUT[1];
        inputs[0].type = 1;
        inputs[0].ki.wVk = 0;
        inputs[0].ki.wScan = ch;
        inputs[0].ki.dwFlags = (down ? 4u : 6u);
        inputs[0].ki.time = 0;
        inputs[0].ki.dwExtraInfo = IntPtr.Zero;
        return SendInput(1, inputs, Marshal.SizeOf(typeof(INPUT))) == 1u;
    }

    private static long FileTimeToMs(FILETIME ft)
    {
        ulong ticks = ((ulong)ft.dwHighDateTime << 32) | ft.dwLowDateTime;
        return (long)(ticks / 10000UL);
    }

    public static long CpuMs(IntPtr hProcess)
    {
        FILETIME creation, exit, kernel, user;
        if (!GetProcessTimes(hProcess, out creation, out exit, out kernel, out user)) return -1;
        return FileTimeToMs(kernel) + FileTimeToMs(user);
    }

    public static uint HandleCount(IntPtr hProcess)
    {
        uint count = 0;
        if (!GetProcessHandleCount(hProcess, out count)) return 0u;
        return count;
    }

    public static uint GdiObjects(IntPtr hProcess)
    {
        return GetGuiResources(hProcess, 0u);
    }

    public static bool Memory(IntPtr hProcess, out long privateBytes, out long workingSetBytes)
    {
        PROCESS_MEMORY_COUNTERS_EX c = new PROCESS_MEMORY_COUNTERS_EX();
        c.cb = (uint)Marshal.SizeOf(typeof(PROCESS_MEMORY_COUNTERS_EX));
        privateBytes = 0;
        workingSetBytes = 0;
        if (!GetProcessMemoryInfo(hProcess, ref c, c.cb)) return false;
        privateBytes = (long)c.PrivateUsage.ToUInt64();
        workingSetBytes = (long)c.WorkingSetSize.ToUInt64();
        return true;
    }
}
'@

function Test-Desktop {
    try {
        if (-not [Environment]::UserInteractive) { return "user session is not interactive" }
        $desk = [BloodProbeNative]::OpenInputDesktop(0u, $false, 0x0001u)
        if ($desk.ToInt64() -eq 0) { return "OpenInputDesktop failed (no interactive desktop)" }
        $null = [BloodProbeNative]::CloseDesktop($desk)
        $w = [BloodProbeNative]::GetSystemMetrics(0)
        $h = [BloodProbeNative]::GetSystemMetrics(1)
        if ($w -le 0 -or $h -le 0) { return "no screen metrics" }
        Add-Type -AssemblyName System.Drawing
        $bmp = New-Object -TypeName System.Drawing.Bitmap -ArgumentList 8, 8
        try {
            $g = [System.Drawing.Graphics]::FromImage($bmp)
            $g.CopyFromScreen(0, 0, 0, 0, $bmp.Size)
            $g.Dispose()
        } finally {
            $bmp.Dispose()
        }
        return ""
    } catch {
        return "desktop probe failed: $($_.Exception.Message)"
    }
}

function Resolve-TargetMonitor {
    Add-Type -AssemblyName System.Windows.Forms
    $screens = @([System.Windows.Forms.Screen]::AllScreens)
    $primary = [System.Windows.Forms.Screen]::PrimaryScreen
    $chosen = $primary
    $fallback = $false
    if ($Monitor -eq "primary" -or [string]::IsNullOrWhiteSpace($Monitor)) {
        $chosen = $primary
    } elseif ($Monitor -eq "secondary") {
        $others = @($screens | Where-Object { -not $_.Primary } | Sort-Object { $_.Bounds.X } -Descending)
        if ($others.Count -gt 0) {
            $chosen = $others[0]
        } else {
            $chosen = $primary
            $fallback = $true
        }
    } elseif ($Monitor -match '^\d+$') {
        $idx = [int]$Monitor
        if ($idx -lt 0 -or $idx -ge $screens.Count) {
            throw "monitor index $idx out of range (0..$($screens.Count - 1))"
        }
        $chosen = $screens[$idx]
    } else {
        throw "invalid -Monitor value '$Monitor' (expected primary, secondary, or 0-based index)"
    }
    $b = $chosen.Bounds
    $script:MonitorBounds = [ordered]@{ x = $b.X; y = $b.Y; width = $b.Width; height = $b.Height; primary = $chosen.Primary; device = $chosen.DeviceName }
    $result.targetMonitor = $chosen.DeviceName
    $result.monitorBounds = $script:MonitorBounds
    $result.fallbackUsed = $fallback
}

function Save-Screenshot {
    param([string]$Name)
    Add-Type -AssemblyName System.Drawing
    $b = $script:MonitorBounds
    $x = if ($null -ne $b) { [int]$b.x } else { 0 }
    $y = if ($null -ne $b) { [int]$b.y } else { 0 }
    $w = if ($null -ne $b) { [int]$b.width } else { [BloodProbeNative]::GetSystemMetrics(0) }
    $h = if ($null -ne $b) { [int]$b.height } else { [BloodProbeNative]::GetSystemMetrics(1) }
    if ($w -le 0 -or $h -le 0) { return $false }
    $bmp = New-Object -TypeName System.Drawing.Bitmap -ArgumentList $w, $h
    try {
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen($x, $y, 0, 0, $bmp.Size)
        $g.Dispose()
        $path = Join-Path $OutDir $Name
        $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
        return (Test-Path -LiteralPath $path)
    } catch {
        return $false
    } finally {
        $bmp.Dispose()
    }
}

function Get-Stats {
    param($ProcessObject)
    $h = [BloodProbeNative]::OpenProcess(0x0410u, $false, $ProcessObject.Id)
    if ($h.ToInt64() -eq 0) { throw "OpenProcess failed for pid $($ProcessObject.Id)" }
    try {
        $private = 0L
        $ws = 0L
        $null = [BloodProbeNative]::Memory($h, [ref]$private, [ref]$ws)
        return [ordered]@{
            cpuMs = [BloodProbeNative]::CpuMs($h)
            privateWorkingSetBytes = $private
            workingSetBytes = $ws
            handles = [BloodProbeNative]::HandleCount($h)
            gdiObjects = [BloodProbeNative]::GdiObjects($h)
        }
    } finally {
        $null = [BloodProbeNative]::CloseHandle($h)
    }
}

function Send-Vk {
    param([uint16]$Vk, [bool]$Down)
    if (-not [BloodProbeNative]::KeyVk($Vk, $Down)) {
        throw "SendInput failed for virtual key $Vk (down=$Down, lastError=$([System.Runtime.InteropServices.Marshal]::GetLastWin32Error()))"
    }
}

function Send-Unicode {
    param([char]$Ch, [bool]$Down)
    if (-not [BloodProbeNative]::KeyUnicode($Ch, $Down)) {
        throw "SendInput failed for character '$Ch' (down=$Down, lastError=$([System.Runtime.InteropServices.Marshal]::GetLastWin32Error()))"
    }
}

$proc = $null
try {
    try {
        Add-Type -TypeDefinition $nativeSource -ErrorAction Stop
    } catch {
        $result.skipped = $true
        $result.reason = "skipped (no desktop): native probe helper failed: $($_.Exception.Message)"
        Write-Probe
        Write-Host $result.reason
        exit 0
    }
    $desktopProblem = Test-Desktop
    if ($desktopProblem -ne "") {
        $result.skipped = $true
        $result.reason = "skipped (no desktop): $desktopProblem"
        Write-Probe
        Write-Host $result.reason
        exit 0
    }
    Resolve-TargetMonitor
    if (-not $script:MonitorBounds.primary) {
        $cx = [int]($script:MonitorBounds.x + ($script:MonitorBounds.width / 2))
        $cy = [int]($script:MonitorBounds.y + ($script:MonitorBounds.height / 2))
        $null = [BloodProbeNative]::SetCursorPos($cx, $cy)
    }

    $proc = Start-Process -FilePath $Exe -PassThru
    $result.pid = $proc.Id
    $result.started = $true
    Start-Sleep -Milliseconds 1500
    if ($proc.HasExited) {
        throw "BloodToys.exe exited before the probe hotkey (exit $($proc.ExitCode))"
    }

    # Alt+Space opens the panel.
    Send-Vk -Vk 0x12 -Down $true
    Start-Sleep -Milliseconds 30
    Send-Vk -Vk 0x20 -Down $true
    Start-Sleep -Milliseconds 30
    Send-Vk -Vk 0x20 -Down $false
    Start-Sleep -Milliseconds 30
    Send-Vk -Vk 0x12 -Down $false
    Start-Sleep -Milliseconds 800
    if ($proc.HasExited) { throw "BloodToys.exe exited after Alt+Space" }
    $visibleShown = [BloodProbeNative]::VisibleWindowsForPid([uint32]$proc.Id)
    $result.panelVisibleAfterHotkey = ($visibleShown -gt 0)
    if (-not $result.panelVisibleAfterHotkey) {
        throw "panel did not appear after Alt+Space (visible windows for pid: $visibleShown)"
    }
    $result.panelForegroundAfterHotkey = ([BloodProbeNative]::ForegroundPid() -eq [uint32]$proc.Id)
    if (-not $result.panelForegroundAfterHotkey) {
        throw "panel did not take foreground focus after Alt+Space"
    }
    if (Save-Screenshot -Name "probe-shown.png") { $result.screenshots += "probe-shown.png" }

    # Type abc into the focused query field.
    foreach ($ch in "abc".ToCharArray()) {
        Send-Unicode -Ch $ch -Down $true
        Start-Sleep -Milliseconds 20
        Send-Unicode -Ch $ch -Down $false
        Start-Sleep -Milliseconds 40
    }
    Start-Sleep -Milliseconds 500
    if (Save-Screenshot -Name "probe-typed.png") { $result.screenshots += "probe-typed.png" }

    # Esc hides the panel; verify it is hidden before sampling the 60 s hidden window.
    Send-Vk -Vk 0x1B -Down $true
    Start-Sleep -Milliseconds 30
    Send-Vk -Vk 0x1B -Down $false
    Start-Sleep -Milliseconds 1200
    if ($proc.HasExited) { throw "BloodToys.exe exited after Esc" }
    $visibleAfterEsc = [BloodProbeNative]::VisibleWindowsForPid([uint32]$proc.Id)
    $result.panelVisibleAfterEscCount = $visibleAfterEsc
    $result.panelHiddenAfterEsc = ($visibleAfterEsc -eq 0)
    if (-not $result.panelHiddenAfterEsc) {
        throw "panel remained visible after Esc (visible windows for pid: $visibleAfterEsc)"
    }
    if (Save-Screenshot -Name "probe-hidden.png") { $result.screenshots += "probe-hidden.png" }

    $baseline = Get-Stats -ProcessObject $proc
    $result.baseline = $baseline
    $deadline = (Get-Date).AddSeconds($HiddenSeconds)
    while ((Get-Date) -lt $deadline) {
        if ($proc.HasExited) { throw "BloodToys.exe exited while hidden (exit $($proc.ExitCode))" }
        Start-Sleep -Milliseconds 500
    }
    if ($proc.HasExited) { throw "BloodToys.exe exited while hidden (exit $($proc.ExitCode))" }
    $after = Get-Stats -ProcessObject $proc
    $result.after = $after
    $result.cpuMs = $after.cpuMs
    $delta = $after.cpuMs - $baseline.cpuMs
    if ($delta -lt 0) { $delta = 0 }
    $result.cpuMsHiddenDelta = $delta
    $result.privateWorkingSetBytes = $after.privateWorkingSetBytes
    $result.privateWorkingSetMB = [math]::Round($after.privateWorkingSetBytes / 1048576.0, 2)
    $result.workingSetBytes = $after.workingSetBytes
    $result.handles = $after.handles
    $result.gdiObjects = $after.gdiObjects
    Write-Host ("desktop probe ok: cpu={0} ms hiddenDelta={1} ms private={2} MB handles={3} gdi={4} screenshots={5}" -f `
        $result.cpuMs, $result.cpuMsHiddenDelta, $result.privateWorkingSetMB, $result.handles, $result.gdiObjects, $result.screenshots.Count)
    Write-Probe
} catch {
    $result.error = $_.Exception.Message
    $result.reason = "error: $($_.Exception.Message)"
    Write-Probe
    Write-Host "desktop probe error: $($_.Exception.Message)"
    exit 1
} finally {
    try {
        $null = [BloodProbeNative]::KeyVk(0x12, $false)
        $null = [BloodProbeNative]::KeyVk(0x20, $false)
        $null = [BloodProbeNative]::KeyVk(0x1B, $false)
    } catch {
    }
    if ($null -ne $proc) {
        try {
            if (-not $proc.HasExited) {
                Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
                $proc.WaitForExit(3000) | Out-Null
            }
        } catch {
        }
    }
}
exit 0
