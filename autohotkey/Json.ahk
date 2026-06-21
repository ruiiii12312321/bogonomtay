#Requires AutoHotkey v2.0

Json_Load(json) {
    i := 1
    Json_SkipWS(json, &i)
    value := Json_ParseValue(json, &i)
    Json_SkipWS(json, &i)
    if (i <= StrLen(json))
        throw Error("Invalid JSON: trailing data at position " i)
    return value
}

Json_LoadFile(path) {
    if !FileExist(path)
        return Map()
    return Json_Load(FileRead(path, "UTF-8"))
}

Json_SaveFile(path, value) {
    tmp := Json_Dump(value, 0)
    f := FileOpen(path, "w", "UTF-8-RAW")
    f.Write(tmp)
    f.Close()
}

Json_Dump(value, indent := 0) {
    if IsObject(value) {
        if value is Array
            return Json_DumpArray(value, indent)
        if value is Map
            return Json_DumpMap(value, indent)
        if value is ComObject
            return Json_DumpString(value.ToString())
        return Json_DumpString(value.ToString())
    }
    if (value is String)
        return Json_DumpString(value)
    if (value is Integer) || (value is Float)
        return value + 0
    if (value is Number)
        return value + 0
    if (value is True)
        return "true"
    if (value is False)
        return "false"
    if (value = "")
        return "null"
    return Json_DumpString(value . "")
}

Json_DumpArray(arr, indent) {
    if (arr.Length = 0)
        return "[]"
    pad := Json_Indent(indent)
    pad2 := Json_Indent(indent + 2)
    out := "[`n"
    for idx, v in arr {
        out .= pad2 Json_Dump(v, indent + 2)
        if (idx < arr.Length)
            out .= ","
        out .= "`n"
    }
    out .= pad "]"
    return out
}

Json_DumpMap(map, indent) {
    if (map.Count = 0)
        return "{}"
    pad := Json_Indent(indent)
    pad2 := Json_Indent(indent + 2)
    out := "{`n"
    i := 0
    for k, v in map {
        i += 1
        out .= pad2 Json_DumpString(k) ": " Json_Dump(v, indent + 2)
        if (i < map.Count)
            out .= ","
        out .= "`n"
    }
    out .= pad "}"
    return out
}

Json_DumpString(s) {
    s := StrReplace(s, "\", "\\")
    s := StrReplace(s, "`"", "\`"")
    s := StrReplace(s, "`r", "\r")
    s := StrReplace(s, "`n", "\n")
    s := StrReplace(s, "`t", "\t")
    return "`"" s "`""
}

Json_Indent(n) {
    if (n <= 0)
        return ""
    return Format("{: " n "}", "")
}

Json_SkipWS(s, &i) {
    len := StrLen(s)
    while (i <= len) {
        ch := SubStr(s, i, 1)
        if (ch != " " && ch != "`t" && ch != "`r" && ch != "`n" && ch != Chr(0xFEFF))
            break
        i += 1
    }
}

Json_ParseValue(s, &i) {
    Json_SkipWS(s, &i)
    ch := SubStr(s, i, 1)
    if (ch = "{")
        return Json_ParseObject(s, &i)
    if (ch = "[")
        return Json_ParseArray(s, &i)
    if (ch = "`"")
        return Json_ParseString(s, &i)
    if (SubStr(s, i, 4) = "true") {
        i += 4
        return true
    }
    if (SubStr(s, i, 5) = "false") {
        i += 5
        return false
    }
    if (SubStr(s, i, 4) = "null") {
        i += 4
        return ""
    }
    if (ch = "-" || (Ord(ch) >= 48 && Ord(ch) <= 57))
        return Json_ParseNumber(s, &i)
    throw Error("Invalid JSON value at position " i)
}

Json_ParseObject(s, &i) {
    obj := Map()
    i += 1
    Json_SkipWS(s, &i)
    if (SubStr(s, i, 1) = "}") {
        i += 1
        return obj
    }
    loop {
        Json_SkipWS(s, &i)
        if (SubStr(s, i, 1) != "`"")
            throw Error("Invalid JSON object key at position " i)
        key := Json_ParseString(s, &i)
        Json_SkipWS(s, &i)
        if (SubStr(s, i, 1) != ":")
            throw Error("Invalid JSON object: expected ':' at position " i)
        i += 1
        val := Json_ParseValue(s, &i)
        obj[key] := val
        Json_SkipWS(s, &i)
        ch := SubStr(s, i, 1)
        if (ch = "}") {
            i += 1
            break
        }
        if (ch != ",")
            throw Error("Invalid JSON object: expected ',' or '}' at position " i)
        i += 1
    }
    return obj
}

Json_ParseArray(s, &i) {
    arr := []
    i += 1
    Json_SkipWS(s, &i)
    if (SubStr(s, i, 1) = "]") {
        i += 1
        return arr
    }
    loop {
        val := Json_ParseValue(s, &i)
        arr.Push(val)
        Json_SkipWS(s, &i)
        ch := SubStr(s, i, 1)
        if (ch = "]") {
            i += 1
            break
        }
        if (ch != ",")
            throw Error("Invalid JSON array: expected ',' or ']' at position " i)
        i += 1
    }
    return arr
}

Json_ParseString(s, &i) {
    if (SubStr(s, i, 1) != "`"")
        throw Error("Invalid JSON string at position " i)
    i += 1
    out := ""
    len := StrLen(s)
    while (i <= len) {
        ch := SubStr(s, i, 1)
        if (ch = "`"") {
            i += 1
            return out
        }
        if (ch = "\") {
            i += 1
            esc := SubStr(s, i, 1)
            if (esc = "`"")
                out .= "`""
            else if (esc = "\")
                out .= "\"
            else if (esc = "/")
                out .= "/"
            else if (esc = "b")
                out .= Chr(8)
            else if (esc = "f")
                out .= Chr(12)
            else if (esc = "n")
                out .= "`n"
            else if (esc = "r")
                out .= "`r"
            else if (esc = "t")
                out .= "`t"
            else if (esc = "u") {
                hex := SubStr(s, i + 1, 4)
                if !RegExMatch(hex, "^[0-9A-Fa-f]{4}$")
                    throw Error("Invalid JSON unicode escape at position " i)
                code := Integer("0x" hex)
                out .= Chr(code)
                i += 4
            } else {
                throw Error("Invalid JSON escape at position " i)
            }
            i += 1
            continue
        }
        out .= ch
        i += 1
    }
    throw Error("Unterminated JSON string")
}

Json_ParseNumber(s, &i) {
    start := i
    len := StrLen(s)
    while (i <= len) {
        ch := SubStr(s, i, 1)
        if !InStr("0123456789+-eE.", ch)
            break
        i += 1
    }
    numStr := SubStr(s, start, i - start)
    if InStr(numStr, ".") || InStr(numStr, "e") || InStr(numStr, "E")
        return Float(numStr)
    return Integer(numStr)
}

