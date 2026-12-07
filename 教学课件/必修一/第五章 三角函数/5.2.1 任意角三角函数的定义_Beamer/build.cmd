@echo off
setlocal
pushd "%~dp0"
if errorlevel 1 exit /b 1
if not exist "build" mkdir "build"
xelatex -interaction=nonstopmode -halt-on-error -output-directory=build main.tex
if errorlevel 1 goto failed
xelatex -interaction=nonstopmode -halt-on-error -output-directory=build main.tex
if errorlevel 1 goto failed
echo PDF: "%CD%\build\main.pdf"
popd
exit /b 0

:failed
echo XeLaTeX failed. See build\main.log.
popd
exit /b 1
