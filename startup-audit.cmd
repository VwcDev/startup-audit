@echo off
setlocal

:: startup-audit.cmd [--csv]
:: Everything that starts with Windows, from every place it can
:: hide: Run / RunOnce keys (user + machine + 32-bit), Startup
:: folders and logon scheduled tasks. Read-only - it changes nothing.

set "CSV="
if /i "%~1"=="--csv" set "CSV=%~dp0startup-%COMPUTERNAME%.csv"

powershell -NoProfile -Command ^
  "$keys = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run','HKCU:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\Microsoft\Windows\CurrentVersion\Run','HKLM:\Software\Microsoft\Windows\CurrentVersion\RunOnce','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run';" ^
  "$out = @();" ^
  "foreach ($k in $keys) { if (Test-Path $k) { $p = Get-ItemProperty $k; $p.PSObject.Properties | Where-Object { $_.Name -notlike 'PS*' } | ForEach-Object { $out += [pscustomobject]@{ Source = ($k -replace 'Software\\Microsoft\\Windows\\CurrentVersion\\','' -replace 'Software\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\','(32) '); Name = $_.Name; Command = $_.Value } } } };" ^
  "foreach ($f in [Environment]::GetFolderPath('Startup'), [Environment]::GetFolderPath('CommonStartup')) { Get-ChildItem $f -File -ErrorAction SilentlyContinue | Where-Object Name -ne 'desktop.ini' | ForEach-Object { $out += [pscustomobject]@{ Source = 'Startup folder'; Name = $_.BaseName; Command = $_.FullName } } };" ^
  "Get-ScheduledTask -ErrorAction SilentlyContinue | Where-Object { $_.State -ne 'Disabled' -and ($_.Triggers | Where-Object { $_.CimClass.CimClassName -eq 'MSFT_TaskLogonTrigger' }) -and $_.TaskPath -notlike '\Microsoft\*' } | ForEach-Object { $out += [pscustomobject]@{ Source = 'Task (logon)'; Name = $_.TaskName; Command = ($_.Actions | ForEach-Object { $_.Execute + ' ' + $_.Arguments }) -join '; ' } };" ^
  "$out | Format-Table -AutoSize -Wrap | Out-String -Width 220;" ^
  "'  {0} startup entries' -f $out.Count;" ^
  "if ($env:CSV) { $out | Export-Csv $env:CSV -NoTypeInformation -Encoding UTF8; '  saved to ' + $env:CSV }"
echo.
echo   disable things in Task Manager ^> Startup apps, or delete the entry above.
exit /b 0
