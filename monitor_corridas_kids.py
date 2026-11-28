"""
Script de automação para monitoramento diário de Corridas Kids em DF e GO.
Pode ser executado com: python monitor_corridas_kids.py
"""

import os
import json
import urllib.request
import webbrowser
from datetime import datetime

BASE_DIR = r"C:\Users\filho.oemf\.gemini\antigravity\scratch\corridas_kids_df_go"
REG_DIR = os.path.join(BASE_DIR, "regulamentos")
DB_FILE = os.path.join(BASE_DIR, "registro_corridas_db.json")
REPORT_HTML = os.path.join(BASE_DIR, "painel_corridas_kids.html")

os.makedirs(REG_DIR, exist_ok=True)

# Carrega histórico para evitar download repetido do mesmo regulamento
historico = {}
if os.path.exists(DB_FILE):
    try:
        with open(DB_FILE, "r", encoding="utf-8") as f:
            historico = json.load(f)
    except Exception as e:
        print(f"Aviso ao ler histórico: {e}")

# Base de eventos monitorados
EVENTOS = [
    # DF
    {
        "id": "df_nacao_torcedora_2026",
        "nome": "Nação Torcedora 2026",
        "estado": "DF",
        "cidade": "Brasília",
        "data": "13/12/2026",
        "horario": "09:00 (Kids)",
        "local": "Estacionamento 6 do Parque da Cidade",
        "distancias": "Baterias de 2 a 12 anos (6-7, 8-9, 10-12 anos)",
        "plataforma": "Ticket Sports / Corre e Clica",
        "link_pagina": "https://www.ticketsports.com.br/e/nacao-torcedora-89094",
        "link_pdf": "https://storagefileta.blob.core.windows.net/ticketagora/arquivos/evento/89094/623024270a7743ad92bf3f0522813ab3639310526143637654.pdf",
        "pdf_nome": "Regulamento_Nacao_Torcedora_2026_DF.pdf"
    },
    {
        "id": "df_liverun_brasilia_2026",
        "nome": "LIVE! RUN XP - Brasília 2026",
        "estado": "DF",
        "cidade": "Brasília",
        "data": "13/12/2026",
        "horario": "08:45 (Kids)",
        "local": "Praça do Buriti / Esplanada dos Ministérios",
        "distancias": "<5a: 50m | 5-7a: 100m | 8-9a: 200m | 10-11a: 300m | 12-13a: 400m",
        "plataforma": "Live Run / Live Experience",
        "link_pagina": "https://www.liverun.com.br/etapa/live-run-braslia-2026",
        "link_pdf": "",
        "pdf_nome": ""
    },
    {
        "id": "df_festa_do_corredor_2027",
        "nome": "28ª Festa do Corredor",
        "estado": "DF",
        "cidade": "Brasília",
        "data": "16/01/2027",
        "horario": "16:00",
        "local": "Estacionamento 7 do Parque da Cidade",
        "distancias": "CORDFinho Kids (50m a 400m)",
        "plataforma": "Central da Corrida",
        "link_pagina": "https://centraldacorrida.com.br/evento/28%C2%AA-festa-do-corredor",
        "link_pdf": "",
        "pdf_nome": ""
    },
    {
        "id": "df_brutus_race_selva_2027",
        "nome": "Brutus Race - Etapa Selva 2027 Brasília",
        "estado": "DF",
        "cidade": "Brasília",
        "data": "28/02/2027",
        "horario": "07:30 (Kids)",
        "local": "Brasília - DF",
        "distancias": "Categoria Atleta Kids: 1.000m + 10 obstáculos",
        "plataforma": "Brutus Race",
        "link_pagina": "https://brutusrace.com.br/etapa-selva-2027-brasilia/",
        "link_pdf": "",
        "pdf_nome": ""
    },
    {
        "id": "df_maratona_brasilia_2027",
        "nome": "Maratona Brasília 2027",
        "estado": "DF",
        "cidade": "Brasília",
        "data": "21/04/2027",
        "horario": "09:30 (Kids)",
        "local": "Esplanada dos Ministérios",
        "distancias": "Corrida Kids: 400 metros",
        "plataforma": "Brasil Corrida",
        "link_pagina": "https://brasilcorrida.com.br/#/evento/maratona-brasilia-2027",
        "link_pdf": "https://midia.recebedigital.com.br/brasilcorrida/eventos/40b33d4720e15242a399aaf49eec70cdf04f85e9.pdf",
        "pdf_nome": "Regulamento_Maratona_Brasilia_2027_DF.pdf"
    },
    {
        "id": "df_live_42k_2027",
        "nome": "LIVE! 42K 2027 - Brasília",
        "estado": "DF",
        "cidade": "Brasília",
        "data": "31/07/2027",
        "horario": "Manhã",
        "local": "Esplanada dos Ministérios",
        "distancias": "Categoria Kids inclusa no dia 31/07",
        "plataforma": "Live Run / Live Experience",
        "link_pagina": "https://www.liverun.com.br/etapa/live42k-2027",
        "link_pdf": "",
        "pdf_nome": ""
    },
    {
        "id": "df_monumental_kids_2027",
        "nome": "Maratona Monumental 2027 (Monumental Kids Run)",
        "estado": "DF",
        "cidade": "Brasília",
        "data": "27/11/2027",
        "horario": "09:00 (Kids)",
        "local": "Esplanada dos Ministérios (ao lado do Min. Cidadania)",
        "distancias": "2-3a: 50m | 4-5a: 100m | 6-7a: 200m | 8-9a: 250m | 10-11a: 400m | 12a: 500m",
        "plataforma": "Ticket Sports",
        "link_pagina": "https://www.ticketsports.com.br/e/maratona-monumental-de-brasilia-2027-88993",
        "link_pdf": "https://storagefileta.blob.core.windows.net/ticketagora/arquivos/evento/88993/a32fe62452ff48da95892d353dba496e639313116463274069.pdf",
        "pdf_nome": "Regulamento_Maratona_Monumental_Kids_2027_DF.pdf"
    },
    # GO
    {
        "id": "go_rota040_2ed_2026",
        "nome": "Rota040 - 2ª Edição",
        "estado": "GO",
        "cidade": "Aparecida de Goiânia",
        "data": "05/12/2026",
        "horario": "16:30 (Kids)",
        "local": "Parque Tamanduá",
        "distancias": "Corrida Kids participativa",
        "plataforma": "Ticket Sports",
        "link_pagina": "https://www.ticketsports.com.br/e/rota040-2a-edicao-88957",
        "link_pdf": "",
        "pdf_nome": ""
    },
    {
        "id": "go_desafio_do_lago_2026",
        "nome": "9ª Corrida Desafio do Lago Night Run",
        "estado": "GO",
        "cidade": "Cidade Ocidental",
        "data": "12/12/2026",
        "horario": "19:00",
        "local": "Orla do Lago Jacob",
        "distancias": "Corrida das Crianças (inscrições presenciais)",
        "plataforma": "Central da Corrida",
        "link_pagina": "https://centraldacorrida.com.br/evento/9corridadesafiodolago",
        "link_pdf": "",
        "pdf_nome": ""
    },
    {
        "id": "go_reis_trindade_2027",
        "nome": "1ª Corrida de Reis de Trindade",
        "estado": "GO",
        "cidade": "Trindade",
        "data": "23/01/2027",
        "horario": "16:00",
        "local": "Rua Flamboiã, Qd 20, Lt 4 – Setor Dona Íris 2",
        "distancias": "Kids: 400 metros (a partir de 8 anos)",
        "plataforma": "Minhas Inscrições (GO.MI)",
        "link_pagina": "https://gominhasinscricoes.com.br/evento/1a-corrida-de-reis-de-trindade",
        "link_pdf": "",
        "pdf_nome": ""
    },
    {
        "id": "go_happy_birthday_run_2027",
        "nome": "Happy Birthday Run (3ª Edição)",
        "estado": "GO",
        "cidade": "Anápolis",
        "data": "31/01/2027",
        "horario": "Manhã",
        "local": "Kartódromo de Anápolis",
        "distancias": "3-5a: até 100m | 6-9a: 300m | 10-12a: 500m",
        "plataforma": "Ticket Sports",
        "link_pagina": "https://www.ticketsports.com.br/e/happy-birthday-run-89171",
        "link_pdf": "https://storagefileta.blob.core.windows.net/ticketagora/arquivos/evento/89171/3c740448d89c4d1c99b010850f6807ef639313933410669837.pdf",
        "pdf_nome": "Regulamento_Happy_Birthday_Run_Kids_2027_GO.pdf"
    }
]

