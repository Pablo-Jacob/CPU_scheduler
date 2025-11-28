-- database/schema/01_create_tables.sql
/*
 * Script: Creación de procedimientos almacenados.
 * Descripción: Create, Read de procesos.
 */
create table if not exists simulaciones (
    id_simulacion			int auto_increment primary key,
    fecha					datetime not null default current_timestamp,
    algoritmo				varchar(100) not null,
    quantum					int default null,
    tiempo_retorno_promedio	decimal(10,2) default 0,
    tiempo_espera_promedio	decimal(10,2) default 0
);
create table if not exists procesos_simulados (
    id_proceso		int auto_increment primary key,
    id_simulacion	int not null,
    nombre_proceso	varchar(100) not null,
    tiempo_llegada	int not null default 0,
    tiempo_rafaga	int not null default 0,
    tiempo_retorno	int default 0,
    tiempo_espera	int default 0,
    foreign key(id_simulacion) references simulaciones(id_simulacion)
		on delete cascade
        on update cascade
);