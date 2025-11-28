# 🖥️ Simulador de Planificación de CPU (FCFS, SJF, RR)

Proyecto que implementa tres algoritmos fundamentales de planificación de CPU: **FCFS**, **SJF** y **Round Robin (RR)**.  
El sistema permite:

- Ingresar procesos manualmente.
- Guardar procesos y resultados en archivos CSV.
- Ejecutar los algoritmos mediante scripts Batch (`.bat`).
- Registrar todas las simulaciones y procesos calculados dentro de una **base de datos MySQL**, mediante procedimientos almacenados.

---

## 📌 Características Principales

- ✔ Implementación real de algoritmos FCFS, SJF y Round Robin.  
- ✔ Entrada automatizada de procesos mediante archivo `processes.csv`.  
- ✔ Exportación de resultados a `results.csv`.  
- ✔ Conexión directa a MySQL para almacenar simulaciones y procesos.  
- ✔ Scripts totalmente funcionales en Windows CMD (Batch).  
- ✔ Scripts SQL organizados por **creación de BD**, **tablas**, **privilegios** y **procedimientos**.

---

## ⚙️ Requisitos

### **MySQL**

Se requiere un usuario con permisos limitados (creado automáticamente con tu script):

Usuario: planificador_user
Clave: password_proyect_123
BD: planificador_procesos

---

## 🧱 Configuración de la Base de Datos

Ejecutar en este orden:

1️⃣ `database/setup/01_create_database.sql`  
2️⃣ `database/setup/02_grant_privileges.sql`  
3️⃣ `database/schema/01_create_tables.sql`  
4️⃣ `database/procedures/01_semi_crud.sql`

---

## ▶️ ¿Cómo ejecutar el simulador?

### **1. Ingresar procesos**

Genera automáticamente el archivo:
data/processes.csv

## **2. Ejecutar un algoritmo**

Cada algoritmo:

- Calcula tiempos de inicio, fin, retorno y espera.
- Calcula promedios.
- Guarda resultados en data/results.csv.
- Inserta automáticamente los datos en MySQL.

--

## 🧮 Implementación SQL

Incluye:
✔ Creación de base de datos
✔ Tablas:
- simulaciones
- procesos_simulados

✔ Procedimientos almacenados:
- insertar_simulacion
- insertar_proceso

--

## 🧑‍💻 Autor
**Pablo Jacob**
Estudiante de Ingeniería en Sistemas de Información y Ciencias de la Computación.
Interesado en desarrollo backend y automatización.