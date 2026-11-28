Set WshShell = CreateObject("WScript.Shell")
dotnetExe = WshShell.ExpandEnvironmentStrings("%LOCALAPPDATA%\Microsoft\dotnet\dotnet.exe")
dllPath = "C:\Users\mayco\projetos\ilha-dinamica-wpf\dist\IlhaDinamica.dll"
WshShell.Run """" & dotnetExe & """ """ & dllPath & """", 0, False
