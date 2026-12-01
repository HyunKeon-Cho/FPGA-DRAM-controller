@echo off
setlocal EnableExtensions DisableDelayedExpansion

rem ----------------------------------------------------------------
rem init
rem ----------------------------------------------------------------
for %%I in ("%~dp0..") do set "ROOT=%%~fI"

set "TB_NAME="
set "GUI_STATIC="
set "GUI_LIVE="
set "NO_WDB="
set "SKIP_COMPILE="
set "COMPILE_FLAGS=%TB_SIM_COMPILE_FLAGS%"
set "NETLIST=%TB_SIM_NETLIST%"
set "C_SOURCES="
set "UVM_FLAGS=-L uvm"
set "DPI_FLAGS="

:options
if "%~1"=="" goto configure
if /i "%~1"=="--gui" goto option_gui
if /i "%~1"=="--gui-live" goto option_gui_live
if /i "%~1"=="--no-wdb" goto option_no_wdb
if /i "%~1"=="--skip-compile" goto option_skip_compile
if not defined TB_NAME set "TB_NAME=%~1"
shift /1
goto options

:option_gui
set "GUI_STATIC=1"
shift /1
goto options

:option_gui_live
set "GUI_LIVE=1"
shift /1
goto options

:option_no_wdb
set "NO_WDB=1"
shift /1
goto options

:option_skip_compile
set "SKIP_COMPILE=1"
shift /1
goto options

rem ----------------------------------------------------------------
rem configure
rem ----------------------------------------------------------------
:configure
if defined NO_WDB set "GUI_STATIC="
if defined GUI_LIVE set "GUI_STATIC="
if not defined TB_NAME set "TB_NAME=tb_core"
set "TB_PATH=%ROOT%\tb\%TB_NAME%"
set "TB_FILES=%TB_PATH%\%TB_NAME%.f"
set "WAVE_CONFIG="
if exist "%TB_PATH%\%TB_NAME%.wcfg" set "WAVE_CONFIG=%TB_PATH%\%TB_NAME%.wcfg"
set "PATH_LOG=%ROOT%\.log\sim\%TB_NAME%"
if defined NETLIST set "PATH_LOG=%PATH_LOG%_synthesis"
set "WDB_PATH=%PATH_LOG%\behav_tb.wdb"
set "ELAB_TARGETS=%TB_NAME% %TB_SIM_ELAB_TARGETS%"
set "WAVE_SETUP=%~dp0wave_setup.tcl"
if not exist "%PATH_LOG%" mkdir "%PATH_LOG%"
if defined SKIP_COMPILE goto reuse_snapshot
pushd "%TB_PATH%"

type nul > "%PATH_LOG%\compile_args.f"
>> "%PATH_LOG%\compile_args.f" echo -i "%TB_PATH:\=/%"
if exist "%TB_PATH%\include\" >> "%PATH_LOG%\compile_args.f" echo -i "%TB_PATH:\=/%/include"
if exist "%ROOT%\tb\libs\" >> "%PATH_LOG%\compile_args.f" echo -i "%ROOT:\=/%/tb/libs"
type nul > "%PATH_LOG%\sources.prj"
rem The functional netlist already includes glbl.
if defined NETLIST >> "%PATH_LOG%\sources.prj" echo verilog work "%NETLIST:\=/%"
for /f "usebackq eol=# tokens=*" %%F in ("%TB_FILES%") do (
    call :add_source "%%F"
)

popd
pushd "%PATH_LOG%"

rem ----------------------------------------------------------------
rem compile and elaborate
rem ----------------------------------------------------------------
echo ----------------------------------------------------------------
echo [1/3] Compiling HDL...
echo ----------------------------------------------------------------

call xvlog.bat -prj sources.prj -f compile_args.f %UVM_FLAGS% %COMPILE_FLAGS% -log compile.log

echo ----------------------------------------------------------------
echo [2/3] Elaborating %TB_NAME%...
echo ----------------------------------------------------------------

set "DEBUG_FLAGS=-debug all"
if defined NO_WDB (
    set "DEBUG_FLAGS="
    if defined GUI_LIVE set "DEBUG_FLAGS=-debug typical"
)
if defined C_SOURCES (
    call xsc.bat %C_SOURCES%
    set "DPI_FLAGS=-sv_lib dpi"
)
call xelab.bat %ELAB_TARGETS% %UVM_FLAGS% %DPI_FLAGS% -s behav_tb %DEBUG_FLAGS% -timescale 1ns/1ps -log elaborate.log
goto simulate

rem ----------------------------------------------------------------
rem reuse the existing snapshot
rem ----------------------------------------------------------------
:reuse_snapshot
pushd "%PATH_LOG%"
echo [ INFO ] Reusing the %TB_NAME% simulation snapshot.

