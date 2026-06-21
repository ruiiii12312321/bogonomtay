#Requires AutoHotkey v2.0

class CandidatePopup {
    static Choose(candidates, maxCandidates := 9, ownerGui := 0) {
        global App
        if !(candidates is Array) || (candidates.Length = 0)
            return ""
        if (candidates.Length = 1)
            return candidates[1]

        limit := Min(maxCandidates, candidates.Length)
        items := []
        Loop limit
            items.Push(candidates[A_Index])

        selected := ""
        g := Gui("+AlwaysOnTop -MinimizeBox -MaximizeBox +ToolWindow", "Nôm Tày Candidates")
        g.MarginX := 10
        g.MarginY := 10
        g.SetFont("s10", "Segoe UI")

        nomFont := "Segoe UI"
        if IsObject(App) && App.HasOwnProp("FontFamily") && (Trim(App.FontFamily) != "")
            nomFont := App.FontFamily

        Loop items.Length {
            idx := A_Index
            g.SetFont("s10", "Segoe UI")
            g.AddText("xm w28", idx ":")
            g.SetFont("s20", nomFont)
            g.AddText("x+6 yp-4 w240", items[idx])
        }

        g.SetFont("s9", "Segoe UI")
        hint := g.AddText("xm w260 cGray", "Press 1-" items.Length " to choose, Esc to cancel")

        if (ownerGui)
            g.Opt("+Owner" ownerGui.Hwnd)

        g.Show("NoActivate AutoSize")

        active := true
        picked := ""
        cond := (*) => active
        makePick := (val) => (*) => (picked := val)
        HotIf cond
        Hotkey("*Esc", makePick("Escape"), "On")
        Loop items.Length {
            k := A_Index . ""
            Hotkey("*" k, makePick(k), "On")
            Hotkey("*Numpad" k, makePick(k), "On")
        }
        HotIf

        while (picked = "") {
            Sleep 20
        }

        active := false
        HotIf cond
        Hotkey("*Esc", "Off")
        Loop items.Length {
            k := A_Index . ""
            Hotkey("*" k, "Off")
            Hotkey("*Numpad" k, "Off")
        }
        HotIf

        if (picked = "Escape") {
            g.Destroy()
            return ""
        }
        if RegExMatch(picked, "^\d$") {
            n := Integer(picked)
            if (n >= 1 && n <= items.Length)
                selected := items[n]
        }
        g.Destroy()
        return selected
    }
}

