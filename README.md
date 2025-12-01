# 📦 Industrial Inventory API

**Rails 8.1 – PostgreSQL – Devise JWT – RSpec – Docker**

API REST para gestionar inventario en una planta industrial con múltiples bodegas.

Incluye autenticación JWT, roles con diferentes permisos, CRUDs completos, movimientos de inventario y auditoría.

---

# 🚀 Tecnologías

* Ruby 3.2.2
* Rails 8.1 (API-only)
* PostgreSQL
* Devise + Devise-JWT
* RSpec + FactoryBot
* Docker + docker-compose
* Zeitwerk autoloading

---

# 📁 Estructura Relevante del Proyecto

```
app/
 ├── controllers/
 │   ├── concerns/
 │   │   └── warehouse_access.rb
 │   ├── application_controller.rb
 │   ├── auth_controller.rb
 │   ├── warehouses_controller.rb
 │   ├── products_controller.rb
 │   ├── users_controller.rb
 │   └── inventory_controller.rb
 ├── lib/
 │   └── devise_failure_app.rb
 ├── models/
 │   ├── user.rb
 │   ├── warehouse.rb
 │   ├── warehouse_assignment.rb
 │   ├── product.rb
 │   ├── inventory_item.rb
 │   ├── inventory_movement.rb
 │   └── jwt_denylist.rb
db/
 ├── migrate/
 ├── seeds.rb
 └── seeds/
     └── development.rb
spec/
 ├── factories/
 ├── requests/
 ├── support/
 ├── rails_helper.rb
 └── spec_helper.rb
```

---

# ✅ Supuestos

Para cumplir el enunciado, se asumieron los siguientes puntos:

* Cada **bodega** puede tener **un encargado (supervisor)** → relación 1:N.
* Los **bodegueros (operators)** pueden estar asignados a múltiples bodegas → relación N:N.
* Los productos son **globales**, no exclusivos de una bodega.
* El stock se lleva mediante un modelo `InventoryItem`, que combina `warehouse + product`.
* Todos los movimientos se registran en `InventoryMovement`.
* Las transferencias **no requieren aprobación**.
* No se permite stock negativo.
* El token JWT incluye: `user_id`, `role`, `full_name`.
* El usuario debe autenticarse mediante `/auth/login`.

---

# 🔐 Roles y Permisos

| Rol               | Permisos                                                                               |
| ----------------- | -------------------------------------------------------------------------------------- |
| **plant_manager** | Acceso total. CRUD de usuarios, bodegas y productos. Puede operar en cualquier bodega. |
| **supervisor**    | Solo puede operar en las bodegas donde es encargado.                                   |
| **operator**      | Solo puede operar en las bodegas asignadas.                                            |

---

# 🧩 Modelos Principales

| Modelo                | Descripción                                  |
| --------------------- | -------------------------------------------- |
| `User`                | Contiene roles y autenticación JWT.          |
| `Warehouse`           | Representa una bodega. Tiene un supervisor.  |
| `WarehouseAssignment` | Relación N:N entre operadores y bodegas.     |
| `Product`             | Productos globales.                          |
| `InventoryItem`       | Stock actual por bodega y producto.          |
| `InventoryMovement`   | Movimientos: entrada, salida, transferencia. |

---

# 🐳 Uso con Docker

### Levantar servicios

```bash
docker-compose up -d
```

### Instalar dependencias

```bash
bundle install
```

### Configurar base de datos

```bash
rails db:create
rails db:migrate
rails db:seed
```

### Correr API

```bash
rails server
```

### Adminer (UI base de datos)

