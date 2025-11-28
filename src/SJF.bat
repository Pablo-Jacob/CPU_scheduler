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
    SET "ejecutado[!n!]=0"
)

SET /A tiempo_actual=0
SET /A suma_retorno=0
SET /A suma_espera=0
SET /A completados=0

REM Iniciar archivo CSV de resultados
CALL export_csv.bat iniciar_resultados ""

REM Bucle principal: ejecutar hasta completar todos los procesos
:BUCLE_PRINCIPAL
IF !completados! GEQ !n! GOTO CALCULAR_PROMEDIOS

SET /A menor_rafaga=99999
SET /A proceso_elegido=-1

REM Buscar el proceso con la menor ráfaga entre los que ya llegaron
FOR /L %%i IN (1, 1, %n%) DO (
    IF !ejecutado[%%i]! EQU 0 (
        IF !llegada[%%i]! LEQ !tiempo_actual! (
            IF !rafaga[%%i]! LSS !menor_rafaga! (
                SET /A menor_rafaga=!rafaga[%%i]!
                SET /A proceso_elegido=%%i
            )
        )
    )
)

REM Si ningún proceso ha llegado aún, avanzar el tiempo
IF !proceso_elegido! EQU -1 (
    SET /A tiempo_actual+=1

    GOTO BUCLE_PRINCIPAL
)

REM Calcular tiempos para el proceso elegido
SET /A i=!proceso_elegido!
SET /A inicio=!tiempo_actual!
SET /A fin=!inicio!+!rafaga[%i%]!
SET /A retorno=!fin!-!llegada[%i%]!
SET /A espera=!inicio!-!llegada[%i%]!
SET inicio[%i%]=!inicio!
SET fin[%i%]=!fin!
SET retorno[%i%]=!retorno!
SET espera[%i%]=!espera!
SET /A ejecutado[%i%]=1
SET /A completados+=1
SET /A tiempo_actual=!fin!
SET /A suma_retorno+=!retorno!
SET /A suma_espera+=!espera!

REM Guardar en CSV
SET "cadena=SJF,0,!nombre[%i%]!,!llegada[%i%]!,!rafaga[%i%]!,!inicio[%i%]!,!fin[%i%]!,!retorno[%i%]!,!espera[%i%]!"

CALL export_csv.bat agregar_resultado "!cadena!"

GOTO BUCLE_PRINCIPAL

:CALCULAR_PROMEDIOS
SET /A prom_retorno=!suma_retorno!/%n%
SET /A prom_espera=!suma_espera!/%n%

FOR /L %%i IN (1, 1, %n%) DO (
    ECHO Proceso: !nombre[%%i]! ^| T.Retorno: !retorno[%%i]! ^|T.Espera: !espera[%%i]!
)

ECHO.
ECHO T.Retorno Promedio: !prom_retorno!
ECHO T.Espera Promedio: !prom_espera!

ECHO.
ECHO Resultados guardados en data\results.csv

REM Guardar en base de datos
CALL connection.bat

FOR /F "TOKENS=1" %%a IN  ('mysql -u %db_user% -p%db_pass% -h %db_host% -N -D %db_name% -e "CALL insertar_simulacion('SJF', null, !prom_retorno!, !prom_espera!);"') DO (
    SET id_simulacion=%%a
)

FOR /L  %%i IN (1, 1, %n%) DO (
    mysql -u %db_user% -p%db_pass% -h %db_host% -D %db_name% -e "CALL insertar_proceso(!id_simulacion!, '!nombre[%%i]!', !llegada[%%i]!, !rafaga[%%i]!, !retorno[%%i]!, !espera[%%i]!);"
)

ECHO.
ECHO Datos guardados en base de datos correctamente.

PAUSE
ENDLOCAL