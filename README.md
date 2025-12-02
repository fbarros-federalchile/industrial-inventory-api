# 📦 Industrial Inventory API

**Rails 8.1 – PostgreSQL – Devise JWT – RSpec – Docker**

API REST para gestionar inventario en una planta industrial con múltiples bodegas. Incluye autenticación JWT, roles con diferentes permisos, CRUDs completos, movimientos de inventario y auditoría.

---

# 🚀 Inicio Rápido

## Comandos en orden

```bash
docker compose up -d

docker compose ps

bundle install

rails db:create
rails db:migrate
rails db:seed

rails server
```

**Notas importantes:**
- Si el puerto 8080 está en uso, Adminer no se iniciará. Puedes omitirlo o cambiar el puerto en `docker-compose.yml`
- Si `rails db:create` falla con "Connection refused", espera unos segundos y vuelve a intentar, o verifica que el contenedor esté corriendo con `docker compose ps`
- Para detener los servicios: `docker compose down`
- Para ver los logs: `docker compose logs db`

**API disponible en:** `http://localhost:3000`

**Adminer (UI base de datos):** `http://localhost:8080` (si está disponible)
- System: PostgreSQL
- Server: db
- Username: postgres
- Password: postgres
- Database: inventory

## Ejecutar tests

```bash
docker compose up -d db

RAILS_ENV=test bin/rails db:test:prepare

bundle exec rspec
```

**Total: 29 examples** - Cobertura completa de endpoints, permisos y casos de error.

---

# 🔐 Autenticación

### Login

```
POST /auth/login
```

Body:
```json
{
  "user": {
    "email": "admin@inventory.com",
    "password": "123456"
  }
}
```

Respuesta:
```json
{
  "message": "Login successful",
  "data": {
    "user": {
      "id": 1,
      "email": "admin@inventory.com",
      "full_name": "Admin Master",
      "role": "plant_manager"
    }
  }
}
```

**El token JWT se envía en el header de respuesta:** `Authorization: Bearer <jwt>`

**Usar el token en peticiones:** Incluir el header `Authorization: Bearer <jwt>` en todas las peticiones autenticadas.

---

# 📦 Endpoints

## 🔐 Auth

| Método | Ruta          | Descripción     |
| ------ | ------------- | -------------- |
| POST   | `/auth/login` | Iniciar sesión |
| DELETE | `/auth/logout`| Cerrar sesión  |

## 🏭 Warehouses

| Método | Ruta                              | Descripción                           |
| ------ | --------------------------------- | ------------------------------------- |
| GET    | `/warehouses`                     | Listar bodegas                        |
| GET    | `/warehouses/:id`                 | Ver detalle                           |
| POST   | `/warehouses`                     | **Crear bodega (solo plant_manager)** |
| PATCH  | `/warehouses/:id`                 | **Editar bodega**                     |
| DELETE | `/warehouses/:id`                 | **Eliminar bodega**                   |
| POST   | `/warehouses/:id/assign_manager`  | Asignar encargado                     |
| POST   | `/warehouses/:id/assign_operator` | Asignar bodeguero                     |
| GET    | `/warehouses/:id/stock`           | Ver stock                             |

## 📦 Products

| Método | Ruta            | Descripción        |
| ------ | --------------- | ------------------ |
| GET    | `/products`     | Listar productos   |
| GET    | `/products/:id` | Ver detalle        |
| POST   | `/products`     | Crear producto     |
| PATCH  | `/products/:id` | Actualizar producto|
| DELETE | `/products/:id` | Eliminar producto  |

## 👥 Users

| Método | Ruta         | Descripción                      |
| ------ | ------------ | -------------------------------- |
| GET    | `/users`     | Listar usuarios                  |
| GET    | `/users/:id` | Ver detalle                      |
| POST   | `/users`     | **Crear usuario (solo plant_manager)** |
| PATCH  | `/users/:id` | **Actualizar usuario**           |
| DELETE | `/users/:id` | **Eliminar usuario**             |

## 📦 Inventory

| Método | Ruta                   | Descripción             |
| ------ | ---------------------- | ----------------------- |
| POST   | `/inventory/entry`     | Registrar entrada       |
| POST   | `/inventory/exit`      | Registrar salida        |
| POST   | `/inventory/transfer`  | Registrar transferencia |
| GET    | `/inventory/movements` | Historial               |

---

# 🔄 Movimientos de Inventario

### Entrada (`POST /inventory/entry`)
```json
{
  "warehouse_id": 1,
  "product_id": 5,
  "quantity": 10
}
```

### Salida (`POST /inventory/exit`)
```json
{
  "warehouse_id": 1,
  "product_id": 5,
  "quantity": 5
}
```
**Nota:** Falla si el stock es insuficiente (retorna 422).

### Transferencia (`POST /inventory/transfer`)
```json
{
  "warehouse_from_id": 1,
  "warehouse_to_id": 3,
  "product_id": 1,
  "quantity": 8
}
```

---

# 🔐 Roles y Permisos

| Rol               | Permisos                                                                               |
| ----------------- | -------------------------------------------------------------------------------------- |
| **plant_manager** | Acceso total. CRUD de usuarios, bodegas y productos. Puede operar en cualquier bodega. |
| **supervisor**    | Solo puede operar en las bodegas donde es encargado.                                   |
| **operator**      | Solo puede operar en las bodegas asignadas.                                            |

---

# 🌱 Seeds

`rails db:seed` crea:
- 1 plant_manager (`admin@inventory.com`)
- 2 supervisores (`supervisor1@inventory.com`, `supervisor2@inventory.com`)
- 3 operadores (`operator1@inventory.com`, `operator2@inventory.com`, `operator3@inventory.com`)
- 3 bodegas (Central, North, South)
- 10 productos
- Stock inicial y movimientos de ejemplo

**Todas las contraseñas: `123456`**

---

# ✅ Supuestos del Diseño

* Cada bodega tiene un encargado (supervisor) → relación 1:N
* Los operadores pueden estar asignados a múltiples bodegas → relación N:N
* Los productos son globales, no exclusivos de una bodega
* El stock se lleva mediante `InventoryItem` (warehouse + product)
* Todos los movimientos se registran en `InventoryMovement`
* No se permite stock negativo
* Las transferencias no requieren aprobación

---

# 🚀 Tecnologías

* Ruby 3.2.2
* Rails 8.1 (API-only)
* PostgreSQL
* Devise + Devise-JWT
* RSpec + FactoryBot
* Docker + Docker Compose

---

# 📚 Recursos Adicionales

* [Documentación de Rails](https://guides.rubyonrails.org/)
* [Devise Documentation](https://github.com/heartcombo/devise)
* [Devise-JWT](https://github.com/waiting-for-dev/devise-jwt)
* [RSpec Documentation](https://rspec.info/)
