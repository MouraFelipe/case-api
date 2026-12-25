@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "PYTHONUTF8=1"

rem Na primeira vez prepara tudo. Depois, so roda.
if not exist .venv\Scripts\python.exe (
    echo Preparando o Python...
    python -m venv .venv || goto sem_python
)
.venv\Scripts\python -m pip install --quiet --disable-pip-version-check -r requisitos.txt || goto falhou

set "AMBIENTE=local"
if not exist node_modules\serverest (
    echo Preparando a loja de exemplo...
    call npm ci --silent --no-fund --no-audit || set "AMBIENTE=nuvem"
)
if "%AMBIENTE%"=="nuvem" echo Nao consegui preparar a loja aqui. Vou usar a da internet: serverest.dev

.venv\Scripts\python -m robot --outputdir resultados --variable AMBIENTE:%AMBIENTE% %* exemplos
set "SAIDA=%errorlevel%"
if defined CI exit /b %SAIDA%
if exist resultados\log.html start "" resultados\log.html
pause
exit /b %SAIDA%

:sem_python
echo Nao achei o Python. Instale em python.org e marque "Add python.exe to PATH".
if not defined CI pause
exit /b 1

:falhou
echo Nao consegui instalar o Robot Framework. Confira a internet e tente de novo.
if not defined CI pause
exit /b 1
