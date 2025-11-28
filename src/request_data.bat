@ECHO OFF
SETLOCAL ENABLEDELAYEDEXPANSION

ECHO.
ECHO Ingreso de Datos
CALL export_csv.bat iniciar_procesos ""

SET /P "cant_procesos=Ingrese la cantidad de procesos: "

FOR /L %%i IN (1, 1, %cant_procesos%) DO (
    ECHO.
    ECHO No. Poceso %%i
    SET /P "nombre_proceso=Nombre Proceso: "
    SET /P "tiempo_llegada=Tiempo Llegada: "
    SET /P "tiempo_rafaga=Tiempo Rafaga: "

    SET "cadena=!nombre_proceso!,!tiempo_llegada!,!tiempo_rafaga!"

    CALL export_csv.bat agregar_proceso "!cadena!"
)

ECHO.
ECHO Datos guardados en data/processes.csv
ECHO.
ENDLOCAL