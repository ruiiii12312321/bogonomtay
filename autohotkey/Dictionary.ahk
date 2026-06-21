#Requires AutoHotkey v2.0

#Include Json.ahk

class DictionaryStore {
    __New(path) {
        this.Path := path
        this.Map := Map()
        this.Reload()
    }

    Reload() {
        raw := Json_LoadFile(this.Path)
        if (raw is Map) {
            this.Map := raw
        } else {
            this.Map := Map()
            if (raw is Object)
                for k, v in raw
                    this.Map[k] := v
        }
        for k, v in this.Map {
            if !(v is Array) {
                arr := []
                if (v != "")
                    arr.Push(v)
                this.Map[k] := arr
            }
        }
    }

    Save() {
        Json_SaveFile(this.Path, this.Map)
    }

    GetCandidates(key) {
        if this.Map.Has(key)
            return this.Map[key]
        return []
    }

    AddEntry(key, value) {
        key := StrLower(Trim(key))
        if (key = "")
            return false
        if !this.Map.Has(key)
            this.Map[key] := []
        arr := this.Map[key]
        for _, v in arr {
            if (v = value)
                return true
        }
        arr.Push(value)
        this.Map[key] := arr
        return true
    }
}

