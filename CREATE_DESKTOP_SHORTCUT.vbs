' Double-click once: puts a "MoodSense AI" icon on your Desktop.
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
root = fso.GetParentFolderName(WScript.ScriptFullName)
Set lnk = sh.CreateShortcut(sh.SpecialFolders("Desktop") & "\MoodSense AI.lnk")
lnk.TargetPath = root & "\MoodSense.vbs"
lnk.WorkingDirectory = root
lnk.IconLocation = root & "\MoodSense.ico"
lnk.Description = "MoodSense AI - Created by Sabir MGALLES"
lnk.Save
MsgBox "Done! Use the MoodSense AI icon on your Desktop.", 64, "MoodSense AI"
