Attribute VB_Name = "modNomTayFont"
Option Explicit

Public Const NOM_TAY_FONT As String = "Arial Nôm Tày"

Public gEnabled As Boolean
Public gEvents As clsNomTayEvents

Public Sub StartNomTayEnforcer()
    gEnabled = True
    If gEvents Is Nothing Then Set gEvents = New clsNomTayEvents
    gEvents.HookApplication
    InstallPasteHotkeys
    If Not IsFontAvailable(NOM_TAY_FONT) Then
        MsgBox "Không tìm thấy phông chữ '" & NOM_TAY_FONT & "' trên máy." & vbCrLf & vbCrLf & _
               "Hãy cài đặt font rồi mở lại Word hoặc chạy lại StartNomTayEnforcer.", vbExclamation, "Nôm Tày Font"
        Exit Sub
    End If
    ConfigureActiveDocument
End Sub

Public Sub StopNomTayEnforcer()
    gEnabled = False
End Sub

Public Sub ConfigureActiveDocument()
    On Error Resume Next
    If ActiveDocument Is Nothing Then Exit Sub
    ApplyFontToDocument ActiveDocument, NOM_TAY_FONT
    SetDefaultStyles ActiveDocument, NOM_TAY_FONT
End Sub

Public Function IsFontAvailable(ByVal fontName As String) As Boolean
    Dim f As Variant
    For Each f In Application.FontNames
        If StrComp(CStr(f), fontName, vbTextCompare) = 0 Then
            IsFontAvailable = True
            Exit Function
        End If
    Next f
End Function

Public Sub EnsureSelectionFont(ByVal Sel As Selection)
    On Error Resume Next
    If Not gEnabled Then Exit Sub
    If Sel Is Nothing Then Exit Sub
    Sel.Font.Name = NOM_TAY_FONT
    Sel.Range.Font.Name = NOM_TAY_FONT
End Sub

Public Sub PasteNomTay()
    On Error Resume Next
    If Not gEnabled Then
        Selection.Paste
        Exit Sub
    End If
    If ActiveDocument Is Nothing Then Exit Sub
    Dim s As Long, e As Long
    s = Selection.Start
    Selection.Paste
    e = Selection.End
    If e > s Then
        ActiveDocument.Range(s, e).Font.Name = NOM_TAY_FONT
    Else
        Selection.Font.Name = NOM_TAY_FONT
    End If
End Sub

Public Sub PasteNomTayKeepTextOnly()
    On Error Resume Next
    If Not gEnabled Then
        Selection.PasteSpecial DataType:=wdPasteText
        Exit Sub
    End If
    If ActiveDocument Is Nothing Then Exit Sub
    Dim s As Long, e As Long
    s = Selection.Start
    Selection.PasteSpecial DataType:=wdPasteText
    e = Selection.End
    If e > s Then
        ActiveDocument.Range(s, e).Font.Name = NOM_TAY_FONT
    Else
        Selection.Font.Name = NOM_TAY_FONT
    End If
End Sub

Public Sub ApplyFontToDocument(ByVal doc As Document, ByVal fontName As String)
    On Error Resume Next
    Dim story As Range
    Dim r As Range
    For Each story In doc.StoryRanges
        Set r = story
        Do While Not r Is Nothing
            r.Font.Name = fontName
            Set r = r.NextStoryRange
        Loop
    Next story

    Dim shp As Shape
    For Each shp In doc.Shapes
        If shp.TextFrame.HasText Then
            shp.TextFrame.TextRange.Font.Name = fontName
        End If
    Next shp
End Sub

Public Sub SetDefaultStyles(ByVal doc As Document, ByVal fontName As String)
    On Error Resume Next
    Dim s As Style
    For Each s In doc.Styles
        If s.Type = wdStyleTypeParagraph Or s.Type = wdStyleTypeCharacter Then
            s.Font.Name = fontName
        End If
    Next s
End Sub

Public Sub InstallPasteHotkeys()
    On Error Resume Next
    KeyBindings.Add KeyCategory:=wdKeyCategoryMacro, Command:="PasteNomTay", _
        KeyCode:=BuildKeyCode(wdKeyControl, wdKeyV)
    KeyBindings.Add KeyCategory:=wdKeyCategoryMacro, Command:="PasteNomTay", _
        KeyCode:=BuildKeyCode(wdKeyShift, wdKeyInsert)
    KeyBindings.Add KeyCategory:=wdKeyCategoryMacro, Command:="PasteNomTayKeepTextOnly", _
        KeyCode:=BuildKeyCode(wdKeyControl, wdKeyShift, wdKeyV)
End Sub

