#Requires AutoHotkey v2.0
#SingleInstance Force
DetectHiddenWindows true
SetWinDelay -1
SetTimer(Quiet, 10)

StopFlash(hwnd) {
    fi := Buffer(32, 0)
    NumPut("UInt", 32, fi, 0)
    NumPut("Ptr", hwnd, fi, 8)
    NumPut("UInt", 0, fi, 16)
    DllCall("FlashWindowEx", "Ptr", fi)
}

Quiet() {
    try {
        if !(pid := ProcessExist("UltraViewer_Desktop.exe"))
            return
        static seen := 0
        if (seen = 0)
            seen := A_TickCount
        if (A_TickCount - seen < 15000)      ; give UltraViewer 15 s to start
            return
        for hwnd in WinGetList("ahk_exe UltraViewer_Desktop.exe") {
            if !(WinGetStyle(hwnd) & 0x10000000)
                continue
            StopFlash(hwnd)
            title := WinGetTitle(hwnd)
            WinGetPos(&x, &y, &w, &h, hwnd)
            if (title = "UltraViewer" && w >= 495 && w <= 515 && h >= 215 && h <= 235) {
                WinClose(hwnd)               ; "lost connection" pop-up
            } else if (InStr(title, "Chat Manager")) {
                if (x > -20000)
                    WinMove(-32000, -32000, , , hwnd)   ; chat panel off-screen
            } else if (title = "Form2" && w >= 330 && w <= 360 && h >= 80 && h <= 100) {
                if (x > -20000)
                    WinMove(-32000, -32000, , , hwnd)   ; "just connected to you" pop-up
            }
        }
    }
}