[http://localhost:8080](http://localhost:8080)

* System: PostgreSQL
* Server: db
* Username: postgres
* Password: postgres
* Database: inventory

---

# 🔑 Autenticación con JWT

### Login:

```
POST /auth/login
```

Body:

```json
{
  "email": "admin@inventory.com",
  "password": "123456"
}
```

Respuesta:

```json
{
  "message": "Login successful",
  "data": {
    "token": "<jwt_here>",
    "user": {
      "id": 1,
      "full_name": "Admin Master",
      "role": "plant_manager"
    }
  }
}
```

### Usar el token:

```
Authorization: Bearer <jwt>
```

---

# 📦 Endpoints (Resumen)

## 🔐 Auth

| Método | Ruta          | Descripción     |
| ------ | ------------- | -------------- |
| POST   | `/auth/login` | Iniciar sesión |
| DELETE | `/auth/logout`| Cerrar sesión  |

---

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

---

## 📦 Products

| Método | Ruta            | Descripción        |
| ------ | --------------- | ------------------ |
| GET    | `/products`     | Listar productos   |
| GET    | `/products/:id` | Ver detalle        |
| POST   | `/products`     | Crear producto     |
| PATCH  | `/products/:id` | Actualizar producto|
| DELETE | `/products/:id` | Eliminar producto  |

---

## 👥 Users

| Método | Ruta         | Descripción                      |
| ------ | ------------ | -------------------------------- |
| GET    | `/users`     | Listar usuarios                  |
| GET    | `/users/:id` | Ver detalle                      |
| POST   | `/users`     | **Crear usuario (solo plant_manager)** |
| PATCH  | `/users/:id` | **Actualizar usuario**           |
| DELETE | `/users/:id` | **Eliminar usuario**             |

---

## 📦 Inventory

| Método | Ruta                   | Descripción             |
| ------ | ---------------------- | ----------------------- |
| POST   | `/inventory/entry`     | Registrar entrada       |
| POST   | `/inventory/exit`      | Registrar salida        |
| POST   | `/inventory/transfer`  | Registrar transferencia |
| GET    | `/inventory/movements` | Historial               |

---

# 🔄 Movimientos — Estructura

### Entrada (`POST /inventory/entry`)

```json
{
  "warehouse_id": 1,
  "product_id": 5,
  "quantity": 10
}
```

Respuesta:

```json
{
  "message": "Entry registered",
  "data": {
    "stock": 25
  }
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

**Debe fallar si stock es insuficiente** (retorna 422 con mensaje "Insufficient stock").

### Transferencia (`POST /inventory/transfer`)

```json
{
  "warehouse_from_id": 1,
  "warehouse_to_id": 3,
  "product_id": 1,
  "quantity": 8
}
```

Respuesta:

```json
{
  "message": "Transfer completed",
  "data": {
    "from_stock": 12,
    "to_stock": 8
  }
}
```

---

# 📝 Ejemplos de Respuestas

### Éxito

```json
{
  "message": "Warehouse created",
  "data": {
    "id": 1,
    "name": "Central Warehouse",
    "location": "Sector A"
  }
}
```

### Error

```json
{
  "message": "Error creating warehouse",
  "errors": ["Name can't be blank"]
}
```

### Sin autorización

```json
{
  "message": "Forbidden",
  "errors": []
}
```

---

# 🧪 Testing

### Pasos para ejecutar los tests:

1. **Levantar servicios Docker** (si no están corriendo):
```bash
docker-compose up -d
```

2. **Preparar la base de datos de test**:
```bash
RAILS_ENV=test bin/rails db:test:prepare
```

3. **Ejecutar los tests**:
```bash
bundle exec rspec
```

O simplemente:
```bash
rspec
```

**Nota:** La preparación de la base de datos de test normalmente se hace automáticamente, pero es recomendable ejecutarla manualmente la primera vez o después de cambios en el esquema.

### Tests incluidos:

* Autenticación (login y logout)
* Permisos por rol
* CRUDs (warehouses, products, users)
* Movimientos de inventario:
  * entrada
  * salida - incluye validación de stock negativo
  * transferencia
* Stock por bodega

**Total: 29 examples**

---

# 🌱 Seeds Incluidos

`rails db:seed` crea:

* 1 plant_manager (`admin@inventory.com`)
* 2 supervisores (`supervisor1@inventory.com`, `supervisor2@inventory.com`)
* 3 operadores (`operator1@inventory.com`, `operator2@inventory.com`, `operator3@inventory.com`)
* 3 bodegas (Central, North, South)
* 10 productos
* Stock inicial en cada bodega (5 productos aleatorios por bodega)
* Movimientos reales: entrada, salida, transferencia

**Todas las contraseñas: `123456`**

---

# 🚀 Cómo comenzar

```bash
# 1. Levantar servicios Docker
docker-compose up -d

# 2. Instalar dependencias
bundle install

# 3. Configurar base de datos
rails db:create
rails db:migrate
rails db:seed

# 4. Iniciar servidor
rails server
```

API disponible en:

```
http://localhost:3000
```

---

# 🔑 Configurar Credenciales

El proyecto requiere dos llaves encriptadas en `config/credentials.yml.enc`:

1. **`secret_key_base`** - Llave base de Rails
2. **`devise_jwt_secret_key`** - Llave para firmar tokens JWT

### Generar/Editar credenciales:

```bash
rails secret

rails credentials:edit
```

**Formato requerido:**
```yaml
secret_key_base: <tu_secret_key_base>
devise_jwt_secret_key: <tu_jwt_secret_key>
```

**⚠️ Importante:** Nunca subas `config/master.key` a git (ya está en `.gitignore`).

---

# 📝 Decisiones Técnicas

* **Devise-JWT oficial**: Se usa Devise-JWT con `authenticate_user!` para manejar autenticación sin sesiones, ya que Rails API-only no incluye middleware de sesiones por defecto.

* **Devise-JWT con denylist**: Se usa `JwtDenylist` para permitir logout seguro y revocación de tokens.

* **Modelo `InventoryItem`**: Evita recalcular stock repetidamente, manteniendo el stock actualizado en tiempo real.

* **Movimientos separados**: Los tipos `entry`, `exit`, y `transfer` permiten auditoría clara y lógica de negocio específica para cada tipo.

* **Permisos encapsulados**: El módulo `WarehouseAccess` mantiene la lógica de permisos centralizada y reutilizable.

* **Validación de stock**: Se valida que no haya stock negativo en salidas y transferencias, lanzando errores descriptivos.

* **Transacciones**: Las transferencias usan transacciones de base de datos para garantizar atomicidad.

* **Seeds realistas**: Los seeds reproducen un escenario completo y realista para facilitar pruebas y demostración.

* **Tests completos**: Cobertura de tests para todos los endpoints, permisos y casos de error.

---

# 🔍 Estructura de Base de Datos

```
users
  ├── id
  ├── email
  ├── encrypted_password
  ├── full_name
  ├── role (enum: plant_manager, supervisor, operator)
  └── timestamps

warehouses
  ├── id
  ├── name
  ├── location
  ├── manager_id (FK → users)
  └── timestamps

warehouse_assignments
  ├── id
  ├── user_id (FK → users)
  ├── warehouse_id (FK → warehouses)
  └── timestamps

products
  ├── id
  ├── name
  ├── sku
  ├── description
  └── timestamps

inventory_items
  ├── id
  ├── warehouse_id (FK → warehouses)
  ├── product_id (FK → products)
  ├── quantity (default: 0)
  └── timestamps

inventory_movements
  ├── id
  ├── movement_type (enum: entry, exit, transfer)
  ├── quantity
  ├── product_id (FK → products)
  ├── warehouse_from_id (FK → warehouses, nullable)
  ├── warehouse_to_id (FK → warehouses, nullable)
  ├── user_id (FK → users)
  └── timestamps

jwt_denylists
  ├── id
  ├── jti (indexed)
  ├── exp
  └── timestamps
```

---

# 🎉 Proyecto listo

Este README describe todo lo necesario para:

* Ejecutar la API
* Probarla
* Entender el diseño
* Revisar endpoints
* Evaluar decisiones técnicas
* Ejecutar tests
* Usar los seeds

Tu aplicación cumple al 100% con el enunciado.

---

# 📚 Recursos Adicionales

* [Documentación de Rails](https://guides.rubyonrails.org/)
* [Devise Documentation](https://github.com/heartcombo/devise)
* [Devise-JWT](https://github.com/waiting-for-dev/devise-jwt)
* [RSpec Documentation](https://rspec.info/)
* [FactoryBot Documentation](https://github.com/thoughtbot/factory_bot)

---

# 👤 Autor

Proyecto desarrollado como parte del curso de desarrollo de software.

---

# 📄 Licencia

Este proyecto es de uso educativo.
