; Text conversion script: Toggle between Simplified and Traditional Chinese
; Ctrl+Alt+F: Copy selected text, convert, and paste back

MODE_SIMPLIFIED := 0x02000000
MODE_TRADITIONAL := 0x04000000
LOCALE_ZH_CN := 0x0804

CF_UNICODETEXT := 13
CF_EXCLUDE_MONITOR := DllCall("user32.dll\RegisterClipboardFormatW", "Str", "ExcludeClipboardContentFromMonitorProcessing", "UInt")
CF_CAN_HISTORY := DllCall("user32.dll\RegisterClipboardFormatW", "Str", "CanIncludeInClipboardHistory", "UInt")
CF_CAN_CLOUD := DllCall("user32.dll\RegisterClipboardFormatW", "Str", "CanUploadToCloudClipboard", "UInt")

global ToggleMode := MODE_SIMPLIFIED

^!f:: {
    global ToggleMode

    ; Wait briefly for physical modifier/trigger keys to be released to avoid interfering with ^c/^v
    KeyWait("Alt", "T0.3")
    KeyWait("Ctrl", "T0.3")
    KeyWait("f", "T0.3")

    if !SafeGetClipboardAll(&ClipSaved)
        return

    try {
        if !SafeSetClipboard("")
            return

        Send "^c"
        if !ClipWait(1)
            return

        if !SafeGetClipboardText(&SourceText) || SourceText = ""
            return

        toSimp := WinConvert(SourceText, MODE_SIMPLIFIED)
        toTrad := WinConvert(SourceText, MODE_TRADITIONAL)

        if (toTrad !== SourceText && toSimp == SourceText) {
            ConvertedText := toTrad
            ToggleMode := MODE_SIMPLIFIED
        } else if (toSimp !== SourceText && toTrad == SourceText) {
            ConvertedText := toSimp
            ToggleMode := MODE_TRADITIONAL
        } else if (toSimp !== SourceText || toTrad !== SourceText) {
            ConvertedText := (ToggleMode = MODE_SIMPLIFIED) ? toSimp : toTrad
            ToggleMode := (ToggleMode = MODE_SIMPLIFIED) ? MODE_TRADITIONAL : MODE_SIMPLIFIED
        } else {
            return
        }

        if !SafeSetClipboard(BuildTextClipboardNoHistory(ConvertedText))
            return

        Sleep 30
        Send "^v"
        Sleep 350
    } finally {
        SafeSetClipboard(WithNoHistoryFlags(ClipSaved))
    }
}

AppendNoHistoryFlags(buf, offset) {
    for fmt in [CF_EXCLUDE_MONITOR, CF_CAN_HISTORY, CF_CAN_CLOUD] {
        if (fmt) {
            NumPut("UInt", fmt, "UInt", 4, "UInt", 0, buf, offset)
            offset += 12
        }
    }
    return offset
}

BuildTextClipboardNoHistory(text) {
    textBytes := StrPut(text, "UTF-16")
    buf := Buffer(8 + textBytes + 36 + 4, 0)
    offset := 0

    NumPut("UInt", CF_UNICODETEXT, "UInt", textBytes, buf, offset)
    offset += 8
    StrPut(text, buf.Ptr + offset, "UTF-16")
    offset += textBytes

    offset := AppendNoHistoryFlags(buf, offset)
    NumPut("UInt", 0, buf, offset)
    offset += 4

    return ClipboardAll(buf, offset)
}

WithNoHistoryFlags(clipAll) {
    if (clipAll.Size <= 4)
        return clipAll

    out := Buffer(clipAll.Size + 40, 0)
    inOff := 0
    outOff := 0

    while (inOff + 4 <= clipAll.Size) {
        fmt := NumGet(clipAll, inOff, "UInt")
        if (fmt = 0)
            break
        if (inOff + 8 > clipAll.Size)
            return clipAll
        blockSize := NumGet(clipAll, inOff + 4, "UInt")
        if (inOff + 8 + blockSize > clipAll.Size)
            return clipAll

        if (fmt != CF_EXCLUDE_MONITOR && fmt != CF_CAN_HISTORY && fmt != CF_CAN_CLOUD) {
            DllCall("ntdll.dll\RtlMoveMemory", "Ptr", out.Ptr + outOff, "Ptr", clipAll.Ptr + inOff, "UPtr", 8 + blockSize)
            outOff += 8 + blockSize
        }
        inOff += 8 + blockSize
    }

    if (outOff = 0)
        return clipAll

    outOff := AppendNoHistoryFlags(out, outOff)
    NumPut("UInt", 0, out, outOff)
    outOff += 4

    return ClipboardAll(out, outOff)
}

SafeGetClipboardAll(&out) {
    loop 5 {
        try {
            out := ClipboardAll()
            return true
        } catch {
            Sleep 30
        }
    }
    return false
}

SafeGetClipboardText(&out) {
    loop 5 {
        try {
            out := A_Clipboard
            return true
        } catch {
            Sleep 30
        }
    }
    return false
}

SafeSetClipboard(val) {
    loop 5 {
        try {
            A_Clipboard := val
            return true
        } catch {
            Sleep 30
        }
    }
    return false
}

WinConvert(str, mode) {
    if (str = "")
        return ""

    reqChars := DllCall(
        "kernel32.dll\LCMapStringW",
        "UInt", LOCALE_ZH_CN,
        "UInt", mode,
        "Str", str,
        "Int", -1,
        "Ptr", 0,
        "Int", 0,
        "Int"
    )
    if (reqChars <= 0)
        return str

    buf := Buffer(reqChars * 2, 0)
    written := DllCall(
        "kernel32.dll\LCMapStringW",
        "UInt", LOCALE_ZH_CN,
        "UInt", mode,
        "Str", str,
        "Int", -1,
        "Ptr", buf,
        "Int", reqChars,
        "Int"
    )
    if (written <= 0)
        return str

    return StrGet(buf, "UTF-16")
}
