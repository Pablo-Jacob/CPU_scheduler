@ECHO OFF
SETLOCAL ENABLEDELAYEDEXPANSION

REM Comprobar que la carpeta "data" y el archivo "processes.csv" existe
REM Antes de leer datos
IF NOT EXIST "..\data\processes.csv" (
    ECHO Error: Primero ejecute "request_data.bat"
    PAUSE
    EXIT /B 1
)

SET /A n=0

REM Leer datos desde CSV en lugar de pedir
FOR /F "SKIP=1 TOKENS=1,2,3 DELIMS=," %%A IN (..\data\processes.csv) DO (
    SET /A n+=1
    SET "nombre[!n!]=%%A"
    SET "llegada[!n!]=%%B"
    SET "rafaga[!n!]=%%C"
)

REM ORDENAR procesos por tiempo de llegada (FCFS)
FOR /L %%i IN (1, 1, %n%) DO (
    FOR /L %%j IN (%%i+1, 1, %n%) DO (
        IF !llegada[%%i]! GTR !llegada[%%j]! (
            SET "temp_nombre=!nombre[%%i]!"
            SET "temp_llegada=!llegada[%%i]!"
            SET "temp_rafaga=!rafaga[%%i]!"
            
            SET "nombre[%%i]=!nombre[%%j]!"
            SET "llegada[%%i]=!llegada[%%j]!"
            SET "rafaga[%%i]=!rafaga[%%j]!"
            
            SET "nombre[%%j]=!temp_nombre!"
            SET "llegada[%%j]=!temp_llegada!"
            SET "rafaga[%%j]=!temp_rafaga!"
        )
    )
)

REM Calcular tiempos FCFS
SET /A tiempo_actual=0
SET /A suma_retorno=0
SET /A suma_espera=0

REM Calcular Tiempo de Inicio y Tiempo de Fin
SET /A tiempo_inicio=0
SET /A tiempo_fin=0

FOR /L %%i IN (1, 1, %n%) DO (
    SET /A t_l=!llegada[%%i]!
    SET /A t_r=!rafaga[%%i]!

    IF !tiempo_actual! LSS !t_l! (
        SET /A tiempo_actual=!t_l!
    )
    SET /A tiempo_actual+=!t_r!
    SET /A retorno=!tiempo_actual!-!t_l!
    SET /A espera=!retorno!-!t_r!

    SET retorno[%%i]=!retorno!
    SET espera[%%i]=!espera!
    SET /A suma_retorno+=!retorno!
    SET /A suma_espera+=!espera!
    
    SET /A tiempo_inicio=!t_l!
    SET /A tiempo_fin=!tiempo_inicio!+!t_r!
    SET inicio[%%i]=!tiempo_inicio!
    SET fin[%%i]=!tiempo_fin!
)

REM Calcular promedios
SET /A prom_retorno=!suma_retorno!/%n%
SET /A prom_espera=!suma_espera!/%n%

FOR /L %%i IN (1, 1, %n%) DO (
    ECHO Proceso: !nombre[%%i]! ^| T.Retorno: !retorno[%%i]! ^| T.Espera: !espera[%%i]!
)

ECHO.
ECHO T.Retorno Promedio: !prom_retorno!
ECHO T.Espera Promedio: !prom_espera!

REM Guardar en CSV
CALL export_csv.bat iniciar_resultados ""

FOR /L %%i IN (1, 1, %n%) DO (
    REM "Setear" una cadena incluyendo todos los datos antes de envíar a CSV
    SET "cadena=FCFS,0,!nombre[%%i]!,!llegada[%%i]!,!rafaga[%%i]!,!inicio[%%i]!,!fin[%%i]!,!retorno[%%i]!,!espera[%%i]!"

    CALL export_csv.bat agregar_resultado "!cadena!"
)

ECHO.
ECHO Resultados guardados en data\results.csv

REM Guardar en base de datos
CALL connection.bat

FOR /F "TOKENS=1" %%a IN ('mysql -u %db_user% -p%db_pass% -h %db_host% -N -D %db_name% -e "CALL insertar_simulacion('FCFS', null, !prom_retorno!, !prom_espera!);"') DO (
    SET id_simulacion=%%a
)

FOR /L %%i IN (1, 1, %n%) DO (
    mysql -u %db_user% -p%db_pass% -h %db_host% -D %db_name% -e "CALL insertar_proceso(!id_simulacion!, '!nombre[%%i]!', !llegada[%%i]!, !rafaga[%%i]!, !retorno[%%i]!, !espera[%%i]!);"
)

ECHO.
ECHO Datos guardados en base de datos correctamente.

PAUSE
ENDLOCAL