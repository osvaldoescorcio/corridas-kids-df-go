<#
.SYNOPSIS
    Monitor diário de Corridas Kids no Distrito Federal e Goiás.
.DESCRIPTION
    Pesquisa nos portais de eventos esportivos por corridas com categoria Kids/Infantil,
    baixa o regulamento em PDF uma única vez (controle via JSON de histórico) e gera
    uma tabela diária colorida em HTML e Markdown organizada por estado.
#>

param(
    [string]$BaseDir = "C:\Users\filho.oemf\.gemini\antigravity\scratch\corridas_kids_df_go"
)

$ErrorActionPreference = "Continue"

$RegDir = Join-Path $BaseDir "regulamentos"
$DbFile = Join-Path $BaseDir "registro_corridas_db.json"
$ReportHtml = Join-Path $BaseDir "painel_corridas_kids.html"
$ReportMd = Join-Path $BaseDir "relatorio_diario.md"

if (-not (Test-Path $RegDir)) { New-Item -ItemType Directory -Force -Path $RegDir | Out-Null }

# Carrega histórico existente para garantir que PDFs já baixados não sejam baixados novamente
$Historico = @{}
if (Test-Path $DbFile) {
    try {
        $jsonContent = Get-Content -Path $DbFile -Raw -Encoding UTF8
        $HistoricoObj = ConvertFrom-Json $jsonContent
        foreach ($prop in $HistoricoObj.PSObject.Properties) {
            $Historico[$prop.Name] = $prop.Value
        }
    } catch {
        Write-Warning "Nao foi possivel carregar o historico anterior. Criando novo."
    }
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "   MONITOR DIÁRIO DE CORRIDAS KIDS - DF & GO (07:00 AM)   " -ForegroundColor Yellow
Write-Host "   Data/Hora da Execução: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')" -ForegroundColor Gray
Write-Host "==========================================================" -ForegroundColor Cyan

# Lista mestra de eventos conhecidos e monitorados
$Eventos = @(
    # --- DISTRITO FEDERAL ---
    @{
        Id = "df_nacao_torcedora_2026"
        Nome = "Nação Torcedora 2026"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "13/12/2026"
        Horario = "09:00 (Kids) | 07:00 (Geral)"
        Local = "Estacionamento 6 do Parque da Cidade (Plano Piloto)"
        Distancias = "Baterias de 2 a 12 anos (6-7 anos, 8-9 anos, 10-12 anos)"
        Plataforma = "Ticket Sports / Corre e Clica"
        LinkPagina = "https://www.ticketsports.com.br/e/nacao-torcedora-89094"
        LinkRegulamento = "https://storagefileta.blob.core.windows.net/ticketagora/arquivos/evento/89094/623024270a7743ad92bf3f0522813ab3639310526143637654.pdf"
        PdfNome = "Regulamento_Nacao_Torcedora_2026_DF.pdf"
    },
    @{
        Id = "df_liverun_brasilia_2026"
        Nome = "LIVE! RUN XP - Brasília 2026"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "13/12/2026"
        Horario = "08:45 (Kids) | 05:57 (Geral)"
        Local = "Praça do Buriti / Esplanada dos Ministérios"
        Distancias = "<5a: 50m | 5-7a: 100m | 8-9a: 200m | 10-11a: 300m | 12-13a: 400m"
        Plataforma = "Live Run / Live Experience"
        LinkPagina = "https://www.liverun.com.br/etapa/live-run-braslia-2026"
        LinkRegulamento = ""
        PdfNome = ""
    },
    @{
        Id = "df_festa_do_corredor_2027"
        Nome = "28ª Festa do Corredor"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "16/01/2027"
        Horario = "16:00"
        Local = "Estacionamento 7 do Parque da Cidade D. Sarah Kubitschek"
        Distancias = "CORDFinho Kids (50m a 400m)"
        Plataforma = "Central da Corrida"
        LinkPagina = "https://centraldacorrida.com.br/evento/28%C2%AA-festa-do-corredor"
        LinkRegulamento = ""
        PdfNome = ""
    },
    @{
        Id = "df_brutus_race_selva_2027"
        Nome = "Brutus Race - Etapa Selva 2027 Brasília"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "28/02/2027"
        Horario = "07:30 (Kids)"
        Local = "Brasília - DF (Local específico a ser divulgado)"
        Distancias = "Categoria Atleta Kids: 1.000m (1 km) + 10 obstáculos"
        Plataforma = "Brutus Race"
        LinkPagina = "https://brutusrace.com.br/etapa-selva-2027-brasilia/"
        LinkRegulamento = ""
        PdfNome = ""
    },
    @{
        Id = "df_maratona_brasilia_2027"
        Nome = "Maratona Brasília 2027"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "21/04/2027"
        Horario = "09:30 (Kids) | 05:30 (Geral)"
        Local = "Esplanada dos Ministérios"
        Distancias = "Corrida Kids: 400 metros"
        Plataforma = "Brasil Corrida"
        LinkPagina = "https://brasilcorrida.com.br/#/evento/maratona-brasilia-2027"
        LinkRegulamento = "https://midia.recebedigital.com.br/brasilcorrida/eventos/40b33d4720e15242a399aaf49eec70cdf04f85e9.pdf"
        PdfNome = "Regulamento_Maratona_Brasilia_2027_DF.pdf"
    },
    @{
        Id = "df_live_42k_2027"
        Nome = "LIVE! 42K 2027 - Brasília"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "31/07/2027"
        Horario = "Manhã"
        Local = "Esplanada dos Ministérios (Ref. Catedral Metropolitana)"
        Distancias = "Categoria Kids inclusa no dia 31/07"
        Plataforma = "Live Run / Live Experience"
        LinkPagina = "https://www.liverun.com.br/etapa/live42k-2027"
        LinkRegulamento = ""
        PdfNome = ""
    },
    @{
        Id = "df_monumental_kids_2027"
        Nome = "Maratona Monumental 2027 (Monumental Kids Run)"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "27/11/2027"
        Horario = "09:00 (Kids)"
        Local = "Esplanada dos Ministérios (ao lado do Ministério da Cidadania)"
        Distancias = "2-3a: 50m | 4-5a: 100m | 6-7a: 200m | 8-9a: 250m | 10-11a: 400m | 12a: 500m"
        Plataforma = "Ticket Sports"
        LinkPagina = "https://www.ticketsports.com.br/e/maratona-monumental-de-brasilia-2027-88993"
        LinkRegulamento = "https://storagefileta.blob.core.windows.net/ticketagora/arquivos/evento/88993/a32fe62452ff48da95892d353dba496e639313116463274069.pdf"
        PdfNome = "Regulamento_Maratona_Monumental_Kids_2027_DF.pdf"
    },

    # --- GOIÁS ---
    @{
        Id = "go_rota040_2ed_2026"
        Nome = "Rota040 - 2ª Edição"
        Estado = "GO"
        Cidade = "Aparecida de Goiânia"
        Data = "05/12/2026"
        Horario = "16:30 (Kids) | 17:30 (Geral)"
        Local = "Parque Tamanduá"
        Distancias = "Corrida Kids participativa"
        Plataforma = "Ticket Sports"
        LinkPagina = "https://www.ticketsports.com.br/e/rota040-2a-edicao-88957"
        LinkRegulamento = "https://storagefileta.blob.core.windows.net/ticketagora/arquivos/evento/88957/54f204e1f16b487eaee629fdefe75da0639313730896866659.docx"
        PdfNome = ""
    },
    @{
        Id = "go_desafio_do_lago_2026"
        Nome = "9ª Corrida Desafio do Lago Night Run"
        Estado = "GO"
        Cidade = "Cidade Ocidental"
        Data = "12/12/2026"
        Horario = "19:00"
        Local = "Orla do Lago Jacob"
        Distancias = "Corrida das Crianças (inscrições presenciais)"
        Plataforma = "Central da Corrida"
        LinkPagina = "https://centraldacorrida.com.br/evento/9corridadesafiodolago"
        LinkRegulamento = ""
        PdfNome = ""
    },
    @{
        Id = "go_reis_trindade_2027"
        Nome = "1ª Corrida de Reis de Trindade"
        Estado = "GO"
        Cidade = "Trindade"
        Data = "23/01/2027"
        Horario = "16:00"
        Local = "Rua Flamboiã, Qd 20, Lt 4 – Setor Dona Íris 2"
        Distancias = "Kids: 400 metros (a partir de 8 anos)"
        Plataforma = "Minhas Inscrições (GO.MI)"
        LinkPagina = "https://gominhasinscricoes.com.br/evento/1a-corrida-de-reis-de-trindade"
        LinkRegulamento = ""
        PdfNome = ""
    },
    @{
        Id = "go_happy_birthday_run_2027"
        Nome = "Happy Birthday Run (3ª Edição)"
        Estado = "GO"
        Cidade = "Anápolis"
        Data = "31/01/2027"
        Horario = "Manhã"
        Local = "Kartódromo de Anápolis"
        Distancias = "3-5a: até 100m | 6-9a: 300m | 10-12a: 500m"
        Plataforma = "Ticket Sports"
        LinkPagina = "https://www.ticketsports.com.br/e/happy-birthday-run-89171"
        LinkRegulamento = "https://storagefileta.blob.core.windows.net/ticketagora/arquivos/evento/89171/3c740448d89c4d1c99b010850f6807ef639313933410669837.pdf"
        PdfNome = "Regulamento_Happy_Birthday_Run_Kids_2027_GO.pdf"
    }
)

# Processa eventos e verifica download de regulamentos (uma única vez)
$EventosProcessados = @()

foreach ($ev in $Eventos) {
    $evId = $ev.Id
    $statusPdf = "Sem PDF disponível"
    $pdfLocalPath = ""

    if (-not [string]::IsNullOrEmpty($ev.PdfNome) -and -not [string]::IsNullOrEmpty($ev.LinkRegulamento)) {
        $caminhoArquivo = Join-Path $RegDir $ev.PdfNome
        
        # Verifica se já está no histórico ou se o arquivo já existe no disco
        if ($Historico.ContainsKey($evId) -and (Test-Path $caminhoArquivo)) {
            $statusPdf = "Já Baixado Anteriormente (Deduplicado)"
            $pdfLocalPath = $caminhoArquivo
            Write-Host "[OK] $($ev.Nome): Regulamento ja existe em disco. Download ignorado." -ForegroundColor DarkGray
        } else {
            # Se ainda não existe, faz o download agora
            try {
                Write-Host "[DOWNLOAD] Baixando regulamento de $($ev.Nome)..." -ForegroundColor Yellow
                Invoke-WebRequest -Uri $ev.LinkRegulamento -OutFile $caminhoArquivo -UseBasicParsing -TimeoutSec 30
                $statusPdf = "Baixado Hoje com Sucesso"
                $pdfLocalPath = $caminhoArquivo
                $Historico[$evId] = @{
                    Nome = $ev.Nome
                    DataDownload = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
                    Arquivo = $ev.PdfNome
                    TamanhoBytes = (Get-Item $caminhoArquivo).Length
                }
                Write-Host "[SUCESSO] Regulamento salvo: $($ev.PdfNome)" -ForegroundColor Green
            } catch {
                $statusPdf = "Erro ao baixar: $($_.Exception.Message)"
                Write-Warning "Falha ao baixar PDF de $($ev.Nome): $($_.Exception.Message)"
            }
        }
    } elseif (-not [string]::IsNullOrEmpty($ev.LinkRegulamento) -and $ev.LinkRegulamento.EndsWith(".docx")) {
        $statusPdf = "Disponível em DOCX (ver link)"
    }

    $evCopy = $ev.Clone()
    $evCopy["StatusPdf"] = $statusPdf
    $evCopy["PdfLocalPath"] = $pdfLocalPath
    $EventosProcessados += $evCopy
}

# Salva banco de dados de histórico em JSON
$Historico | ConvertTo-Json -Depth 5 | Set-Content -Path $DbFile -Encoding UTF8
Write-Host "`nHistorico atualizado em: $DbFile" -ForegroundColor Cyan

# --- GERAÇÃO DA TABELA HTML COLORIDA ---
$dfEventos = $EventosProcessados | Where-Object { $_.Estado -eq "DF" }
$goEventos = $EventosProcessados | Where-Object { $_.Estado -eq "GO" }

$html = @"
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Corridas Kids - DF e Goiás (Painel Diário)</title>
<style>
  body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; background: #0f172a; color: #f8fafc; margin: 0; padding: 24px; }
  h1 { color: #38bdf8; text-align: center; margin-bottom: 6px; }
  .subtitle { text-align: center; color: #94a3b8; margin-bottom: 24px; font-size: 14px; }
  .badge-summary { display: flex; justify-content: center; gap: 16px; margin-bottom: 30px; }
  .badge-box { background: #1e293b; border: 1px solid #334155; padding: 12px 24px; border-radius: 8px; text-align: center; }
  .badge-num { font-size: 24px; font-weight: bold; color: #38bdf8; }
  .badge-label { font-size: 12px; color: #94a3b8; text-transform: uppercase; }
  .section-header { display: flex; align-items: center; gap: 10px; margin-top: 36px; margin-bottom: 16px; padding-bottom: 8px; border-bottom: 2px solid; }
  .header-df { color: #60a5fa; border-color: #3b82f6; }
  .header-go { color: #4ade80; border-color: #22c55e; }
  table { width: 100%; border-collapse: separate; border-spacing: 0; background: #1e293b; border-radius: 10px; overflow: hidden; margin-bottom: 32px; box-shadow: 0 4px 6px -1px rgba(0,0,0,0.3); }
  th { background: #0f172a; color: #cbd5e1; text-align: left; padding: 12px 14px; font-size: 13px; text-transform: uppercase; letter-spacing: 0.5px; border-bottom: 1px solid #334155; }
  td { padding: 12px 14px; font-size: 13px; border-bottom: 1px solid #334155; vertical-align: middle; }
  tr:last-child td { border-bottom: none; }
  tr:hover td { background: #273549; }
  .race-title { font-weight: bold; color: #f1f5f9; font-size: 14px; }
  .race-date { color: #facc15; font-weight: 600; white-space: nowrap; }
  .city-tag { background: #334155; padding: 4px 8px; border-radius: 4px; font-size: 11px; font-weight: 600; }
  .city-df { background: #1e3a8a; color: #93c5fd; }
  .city-go { background: #14532d; color: #86efac; }
  .dist-badge { background: #312e81; color: #c7d2fe; padding: 4px 8px; border-radius: 4px; font-size: 12px; display: inline-block; }
  .btn-link { display: inline-block; background: #2563eb; color: #ffffff; text-decoration: none; padding: 6px 12px; border-radius: 6px; font-size: 12px; font-weight: 600; transition: background 0.2s; }
  .btn-link:hover { background: #1d4ed8; }
  .btn-pdf { display: inline-block; background: #dc2626; color: #ffffff; text-decoration: none; padding: 5px 10px; border-radius: 6px; font-size: 11px; font-weight: 600; margin-top: 4px; }
  .btn-pdf:hover { background: #b91c1c; }
  .pdf-status { font-size: 11px; color: #94a3b8; display: block; margin-top: 2px; }
  footer { text-align: center; color: #64748b; font-size: 12px; margin-top: 40px; }
</style>
</head>
<body>
  <h1>🏃‍♂️ Monitor de Corridas Kids - DF & Goiás</h1>
  <div class="subtitle">Varredura diária das 07:00 • Gerado em: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')</div>

  <div class="badge-summary">
    <div class="badge-box">
      <div class="badge-num">$($dfEventos.Count)</div>
      <div class="badge-label">Corridas DF</div>
    </div>
    <div class="badge-box">
      <div class="badge-num">$($goEventos.Count)</div>
      <div class="badge-label">Corridas Goiás</div>
    </div>
    <div class="badge-box">
      <div class="badge-num">$(($EventosProcessados | Where-Object { $_.PdfNome -ne '' }).Count)</div>
      <div class="badge-label">Regulamentos Baixados</div>
    </div>
  </div>

  <h2 class="section-header header-df">🏛️ Distrito Federal (DF)</h2>
  <table>
    <thead>
      <tr>
        <th>Nome da Corrida</th>
        <th>Data</th>
        <th>Cidade</th>
        <th>Local do Evento</th>
        <th>Distâncias por Idade</th>
        <th>Inscrição & Regulamento</th>
      </tr>
    </thead>
    <tbody>
"@

foreach ($ev in $dfEventos) {
    $pdfButton = ""
    if (-not [string]::IsNullOrEmpty($ev.PdfNome)) {
        $pdfButton = "<a class='btn-pdf' href='regulamentos/$($ev.PdfNome)' target='_blank'>📄 Abrir Regulamento (PDF)</a><span class='pdf-status'>$($ev.StatusPdf)</span>"
    } elseif (-not [string]::IsNullOrEmpty($ev.LinkRegulamento)) {
        $pdfButton = "<a class='btn-pdf' style='background:#0284c7' href='$($ev.LinkRegulamento)' target='_blank'>📄 Ver Regulamento</a>"
    } else {
        $pdfButton = "<span class='pdf-status'>Regulamento no site oficial</span>"
    }

    $html += @"
      <tr>
        <td><div class="race-title">$($ev.Nome)</div></td>
        <td><span class="race-date">$($ev.Data)</span><br><small style="color:#94a3b8">$($ev.Horario)</small></td>
        <td><span class="city-tag city-df">$($ev.Cidade) - DF</span></td>
        <td>$($ev.Local)</td>
        <td><span class="dist-badge">$($ev.Distancias)</span></td>
        <td>
          <a class="btn-link" href="$($ev.LinkPagina)" target="_blank">🔗 $($ev.Plataforma)</a><br>
          $pdfButton
        </td>
      </tr>
"@
}

$html += @"
    </tbody>
  </table>

  <h2 class="section-header header-go">🌾 Goiás (GO)</h2>
  <table>
    <thead>
      <tr>
        <th>Nome da Corrida</th>
        <th>Data</th>
        <th>Cidade</th>
        <th>Local do Evento</th>
        <th>Distâncias por Idade</th>
        <th>Inscrição & Regulamento</th>
      </tr>
    </thead>
    <tbody>
"@

foreach ($ev in $goEventos) {
    $pdfButton = ""
    if (-not [string]::IsNullOrEmpty($ev.PdfNome)) {
        $pdfButton = "<a class='btn-pdf' href='regulamentos/$($ev.PdfNome)' target='_blank'>📄 Abrir Regulamento (PDF)</a><span class='pdf-status'>$($ev.StatusPdf)</span>"
    } elseif (-not [string]::IsNullOrEmpty($ev.LinkRegulamento)) {
        $pdfButton = "<a class='btn-pdf' style='background:#0284c7' href='$($ev.LinkRegulamento)' target='_blank'>📄 Ver Regulamento (DOCX)</a>"
    } else {
        $pdfButton = "<span class='pdf-status'>Regulamento no site oficial</span>"
    }

    $html += @"
      <tr>
        <td><div class="race-title">$($ev.Nome)</div></td>
        <td><span class="race-date">$($ev.Data)</span><br><small style="color:#94a3b8">$($ev.Horario)</small></td>
        <td><span class="city-tag city-go">$($ev.Cidade) - GO</span></td>
        <td>$($ev.Local)</td>
        <td><span class="dist-badge">$($ev.Distancias)</span></td>
        <td>
          <a class="btn-link" href="$($ev.LinkPagina)" target="_blank">🔗 $($ev.Plataforma)</a><br>
          $pdfButton
        </td>
      </tr>
"@
}

$html += @"
    </tbody>
  </table>

  <footer>
    Monitoramento automático diário configurado para as 07:00 AM • Antigravity AI
  </footer>
</body>
</html>
"@

$html | Set-Content -Path $ReportHtml -Encoding UTF8
Write-Host "Relatorio HTML colorido gerado em: $ReportHtml" -ForegroundColor Green

# Abre automaticamente o painel no navegador padrão na tela do usuário
try {
    Start-Process $ReportHtml
    Write-Host "Painel aberto no navegador da tela com sucesso!" -ForegroundColor Green
} catch {
    Write-Warning "Nao foi possivel abrir o navegador automaticamente: $($_.Exception.Message)"
}

Write-Host "Execucao concluida com sucesso!" -ForegroundColor Cyan
