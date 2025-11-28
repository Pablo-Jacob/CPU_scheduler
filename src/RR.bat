@ECHO OFF
SETLOCAL ENABLEDELAYEDEXPANSION

SET /A quantum=4
SET /A tiempo_actual=0
SET /A suma_retorno=0
SET /A suma_espera=0
SET /A completados=0

REM Comprobar que la carpeta "data" y el archivo "processes.csv" existe
REM Antes de leer datos
IF NOT EXIST "..\data\processes.csv" (
    ECHO Error: Primero ejecute "request_data.bat"
    PAUSE
    EXIT /B 1
)

REM Leer datos desde CSV en lugar de pedir
SET /A n=0

FOR /F "SKIP=1 TOKENS=1,2,3 DELIMS=," %%A IN (..\data\processes.csv) DO (
    SET /A n+=1
    SET "nombre[!n!]=%%A"
    SET "llegada[!n!]=%%B"
    SET "rafaga[!n!]=%%C"
    SET "restante[!n!]=%%C"
    SET "inicio[!n!]=-1"
    SET "fin[!n!]=0"
    SET "retorno[!n!]=0"
    SET "espera[!n!]=0"
    SET "completado[!n!]=0"
)

REM Simulación del algoritmo Round Robin
SET "cola="
SET /A procesos_listos=0

REM Inicializar cola con procesos que ya llegaron al inicio
FOR /L %%i IN (1, 1, %n%) DO (
    IF !llegada[%%i]! LEQ !tiempo_actual! (
        SET "cola=!cola! %%i"
    )
)

:LOOP
IF !completados! GEQ !n! GOTO CALCULAR_RESULTADOS

REM Si la cola está vacía, avanzar tiempo hasta que llegue el siguiente proceso
IF "!cola!"=="" (
    SET /A tiempo_actual+=1
    FOR /L %%i IN (1, 1, %n%) DO (
        IF !llegada[%%i]! LEQ !tiempo_actual! IF !completado[%%i]!==0 (
            SET "cola=!cola! %%i"
        )
    )
    GOTO LOOP
)

REM Tomar el primer proceso en la cola
FOR %%i IN (!cola!) DO (
    SET /A actual=%%i
    
    GOTO EJECUTAR
)

:EJECUTAR
REM Si es la primera vez que se ejecuta, registrar tiempo de inicio
IF !inicio[%actual%]! EQU -1 SET /A inicio[%actual%]=!tiempo_actual!

REM Ejecutar proceso por quantum o hasta que termine
IF !restante[%actual%]! LEQ %quantum% (
    SET /A tiempo_ejecucion=!restante[%actual%]!
    SET /A restante[%actual%]=0
    SET /A completado[%actual%]=1
    SET /A completados+=1
) ELSE (
    SET /A tiempo_ejecucion=%quantum%
    SET /A restante[%actual%]-=%quantum%
)

REM Avanzar el tiempo actual
SET /A tiempo_actual+=!tiempo_ejecucion!

REM Actualizar tiempos si el proceso terminó
IF !completado[%actual%]! EQU 1 (
    SET /A fin[%actual%]=!tiempo_actual!
    SET /A retorno[%actual%]=!fin[%actual%]!-!llegada[%actual%]!
    SET /A espera[%actual%]=!retorno[%actual%]!-!rafaga[%actual%]!
    SET /A suma_retorno+=!retorno[%actual%]!
    SET /A suma_espera+=!espera[%actual%]!
)

REM Actualizar cola (Round Robin circular)
SET "nueva_cola="

REM Agregar procesos nuevos que llegan durante esta ejecución
FOR /L %%j IN (1, 1, %n%) DO (
    IF !llegada[%%j]! LEQ !tiempo_actual! IF !completado[%%j]! EQU 0 (
        SET "existe=0"
        
        FOR %%k IN (!cola!) DO (
            IF %%k==%%j SET "existe=1"
        )
        
        IF !existe! EQU 0 (
            SET "nueva_cola=!nueva_cola! %%j"
        )
    )
)

REM Si el proceso actual no terminó, volverlo a meter al final
IF !completado[%actual%]! EQU 0 (
    SET "nueva_cola=!nueva_cola! %actual%"
)

REM Actualizar cola completa
SET "cola=!nueva_cola!"

GOTO LOOP

REM Calcular promedios e imprimir resultados
:CALCULAR_RESULTADOS
IF %n% LEQ 0 GOTO FIN

SET /A prom_retorno=!suma_retorno!/%n%
SET /A prom_espera=!suma_espera!/%n%

FOR /L %%i IN (1, 1, %n%) DO (
    ECHO Proceso: !nombre[%%i]! ^| T.Retorno: !retorno[%%i]! ^| T.Espera: !espera[%%i]!
)

ECHO.
ECHO T.Retorno Promedio: !prom_retorno!
ECHO T.Espera Promedio: !prom_espera!

REM Guardar resultados en CSV
CALL export_csv.bat iniciar_resultados ""

FOR /L %%i IN (1,1,%n%) DO (
    SET "cadena=Round Robin,!quantum!,!nombre[%%i]!,!llegada[%%i]!,!rafaga[%%i]!,!inicio[%%i]!,!fin[%%i]!,!retorno[%%i]!,!espera[%%i]!"
    
    CALL export_csv.bat agregar_resultado "!cadena!"
)

ECHO.
ECHO Resultados guardados en data\results.csv
ECHO.

REM Guardar en base de datos
CALL connection.bat

FOR /F "TOKENS=1" %%a IN ('mysql -u %db_user% -p%db_pass% -h %db_host% -N -D %db_name% -e "CALL insertar_simulacion('Round Robin', %quantum%, !prom_retorno!, !prom_espera!);"') DO (
    SET id_simulacion=%%a
)

FOR /L %%i IN (1, 1, %n%) DO (
    mysql -u %db_user% -p%db_pass% -h %db_host% -D %db_name% -e "CALL insertar_proceso(!id_simulacion!, '!nombre[%%i]!', !llegada[%%i]!, !rafaga[%%i]!, !retorno[%%i]!, !espera[%%i]!);"
)

ECHO.
ECHO Datos guardados en base de datos correctamente.

:FIN
PAUSE
ENDLOCAL