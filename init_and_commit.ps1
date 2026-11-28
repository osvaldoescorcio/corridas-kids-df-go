$gitExe = "C:\Users\filho.oemf\AppData\Local\Programs\MinGit\cmd\git.exe"
$repoDir = "C:\Users\filho.oemf\.gemini\antigravity\scratch\corridas_kids_df_go"

Set-Location $repoDir

# 1. Configura Git User se ainda não configurado
$userName = & $gitExe config user.name
if ([string]::IsNullOrEmpty($userName)) {
    & $gitExe config --global user.name "Usuario"
    & $gitExe config --global user.email "usuario@example.com"
}

# 2. Inicializa o repositório
if (-not (Test-Path "$repoDir\.git")) {
    & $gitExe init -b main
    Write-Host "Repositório Git inicializado na branch main."
} else {
    Write-Host "Repositório Git já existe."
}

# 3. Adiciona arquivos e realiza commit inicial
& $gitExe add .
$status = & $gitExe status --porcelain
if ($status) {
    & $gitExe commit -m "feat: painel diário de corridas kids DF e GO com automação e regulamentos"
    Write-Host "Commit inicial realizado com sucesso!"
} else {
    Write-Host "Nenhuma alteração para commitar."
}

& $gitExe log -1 --oneline
& $gitExe remote -v
