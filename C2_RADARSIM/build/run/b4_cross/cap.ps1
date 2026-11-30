Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WinCap {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowW(IntPtr cls, string title);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
}
"@
$title = "C2Center - Trung t" + [char]0x00E2 + "m C2"
$h = [WinCap]::FindWindowW([IntPtr]::Zero, $title)
Write-Output ("HWND=" + $h)
if ($h -eq [IntPtr]::Zero) { Write-Output "WINDOW_NOT_FOUND"; exit 2 }
$r = New-Object WinCap+RECT
[void][WinCap]::GetWindowRect($h, [ref]$r)
$w = $r.Right - $r.Left; $ht = $r.Bottom - $r.Top
Write-Output ("RECT=" + $r.Left + "," + $r.Top + "," + $r.Right + "," + $r.Bottom + " SIZE=" + $w + "x" + $ht)
$bmp = New-Object System.Drawing.Bitmap $w, $ht
$g = [System.Drawing.Graphics]::FromImage($bmp)
$ok = [WinCap]::PrintWindow($h, $g.GetHdc(), 2)
$g.ReleaseHdc()
Write-Output ("PrintWindow=" + $ok)
if ($ok -eq 0) {
  Write-Output "FALLBACK CopyFromScreen"
  $g.CopyFromScreen($r.Left, $r.Top, 0, 0, (New-Object System.Drawing.Size $w, $ht))
}
$bmp.Save("build/logs/b4_testscr.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Output "SAVED"
