# Builds WritingAssistant.exe with the C# compiler included in Windows (.NET Framework 4.8). No SDK needed.
$ErrorActionPreference = 'Stop'
$fw  = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319"
$wpf = "$fw\WPF"
& "$fw\csc.exe" /nologo /target:winexe /optimize+ /out:WritingAssistant.exe `
    /r:System.Web.Extensions.dll /r:System.Windows.Forms.dll /r:System.Drawing.dll /r:System.Core.dll `
    /r:"$wpf\UIAutomationClient.dll" /r:"$wpf\UIAutomationTypes.dll" /r:"$wpf\WindowsBase.dll" `
    SlackSpellCheck.cs
if ($LASTEXITCODE -ne 0) { throw "Build failed" }
Write-Host "Built WritingAssistant.exe"
