@echo off
call python countdown.py %1 T
cls
call cat todo.txt -l
pause
