#Requires AutoHotkey v2.0

#Include ..\Json.ahk
#Include ..\VietnameseF.ahk

main() {
    inPath := A_Args.Length >= 1 ? A_Args[1] : ""
    outPath := A_Args.Length >= 2 ? A_Args[2] : (A_ScriptDir "\converted_dictionary.json")

    raw := ""
    if (inPath != "" && FileExist(inPath))
        raw := FileRead(inPath, "UTF-8")
    else
        raw := A_Clipboard

    dict := ParseMappings(raw)
    Json_SaveFile(outPath, dict)
    MsgBox "OK: wrote " dict.Count " keys`n" outPath
}

ParseMappings(raw) {
    dict := Map()
    for _, line in StrSplit(raw, "`n", "`r") {
        line := Trim(line)
        if (line = "")
            continue
        pair := SplitMappingLine(line)
        if (pair.Length != 2)
            continue
        key := NormalizeKey(pair[1])
        val := Trim(pair[2])
        if (key = "" || val = "")
            continue
        if !dict.Has(key)
            dict[key] := []
        arr := dict[key]
        exists := false
        for _, v in arr {
            if (v = val) {
                exists := true
                break
            }
        }
        if !exists {
            arr.Push(val)
            dict[key] := arr
        }
    }
    return dict
}

SplitMappingLine(line) {
    if InStr(line, "`t") {
        parts := StrSplit(line, "`t")
        k := Trim(parts[1])
        v := ""
        Loop parts.Length - 1
            v .= (A_Index = 1 ? "" : "`t") parts[A_Index + 1]
        return [k, Trim(v)]
    }
    if RegExMatch(line, "^(.*?)(?:\\s{2,})(.+)$", &m)
        return [Trim(m[1]), Trim(m[2])]
    return []
}

NormalizeKey(key) {
    key := Trim(key)
    if (key = "")
        return ""
    return StrLower(VietPhrase_ToNoMarkSuffixF(key))
}

main()
