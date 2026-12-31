# Task 25 real check: load every CPU, type keys into our own text box, compare.
# Run `BloodToys.exe --input-soak 320 --report soak.txt` first, then this script.
# Do not touch the keyboard or mouse while it runs. The soak report must then show
# `keys seen` >= 20000. Exit 0 pass, 1 fail, 2 not typed.
param([int]$Keys = 10000, [int]$Seconds = 300, [int]$Batch = 50)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -Namespace BloodToys -Name Soak -MemberDefinition '[DllImport("user32.dll")] public static extern System.IntPtr GetForegroundWindow();'

function Test-Soak {
    @(Get-CimInstance Win32_Process -Filter "Name='BloodToys.exe'" | Where-Object { $_.CommandLine -like '*--input-soak*' }).Count -gt 0
}
if (-not (Test-Soak)) {
    Write-Host 'No BloodToys --input-soak process is running: nothing would be measured.'
    exit 2
}

$alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789'
$rng = New-Object System.Random 25
$expected = -join (1..$Keys | ForEach-Object { $alphabet[$rng.Next($alphabet.Length)] })

$form = New-Object System.Windows.Forms.Form
$form.Text = 'BloodToys input soak'
$form.Width = 800; $form.Height = 500; $form.TopMost = $true
$box = New-Object System.Windows.Forms.TextBox
$box.Multiline = $true; $box.Dock = 'Fill'; $box.MaxLength = 0
$form.Controls.Add($box)
$script:result = 2

$form.Add_Shown({
    $load = @()
    try {
        $load = 1..[Environment]::ProcessorCount | ForEach-Object { Start-Job { while ($true) { } } }
        $form.Activate(); [void]$box.Focus()
        $clock = [Diagnostics.Stopwatch]::StartNew()
        $pause = 1000.0 * $Seconds * $Batch / $Keys
        for ($i = 0; $i -lt $Keys; $i += $Batch) {
            $due = $pause * $i / $Batch
            while ($clock.ElapsedMilliseconds -lt $due) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 10 }
            if ([BloodToys.Soak]::GetForegroundWindow() -ne $form.Handle -or -not $box.Focused) {
                Write-Host "Stopped after $i keys: this window is not in the foreground."
                return
            }
            [System.Windows.Forms.SendKeys]::SendWait($expected.Substring($i, [Math]::Min($Batch, $Keys - $i)))
        }
        $until = $clock.ElapsedMilliseconds + 5000
        while ($box.TextLength -lt $Keys -and $clock.ElapsedMilliseconds -lt $until) { [System.Windows.Forms.Application]::DoEvents() }
        if (-not (Test-Soak)) {
            Write-Host 'FAIL: the BloodToys --input-soak process ended before the typing did.'
            $script:result = 1
        } elseif ($box.Text -ceq $expected) {
            Write-Host "PASS: $Keys keys arrived in order in $([int]$clock.Elapsed.TotalSeconds) s."
            $script:result = 0
        } else {
            Write-Host "FAIL: expected $Keys characters, got $($box.TextLength), text differs."
            $script:result = 1
        }
    } finally {
        $load | Stop-Job
        $load | Remove-Job
        $form.Close()
    }
})
[void]$form.ShowDialog()
exit $script:result
