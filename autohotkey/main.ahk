#Requires AutoHotkey v2.0
#SingleInstance Force

SendMode "Input"

#Include Json.ahk
#Include Dictionary.ahk
#Include CandidateUI.ahk

global App := {
    Enabled: false,
    LearningMode: true,
    MaxCandidates: 9,
    ToggleHotkey: "^!n",
    ReloadDictionaryHotkey: "^!r",
    FontFamily: "Segoe UI",
    FontFilePath: "",
    Dict: 0,
    DictKeys: [],
    Gui: 0,
    StatusText: 0,
    LearningToggle: 0,
    EnableBtn: 0,
    KeyEdit: 0,
    ValEdit: 0,
    DictCountText: 0,
    FontDropText: 0,
    FontNameEdit: 0,
    FontPathText: 0,
    StatsText: 0,
    Stats: { conversions: 0, wordsSeen: 0 },
    Hook: 0,
    PreviewGui: 0,
    LastPreviewKey: "",
    LoadedFonts: []
}

global Paths := {
    Root: A_ScriptDir,
    Config: A_ScriptDir "\config.json",
    Dictionary: A_ScriptDir "\dictionary.json",
    Fonts: A_ScriptDir "\fonts"
}

AppLoadConfig()
App.Dict := DictionaryStore(Paths.Dictionary)
EnsureFontsDir()
AppRefreshDictKeys()
FontLoadConfigured()

BuildGui()
ApplyHotkeys()
AppSetEnabled(App.Enabled)

OnExit(*) => AppShutdown()

AppLoadConfig() {
    global App, Paths
    cfg := Json_LoadFile(Paths.Config)
    if (cfg is Map) {
        if cfg.Has("enabled")
            App.Enabled := !!cfg["enabled"]
        if cfg.Has("learningMode")
            App.LearningMode := !!cfg["learningMode"]
        if cfg.Has("toggleHotkey")
            App.ToggleHotkey := cfg["toggleHotkey"]
        if cfg.Has("reloadDictionaryHotkey")
            App.ReloadDictionaryHotkey := cfg["reloadDictionaryHotkey"]
        if cfg.Has("maxCandidates")
            App.MaxCandidates := Integer(cfg["maxCandidates"])
        if cfg.Has("fontFamily")
            App.FontFamily := cfg["fontFamily"]
        if cfg.Has("fontFilePath")
            App.FontFilePath := cfg["fontFilePath"]
    }
}

AppSaveConfig() {
    global App, Paths
    cfg := Map(
        "enabled", App.Enabled,
        "learningMode", App.LearningMode,
        "toggleHotkey", App.ToggleHotkey,
        "reloadDictionaryHotkey", App.ReloadDictionaryHotkey,
        "maxCandidates", App.MaxCandidates,
        "fontFamily", App.FontFamily,
        "fontFilePath", App.FontFilePath
    )
    Json_SaveFile(Paths.Config, cfg)
}

ApplyHotkeys() {
    global App
    Hotkey(App.ToggleHotkey, (*) => AppToggle())
    Hotkey(App.ReloadDictionaryHotkey, (*) => DictReload())
}

