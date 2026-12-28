# Windows PowerShell: read only the selected NIIMBOT clipboard format.
# Copy a non-sensitive test object in NIIMBOT when prompted.
param([string]$OutputPath)
$ErrorActionPreference = 'Stop'
if (-not ('NiimbotCanvasReader' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Threading;
public static class NiimbotCanvasReader {
    [DllImport("user32.dll", SetLastError=true)] static extern bool OpenClipboard(IntPtr hwnd);
    [DllImport("user32.dll")] static extern bool CloseClipboard();
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern uint RegisterClipboardFormat(string name);
    [DllImport("user32.dll")] static extern IntPtr GetClipboardData(uint format);
    [DllImport("kernel32.dll")] static extern IntPtr GlobalLock(IntPtr handle);
    [DllImport("kernel32.dll")] static extern bool GlobalUnlock(IntPtr handle);
    [DllImport("kernel32.dll")] static extern UIntPtr GlobalSize(IntPtr handle);
    public static byte[] Read() {
        uint format=RegisterClipboardFormat("com.niimbot.canvas");
        if (format==0) throw new Exception("Cannot register clipboard format");
        bool opened=false;
        for(int i=0;i<20;i++) { if(OpenClipboard(IntPtr.Zero)){opened=true;break;} Thread.Sleep(100); }
        if(!opened) throw new Exception("Cannot open clipboard");
        try {
            IntPtr h=GetClipboardData(format);
            if(h==IntPtr.Zero) throw new Exception("NIIMBOT data not found; copy the selected object again");
            ulong size=GlobalSize(h).ToUInt64();
            if(size==0 || size>4194304) throw new Exception("Unexpected data size");
            IntPtr ptr=GlobalLock(h);
            if(ptr==IntPtr.Zero) throw new Exception("Cannot lock clipboard data");
            try { byte[] b=new byte[(int)size]; Marshal.Copy(ptr,b,0,b.Length); return b; }
            finally { GlobalUnlock(h); }
        } finally { CloseClipboard(); }
    }
}
'@
}
$null = Read-Host 'Select a test object in NIIMBOT, press Ctrl+C, return here and press Enter'
$bytes = [NiimbotCanvasReader]::Read()
$json = [Text.Encoding]::UTF8.GetString($bytes).TrimEnd([char]0)
$parsed = $json | ConvertFrom-Json -ErrorAction Stop
if ($null -eq $parsed.elements) { throw 'No elements array in clipboard payload' }
$parsed | ConvertTo-Json -Depth 50
if ($OutputPath) {
    $full = [IO.Path]::GetFullPath($OutputPath)
    if (Test-Path -LiteralPath $full) { throw 'Output already exists; choose another filename' }
    [IO.File]::WriteAllText($full, $json, (New-Object Text.UTF8Encoding($false)))
}