rem ----------------------------------------------------------------
rem simulate
rem ----------------------------------------------------------------
:simulate
type nul > simulate.log
if exist "uvm_test_passed" del /q "uvm_test_passed"
if not defined NO_WDB if exist "%WDB_PATH%" del /q "%WDB_PATH%"

echo ----------------------------------------------------------------
echo [3/3] Running %TB_NAME%...
echo ----------------------------------------------------------------

> simulate_args.f echo -testplusarg "TB_DIR=%TB_PATH:\=/%"
if defined INPUT_GAP >> simulate_args.f echo -testplusarg "input_gap=%INPUT_GAP%"
set "SIM_FLAGS=-f simulate_args.f"
if defined GUI_LIVE (
    call :run_live_wave_view
) else if defined NO_WDB (
    call xsim.bat behav_tb -log simulate.log %SIM_FLAGS% -runall
    if exist "behav_tb.wdb" del /q "behav_tb.wdb"
) else (
    call xsim.bat behav_tb -log simulate.log %SIM_FLAGS% -wdb "%WDB_PATH:\=/%" -onfinish stop -tclbatch "%WAVE_SETUP:\=/%"
)

if defined GUI_STATIC call :open_wave_view

powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -Command "if (Get-Module -ListAvailable -Name BurntToast) { Import-Module BurntToast; New-BurntToastNotification -Text 'Behavior Simulation complete.', 'Check your log.' } else { Write-Host 'Build complete. BurntToast is not installed.' }"

goto finish

rem ----------------------------------------------------------------
rem waveform viewers
rem ----------------------------------------------------------------
:run_live_wave_view
set GUI_VIEW=
if defined WAVE_CONFIG set GUI_VIEW=-view "%WAVE_CONFIG:\=/%"
set "LIVE_WDB_PATH=%WDB_PATH%"
> gui_run.tcl echo if {![llength [get_wave_configs *]]} {create_wave_config}
if defined NO_WDB (
    set "LIVE_WDB_PATH=%PATH_LOG%\live_tmp.wdb"
    >> gui_run.tcl echo run all
) else (
    >> gui_run.tcl echo set wave_live 1
    >> gui_run.tcl echo source {%WAVE_SETUP:\=/%}
)
call xsim.bat behav_tb -log simulate.log %SIM_FLAGS% -wdb "%LIVE_WDB_PATH:\=/%" -gui %GUI_VIEW% -onfinish stop -tclbatch gui_run.tcl
if defined NO_WDB if exist "%LIVE_WDB_PATH%" del /q "%LIVE_WDB_PATH%"
exit /b 0

:open_wave_view
set "VIEW_DIR=%ROOT%\.log\wave_viewer"
if not exist "%VIEW_DIR%\" mkdir "%VIEW_DIR%"
set "VIEW_REQUEST=%VIEW_DIR%\%RANDOM%-%RANDOM%-%RANDOM%"
mkdir "%VIEW_REQUEST%"
powershell.exe -NoProfile -NonInteractive -Command ^
    "$request = $env:VIEW_REQUEST;" ^
    "Copy-Item -LiteralPath $env:WDB_PATH -Destination $request;" ^
    "[IO.File]::WriteAllText((Join-Path $request 'config.txt'), [string]$env:WAVE_CONFIG);" ^
    "New-Item -ItemType File -Path (Join-Path $request 'ready') | Out-Null"

rem A fresh heartbeat identifies the Vivado window connected to this repository.
for /f %%I in ('powershell.exe -NoProfile -NonInteractive -Command "if (((Get-Date) - [IO.File]::GetLastWriteTime((Join-Path $env:VIEW_DIR 'heartbeat'))).TotalSeconds -gt 5) { 'start' }"') do (
    start "Vivado waveform viewer" /b /d "%VIEW_DIR%" "%ComSpec%" /d /c call vivado.bat -mode gui -source "%~dp0wave_viewer.tcl" -log wave_view.log -journal wave_view.jou
)
exit /b 0

rem ----------------------------------------------------------------
rem source manifest
rem ----------------------------------------------------------------
:: Each manifest entry is a path relative to the TB directory.
:add_source
set "SOURCE=%~1"
if "%SOURCE:~0,1%"=="#" exit /b 0
if "%SOURCE:~0,2%"=="//" exit /b 0
if defined NETLIST if /i "%~dp1"=="%TB_SIM_RTL_DIR%\" exit /b 0
set "SOURCE_PATH=%~f1"
set "SOURCE_DIR=%~dp1"
if /i "%~x1"==".c" (
    set C_SOURCES=%C_SOURCES% "%SOURCE_PATH%"
    exit /b 0
)
>> "%PATH_LOG%\compile_args.f" echo -i "%SOURCE_DIR:\=/%"
>> "%PATH_LOG%\sources.prj" echo sv work "%SOURCE_PATH:\=/%"
exit /b 0

:finish
popd
exit /b 0
