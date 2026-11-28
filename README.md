# 🏃‍♂️ Monitor de Corridas Kids — Distrito Federal & Goiás

Calendário atualizado de corridas infantis e categorias kids no DF e GO, com varredura automática e diária em 16 plataformas. Inclui locais, datas, valores, distâncias, links para inscrições, regulamentos em PDF para download direto e destaque para eventos novos.

🌐 **Acesse a Tabela Online (GitHub Pages):**
> [https://osvaldoescorcio.github.io/corridas-kids-df-go/](https://osvaldoescorcio.github.io/corridas-kids-df-go/)

---

## 🎯 Funcionalidades

- **Monitoramento em 16 Plataformas:** Ticket Sports, Central da Corrida, Minhas Inscrições, Live Run, Corre e Clica, Brasil Corrida, Brutus Race, Sympla e outros.
- **Painel Interativo:** Tabela responsiva organizada por estado (DF e GO) com datas, locais, metragens por faixa etária e links diretos de inscrição.
- **Download Inteligente de Regulamentos:** Baixa automaticamente o PDF oficial do regulamento na pasta `regulamentos/` uma única vez (deduplicação via banco JSON `registro_corridas_db.json`).
- **Automação Híbrida:**
  - **Local:** Roda no Windows via Agendador de Tarefas às 07:00 AM e abre o painel direto na sua tela.
  - **Na Nuvem (GitHub Actions):** Roda diariamente no GitHub e mantém o site do GitHub Pages sempre atualizado para qualquer pessoa acessar.

---

## 📁 Estrutura do Repositório

```text
├── index.html                       # Página web servida pelo GitHub Pages
├── monitor_corridas_kids.ps1        # Script nativo em PowerShell para Windows
├── monitor_corridas_kids.py         # Script Python multiplataforma
├── executar_busca_diaria.bat        # Executável para o Agendador de Tarefas do Windows
├── agendar_tarefa_diaria.bat        # Script de 1 clique para agendar a tarefa diária às 07:00
├── registro_corridas_db.json        # Banco de dados com histórico de deduplicação
├── regulamentos/                    # PDFs oficiais baixados dos eventos
│   ├── Regulamento_Nacao_Torcedora_2026_DF.pdf
│   ├── Regulamento_Maratona_Brasilia_2027_DF.pdf
│   ├── Regulamento_Maratona_Monumental_Kids_2027_DF.pdf
│   └── Regulamento_Happy_Birthday_Run_Kids_2027_GO.pdf
└── .github/workflows/daily_scan.yml # Rotina diária no GitHub Actions (07:00 BRT)
```

---

## 🚀 Como Compartilhar com Outras Pessoas (GitHub Pages)

1. No repositório no GitHub, clique na aba **Settings**.
2. No menu lateral esquerdo, clique em **Pages**.
3. Em **Build and deployment > Branch**, selecione a branch `main` (ou `master`) e a pasta `/ (root)`.
4. Clique em **Save**.
5. Em poucos instantes, o GitHub gerará um link público gratuito (ex: `https://seu-usuario.github.io/corridas-kids-df-go/`) que você pode enviar para quem quiser! Qualquer pessoa poderá ver a tabela e baixar os PDFs com um clique.
