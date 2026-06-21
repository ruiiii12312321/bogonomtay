#Requires AutoHotkey v2.0

#Include ..\VietnameseF.ahk

AssertEq(actual, expected, label) {
    if (actual != expected) {
        MsgBox "FAIL: " label "`nExpected: " expected "`nActual: " actual
        ExitApp 1
    }
}

AssertEq(VietToken_ToNoMarkSuffixF("tày"), "tayf", "tày -> tayf")
AssertEq(VietToken_ToNoMarkSuffixF("Tày"), "Tayf", "Tày -> Tayf")
AssertEq(VietToken_ToNoMarkSuffixF("TÀY"), "TAYF", "TÀY -> TAYF")
AssertEq(VietToken_ToNoMarkSuffixF("tay"), "tay", "tay -> tay")
AssertEq(VietToken_ToNoMarkSuffixF("người"), "nguoif", "người -> nguoif")
AssertEq(VietToken_ToNoMarkSuffixF("nông"), "nongf", "nông -> nongf")
AssertEq(VietToken_ToNoMarkSuffixF("ĐẮC"), "DACF", "ĐẮC -> DACF")
AssertEq(VietText_ToNoMarkSuffixF("Tày, người!"), "Tayf, nguoif!", "sentence")
AssertEq(VietText_ToNoMarkSuffixF("hoc nguoi tay"), "hoc nguoi tay", "no diacritics untouched")
AssertEq(VietPhrase_ToNoMarkSuffixF("ANH HÙNG"), "ANH HUNGF", "phrase: ANH HÙNG -> ANH HUNGF")
AssertEq(VietPhrase_ToNoMarkSuffixF("BẮC BẢU"), "BAC BAUF", "phrase: BẮC BẢU -> BAC BAUF")

MsgBox "OK: all tests passed"
ExitApp 0
