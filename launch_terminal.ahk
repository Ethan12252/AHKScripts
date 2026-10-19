#Requires AutoHotkey v2.0-a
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
            Run 'wt.exe -d "' currentPath '"'
            return
        }
    }
    Run "wt.exe"
}

; Run AI Desktop Tool with Ctrl+Alt+P (Antigravity / Codex Desktop / Claude Code Desktop)
^!p:: {
    aiCmd := IniRead(".\config.ini", "LaunchTerminal", "AiDesktopCmd", "Antigravity")
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        currentPath := GetFileExplorerPath()
        if (currentPath != "") {
            Run '"' aiCmd '" "' currentPath '"'
            return
        }
    }
    Run '"' aiCmd '"'
}

GetFileExplorerPath() {
    hwnd := WinGetID("A")
    for window in ComObject("Shell.Application").Windows {
        if (window.hwnd == hwnd) {
            return window.Document.Folder.Self.Path
        }
    }
    return ""
}

; Launch WSL (profile name from config.ini)
^!u:: {
    wslConfigName := IniRead(".\config.ini", "LaunchTerminal", "WslProfileName", "archlinux")
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        currentPath := GetFileExplorerPath()
        if (currentPath != "") {
            wslPath := ConvertToWSLPath(currentPath)
            Run 'wt.exe -p "' wslConfigName '" -d "' wslPath '"'
            return
        }
    }
    Run 'wt.exe -p "' wslConfigName '"'
}

; Convert Windows path to a WSL/Linux path under /mnt/<drive>
ConvertToWSLPath(windowsPath) {
    if (RegExMatch(windowsPath, "^([A-Za-z]):", &match)) {
        drive := StrLower(match[1])
        wslPath := "/mnt/" drive SubStr(windowsPath, 3)
        wslPath := StrReplace(wslPath, "\", "/")
        return wslPath
    }
    return windowsPath
}

; Run VSCodium with Ctrl+Alt+Y (opens at Explorer path if focused)
^!y:: {
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        currentPath := GetFileExplorerPath()
        if (currentPath != "") {
            Run 'cmd /c start /B codium "' . currentPath . '"', , "Hide"
            return
        }
    }
    Run "cmd /c codium"
}

; Run SourceGit with Ctrl+Alt+G (opens at Explorer path if focused)
^!g:: {
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        currentPath := GetFileExplorerPath()
        if (currentPath != "") {
            Run 'cmd /c start /B sourcegit "' . currentPath . '"', , "Hide"
            return
        }
    }
    Run "sourcegit"
}
