@echo off
cls
call cat todo.txt -l
pause



call :doit 1 1.0
call :doit 6 1.1
call :doit 6 1.2
call :doit 4 1.3
call :doit 3 1.4
call :doit 6 1.5
call :doit 5 1.6
call :doit 6 1.7
call :doit 5 1.8
call :doit 6 1.9
call :doit 6 1.10

echo "delete 2 emails"
pause

call :doit 2 2.0
call :doit 4 2.1
exit /b
call :doit 2 2.2
call :doit 2 2.3
call :doit 2 2.4
call :doit 2 2.5
call :doit 2 2.6
call :doit 2 2.7
call :doit 2 2.8
call :doit 2 2.9
call :doit 2 2.10

echo "delete 4 emails"
pause


call :doit 3 3.0
call :doit 3 3.1
call :doit 3 3.2
call :doit 3 3.3
call :doit 3 3.4
call :doit 3 3.5
call :doit 3 3.6
call :doit 3 3.7
call :doit 3 3.8
call :doit 3 3.9
call :doit 3 3.10

echo "delete 6 emails"
pause

call :doit 4 4.0
call :doit 4 4.1
call :doit 4 4.2
call :doit 4 4.3
call :doit 4 4.4
call :doit 4 4.5
call :doit 4 4.6
call :doit 4 4.7
call :doit 4 4.8
call :doit 4 4.9
call :doit 4 4.10

echo "delete 8 emails"
pause


call :doit 5 5.0
call :doit 5 5.1
call :doit 5 5.2
call :doit 5 5.3
call :doit 5 5.4
call :doit 5 5.5
call :doit 5 5.6
call :doit 5 5.7
call :doit 5 5.8
call :doit 5 5.9
call :doit 5 5.10

echo "delete 10 emails"
pause


call :doit 6 6.0
call :doit 6 6.1
call :doit 6 6.2
call :doit 6 6.3
call :doit 6 6.4
call :doit 6 6.5
call :doit 6 6.6
call :doit 6 6.7
call :doit 6 6.8
call :doit 6 6.9
call :doit 6 6.10

echo "delete 12 emails"
pause


call :doit 7 7.0
call :doit 7 7.1
call :doit 7 7.2
call :doit 7 7.3
call :doit 7 7.4
call :doit 7 7.5
call :doit 7 7.6
call :doit 7 7.7
call :doit 7 7.8
call :doit 7 7.9
call :doit 7 7.10

echo "delete 14 emails"
pause





:doit
call python countdown.py %~1 %~2
call cat todo.txt -l
pause
goto :eof

:delete
echo delete %~1 mails
pause
call py countdown.py %~2 %~2
call cat todo.txt -l
pause
exit /b

:exitNow
echo delete %~1 mails
pause
goto :eof


REM bd23decea3d84b10b6f84cda6f4a41f5
REM 18 58f834cf924b4f60a5f51ee9f2ed08f7