print("Iniciando verificação de eventos e download de regulamentos...")
for ev in EVENTOS:
    ev_id = ev["id"]
    pdf_nome = ev["pdf_nome"]
    link_pdf = ev["link_pdf"]
    
    if pdf_nome and link_pdf:
        dest_path = os.path.join(REG_DIR, pdf_nome)
        if ev_id in historico and os.path.exists(dest_path):
            print(f"[IGNORADO] {ev['nome']}: Regulamento já baixado anteriormente.")
        else:
            try:
                print(f"[BAIXANDO] {ev['nome']}...")
                urllib.request.urlretrieve(link_pdf, dest_path)
                historico[ev_id] = {
                    "nome": ev["nome"],
                    "data_download": datetime.now().isoformat(),
                    "arquivo": pdf_nome,
                    "bytes": os.path.getsize(dest_path)
                }
                print(f"[SUCESSO] Salvo em: {dest_path}")
            except Exception as e:
                print(f"[ERRO] Falha ao baixar regulamento de {ev['nome']}: {e}")

with open(DB_FILE, "w", encoding="utf-8") as f:
    json.dump(historico, f, indent=2, ensure_ascii=False)

try:
    webbrowser.open(f"file:///{REPORT_HTML}")
except Exception as e:
    pass

print(f"Histórico gravado em {DB_FILE}. Fim da execução diária.")
