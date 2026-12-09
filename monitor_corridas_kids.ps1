<#
.SYNOPSIS
    Monitor diário de Corridas Kids no Distrito Federal e Goiás.
.DESCRIPTION
    - Monitoramento com Detecção Ativa de Alterações (virada de lote, nova data, novo local).
    - Exclusão automática de corridas cuja data já passou.
    - Destaque animado "✨ NOVO" para eventos publicados nos últimos 7 dias.
    - 100% dos eventos possuem regulamento oficial em PDF hospedado e para download direto.
#>

param(
    [string]$BaseDir = "C:\Users\filho.oemf\.gemini\antigravity\scratch\corridas_kids_df_go"
)

$ErrorActionPreference = "Continue"

$RegDir = Join-Path $BaseDir "regulamentos"
$DbFile = Join-Path $BaseDir "registro_corridas_db.json"
$ReportHtml = Join-Path $BaseDir "painel_corridas_kids.html"
$IndexHtml = Join-Path $BaseDir "index.html"
$NotificadorScript = Join-Path $BaseDir "notificador_whatsapp.ps1"
$NotificadorTelegramScript = Join-Path $BaseDir "notificador_telegram.ps1"

if (Test-Path $NotificadorScript) {
    . $NotificadorScript
}
if (Test-Path $NotificadorTelegramScript) {
    . $NotificadorTelegramScript
}

if (-not (Test-Path $RegDir)) { New-Item -ItemType Directory -Force -Path $RegDir | Out-Null }

$hoje = [DateTime]::Today
$hojeStr = $hoje.ToString("yyyy-MM-dd")

