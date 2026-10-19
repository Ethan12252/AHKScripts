#Requires AutoHotkey v2.0 
#SingleInstance Force

IsRdpClientActive() {
    return WinActive("ahk_exe msrdc.exe") || WinActive("ahk_exe mstsc.exe")
}

StartX := 0
StartY := 0

; When an RDP client is focused, don't intercept the right button at all so the
; raw events reach the remote session and its own gesture script handles them.
#HotIf !IsRdpClientActive()

; Right mouse button down - record position
RButton::
{
    global StartX, StartY
    MouseGetPos(&StartX, &StartY)
}

; Right mouse button up - check movement and act
RButton Up::
{
    global StartX, StartY
    
    MouseGetPos(&CurrentX, &CurrentY)
    Movement := CurrentX - StartX
    
    if (Movement < -50) {
        ; Dragged left - go foward (send alt+right)
        Send("!{Right}")
    } else if (Movement > 50) {
        ; Dragged right - go back (send alt+left)
        Send("!{Left}")
    } else {
        ; Small movement - normal right click
        Click("Right")
    }
}

#HotIf
