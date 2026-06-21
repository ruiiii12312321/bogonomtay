VERSION 1.0 CLASS
BEGIN
  MultiUse = -1
END
Attribute VB_Name = "ThisDocument"
Attribute VB_GlobalNameSpace = False
Attribute VB_Creatable = False
Attribute VB_PredeclaredId = True
Attribute VB_Exposed = True
Option Explicit

Private Sub Document_Open()
    On Error Resume Next
    StartNomTayEnforcer
End Sub

Private Sub Document_New()
    On Error Resume Next
    StartNomTayEnforcer
End Sub

