@ECHO OFF
SETLOCAL ENABLEDELAYEDEXPANSION

REM "Parámetros" que recibe el archivo batch
SET "TIPO=%~1"
SET "DATOS=%~2"

REM Ruta de archivo CSV para resultados
SET "CARPETA_DATA=..\data"

REM Crear carpeta si no existe
IF NOT EXIST "%CARPETA_DATA%" (
    MKDIR "%CARPETA_DATA%"
)

REM Crear archvio "processes.csv" con encabezados
REM Para guardar información temporalmente
IF "%TIPO%"=="iniciar_procesos" (
    ECHO Nombre_Proceso,Tiempo_Llegada,Tiempo_Rafaga > "%CARPETA_DATA%\processes.csv"

    REM "EOF": Ir al fin del archivo
    GOTO :EOF
)

REM Guardar datos en archivo "processes.csv", respetando el orden de encabezados
IF "%TIPO%"=="agregar_proceso" (
    >> "%CARPETA_DATA%\processes.csv" ECHO %DATOS%
    GOTO :EOF
)

REM Crear archivo "results.csv" con encabezados
IF "%TIPO%"=="iniciar_resultados" (
    ECHO Algoritmo,Quantum,Nombre_Proceso,Tiempo_Llegada,Tiempo_Rafaga,Tiempo_Inicio,Tiempo_Fin,Tiempo_Retorno,T_Espera > "%CARPETA_DATA%\results.csv"
    GOTO :EOF
)

REM Guardar datos en archivo "results.csv", respetando el orden de encabezados
IF "%TIPO%"=="agregar_resultado" (
    >> "%CARPETA_DATA%\results.csv" ECHO %DATOS%
    GOTO :EOF
)

EXIT /B 1