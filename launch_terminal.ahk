#Requires AutoHotkey v2.0
#SingleInstance Force

/*
    - Ctrl+Alt+T: Windows Terminal default profile (pwsh 7 if that is WT default)
    - Ctrl+Alt+P: AI Desktop Tool (Antigravity / Codex Desktop / Claude Code Desktop)
    - Ctrl+Alt+U: WSL (WT profile from config.ini)
    - Ctrl+Alt+Y: VSCodium
    - Ctrl+Alt+G: SourceGit
    - Opens at the File Explorer path when Explorer is focused.

    Profiles (config.ini [LaunchTerminal]):
      WslProfileName   e.g. archlinux
      AiDesktopCmd     e.g. C:\...\Antigravity.exe
*/

; Run Windows Terminal with Ctrl+Alt+T (default profile; opens at Explorer path if focused)
^!t:: {
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        currentPath := GetFileExplorerPath()
        if (currentPath != "") {
            SafeRun('wt.exe -d "' EscapeArgPath(currentPath) '"')
            return
        }
    }
    SafeRun("wt.exe")
}

; Run AI Desktop Tool with Ctrl+Alt+P (Antigravity / Codex Desktop / Claude Code Desktop)
^!p:: {
    aiCmd := IniRead(A_ScriptDir "\config.ini", "LaunchTerminal", "AiDesktopCmd", "Antigravity")
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        currentPath := GetFileExplorerPath()
        if (currentPath != "") {
            SafeRun('"' aiCmd '" "' EscapeArgPath(currentPath) '"')
            return
        }
    }
    SafeRun('"' aiCmd '"')
}

GetFileExplorerPath() {
    try {
        hwnd := WinGetID("A")
    } catch {
        return ""
    }

    activeTab := 0
    try activeTab := ControlGetHwnd("ShellTabWindowClass1", hwnd)

    static IID_IShellBrowser := "{000214E2-0000-0000-C000-000000000046}"

    try {
        for window in ComObject("Shell.Application").Windows {
            try {
                if (window.hwnd != hwnd)
                    continue
                if (activeTab) {
                    shellBrowser := ComObjQuery(window, IID_IShellBrowser, IID_IShellBrowser)
                    ComCall(3, shellBrowser, "Ptr*", &thisTab := 0)
                    if (thisTab != activeTab)
                        continue
                }
                path := window.Document.Folder.Self.Path
                if (path != "" && DirExist(path))
                    return path
            }
        }
    }
    return ""
}

EscapeArgPath(path) {
    ; Double trailing backslashes (e.g. "D:\" -> "D:\\") so Windows argv parsing doesn't escape the closing quote.
    return RegExReplace(path, "(\\*)$", "$1$1")
}

SafeRun(cmd, opts := "") {
    try {
        if (opts != "")
            Run(cmd, , opts)
        else
            Run(cmd)
    } catch as err {
        ToolTip("Launch failed: " err.Message)
        SetTimer(() => ToolTip(), -2500)
    }
}

; Launch WSL (profile name from config.ini)
^!u:: {
    wslConfigName := IniRead(A_ScriptDir "\config.ini", "LaunchTerminal", "WslProfileName", "archlinux")
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        currentPath := GetFileExplorerPath()
        if (currentPath != "") {
            SafeRun('wt.exe -p "' wslConfigName '" -d "' EscapeArgPath(currentPath) '"')
            return
        }
    }
    SafeRun('wt.exe -p "' wslConfigName '"')
}

; Run VSCodium with Ctrl+Alt+Y (opens at Explorer path if focused)
^!y:: {
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        currentPath := GetFileExplorerPath()
        if (currentPath != "") {
            SafeRun('cmd /c start /B codium "' EscapeArgPath(currentPath) '"', "Hide")
            return
        }
    }
    SafeRun("cmd /c start /B codium", "Hide")
}

; Run SourceGit with Ctrl+Alt+G (opens at Explorer path if focused)
^!g:: {
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        currentPath := GetFileExplorerPath()
        if (currentPath != "") {
            SafeRun('cmd /c start /B sourcegit "' EscapeArgPath(currentPath) '"', "Hide")
            return
        }
    }
    SafeRun("sourcegit")
}
