#Requires AutoHotkey v2.0
#SingleInstance Force

; Block F1 (Help) in Microsoft Edge
#HotIf WinActive("ahk_exe msedge.exe")
F1::return
#HotIf
