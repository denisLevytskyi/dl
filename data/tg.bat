@echo off
color 2

rem %1 - сообщение

echo [%date% %time%] TG %1 >> %~dp0_log.txt

set /p tg_token=<%~dp0var_tg_token.txt
set /p tg_chat=<%~dp0var_tg_chat.txt
set wget=%~dp0WGET\WGET.exe

:loop
%wget% -q --timeout=10 --tries=1 -O NUL --no-check-certificate "https://api.telegram.org/bot%tg_token%/sendMessage?chat_id=%tg_chat%&text=%1"
if %errorlevel% neq 0 (
    echo [%date% %time%] TG ERROR >> %~dp0_log.txt
    echo ====================
    echo ERROR...
    timeout /t 15 >nul 2>&1
    goto loop
)

echo ====================
echo TG MSG SEND...
timeout /t 10 >nul 2>&1

exit
