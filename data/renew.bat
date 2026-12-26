rem %1 - проверка контроля

echo [%date% %time%] RENEW >> %~dp0_log.txt

set /p level_speakers=<%~dp0var_level_speakers.txt
set /p level_stream=<%~dp0var_level_stream.txt
set /p response=<%~dp0var_response.txt
set /p stream=<%~dp0var_stream.txt
set blinker_path=%~dp0var_blinker.txt
set cursor_block_path=%~dp0var_cursor_block.txt
set svv=%~dp0SVV\SVV.exe
set tg=%~dp0tg.bat

if %response% neq "N" (
    start "" /min %tg% RENEW_DECLINE

    echo [%date% %time%] RENEW DECLINE >> %~dp0_log.txt
    echo ====================
    echo STREAM RENEW DECLINE...
    timeout /t 10 >nul 2>&1
    exit
)

%svv% /Unmute "Speakers"
%svv% /SetVolume "Speakers" %level_speakers%
%svv% /Unmute "%stream%"
%svv% /SetVolume "%stream%" %level_stream%
%svv% /GetPercent "%stream%"

if %1==1 (
    if %errorlevel%==0 (
        start "" /min %tg% CHECK_CONTROL_FAIL

        color 4
        echo [%date% %time%] CHECK CONTROL FAIL >> %~dp0_log.txt
        echo ====================
        echo CHECK CONTROL FAIL...

        echo 1 > %blinker_path%
        echo [%date% %time%] BLINKER THROWN OUT >> %~dp0_log.txt
        echo ====================
        echo BLINKER THROWN OUT...
    
        echo 0 > %cursor_block_path%
        echo [%date% %time%] CURSOR UNBLOCKED >> %~dp0_log.txt
        echo ====================
        echo CURSOR IS NOW UNBLOCKED...

        call %~dp0reboot.bat
    ) else (
        start "" /min %tg% CHECK_CONTROL_OK

        echo [%date% %time%] CHECK CONTROL ОК >> %~dp0_log.txt
        echo ====================
        echo CHECK CONTROL OK...
    )
) else (
    start "" /min %tg% CHECK_CONTROL_DECLINE

    echo [%date% %time%] CHECK CONTROL DECLINE >> %~dp0_log.txt
    echo ====================
    echo CHECK CONTROL DECLINE...
)

timeout /t 5 >nul 2>&1
start "" /min %tg% RENEW

echo ====================
echo STREAM RENEW...
timeout /t 10 >nul 2>&1