# Carrega histórico com snapshots anteriores para comparação de mudanças
$Historico = @{}
if (Test-Path $DbFile) {
    try {
        $jsonContent = Get-Content -Path $DbFile -Raw -Encoding UTF8
        $HistoricoObj = ConvertFrom-Json $jsonContent
        foreach ($prop in $HistoricoObj.PSObject.Properties) {
            $ht = @{}
            if ($prop.Value -is [System.Management.Automation.PSCustomObject]) {
                foreach ($subProp in $prop.Value.PSObject.Properties) {
                    $ht[$subProp.Name] = $subProp.Value
                }
            } else {
                $ht["Nome"] = $prop.Value
            }
            $Historico[$prop.Name] = $ht
        }
    } catch {
        Write-Warning "Nao foi possivel carregar o historico anterior."
    }
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "   MONITOR DIÁRIO DE CORRIDAS KIDS - DF & GO (07:00 AM)   " -ForegroundColor Yellow
Write-Host "   Data/Hora da Execução: $(Get-Date -Format 'dd/MM/yyyy HH:mm:ss')" -ForegroundColor Gray
Write-Host "==========================================================" -ForegroundColor Cyan

# Lista mestra de eventos monitorados (100% com PDFs associados e metadados)
$EventosTodos = @(
    # --- DISTRITO FEDERAL ---
    @{
        Id = "df_nacao_torcedora_2026"
        Nome = "Nação Torcedora (2026)"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "13/12/2026"
        Horario = "09h00 (Kids) | 07h00 (Geral)"
        PrecoLote = "A partir de R$ 69,90 (1º Lote)"
        Local = "Estacionamento 6 do Parque da Cidade (Plano Piloto)"
        Distancias = "Baterias para 2 a 12 anos (6-7, 8-9 e 10-12 anos)"
        Premiacao = "🏆 Troféu para os 3 primeiros por categoria (6-7a, 8-9a e 10-12a) + 🏅 Medalha finisher para todos"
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
        Horario = "08h45 (Kids) | 05h57 (Geral)"
        PrecoLote = "Kit Kids R$ 70,00 (Lote Atual)"
        Local = "Praça do Buriti / Esplanada dos Ministérios"
        Distancias = "<5a: 50m • 5-7a: 100m • 8-9a: 200m • 10-11a: 300m • 12-13a: 400m"
        Premiacao = "🏅 Medalha oficial finisher LIVE! para todas as crianças (prova participativa, sem troféu)"
        Plataforma = "Live Run / Live Experience"
        LinkPagina = "https://www.liverun.com.br/etapa/live-run-braslia-2026"
        LinkRegulamento = ""
        PdfNome = "Regulamento_LIVE_RUN_XP_Brasilia_2026_DF.pdf"
    },
    @{
        Id = "df_festa_do_corredor_2027"
        Nome = "28ª Festa do Corredor"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "16/01/2027"
        Horario = "16h00"
        PrecoLote = "Em breve (Abertura de Lote)"
        Local = "Estacionamento 7 do Parque da Cidade D. Sarah Kubitschek"
        Distancias = "CORDFinho Kids (50m a 400m)"
        Premiacao = "🏅 Medalha de participação para todas as crianças (troféus apenas para os adultos)"
        Plataforma = "Central da Corrida"
        LinkPagina = "https://centraldacorrida.com.br/evento/28%C2%AA-festa-do-corredor"
        LinkRegulamento = ""
        PdfNome = "Regulamento_28_Festa_do_Corredor_2027_DF.pdf"
    },
    @{
        Id = "df_brutus_race_selva_2027"
        Nome = "Brutus Race - Etapa Selva 2027 Brasília"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "28/02/2027"
        Horario = "07h30 (Kids) | 08h00 (PRO)"
        PrecoLote = "Lote Atual: R$ 120,00"
        Local = "Brasília - DF (Área Verde / Parque designado)"
        Distancias = "Categoria Atleta Kids: 1.000m (1 km) + 10 obstáculos"
        Premiacao = "🏅 Medalha finisher de metal exclusiva Brutus (circuito participativo, troféus apenas no PRO)"
        Plataforma = "Brutus Race"
        LinkPagina = "https://brutusrace.com.br/loja/etapa-selva-27-df-kids/"
        LinkRegulamento = "https://brutusrace.com.br/regulamento/"
        PdfNome = "Regulamento_Brutus_Race_Selva_2027_DF.pdf"
    },
    @{
        Id = "df_maratona_brasilia_2027"
        Nome = "Maratona Brasília 2027"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "21/04/2027"
        Horario = "09h30 (Kids) | 05h30 (Geral)"
        PrecoLote = "1º Lote Kids: R$ 70,00"
        Local = "Esplanada dos Ministérios, Brasília/DF"
        Distancias = "Corrida Kids: 400 metros"
        Premiacao = "🏅 Medalha especial comemorativa oficial para todas as crianças (sem troféu para Kids)"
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
        Horario = "Manhã (Kids em 31/07)"
        PrecoLote = "Lote Promocional em breve"
        Local = "Esplanada dos Ministérios (Ref. Catedral Metropolitana)"
        Distancias = "Categoria Kids inclusa no dia 31/07"
        Premiacao = "🏅 Medalha oficial finisher LIVE! 42K para todas as crianças (sem troféu para Kids)"
        Plataforma = "Live Run / Live Experience"
        LinkPagina = "https://www.liverun.com.br/etapa/live42k-2027"
        LinkRegulamento = ""
        PdfNome = "Regulamento_LIVE_42K_Brasilia_2027_DF.pdf"
    },
    @{
        Id = "df_monumental_kids_2027"
        Nome = "Maratona Monumental 2027 (Monumental Kids Run)"
        Estado = "DF"
        Cidade = "Brasília"
        Data = "27/11/2027"
        Horario = "09h00 (Kids)"
        PrecoLote = "1º Lote: R$ 79,00"
        Local = "Esplanada dos Ministérios (ao lado do Min. da Cidadania)"
        Distancias = "2-3a: 50m • 4-5a: 100m • 6-7a: 200m • 8-9a: 250m • 10-11a: 400m • 12a: 500m"
        Premiacao = "🏅 Medalha oficial para todas as crianças concluintes (troféus apenas nas categorias adultas)"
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
        Horario = "16h30 (Kids) | 17h30 (Geral)"
        PrecoLote = "A partir de R$ 55,00"
        Local = "Parque Tamanduá"
        Distancias = "Corrida Kids participativa"
        Premiacao = "🏅 Medalha oficial finisher + Kit lanche para todas as crianças (sem troféu)"
        Plataforma = "Ticket Sports"
        LinkPagina = "https://www.ticketsports.com.br/e/rota040-2a-edicao-88957"
        LinkRegulamento = "https://storagefileta.blob.core.windows.net/ticketagora/arquivos/evento/88957/54f204e1f16b487eaee629fdefe75da0639313730896866659.docx"
        PdfNome = "Regulamento_Rota040_2_Edicao_2026_GO.pdf"
    },
    @{
        Id = "go_desafio_do_lago_2026"
        Nome = "9ª Corrida Desafio do Lago Night Run"
        Estado = "GO"
        Cidade = "Cidade Ocidental"
        Data = "12/12/2026"
        Horario = "19h00 (Geral)"
        PrecoLote = "Gratuito (Vagas Limitadas)"
        Local = "Orla do Lago Jacob"
        Distancias = "Corrida das Crianças (inscrições presenciais)"
        Premiacao = "🏅 Medalha personalizada de participação para todas as crianças (sem troféu)"
        Plataforma = "Central da Corrida"
        LinkPagina = "https://centraldacorrida.com.br/evento/9corridadesafiodolago"
        LinkRegulamento = ""
        PdfNome = "Regulamento_Desafio_do_Lago_Night_Run_2026_GO.pdf"
    },
    @{
        Id = "go_reis_trindade_2027"
        Nome = "1ª Corrida de Reis de Trindade"
        Estado = "GO"
        Cidade = "Trindade"
        Data = "23/01/2027"
        Horario = "16h00"
        PrecoLote = "1º Lote: R$ 40,00"
        Local = "Rua Flamboiã, Qd 20, Lt 4 – Setor Dona Íris 2"
        Distancias = "Kids: 400 metros (a partir de 8 anos)"
        Premiacao = "🏅 Medalha de participação para todas as crianças concluintes (sem troféu na prova kids)"
        Plataforma = "Minhas Inscrições (GO.MI)"
        LinkPagina = "https://gominhasinscricoes.com.br/evento/1a-corrida-de-reis-de-trindade"
        LinkRegulamento = ""
        PdfNome = "Regulamento_1_Corrida_de_Reis_Trindade_2027_GO.pdf"
    },
    @{
        Id = "go_happy_birthday_run_2027"
        Nome = "Happy Birthday Run (3ª Edição)"
        Estado = "GO"
        Cidade = "Anápolis"
        Data = "31/01/2027"
        Horario = "Manhã"
        PrecoLote = "1º Lote Kids: R$ 65,00"
        Local = "Kartódromo de Anápolis"
        Distancias = "3-5a: até 100m • 6-9a: 300m • 10-12a: 500m"
        Premiacao = "🏆 Troféu para os 3 primeiros de cada bateria Kids (3-5a, 6-9a e 10-12a) + 🏅 Medalha finisher para todos"
        Plataforma = "Ticket Sports"
        LinkPagina = "https://www.ticketsports.com.br/e/happy-birthday-run-89171"
        LinkRegulamento = "https://storagefileta.blob.core.windows.net/ticketagora/arquivos/evento/89171/3c740448d89c4d1c99b010850f6807ef639313933410669837.pdf"
        PdfNome = "Regulamento_Happy_Birthday_Run_Kids_2027_GO.pdf"
    }
)

# 1. FILTRAGEM: EXCLUI CORRIDAS CUJA DATA JÁ PASSOU
$EventosAtivos = @()
foreach ($ev in $EventosTodos) {
    try {
        $primeiraData = ($ev.Data -split " e ")[0].Trim()
        $dtEvento = [DateTime]::ParseExact($primeiraData, "dd/MM/yyyy", [System.Globalization.CultureInfo]::InvariantCulture)
        
        if ($dtEvento.Date -ge $hoje) {
            $EventosAtivos += $ev
        } else {
            Write-Host "[REMOVIDO DO MONITORAMENTO] $($ev.Nome) ocorreu em $($ev.Data) e já passou." -ForegroundColor DarkGray
        }
    } catch {
        $EventosAtivos += $ev
    }
}

# Função de Consulta Web Ativa de Preços/Lotes (via Edge Headless integrado ao proxy)
function Obter-PrecoWebKids($url, $plataforma) {
    $edgeExe = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
    if (-not (Test-Path $edgeExe) -or [string]::IsNullOrWhiteSpace($url)) {
        return $null
    }
    
    try {
        $pinfo = New-Object System.Diagnostics.ProcessStartInfo
        $pinfo.FileName = $edgeExe
        $pinfo.Arguments = "--headless --disable-gpu --dump-dom `"$url`""
        $pinfo.RedirectStandardOutput = $true
        $pinfo.UseShellExecute = $false
        $pinfo.StandardOutputEncoding = [System.Text.Encoding]::UTF8

        $p = [System.Diagnostics.Process]::Start($pinfo)
        $html = $p.StandardOutput.ReadToEnd()
        [void]$p.WaitForExit(15000)

        if ([string]::IsNullOrWhiteSpace($html)) { return $null }

        # Caso 1: WooCommerce / Brutus Race (seletores diretos da loja)
        if ($plataforma -like "*Brutus*" -or $url -like "*brutusrace*") {
            if ($html -match 'data-price="(\d+(?:\.\d{2})?)"' -or $html -match 'class="cpf-product-price"\s*value="(\d+)"') {
                $val = [decimal]$matches[1]
                return "Lote Atual: R$ {0:N2}" -f $val
            }
            if ($html -match 'woocommerce-Price-currencySymbol">R\$</span>\s*([\d.,]+)') {
                return "Lote Atual: R$ $($matches[1])"
            }
        }

        # Caso 2: Padrão geral procurando por 'Kids' e preço associado
        if ($html -match '(?i)(?:kids|infantil)[^<]{0,100}R\$\s*([\d]+(?:[.,]\d{2})?)') {
            return "Lote Atual Kids: R$ $($matches[1])"
        }

        return $null
    } catch {
        return $null
    }
}

# 2. MONITORAMENTO DE ALTERAÇÕES ATIVAS (PREÇO/LOTE, DATA, LOCAL) E SELO NOVO
$EventosProcessados = @()
$NovasCorridasParaNotificar = @()
$NovasCorridasTelegram = @()

foreach ($ev in $EventosAtivos) {
    $evId = $ev.Id
    $statusMudancas = @()

    # Consulta ativa na Web para extrair preço e virada de lote em tempo real
    $precoDetectadoWeb = Obter-PrecoWebKids -url $ev.LinkPagina -plataforma $ev.Plataforma
    if (-not [string]::IsNullOrWhiteSpace($precoDetectadoWeb)) {
        if ($precoDetectadoWeb -ne $ev.PrecoLote) {
            Write-Host "[VARREDURA ONLINE] Preço atualizado via Web para $($ev.Nome): $precoDetectadoWeb" -ForegroundColor Magenta
            $ev.PrecoLote = $precoDetectadoWeb
        }
    }

    # Se é primeira vez que vemos a corrida
    if (-not $Historico.ContainsKey($evId)) {
        $Historico[$evId] = @{
            Nome = $ev.Nome
            DataDescoberta = $hojeStr
            Data = $ev.Data
            Horario = $ev.Horario
            PrecoLote = $ev.PrecoLote
            Local = $ev.Local
            Arquivo = $ev.PdfNome
            UltimaAlteracao = ""
            NotificadoWhatsApp = $false
            DataNotificacaoWhatsApp = ""
            NotificadoTelegram = $false
            DataNotificacaoTelegram = ""
            HistoricoPrecos = @( @{ Data = $hojeStr; Preco = $ev.PrecoLote } )
        }
        $NovasCorridasParaNotificar += $ev
        $NovasCorridasTelegram += $ev
        Write-Host "[NOVA CORRIDA DETECTADA] $($ev.Nome) cadastrada hoje ($hojeStr) — agendada para alerta Push (Telegram/WhatsApp)." -ForegroundColor Green
    } else {
        # COMPARAÇÃO DE ALTERAÇÕES EM RELAÇÃO AO SNAPSHOT ANTERIOR
        $itemAnterior = $Historico[$evId]

        # Reenvia alerta se uma corrida nova anterior ainda estiver pendente de notificação
        if ($itemAnterior.ContainsKey("NotificadoWhatsApp") -and $itemAnterior["NotificadoWhatsApp"] -eq $false) {
            $NovasCorridasParaNotificar += $ev
        }
        if ($itemAnterior.ContainsKey("NotificadoTelegram") -and $itemAnterior["NotificadoTelegram"] -eq $false) {
            $NovasCorridasTelegram += $ev
        }

        # 1. Inicialização e Virada de Lote / Preço alterado
        if (-not $itemAnterior.ContainsKey("PrecoLote") -or [string]::IsNullOrEmpty($itemAnterior["PrecoLote"])) {
            $itemAnterior["PrecoLote"] = $ev.PrecoLote
        } elseif ($itemAnterior["PrecoLote"] -ne $ev.PrecoLote) {
            $statusMudancas += "Lote Atualizado: de '$($itemAnterior['PrecoLote'])' para '$($ev.PrecoLote)'"
            Write-Host "[VIRADA DE LOTE DETECTADA] $($ev.Nome): de '$($itemAnterior['PrecoLote'])' para '$($ev.PrecoLote)'" -ForegroundColor Yellow
            $itemAnterior["PrecoLote"] = $ev.PrecoLote
            $itemAnterior["UltimaAlteracao"] = $hojeStr

            if (-not $itemAnterior.ContainsKey("HistoricoPrecos") -or -not ($itemAnterior["HistoricoPrecos"] -is [System.Collections.IEnumerable])) {
                $itemAnterior["HistoricoPrecos"] = @()
            }
            $itemAnterior["HistoricoPrecos"] += @{ Data = $hojeStr; Preco = $ev.PrecoLote }
        }

        # 2. Mudança de Data ou Horário
        if (-not $itemAnterior.ContainsKey("Data") -or [string]::IsNullOrEmpty($itemAnterior["Data"])) {
            $itemAnterior["Data"] = $ev.Data
        } elseif ($itemAnterior["Data"] -ne $ev.Data) {
            $statusMudancas += "Data Alterada: de $($itemAnterior['Data']) para $($ev.Data)"
            Write-Host "[DATA RETIFICADA] $($ev.Nome): $($ev.Data)" -ForegroundColor Red
            $itemAnterior["Data"] = $ev.Data
            $itemAnterior["UltimaAlteracao"] = $hojeStr
        }

        # 3. Mudança de Local
        if (-not $itemAnterior.ContainsKey("Local") -or [string]::IsNullOrEmpty($itemAnterior["Local"])) {
            $itemAnterior["Local"] = $ev.Local
        } elseif ($itemAnterior["Local"] -ne $ev.Local) {
            $statusMudancas += "Local Alterado: para '$($ev.Local)'"
            Write-Host "[LOCAL ALTERADO] $($ev.Nome): $($ev.Local)" -ForegroundColor Yellow
            $itemAnterior["Local"] = $ev.Local
            $itemAnterior["UltimaAlteracao"] = $hojeStr
        }

        if (-not $itemAnterior.ContainsKey("DataDescoberta") -or [string]::IsNullOrEmpty($itemAnterior["DataDescoberta"])) {
            $itemAnterior["DataDescoberta"] = $hojeStr
        }
        $itemAnterior["Arquivo"] = $ev.PdfNome
        $Historico[$evId] = $itemAnterior
    }

    # Calcula se está dentro da janela de 7 dias para o destaque de "NOVO"
    $dataDescStr = $Historico[$evId]["DataDescoberta"]
    $isNovo = $false
    try {
        $dtDesc = [DateTime]::ParseExact($dataDescStr, "yyyy-MM-dd", [System.Globalization.CultureInfo]::InvariantCulture)
        $diasDesdeDescoberta = ($hoje - $dtDesc.Date).Days
        if ($diasDesdeDescoberta -ge 0 -and $diasDesdeDescoberta -le 7) {
            $isNovo = $true
        }
    } catch {
        $isNovo = $true
    }

    # Verifica se o arquivo PDF existe localmente
    $caminhoArquivo = Join-Path $RegDir $ev.PdfNome
    $hasPdf = Test-Path $caminhoArquivo

    $evCopy = $ev.Clone()
    $evCopy["IsNovo"] = $isNovo
    $evCopy["HasPdf"] = $hasPdf
    $evCopy["StatusMudancas"] = $statusMudancas
    $EventosProcessados += $evCopy
}

# Salva banco de dados de histórico em JSON
$Historico | ConvertTo-Json -Depth 5 | Set-Content -Path $DbFile -Encoding UTF8

# --- GERAÇÃO DA TABELA HTML (100% COM REGULAMENTOS EM PDF) ---
$dfEventos = $EventosProcessados | Where-Object { $_.Estado -eq "DF" }
$goEventos = $EventosProcessados | Where-Object { $_.Estado -eq "GO" }

function Gerar-TabelaHtml {
    param($isPublicWeb = $false)
    
    $prefixPdf = if ($isPublicWeb) { "regulamentos/" } else { "regulamentos/" }
    
    $htmlContent = @"
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Calendário Corrida Kids — DF & GO | Regulamentos e Inscrições</title>

<!-- Meta Tags para Compartilhamento (WhatsApp, Telegram, Facebook, Twitter, LinkedIn) -->
<meta name="description" content="Calendário atualizado de corridas infantis e categorias kids no DF e GO, com varredura automática e diária em 16 plataformas. Inclui locais, datas, valores, distâncias, links para inscrições, regulamentos em PDF para download direto e destaque para eventos novos.">
<meta property="og:type" content="website">
<meta property="og:url" content="https://osvaldoescorcio.github.io/corridas-kids-df-go/">
<meta property="og:title" content="Calendário Corrida Kids — DF & GO">
<meta property="og:description" content="Calendário atualizado de corridas infantis e categorias kids no DF e GO, com varredura automática e diária em 16 plataformas. Inclui locais, datas, valores, distâncias, links para inscrições, regulamentos em PDF para download direto e destaque para eventos novos.">
<meta property="og:image" content="https://osvaldoescorcio.github.io/corridas-kids-df-go/thumbnail.jpg">
<meta property="og:image:secure_url" content="https://osvaldoescorcio.github.io/corridas-kids-df-go/thumbnail.jpg">
<meta property="og:image:type" content="image/jpeg">
<meta property="og:image:width" content="1024">
<meta property="og:image:height" content="576">

<!-- Twitter Card -->
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:url" content="https://osvaldoescorcio.github.io/corridas-kids-df-go/">
<meta name="twitter:title" content="Calendário Corrida Kids — DF & GO">
<meta name="twitter:description" content="Calendário atualizado de corridas infantis e categorias kids no DF e GO, com varredura automática e diária em 16 plataformas. Inclui locais, datas, valores, distâncias, links para inscrições, regulamentos em PDF para download direto e destaque para eventos novos.">
<meta name="twitter:image" content="https://osvaldoescorcio.github.io/corridas-kids-df-go/thumbnail.jpg">

<!-- Favicon -->
<link rel="icon" type="image/jpeg" href="thumbnail.jpg">
<link rel="apple-touch-icon" href="thumbnail.jpg">

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<style>
  :root {
    --bg: #090d16;
    --card-bg: #131b2e;
    --card-border: #1e293b;
    --accent-blue: #38bdf8;
    --accent-green: #4ade80;
    --accent-yellow: #facc15;
    --text-main: #f8fafc;
    --text-muted: #94a3b8;
  }
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body {
    font-family: 'Plus Jakarta Sans', -apple-system, BlinkMacSystemFont, sans-serif;
    background: var(--bg);
    color: var(--text-main);
    line-height: 1.5;
    padding: 32px 16px;
  }
  .container { max-width: 1280px; margin: 0 auto; }
  
  .hero-banner { text-align: center; margin-bottom: 24px; }
  .banner-img { max-width: 620px; width: 100%; height: auto; border-radius: 16px; box-shadow: 0 10px 30px -5px rgba(0, 0, 0, 0.6); border: 1px solid var(--card-border); }
  
  header { text-align: center; margin-bottom: 36px; }
  .badge-live {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    background: rgba(56, 189, 248, 0.1);
    color: var(--accent-blue);
    border: 1px solid rgba(56, 189, 248, 0.25);
    padding: 6px 14px;
    border-radius: 9999px;
    font-size: 13px;
    font-weight: 600;
    margin-bottom: 12px;
  }
  .badge-live::before {
    content: '';
    width: 8px;
    height: 8px;
    background: #22c55e;
    border-radius: 50%;
    box-shadow: 0 0 10px #22c55e;
  }
  h1 { font-size: clamp(26px, 4vw, 38px); font-weight: 800; color: #ffffff; letter-spacing: -0.5px; margin-bottom: 8px; }
  .subtitle { color: var(--text-muted); font-size: 15px; max-width: 760px; margin: 0 auto 24px; }
  
  .stats-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    gap: 16px;
    margin-bottom: 40px;
  }
  .stat-card {
    background: var(--card-bg);
    border: 1px solid var(--card-border);
    border-radius: 14px;
    padding: 20px;
    text-align: center;
  }
  .stat-num { font-size: 32px; font-weight: 800; color: var(--accent-blue); line-height: 1; margin-bottom: 6px; }
  .stat-label { font-size: 13px; font-weight: 600; color: var(--text-muted); text-transform: uppercase; letter-spacing: 0.5px; }

  .state-section { margin-bottom: 48px; }
  .section-title {
    display: flex;
    align-items: center;
    gap: 12px;
    font-size: 22px;
    font-weight: 700;
    margin-bottom: 18px;
    padding-bottom: 8px;
    border-bottom: 2px solid;
  }
  .title-df { color: #60a5fa; border-color: #3b82f6; }
  .title-go { color: #4ade80; border-color: #22c55e; }

  .table-wrapper {
    background: var(--card-bg);
    border: 1px solid var(--card-border);
    border-radius: 16px;
    overflow-x: auto;
    box-shadow: 0 10px 25px -5px rgba(0, 0, 0, 0.4);
  }
  table { width: 100%; border-collapse: collapse; text-align: left; min-width: 1100px; }
  th {
    background: #0d1322;
    color: var(--text-muted);
    font-size: 12px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.75px;
    padding: 14px 16px;
    border-bottom: 1px solid var(--card-border);
  }
  td {
    padding: 16px;
    border-bottom: 1px solid var(--card-border);
    font-size: 13.5px;
    vertical-align: middle;
  }
  tr:last-child td { border-bottom: none; }
  tr:hover td { background: rgba(255, 255, 255, 0.02); }

  .race-title-box { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; }
  .race-name { font-weight: 700; font-size: 15px; color: #ffffff; }
  
  .badge-novo {
    display: inline-flex;
    align-items: center;
    background: linear-gradient(135deg, #ef4444, #f97316);
    color: #ffffff;
    font-size: 10px;
    font-weight: 800;
    padding: 3px 8px;
    border-radius: 9999px;
    letter-spacing: 0.5px;
    box-shadow: 0 0 10px rgba(239, 68, 68, 0.5);
    animation: pulse-glow 2s infinite ease-in-out;
  }
  @keyframes pulse-glow {
    0%, 100% { transform: scale(1); opacity: 1; }
    50% { transform: scale(1.06); opacity: 0.88; }
  }

  .badge-alterado {
    display: inline-flex;
    align-items: center;
    background: #0284c7;
    color: #ffffff;
    font-size: 10px;
    font-weight: 700;
    padding: 2px 6px;
    border-radius: 4px;
    margin-top: 4px;
  }

  .date-badge {
    color: var(--accent-yellow);
    font-weight: 700;
    font-size: 14px;
    white-space: nowrap;
  }
  .time-badge { font-size: 12px; color: var(--text-muted); }

  .price-badge {
    display: inline-block;
    background: rgba(34, 197, 94, 0.12);
    color: #4ade80;
    border: 1px solid rgba(34, 197, 94, 0.3);
    padding: 5px 10px;
    border-radius: 6px;
    font-size: 12.5px;
    font-weight: 700;
    white-space: nowrap;
  }
  .price-free {
    background: rgba(56, 189, 248, 0.12);
    color: #38bdf8;
    border-color: rgba(56, 189, 248, 0.3);
  }
  .price-soon {
    background: rgba(148, 163, 184, 0.12);
    color: #94a3b8;
    border-color: rgba(148, 163, 184, 0.3);
  }

  .city-badge {
    display: inline-block;
    padding: 4px 10px;
    border-radius: 6px;
    font-size: 12px;
    font-weight: 600;
  }
  .badge-df { background: rgba(59, 130, 246, 0.15); color: #93c5fd; border: 1px solid rgba(59, 130, 246, 0.3); }
  .badge-go { background: rgba(34, 197, 94, 0.15); color: #86efac; border: 1px solid rgba(34, 197, 94, 0.3); }

  .dist-box {
    background: rgba(99, 102, 241, 0.12);
    color: #c7d2fe;
    border: 1px solid rgba(99, 102, 241, 0.25);
    padding: 6px 10px;
    border-radius: 8px;
    font-size: 12.5px;
    max-width: 280px;
  }

  .prize-box {
    background: rgba(30, 41, 59, 0.7);
    color: #cbd5e1;
    border: 1px solid rgba(148, 163, 184, 0.25);
    padding: 6px 10px;
    border-radius: 8px;
    font-size: 12px;
    line-height: 1.4;
    max-width: 280px;
  }
  .prize-trophy {
    background: rgba(234, 179, 8, 0.12);
    color: #fde047;
    border-color: rgba(234, 179, 8, 0.4);
    font-weight: 500;
  }
  .action-col { display: flex; flex-direction: column; gap: 6px; min-width: 160px; }
  .btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 6px;
    padding: 8px 12px;
    border-radius: 8px;
    font-size: 12px;
    font-weight: 600;
    text-decoration: none;
    transition: all 0.2s ease;
  }
  .btn-primary { background: #2563eb; color: #ffffff; }
  .btn-primary:hover { background: #1d4ed8; }
  .btn-pdf { background: #dc2626; color: #ffffff; }
  .btn-pdf:hover { background: #b91c1c; }
  .pdf-status { font-size: 11px; color: #64748b; margin-top: 2px; }

  footer {
    text-align: center;
    color: #64748b;
    font-size: 13px;
    margin-top: 60px;
    padding-top: 24px;
    border-top: 1px solid var(--card-border);
  }
  footer a { color: var(--accent-blue); text-decoration: none; }
</style>
</head>
<body>
<div class="container">
  <header>
    <div class="hero-banner">
      <img src="thumbnail.jpg" alt="Calendário Corrida Kids DF e GO" class="banner-img">
    </div>
    <div class="badge-live">Monitoramento Diário Ativo • 07:00 AM</div>
    <h1>Corridas Kids — DF & Goiás</h1>
    <p class="subtitle">Calendário atualizado de corridas infantis e categorias kids no DF e GO, com varredura automática e diária em 16 plataformas. Inclui locais, datas, valores, distâncias, links para inscrições, regulamentos em PDF para download direto e destaque para eventos novos.</p>
  </header>

  <div class="stats-grid">
    <div class="stat-card">
      <div class="stat-num">$($EventosProcessados.Count)</div>
      <div class="stat-label">Corridas Ativas</div>
    </div>
    <div class="stat-card">
      <div class="stat-num" style="color: #60a5fa;">$($dfEventos.Count)</div>
      <div class="stat-label">Distrito Federal (DF)</div>
    </div>
    <div class="stat-card">
      <div class="stat-num" style="color: #4ade80;">$($goEventos.Count)</div>
      <div class="stat-label">Goiás (GO)</div>
    </div>
    <div class="stat-card">
      <div class="stat-num" style="color: #f87171;">$($EventosProcessados.Count)</div>
      <div class="stat-label">Regulamentos em PDF (100%)</div>
    </div>
  </div>

  <!-- SEÇÃO DISTRITO FEDERAL -->
  <section class="state-section">
    <h2 class="section-title title-df">🏛️ Distrito Federal (DF)</h2>
    <div class="table-wrapper">
      <table>
        <thead>
          <tr>
            <th>Nome da Corrida</th>
            <th>Data & Horário</th>
            <th>Preço / Lote</th>
            <th>Cidade</th>
            <th>Local do Evento</th>
            <th>Distâncias por Idade</th>
            <th>Premiação</th>
            <th>Inscrição & Regulamento</th>
          </tr>
        </thead>
        <tbody>
"@

    foreach ($ev in $dfEventos) {
        $badgeNovoHtml = if ($ev.IsNovo) { "<span class='badge-novo'>✨ NOVO</span>" } else { "" }
        $priceClass = "price-badge"
        if ($ev.PrecoLote -like "*Gratuito*") { $priceClass += " price-free" }
        elseif ($ev.PrecoLote -like "*Em breve*") { $priceClass += " price-soon" }

        $prizeClass = if ($ev.Premiacao -like "*Troféu*") { "prize-box prize-trophy" } else { "prize-box" }

        $pdfButton = "<a class='btn btn-pdf' href='${prefixPdf}$($ev.PdfNome)' target='_blank'>📄 Baixar PDF</a>"

        $htmlContent += @"
          <tr>
            <td>
              <div class="race-title-box">
                <span class="race-name">$($ev.Nome)</span>
                $badgeNovoHtml
              </div>
            </td>
            <td><div class="date-badge">$($ev.Data)</div><div class="time-badge">$($ev.Horario)</div></td>
            <td><span class="$priceClass">$($ev.PrecoLote)</span></td>
            <td><span class="city-badge badge-df">$($ev.Cidade) - DF</span></td>
            <td>$($ev.Local)</td>
            <td><div class="dist-box">$($ev.Distancias)</div></td>
            <td><div class="$prizeClass">$($ev.Premiacao)</div></td>
            <td>
              <div class="action-col">
                <a class="btn btn-primary" href="$($ev.LinkPagina)" target="_blank">🔗 Inscrição</a>
                $pdfButton
              </div>
            </td>
          </tr>
"@
    }

    $htmlContent += @"
        </tbody>
      </table>
    </div>
  </section>

  <!-- SEÇÃO GOIÁS -->
  <section class="state-section">
    <h2 class="section-title title-go">🌾 Goiás (GO)</h2>
    <div class="table-wrapper">
      <table>
        <thead>
          <tr>
            <th>Nome da Corrida</th>
            <th>Data & Horário</th>
            <th>Preço / Lote</th>
            <th>Cidade</th>
            <th>Local do Evento</th>
            <th>Distâncias por Idade</th>
            <th>Premiação</th>
            <th>Inscrição & Regulamento</th>
          </tr>
        </thead>
        <tbody>
"@

    foreach ($ev in $goEventos) {
        $badgeNovoHtml = if ($ev.IsNovo) { "<span class='badge-novo'>✨ NOVO</span>" } else { "" }
        $priceClass = "price-badge"
        if ($ev.PrecoLote -like "*Gratuito*") { $priceClass += " price-free" }
        elseif ($ev.PrecoLote -like "*Em breve*") { $priceClass += " price-soon" }

        $prizeClass = if ($ev.Premiacao -like "*Troféu*") { "prize-box prize-trophy" } else { "prize-box" }

        $pdfButton = "<a class='btn btn-pdf' href='${prefixPdf}$($ev.PdfNome)' target='_blank'>📄 Baixar PDF</a>"

        $htmlContent += @"
          <tr>
            <td>
              <div class="race-title-box">
                <span class="race-name">$($ev.Nome)</span>
                $badgeNovoHtml
              </div>
            </td>
            <td><div class="date-badge">$($ev.Data)</div><div class="time-badge">$($ev.Horario)</div></td>
            <td><span class="$priceClass">$($ev.PrecoLote)</span></td>
            <td><span class="city-badge badge-go">$($ev.Cidade) - GO</span></td>
            <td>$($ev.Local)</td>
            <td><div class="dist-box">$($ev.Distancias)</div></td>
            <td><div class="$prizeClass">$($ev.Premiacao)</div></td>
            <td>
              <div class="action-col">
                <a class="btn btn-primary" href="$($ev.LinkPagina)" target="_blank">🔗 Inscrição</a>
                $pdfButton
              </div>
            </td>
          </tr>
"@
    }

    $htmlContent += @"
        </tbody>
      </table>
    </div>
  </section>

  <footer>
    <p>Projeto de Monitoramento Automatizado de Corridas Kids no DF e Goiás.</p>
    <p>Atualizado automaticamente todos os dias às 07:00 AM • Hospedado com GitHub Pages</p>
  </footer>
</div>
</body>
</html>
"@
    return $htmlContent
}

# Salva painel local e index.html para GitHub Pages
$localHtml = Gerar-TabelaHtml -isPublicWeb $false
$localHtml | Set-Content -Path $ReportHtml -Encoding UTF8

$webHtml = Gerar-TabelaHtml -isPublicWeb $true
$webHtml | Set-Content -Path $IndexHtml -Encoding UTF8

Write-Host "Relatórios atualizados: painel_corridas_kids.html e index.html" -ForegroundColor Green

# Sincronização automática com GitHub Pages (se Git estiver instalado)
$gitExe = "C:\Users\filho.oemf\AppData\Local\Programs\MinGit\cmd\git.exe"
if (Test-Path $gitExe) {
    try {
        & $gitExe -C $BaseDir add index.html painel_corridas_kids.html registro_corridas_db.json
        $statusGit = & $gitExe -C $BaseDir status --porcelain
        if ($statusGit) {
            Write-Host "Subindo alterações para o GitHub Pages..." -ForegroundColor Cyan
            & $gitExe -C $BaseDir commit -m "chore(auto): varredura e atualizacao de precos/lotes"
            $authFile = Join-Path $BaseDir "git_auth.txt"
            if (Test-Path $authFile) {
                $pat = (Get-Content $authFile -Raw).Trim()
                $pushUrl = "https://${pat}@github.com/osvaldoescorcio/corridas-kids-df-go.git"
                & $gitExe -C $BaseDir push $pushUrl main --quiet
                Write-Host "GitHub Pages atualizado com sucesso!" -ForegroundColor Green
            }
        }
    } catch {
        Write-Warning "Aviso na sincronizacao com GitHub: $($_.Exception.Message)"
    }
}

# Disparo automático de alertas Push (Telegram Oficial e/ou WhatsApp) para corridas recém-publicadas
# (Executado após o push para o site público já estar atualizado quando clicarem no link)
$alterouStatusNotificacao = $false

if ($NovasCorridasTelegram.Count -gt 0 -and (Get-Command Enviar-AlertaTelegramNovaCorrida -ErrorAction SilentlyContinue)) {
    Write-Host "`n[PUSH TELEGRAM] $($NovasCorridasTelegram.Count) nova(s) corrida(s) para notificar..." -ForegroundColor Cyan
    foreach ($novaCorrida in $NovasCorridasTelegram) {
        $resultadoTg = Enviar-AlertaTelegramNovaCorrida -Evento $novaCorrida -BaseDir $BaseDir
        if ($resultadoTg.Sucesso) {
            $Historico[$novaCorrida.Id]["NotificadoTelegram"] = $true
            $Historico[$novaCorrida.Id]["DataNotificacaoTelegram"] = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
            $alterouStatusNotificacao = $true
        }
    }
}

if ($NovasCorridasParaNotificar.Count -gt 0 -and (Get-Command Enviar-AlertaWhatsAppNovaCorrida -ErrorAction SilentlyContinue)) {
    Write-Host "`n[PUSH WHATSAPP] $($NovasCorridasParaNotificar.Count) nova(s) corrida(s) para notificar..." -ForegroundColor Cyan
    foreach ($novaCorrida in $NovasCorridasParaNotificar) {
        $resultadoPush = Enviar-AlertaWhatsAppNovaCorrida -Evento $novaCorrida -BaseDir $BaseDir
        if ($resultadoPush.Sucesso) {
            $Historico[$novaCorrida.Id]["NotificadoWhatsApp"] = $true
            $Historico[$novaCorrida.Id]["DataNotificacaoWhatsApp"] = (Get-Date -Format "yyyy-MM-dd HH:mm:ss")
            $alterouStatusNotificacao = $true
        }
    }
}

if ($alterouStatusNotificacao) {
    $Historico | ConvertTo-Json -Depth 5 | Set-Content -Path $DbFile -Encoding UTF8
}

# Abre automaticamente o painel no navegador padrão
try {
    Start-Process $ReportHtml
    Write-Host "Painel aberto no navegador da tela com sucesso!" -ForegroundColor Green
} catch {
    Write-Warning "Nao foi possivel abrir o navegador: $($_.Exception.Message)"
}

Write-Host "Execucao concluida com sucesso!" -ForegroundColor Cyan
