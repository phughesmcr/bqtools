# Plays horde in the window on Windows with a made-up mouse and made-up keys, and keeps what the screen shows. It fails
# if the view doesn't turn with the mouse or move with the keys, if the pointer isn't held, if the game doesn't fill
# the screen when it's asked to, or if it doesn't end when its window is closed. It asks for a graphics card, and where
# there's none, the processor has to draw.
#
#     pwsh .github/play.ps1 FOLDER PICTURES
#
# FOLDER has bqplay.exe and horde. Whatever else is on the screen gets the mouse and the keys too, so it's for a
# machine that nobody is using.
param([Parameter(Mandatory)] [string] $Folder, [Parameter(Mandatory)] [string] $Pictures)
$ErrorActionPreference = "Stop"

Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;

public struct Box { public int Left, Top, Right, Bottom; }

public static class Hands {
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern void mouse_event(uint what, int x, int y, uint data, UIntPtr extra);
    [DllImport("user32.dll")] public static extern void keybd_event(byte key, byte scan, uint what, UIntPtr extra);
    [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint key, uint how);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern bool GetClipCursor(out Box box);
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr window, out Box box);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
}
'@
[void] [Hands]::SetProcessDPIAware()

$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$W = 0x57; $Enter = 0x0D; $Alt = 0x12; $Escape = 0x1B

function Turn([int] $x, [int] $times) {
    foreach ($i in 1..$times) { [Hands]::mouse_event(1, $x, 0, 0, [UIntPtr]::Zero); Start-Sleep -Milliseconds 10 }
}

function Press([byte] $key) { [Hands]::keybd_event($key, [Hands]::MapVirtualKey($key, 0), 0, [UIntPtr]::Zero) }

function Release([byte] $key) { [Hands]::keybd_event($key, [Hands]::MapVirtualKey($key, 0), 2, [UIntPtr]::Zero) }

# Saves the whole screen, and returns the middle of the window as 32 by 18 colours, so that small things don't count.
function Look([string] $name) {
    $whole = [System.Drawing.Bitmap]::new($screen.Width, $screen.Height)
    [System.Drawing.Graphics]::FromImage($whole).CopyFromScreen(0, 0, 0, 0, $whole.Size)
    $whole.Save((Join-Path $Pictures "$name.png"))
    $box = Place
    $width = $box.Right - $box.Left
    $height = $box.Bottom - $box.Top
    $from = [System.Drawing.Rectangle]::new($box.Left + $width / 8, $box.Top + $height / 8, $width * 3 / 4, $height / 2)
    $small = [System.Drawing.Bitmap]::new(32, 18)
    $pen = [System.Drawing.Graphics]::FromImage($small)
    $pen.InterpolationMode = "HighQualityBicubic"
    $pen.DrawImage($whole, [System.Drawing.Rectangle]::new(0, 0, 32, 18), $from, "Pixel")
    foreach ($y in 0..17) { foreach ($x in 0..31) { $dot = $small.GetPixel($x, $y); $dot.R; $dot.G; $dot.B } }
}

function Difference($one, $other) {
    $sum = 0
    foreach ($i in 0..($one.Count - 1)) { $sum += [Math]::Abs($one[$i] - $other[$i]) }
    [Math]::Round($sum / $one.Count, 2)
}

function Place {
    $box = [Box]::new()
    [void] [Hands]::GetWindowRect($game.MainWindowHandle, [ref] $box)
    $box
}

function Holds-Pointer {
    $box = [Box]::new()
    [void] [Hands]::GetClipCursor([ref] $box)
    ($box.Right - $box.Left) -lt 100
}

function Expect([bool] $is, [string] $what) {
    if (-not $is) { $script:wrong += $what }
    Write-Host $(if ($is) { "yes: $what" } else { "NO:  $what" })
}

$wrong = @()
$said = Join-Path $Pictures "said.txt"
$level = Join-Path $Folder "horde/maps/start.bsp"
$game = Start-Process (Join-Path $Folder "bqplay.exe") $level, "-condebug", "+vid_renderer", "gl" -PassThru `
    -RedirectStandardError $said
foreach ($i in 1..60) {
    Start-Sleep 1
    $game.Refresh()
    if ($game.HasExited -or $game.MainWindowHandle -ne 0) { break }
}
if ($game.HasExited) { Get-Content $said; throw "bqplay ended with $($game.ExitCode)" }
Start-Sleep 8

# A click brings the window to the front, as a player's would.
$box = Place
[void] [Hands]::SetCursorPos(($box.Left + $box.Right) / 2, ($box.Top + $box.Bottom) / 2)
[Hands]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero)
Start-Sleep -Milliseconds 100
[Hands]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero)
Start-Sleep 2
Expect ([Hands]::GetForegroundWindow() -eq $game.MainWindowHandle) "the window is in front"
Expect (Holds-Pointer) "the game holds the pointer"

$first = Look "1-first"
Start-Sleep -Milliseconds 500
$still = Difference $first (Look "2-still")
Turn 20 20
Start-Sleep -Milliseconds 300
$turned = Look "3-turned"
$turn = Difference $first $turned
Press $W
Start-Sleep 1
Release $W
Start-Sleep -Milliseconds 300
$walk = Difference $turned (Look "4-walked")
Write-Host "the picture changes by $still on its own, by $turn with the mouse, and by $walk with the keys"
Expect ($turn -gt 3 * $still + 2) "the mouse turns the view"
Expect ($walk -gt 2 * $still + 2) "W walks"

Press $Alt; Press $Enter; Start-Sleep -Milliseconds 100; Release $Enter; Release $Alt
Start-Sleep 3
[void] (Look "5-full")
$box = Place
Expect ($box.Left -le 0 -and $box.Top -le 0 -and $box.Right -ge $screen.Width -and $box.Bottom -ge $screen.Height) `
    "Alt and Enter fill the screen"
Press $Escape; Start-Sleep -Milliseconds 100; Release $Escape
Start-Sleep 2
[void] (Look "6-menu")
Expect (-not (Holds-Pointer)) "the menu lets the pointer go"

[void] $game.CloseMainWindow()
Expect ($game.WaitForExit(10000) -and $game.ExitCode -eq 0) "the game ends when its window is closed"
if (-not $game.HasExited) { Stop-Process $game }

# The desktop opens it as a double click does: with no level, and no terminal for its words.
explorer.exe (Join-Path (Resolve-Path $Folder) "bqplay.exe")
Start-Sleep 10
$game = Get-Process bqplay -ErrorAction SilentlyContinue | Select-Object -First 1
Expect ($null -ne $game -and $game.MainWindowHandle -ne 0) "it opens with a double click"
if ($game) {
    [void] (Look "7-double-click")
    Stop-Process $game
}

Get-Content $said
# Only the log has what the console says.
$words = Get-Content "$env:LOCALAPPDATA/bqtools/qconsole.log"
$words
Expect ([bool] ($words -match "draws the level(:|, as)")) "it says what draws the level"
if ($wrong) { throw "It isn't so that $($wrong -join ', or that ')" }
