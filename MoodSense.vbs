' MoodSense AI for Windows - DOUBLE-CLICK. Opens the app in its own window, no terminal.
' Created by Sabir MGALLES
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
root = fso.GetParentFolderName(WScript.ScriptFullName)
backend = root & "\backend"
logFile = backend & "\server.log"
url = "http://127.0.0.1:5000"

If Not fso.FileExists(backend & "\venv\.core_ok") Then
  ' First launch only: installer window (internet needed, a few minutes). It reopens this app when done.
  sh.Run """" & root & "\START_SERVER.bat""", 1, False
  WScript.Quit
End If

startedHere = False
If Not IsUp() Then
  sh.CurrentDirectory = backend
  sh.Run "cmd /c """"" & backend & "\venv\Scripts\python.exe"" run.py > """ & logFile & """ 2>&1""", 0, False
  startedHere = True
  ok = False
  For i = 1 To 40
    WScript.Sleep 1000
    If IsUp() Then
      ok = True
      Exit For
    End If
  Next
  If Not ok Then
    tail = ""
    If fso.FileExists(logFile) Then
      Set f = fso.OpenTextFile(logFile, 1)
      txt = f.ReadAll
      f.Close
      If Len(txt) > 900 Then txt = Right(txt, 900)
      tail = vbCrLf & vbCrLf & txt
    End If
    MsgBox "MoodSense AI could not start." & tail & vbCrLf & vbCrLf & "Full log: " & logFile, 16, "MoodSense AI - error"
    WScript.Quit
  End If
End If

' Find Edge or Chrome and open the app in its own window (like a normal program)
browser = FindBrowser()
If browser = "" Then
  sh.Run url, 1, False
  MsgBox "MoodSense AI is running in your browser." & vbCrLf & "To stop the server, double-click STOP_SERVER.vbs.", 64, "MoodSense AI"
  WScript.Quit
End If

t0 = Timer
sh.Run """" & browser & """ --app=" & url & " --user-data-dir=""" & backend & "\app-profile"" --window-size=480,860 --no-first-run", 1, True
' If the window really stayed open for a while and was then closed, stop the server too.
If startedHere And (Timer - t0) > 8 Then StopServer

Function FindBrowser()
  FindBrowser = ""
  pf = sh.ExpandEnvironmentStrings("%ProgramFiles%")
  pf86 = sh.ExpandEnvironmentStrings("%ProgramFiles(x86)%")
  la = sh.ExpandEnvironmentStrings("%LocalAppData%")
  cands = Array(pf86 & "\Microsoft\Edge\Application\msedge.exe", pf & "\Microsoft\Edge\Application\msedge.exe", _
                pf & "\Google\Chrome\Application\chrome.exe", pf86 & "\Google\Chrome\Application\chrome.exe", _
                la & "\Google\Chrome\Application\chrome.exe")
  For Each c In cands
    If fso.FileExists(c) Then
      FindBrowser = c
      Exit Function
    End If
  Next
End Function

Function IsUp()
  On Error Resume Next
  Set http = CreateObject("MSXML2.ServerXMLHTTP.6.0")
  http.setTimeouts 1000, 1000, 1000, 1000
  http.Open "GET", url & "/api/health", False
  http.Send
  IsUp = (Err.Number = 0 And http.Status = 200)
  On Error GoTo 0
End Function

Sub StopServer()
  sh.Run "powershell -NoProfile -WindowStyle Hidden -Command ""Get-CimInstance Win32_Process | Where-Object { $_.ExecutablePath -like '" & root & "\backend\venv\*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }""", 0, True
End Sub
