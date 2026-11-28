@echo off
chcp 65001 >nul
echo ==========================================================
echo       PUBLICAR PROJETO NO GITHUB (COM GITHUB PAGES)
echo ==========================================================
echo.
echo Se você ainda não criou o repositório no GitHub:
echo 1. Acesse: https://github.com/new
echo 2. Dê um nome (ex: corridas-kids-df-go)
echo 3. Deixe como PUBLIC (para o link do GitHub Pages funcionar gratuitamente)
echo 4. NÃO marque 'Add a README' (o repositório deve ser criado vazio)
echo 5. Clique em 'Create repository'
echo.
echo ==========================================================
set /p REPO_URL="Cole aqui a URL do seu repositório no GitHub: "

if "%REPO_URL%"=="" (
    echo [ERRO] Nenhuma URL informada. Operação cancelada.
    pause
    exit /b
)

set GIT_EXE="C:\Users\filho.oemf\AppData\Local\Programs\MinGit\cmd\git.exe"

%GIT_EXE% remote remove origin >nul 2>&1
%GIT_EXE% remote add origin %REPO_URL%
%GIT_EXE% branch -M main

echo.
echo Enviando arquivos e regulamentos para o GitHub...
%GIT_EXE% push -u origin main

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ==========================================================
    echo [SUCESSO] Projeto enviado para o GitHub com sucesso!
    echo.
    echo AGORA ATIVE O LINK PÚBLICO (GITHUB PAGES):
    echo 1. Acesse a página do seu repositório no GitHub
    echo 2. Clique em 'Settings' (Configurações) no topo
    echo 3. No menu esquerdo, clique em 'Pages'
    echo 4. Em 'Branch', selecione 'main' e '/ (root)'
    echo 5. Clique em 'Save'
    echo.
    echo Em 1 minuto o seu link público estará no ar!
    echo ==========================================================
) else (
    echo.
    echo [AVISO] Se solicitou login ou senha/token, siga as orientações do GitHub na janela ou terminal.
)

echo.
pause
