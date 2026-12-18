#Requires AutoHotkey v2.0 
#SingleInstance Force

IsRdpClientActive() {
    return WinActive("ahk_exe msrdc.exe") || WinActive("ahk_exe mstsc.exe")
}

GetScreenCursorPos(&x, &y) {
    pt := Buffer(8, 0)
    DllCall("user32.dll\GetCursorPos", "Ptr", pt)
    x := NumGet(pt, 0, "Int")
    y := NumGet(pt, 4, "Int")
}

StartX := 0
StartY := 0
GestureActive := false

; When an RDP client is focused, don't intercept the right button at all so the
; raw events reach the remote session and its own gesture script handles them.
#HotIf !IsRdpClientActive()

; Right mouse button down - record screen position
RButton::
{
    global StartX, StartY, GestureActive
    GetScreenCursorPos(&StartX, &StartY)
    GestureActive := true
}

; Right mouse button up - check movement and act
RButton Up::
{
    global StartX, StartY, GestureActive
    if (!GestureActive)
        return
    GestureActive := false

    GetScreenCursorPos(&CurrentX, &CurrentY)
    dx := CurrentX - StartX
    dy := CurrentY - StartY

    if (Abs(dx) > 50 && Abs(dx) > Abs(dy)) {
        if (dx < 0) {
            ; Dragged left - go forward (send alt+right)
            Send("!{Right}")
        } else {
            ; Dragged right - go back (send alt+left)
            Send("!{Left}")
        }
    } else {
        ; Small or mostly-vertical movement - normal right click
        Click("Right")
    }
}

#HotIf
