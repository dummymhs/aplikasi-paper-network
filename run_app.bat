@echo off
cd /d "%~dp0"
set PY=..\enwebmining\Scripts\python.exe
if not exist "%PY%" set PY=python
"%PY%" -m streamlit run app\streamlit_app.py
