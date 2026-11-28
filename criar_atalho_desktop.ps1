$desktopPath = [System.Environment]::GetFolderPath('Desktop')
$htmlPath = "C:\Users\filho.oemf\.gemini\antigravity\scratch\corridas_kids_df_go\painel_corridas_kids.html"
$regDir = "C:\Users\filho.oemf\.gemini\antigravity\scratch\corridas_kids_df_go\regulamentos"

# 1. Cria atalho .URL na Área de Trabalho para abrir o Painel HTML direto no navegador
$shortcutFile = Join-Path $desktopPath "Corridas Kids - DF e GO.url"
$content = @"
[InternetShortcut]
URL=file:///$htmlPath
IconIndex=0
IconFile=C:\Windows\System32\shell32.dll
"@
[System.IO.File]::WriteAllText($shortcutFile, $content)

# 2. Cria atalho para a pasta de Regulamentos em PDF
$wscript = New-Object -ComObject WScript.Shell
$lnkReg = $wscript.CreateShortcut((Join-Path $desktopPath "Regulamentos Corridas Kids (PDFs).lnk"))
$lnkReg.TargetPath = $regDir
$lnkReg.Description = "Pasta com os regulamentos em PDF baixados"
$lnkReg.Save()

Write-Host "Atalhos criados na Área de Trabalho com sucesso:"
Write-Host "1. $shortcutFile"
Write-Host "2. $(Join-Path $desktopPath 'Regulamentos Corridas Kids (PDFs).lnk')"