BuildGui() {
    global App
    g := Gui("+Resize", "Nôm Tày Smart Keyboard")
    g.SetFont("s10", "Segoe UI")
    g.MarginX := 12
    g.MarginY := 12

    App.StatusText := g.AddText("w380", "")
    App.EnableBtn := g.AddButton("w180", "")
    App.EnableBtn.OnEvent("Click", (*) => AppToggle())

    g.AddText("xm y+16 w380", "Dictionary")
    App.DictCountText := g.AddText("w380 cGray", "")

    g.AddText("xm y+6 w80", "Latin")
    App.KeyEdit := g.AddEdit("x+8 w200")
    g.AddText("x+10 w80", "Nôm Tày")
    App.ValEdit := g.AddEdit("x+8 w200")
    addBtn := g.AddButton("xm y+8 w180", "Add Entry")
    addBtn.OnEvent("Click", (*) => DictAddFromGui())
    reloadBtn := g.AddButton("x+10 w180", "Reload Dictionary")
    reloadBtn.OnEvent("Click", (*) => DictReload())

    g.AddText("xm y+16 w380", "Font (drag a .ttf/.otf into the box)")
    App.FontDropText := g.AddText("w380 r2 Border Center", "Drop font file here")
    App.FontPathText := g.AddText("w380 cGray", "")
    g.AddText("xm y+6 w110", "Font family")
    App.FontNameEdit := g.AddEdit("x+8 w260")
    applyFontBtn := g.AddButton("x+10 w90", "Apply")
    applyFontBtn.OnEvent("Click", (*) => FontApplyFromGui())
    openFontsBtn := g.AddButton("xm y+8 w180", "Open fonts folder")
    openFontsBtn.OnEvent("Click", (*) => Run(Paths.Fonts))
    testPrevBtn := g.AddButton("x+10 w180", "Test preview")
    testPrevBtn.OnEvent("Click", (*) => ShowPreview("稶"))

    App.LearningToggle := g.AddCheckBox("xm y+16 w380", "Learning mode (show Latin → Nôm Tày)")
    App.LearningToggle.Value := App.LearningMode
    App.LearningToggle.OnEvent("Click", (*) => LearningToggleChanged())

    g.AddText("xm y+16 w380", "Statistics")
    App.StatsText := g.AddText("w380 cGray", "")

    g.OnEvent("Close", (*) => g.Hide())
    g.OnEvent("DropFiles", GuiOnDropFiles)
    App.Gui := g

    A_TrayMenu.Delete()
    A_TrayMenu.Add("Show", (*) => g.Show())
    A_TrayMenu.Add()
    A_TrayMenu.Add("Toggle (" App.ToggleHotkey ")", (*) => AppToggle())
    A_TrayMenu.Add("Reload Dictionary (" App.ReloadDictionaryHotkey ")", (*) => DictReload())
    A_TrayMenu.Add()
    A_TrayMenu.Add("Exit", (*) => ExitApp())
    A_IconTip := "Nôm Tày Smart Keyboard"

    g.Show()
    AppRefreshUi()
}

AppRefreshUi() {
    global App
    App.StatusText.Text := "Status: " (App.Enabled ? "ON" : "OFF") "    Hotkey: " App.ToggleHotkey
    App.EnableBtn.Text := App.Enabled ? "Disable" : "Enable"
    App.DictCountText.Text := "Entries: " (App.Dict ? App.Dict.Map.Count : 0)
    App.StatsText.Text := "Words seen: " App.Stats.wordsSeen "    Conversions: " App.Stats.conversions
    App.LearningToggle.Value := App.LearningMode
    if (App.FontNameEdit)
        App.FontNameEdit.Text := App.FontFamily
    if (App.FontPathText)
        App.FontPathText.Text := App.FontFilePath != "" ? ("Font file: " App.FontFilePath) : "Font file: (none)"
}

AppNotify(text) {
    TrayTip "Nôm Tày Smart Keyboard", text, 1
}

AppToggle() {
    global App
    AppSetEnabled(!App.Enabled)
    AppSaveConfig()
    AppRefreshUi()
    AppNotify("Mode " (App.Enabled ? "ON" : "OFF"))
}

AppSetEnabled(on) {
    global App
    App.Enabled := !!on
    if App.Enabled
        HookStart()
    else
        HookStop()
}

LearningToggleChanged() {
    global App
    App.LearningMode := !!App.LearningToggle.Value
    AppSaveConfig()
    AppRefreshUi()
}

DictReload() {
    global App
    App.Dict.Reload()
    AppRefreshDictKeys()
    AppRefreshUi()
    AppNotify("Dictionary reloaded")
}

DictAddFromGui() {
    global App
    key := Trim(App.KeyEdit.Text)
    val := Trim(App.ValEdit.Text)
    if (key = "" || val = "") {
        AppNotify("Enter both Latin and Nôm Tày")
        return
    }
    if App.Dict.AddEntry(key, val) {
        App.Dict.Save()
        App.KeyEdit.Text := ""
        App.ValEdit.Text := ""
        AppRefreshUi()
        AppNotify("Added: " key)
    }
}

