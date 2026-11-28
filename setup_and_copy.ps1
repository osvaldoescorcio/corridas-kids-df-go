$src = "C:\Users\filho.oemf\.gemini\antigravity\brain\481be555-47d9-4a54-9efb-9b43194e8450\browser_sandbox\downloads"
$dst = "C:\Users\filho.oemf\.gemini\antigravity\scratch\corridas_kids_df_go\regulamentos"

if (-not (Test-Path $dst)) {
    New-Item -ItemType Directory -Force -Path $dst | Out-Null
}

$files = @(
    @{ Src = "623024270a7743ad92bf3f0522813ab3639310526143637654.pdf"; Dst = "Regulamento_Nacao_Torcedora_2026_DF.pdf" },
    @{ Src = "40b33d4720e15242a399aaf49eec70cdf04f85e9.pdf"; Dst = "Regulamento_Maratona_Brasilia_2027_DF.pdf" },
    @{ Src = "a32fe62452ff48da95892d353dba496e639313116463274069.pdf"; Dst = "Regulamento_Maratona_Monumental_Kids_2027_DF.pdf" },
    @{ Src = "3c740448d89c4d1c99b010850f6807ef639313933410669837.pdf"; Dst = "Regulamento_Happy_Birthday_Run_Kids_2027_GO.pdf" }
)

foreach ($item in $files) {
    $srcPath = Join-Path $src $item.Src
    $dstPath = Join-Path $dst $item.Dst
    if (Test-Path $srcPath) {
        Copy-Item -Path $srcPath -Destination $dstPath -Force
        Write-Host "COPIADO: $($item.Dst) - Tamanho: $((Get-Item $dstPath).Length) bytes"
    } else {
        Write-Host "NAO ENCONTRADO: $($item.Src)"
    }
}

Write-Host "`nArquivos na pasta regulamentos:"
Get-ChildItem -Path $dst | Format-Table Name, Length, LastWriteTime
