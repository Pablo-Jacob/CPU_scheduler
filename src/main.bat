@ECHO OFF
TITLE Simulador de Planificacion de Procesos (Batch)

:MENU
CLS
ECHO SIMULADOR DE PLANIFICACION DE PROCESOS
ECHO.
ECHO 1. FCFS (First Come First Served)
ECHO 2. SJF (Shortest Job First - No Apropiativo)
ECHO 3. Round Robin (Q = 4)
ECHO 4. Salir
SET /P "opcion=Digite una opcion: "

IF "%opcion%"=="1" (
    CLS
    CALL show_header.bat "FCFS (First Come, First Served)"
    CALL request_data.bat
    CALL FCFS.bat
)

IF "%opcion%"=="2" (
    CLS
    CALL show_header.bat "SJF (Shortest Job First - No Apropiativo)"
    CALL request_data.bat
    CALL SJF.bat
)

IF "%opcion%"=="3" (
    CLS
    CALL show_header.bat "Round Robin (Quantum = 4)"
    CALL request_data.bat
    CALL RR.bat
)

ECHO.
ECHO Simulacion Finalizada.

IF "%opcion%"=="4" EXIT

GOTO MENU
PAUSE