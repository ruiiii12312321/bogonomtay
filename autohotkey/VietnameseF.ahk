#Requires AutoHotkey v2.0

VietText_ToNoMarkSuffixF(text) {
    out := ""
    i := 1
    len := StrLen(text)
    while (i <= len) {
        ch := SubStr(text, i, 1)
        if VietChar_IsWordChar(ch) {
            start := i
            while (i <= len && VietChar_IsWordChar(SubStr(text, i, 1)))
                i += 1
            token := SubStr(text, start, i - start)
            out .= VietToken_ToNoMarkSuffixF(token)
            continue
        }
        out .= ch
        i += 1
    }
    return out
}

VietToken_ToNoMarkSuffixF(token) {
    hadMark := false
    base := ""
    Loop Parse token
        base .= VietChar_ToBase(A_LoopField, &hadMark)

    base := RegExReplace(base, "[\x{0300}-\x{036F}]+")

    if hadMark {
        suffix := VietToken_ShouldUseUpperSuffix(token) ? "F" : "f"
        return base . suffix
    }
    return base
}

VietPhrase_ToNoMarkSuffixF(phrase) {
    hadMark := false
    base := ""
    Loop Parse phrase
        base .= VietChar_ToBase(A_LoopField, &hadMark)

    base := RegExReplace(base, "[\x{0300}-\x{036F}]+")

    if hadMark {
        suffix := VietToken_ShouldUseUpperSuffix(phrase) ? "F" : "f"
        return base . suffix
    }
    return base
}

VietToken_ShouldUseUpperSuffix(token) {
    return !RegExMatch(token, "[a-zàáạảãăằắặẳẵâầấậẩẫèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ]")
}

VietChar_IsWordChar(ch) {
    return RegExMatch(ch, "^[0-9A-Za-zÀ-ỹĐđ]+$")
}

VietChar_ToBase(ch, &hadMark) {
    b := VietChar_Map(ch)
    if (b != ch)
        hadMark := true
    return b
}

VietChar_Map(ch) {
    static m := Map(
        "à","a","á","a","ạ","a","ả","a","ã","a","ă","a","ằ","a","ắ","a","ặ","a","ẳ","a","ẵ","a","â","a","ầ","a","ấ","a","ậ","a","ẩ","a","ẫ","a",
        "À","A","Á","A","Ạ","A","Ả","A","Ã","A","Ă","A","Ằ","A","Ắ","A","Ặ","A","Ẳ","A","Ẵ","A","Â","A","Ầ","A","Ấ","A","Ậ","A","Ẩ","A","Ẫ","A",
        "è","e","é","e","ẹ","e","ẻ","e","ẽ","e","ê","e","ề","e","ế","e","ệ","e","ể","e","ễ","e",
        "È","E","É","E","Ẹ","E","Ẻ","E","Ẽ","E","Ê","E","Ề","E","Ế","E","Ệ","E","Ể","E","Ễ","E",
        "ì","i","í","i","ị","i","ỉ","i","ĩ","i",
        "Ì","I","Í","I","Ị","I","Ỉ","I","Ĩ","I",
        "ò","o","ó","o","ọ","o","ỏ","o","õ","o","ô","o","ồ","o","ố","o","ộ","o","ổ","o","ỗ","o","ơ","o","ờ","o","ớ","o","ợ","o","ở","o","ỡ","o",
        "Ò","O","Ó","O","Ọ","O","Ỏ","O","Õ","O","Ô","O","Ồ","O","Ố","O","Ộ","O","Ổ","O","Ỗ","O","Ơ","O","Ờ","O","Ớ","O","Ợ","O","Ở","O","Ỡ","O",
        "ù","u","ú","u","ụ","u","ủ","u","ũ","u","ư","u","ừ","u","ứ","u","ự","u","ử","u","ữ","u",
        "Ù","U","Ú","U","Ụ","U","Ủ","U","Ũ","U","Ư","U","Ừ","U","Ứ","U","Ự","U","Ử","U","Ữ","U",
        "ỳ","y","ý","y","ỵ","y","ỷ","y","ỹ","y",
        "Ỳ","Y","Ý","Y","Ỵ","Y","Ỷ","Y","Ỹ","Y",
        "đ","d","Đ","D"
    )
    return m.Has(ch) ? m[ch] : ch
}
