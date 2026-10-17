@echo off
for /L %%i in (1,1,140) do (
    echo Running iteration %%i
    py exam.py 1 %%i
)
