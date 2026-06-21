Option Explicit

Dim fso, shell, scriptDir, ahk, mainScript
Set fso = CreateObject("Scripting.FileSystemObject")
Set shell = CreateObject("WScript.Shell")

scriptDir = fso.GetParentFolderName(WScript.ScriptFullName)
mainScript = fso.BuildPath(scriptDir, "main.ahk")

ahk = "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe"
If Not fso.FileExists(ahk) Then
  ahk = "C:\Program Files\AutoHotkey\v2\AutoHotkey.exe"
End If

If Not fso.FileExists(ahk) Then
  MsgBox "AutoHotkey v2 not found. Install AutoHotkey v2, then run main.ahk manually.", vbCritical, "Nôm Tày Smart Keyboard"
  WScript.Quit 2
End If

If Not fso.FileExists(mainScript) Then
  MsgBox "main.ahk not found at: " & mainScript, vbCritical, "Nôm Tày Smart Keyboard"
  WScript.Quit 2
End If

shell.Run """" & ahk & """ """ & mainScript & """", 0, False
