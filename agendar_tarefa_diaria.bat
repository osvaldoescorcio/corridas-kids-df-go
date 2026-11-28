@echo off
echo ==========================================================
echo    CONFIGURADOR DA TAREFA AGENDADA - CORRIDAS KIDS DF/GO
echo ==========================================================
echo.
echo Agendando execucao diaria as 07:00 da manha...
schtasks /create /tn "MonitoramentoCorridasKidsDFGO" /tr "powershell.exe -NoProfile -ExecutionPolicy Bypass -File \"C:\Users\filho.oemf\.gemini\antigravity\scratch\corridas_kids_df_go\monitor_corridas_kids.ps1\"" /sc daily /st 07:00 /f
echo.
if %ERRORLEVEL% EQU 0 (
    echo [SUCESSO] Tarefa 'MonitoramentoCorridasKidsDFGO' criada com sucesso para as 07:00 diariamente!
) else (
    echo [ERRO] Nao foi possivel criar a tarefa. Execute como Administrador.
)
pause
