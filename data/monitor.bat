echo [%date% %time%] MONITOR START >> %~dp0_log.txt

set /p region=<%~dp0var_region.txt
set /p token=<%~dp0var_token.txt
set response_path=%~dp0var_response.txt
set status=0
set tg=%~dp0tg.bat
set wget=%~dp0WGET\WGET.exe

start "" /min %tg% MONITOR_START

:loop
set /p alert_on=<%~dp0var_alert_on.txt
if %alert_on%==1 (
    set alert_on_text=ALERT ON
) else (
    set alert_on_text=ALERT OFF
)

%wget% -q --timeout=10 --tries=1 -O %response_path% https://api.alerts.in.ua/v2/iot/active_air_raid_alerts/%region%.json?token=%token%
if %errorlevel%==0 (
    if exist %response_path% set /p response=<%response_path%
) else (
    echo [%date% %time%] MONITOR ERROR >> %~dp0_log.txt
    echo [%date% %time%] = = = ! ! ! ERROR ! ! ! = = = >> %~dp0_log_monitor.txt
    echo [%date% %time%] = = = ! ! ! ERROR ! ! ! = = =
    timeout /t 15 >nul 2>&1
    goto loop
)

if %response%=="R" (
    if %status%==0 (
        echo [%date% %time%] RED AIR ALARM - %alert_on_text% >> %~dp0_log.txt
        set status=1
        color 4
        if %alert_on%==1 (
            start "" /min %tg% RED_AIR_ALARM_ALERT_ON
            call %~dp0dl_rep.bat 99.mp3 1 5 1 1
        ) else (
            start "" /min %tg% RED_AIR_ALARM_ALERT_OFF
            call %~dp0mute.bat
        )
    )
    echo [%date% %time%] - RED AIR ALARM - %alert_on_text%
)

if %response%=="Y" (
    if %status%==0 (
        echo [%date% %time%] YELLOW AIR ALARM - %alert_on_text% >> %~dp0_log.txt
        set status=1
        color 6
        if %alert_on%==1 (
            start "" /min %tg% YELLOW_AIR_ALARM_ALERT_ON
            call %~dp0dl_rep.bat 99.mp3 1 3 1 1
        ) else (
            start "" /min %tg% YELLOW_AIR_ALARM_ALERT_OFF
            call %~dp0mute.bat
        )
    )
    echo [%date% %time%] - YELLOW AIR ALARM - %alert_on_text%
)

if %response%=="P" (
    if %status%==0 (
        echo [%date% %time%] PART AIR ALARM - %alert_on_text% >> %~dp0_log.txt
        set status=1
        color 6
        if %alert_on%==1 (
            start "" /min %tg% PART_AIR_ALARM_ALERT_ON
            call %~dp0mute.bat
        ) else (
            start "" /min %tg% PART_AIR_ALARM_ALERT_OFF
        )
    )
    echo [%date% %time%] - PART AIR ALARM - %alert_on_text%
)

if %response%=="N" (
    if %status%==1 (
        start "" /min %tg% CLEAR
        echo [%date% %time%] CLEAR SIGNAL RECEIVED - %alert_on_text% >> %~dp0_log.txt
        set status=0
        color 2
        call %~dp0renew.bat 0
    )
    echo [%date% %time%] - NO AIR ALARM - %alert_on_text%
)

echo [%date% %time%] %status% --- %region% --- %response% --- %alert_on% >> %~dp0_log_monitor.txt

timeout /t 15 >nul 2>&1
goto loop
