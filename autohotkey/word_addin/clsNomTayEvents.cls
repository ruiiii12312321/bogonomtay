VERSION 1.0 CLASS
BEGIN
  MultiUse = -1
END
Attribute VB_Name = "clsNomTayEvents"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = False
Attribute VB_Exposed = False
Option Explicit

Public WithEvents App As Word.Application
Attribute App.VB_VarHelpID = -1

Public Sub HookApplication()
    Set App = Word.Application
End Sub

Private Sub App_DocumentChange()
    On Error Resume Next
    If Not gEnabled Then Exit Sub
    ConfigureActiveDocument
End Sub

Private Sub App_WindowSelectionChange(ByVal Sel As Selection)
    On Error Resume Next
    If Not gEnabled Then Exit Sub
    EnsureSelectionFont Sel
End Sub

