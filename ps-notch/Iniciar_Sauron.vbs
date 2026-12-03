Set WshShell = CreateObject("WScript.Shell")
psPath = "C:\Users\mayco\projetos\ilha-dinamica-ps\Sauron.ps1"
WshShell.Run "powershell.exe -NoProfile -STA -WindowStyle Hidden -ExecutionPolicy Bypass -File """ & psPath & """", 0, False