HookStart() {
    global App
    HookStop()
    ih := InputHook("V")
    ih.KeyOpt("{Space}", "ES")
    ih.KeyOpt("{Enter}", "ES")
    ih.KeyOpt("{Tab}", "ES")
    ih.KeyOpt(".", "ES")
    ih.KeyOpt(",", "ES")
    ih.KeyOpt("<", "ES")
    ih.KeyOpt(">", "ES")
    ih.KeyOpt(";", "ES")
    ih.KeyOpt(":", "ES")
    ih.KeyOpt("!", "ES")
    ih.KeyOpt("?", "ES")
    ih.OnChar := HookOnChar
    ih.OnKeyDown := HookOnKeyDown
    ih.OnEnd := HookOnEnd
    ih.Start()
    App.Hook := ih
}

HookStop() {
    global App
    if (App.Hook) {
        try App.Hook.Stop()
        App.Hook := 0
    }
}

HookOnEnd(ih) {
    global App
    if !App.Enabled
        return

    typed := ih.Input
    word := StrLower(typed)
    endKey := ih.EndKey
    RemovePreview()
    endChar := EndKeyToText(endKey)

    if (word = "") {
        if (endChar != "")
            Send "{Text}" . endChar
        HookStart()
        return
    }

    App.Stats.wordsSeen += 1
    candidates := App.Dict.GetCandidates(word)
    if (candidates.Length = 0) {
        if (endChar != "")
            Send "{Text}" . endChar
        AppRefreshUi()
        HookStart()
        return
    }

    chosen := ""
    if (candidates.Length = 1) {
        chosen := candidates[1]
    } else {
        chosen := CandidatePopup.Choose(candidates, App.MaxCandidates, App.Gui)
    }

    if (chosen = "") {
        if (endChar != "")
            Send "{Text}" . endChar
        AppRefreshUi()
        HookStart()
        return
    }

    if ReplaceInWord(typed, chosen, endChar) {
        App.Stats.conversions += 1
        AppRefreshUi()
        if App.LearningMode
            Tooltip word " → " chosen, 20, 20
        SetTimer (*) => Tooltip(), -900
        HookStart()
        return
    }

    DeleteTypedWord(typed)
    Send "{Text}" . chosen
    if (endChar != "")
        Send "{Text}" . endChar

    App.Stats.conversions += 1
    AppRefreshUi()
    if App.LearningMode
        Tooltip word " → " chosen, 20, 20
    SetTimer (*) => Tooltip(), -900
    HookStart()
}

ReplaceInWord(typed, chosen, endChar) {
    global App
    try {
        if (WinGetProcessName("A") != "WINWORD.EXE")
            return false
        w := ComObjActive("Word.Application")
        sel := w.Selection
        len := StrLen(typed)
        if (len > 0) {
            sel.MoveLeft(1, len, 1)
        }
        sel.Font.Name := App.FontFamily
        sel.Text := chosen
        sel.Font.Name := App.FontFamily
        if (endChar != "") {
            sel.Collapse(0)
            sel.TypeText(endChar)
        }
        return true
    }
    return false
}

DeleteTypedWord(typed) {
    len := StrLen(typed)
    if (len <= 0)
        return
    Send "{Backspace " . len . "}"
}

EndKeyToText(endKey) {
    if (endKey = "Space")
        return " "
    if (endKey = "Enter")
        return "`n"
    if (endKey = "Tab")
        return "`t"
    if (endKey = ".")
        return "."
    if (endKey = ",")
        return ","
    if (endKey = ";")
        return ";"
    if (endKey = ":")
        return ":"
    if (endKey = "!")
        return "!"
    if (endKey = "?")
        return "?"
    return ""
}

HookOnChar(ih, char) {
    global App
    if !App.Enabled
        return
    text := StrLower(ih.Input)
    key := FindBestSuffixKey(text)
    if (key = "") {
        RemovePreview()
        return
    }
    if (key = App.LastPreviewKey)
        return
    candidates := App.Dict.GetCandidates(key)
    if (candidates.Length = 0) {
        RemovePreview()
        return
    }
    App.LastPreviewKey := key
    ShowPreview(candidates[1])
}

