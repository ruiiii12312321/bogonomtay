#Requires AutoHotkey v2.0

#Include ..\Json.ahk
#Include ..\VietnameseF.ahk

main() {
    inPath := A_Args.Length >= 1 ? A_Args[1] : ""
    dictPath := A_Args.Length >= 2 ? A_Args[2] : (A_ScriptDir "\..\dictionary.json")

    raw := ""
    if (inPath != "" && FileExist(inPath))
        raw := FileRead(inPath, "UTF-8")
    else
        raw := A_Clipboard

    if (raw = "") {
        MsgBox "No input. Provide a file path or copy the mapping list to clipboard."
        ExitApp 2
    }

    addDict := ParseMappings(raw)
    baseDict := Json_LoadFile(dictPath)
    if !(baseDict is Map)
        baseDict := Map()

    addedKeys := 0
    addedValues := 0

    for k, arr in addDict {
        if !baseDict.Has(k) {
            baseDict[k] := []
            addedKeys += 1
        }
        cur := baseDict[k]
        if !(cur is Array)
            cur := [cur]

        for _, v in arr {
            exists := false
            for _, cv in cur {
                if (cv = v) {
                    exists := true
                    break
                }
            }
            if !exists {
                cur.Push(v)
                addedValues += 1
            }
        }
        baseDict[k] := cur
    }

    Json_SaveFile(dictPath, baseDict)
    MsgBox "OK`nKeys added: " addedKeys "`nValues added: " addedValues "`nDictionary: " dictPath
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
