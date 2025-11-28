-- database/setup/01_create_database.sql
/* 
 * Script: Creación de la Base de Datos
 * Autor: Pablo Jacob
 * Descripción: Este script crea la base de datos 'planificador_procesos' 
 * con la codificación y collation correctos para el proyecto.
 * Es el primer script que debe ejecutarse.
 */
-- Crear la base de datos si no existe
create database if not exists planificador_procesos character set utf8mb4 collate utf8mb4_spanish_ci;
-- Seleccionar la base de datos para operaciones subsiguientes
use planificador_procesos;
-- Mensaje de confirmación
select 'Paso 1 Completado: Base de datos "planificador_procesos" creada' as Resultado;