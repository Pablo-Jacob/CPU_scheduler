-- database/procedures/01_semi_crud.sql
/*
 * Script: Creación de procedimientos almacenados.
 * Descripción: Semi-CRUD (Create, Read) de procesos y simylaciones.
 */
drop procedure if exists insertar_simulacion;
drop procedure if exists insertar_proceso;

delimiter //
create procedure insertar_simulacion(
    in p_algoritmo					varchar(50),
    in p_quantum					int,
    in p_tiempo_retorno_promedio	decimal(10,2),
    in p_tiempo_espera_promedio		decimal(10,2)
)
begin
    insert into simulaciones(algoritmo, quantum, tiempo_retorno_promedio, tiempo_espera_promedio)
		values(p_algoritmo, p_quantum, p_tiempo_retorno_promedio, p_tiempo_espera_promedio);
	select last_insert_id() as id_simulacion;
end //
-- insertar un proceso asociado a una simulación
create procedure insertar_proceso(
    in p_id_simulacion	int,
    in p_nombre			varchar(100),
    in p_llegada		int,
    in p_rafaga			int,
    in p_retorno		int,
    in p_espera			int
)
begin
	insert into procesos_simulados (id_simulacion, nombre_proceso, tiempo_llegada, tiempo_rafaga, tiempo_retorno, tiempo_espera)
		values(p_id_simulacion, p_nombre, p_llegada, p_rafaga, p_retorno, p_espera);
end //
delimiter ;