HookOnKeyDown(ih, vk, sc) {
    global App
    if !App.Enabled
        return
    if (vk = 8) {
        text := StrLower(ih.Input)
        key := FindBestSuffixKey(text)
        if (key = "")
            RemovePreview()
    }
}

FindBestSuffixKey(text) {
    global App
    best := ""
    bestLen := 0
    for _, k in App.DictKeys {
        klen := StrLen(k)
        if (klen <= bestLen)
            continue
        if (klen > StrLen(text))
            continue
        if (SubStr(text, -klen) = k) {
            best := k
            bestLen := klen
        }
    }
    return best
}

ShowPreview(char) {
    global App
    try App.PreviewGui.Destroy()
    g := Gui("+AlwaysOnTop -Caption +ToolWindow")
    g.MarginX := 10
    g.MarginY := 6
    g.SetFont("s40", App.FontFamily)
    g.AddText("", char)
    x := 1000
    y := 600
    try {
        cx := 0
        cy := 0
        if CaretGetPos(&cx, &cy) {
            x := cx + 30
            y := cy + 30
        }
    }
    g.Show("x" x " y" y " NoActivate AutoSize")
    App.PreviewGui := g
    SetTimer RemovePreview, -1000
}

RemovePreview(*) {
    global App
    App.LastPreviewKey := ""
    try App.PreviewGui.Destroy()
    App.PreviewGui := 0
}

EnsureFontsDir() {
    global Paths
    if !DirExist(Paths.Fonts)
        DirCreate(Paths.Fonts)
}

GuiOnDropFiles(guiObj, guiCtrl, files, x, y) {
    global App, Paths
    if !(files is Array) || (files.Length = 0)
        return
    src := files[1]
    ext := StrLower(RegExReplace(src, "^.*\.", ""))
    if (ext != "ttf" && ext != "otf") {
        AppNotify("Please drop a .ttf or .otf font file")
        return
    }
    EnsureFontsDir()
    name := RegExReplace(src, "^.*\\", "")
    dest := Paths.Fonts "\" name
    if FileExist(dest) {
        base := RegExReplace(name, "\.[^.]+$", "")
        dest := Paths.Fonts "\" base "_" A_Now "." ext
    }
    FileCopy src, dest, 1
    App.FontFilePath := dest
    FontLoadFile(dest)
    AppSaveConfig()
    AppRefreshUi()
    AppNotify("Font file saved. Set the font family name, then click Apply.")
}

FontLoadConfigured() {
    global App
    if (App.FontFilePath != "" && FileExist(App.FontFilePath))
        FontLoadFile(App.FontFilePath)
}

FontApplyFromGui() {
    global App
    ff := Trim(App.FontNameEdit.Text)
    if (ff != "")
        App.FontFamily := ff
    if (App.FontFilePath != "" && FileExist(App.FontFilePath))
        FontLoadFile(App.FontFilePath)
    AppSaveConfig()
    AppRefreshUi()
    AppNotify("Font applied: " App.FontFamily)
}

FontLoadFile(path) {
    global App
    try DllCall("gdi32\\AddFontResourceExW", "Str", path, "UInt", 0x10, "Ptr", 0)
    try PostMessage(0x1D, 0, 0)
    for _, p in App.LoadedFonts
        if (p = path)
            return
    App.LoadedFonts.Push(path)
}

FontUnloadAll() {
    global App
    for _, p in App.LoadedFonts {
        try DllCall("gdi32\\RemoveFontResourceExW", "Str", p, "UInt", 0x10, "Ptr", 0)
    }
    try PostMessage(0x1D, 0, 0)
    App.LoadedFonts := []
}

AppRefreshDictKeys() {
    global App
    keys := []
    for k, _ in App.Dict.Map
        keys.Push(k)
    App.DictKeys := keys
}

AppShutdown() {
    global App
    HookStop()
    RemovePreview()
    FontUnloadAll()
}
