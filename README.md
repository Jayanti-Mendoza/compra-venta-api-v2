# 💲 Compra-Venta API v2

API RESTful desarrollada con **Laravel 10** para la gestión completa de un sistema de **compras y ventas**, con autenticación JWT vía **Sanctum**, documentación **Swagger (OpenAPI 3)** y soporte de archivos multimedia (fotos, códigos QR y códigos de barras).

---

## 🚀 Tecnologías principales

| Categoría             | Herramienta / Librería                                                      |
| --------------------- | --------------------------------------------------------------------------- |
| **Framework**         | [Laravel 10](https://laravel.com/)                                          |
| **Autenticación**     | [Laravel Sanctum](https://laravel.com/docs/10.x/sanctum)                    |
| **Documentación API** | [L5-Swagger (OpenAPI 3)](https://github.com/DarkaOnLine/L5-Swagger)         |
| **Frontend base**     | [Laravel Breeze](https://laravel.com/docs/10.x/starter-kits#breeze)         |
| **Base de datos**     | MySQL                                                                       |
| **Códigos QR**        | [Simple QrCode](https://github.com/SimpleSoftwareIO/simple-qrcode)          |
| **Códigos de barras** | [Picqer Barcode Generator](https://github.com/picqer/php-barcode-generator) |
| **Logs**              | Laravel Log + Monolog                                                       |
| **Almacenamiento**    | Laravel Storage (disco `public`)                                            |

---

## 🧹 Estructura del proyecto

```bash
compra-venta-api-v2/
│
├── app/
│   ├── Http/
│   │   └── Controllers/API/        # Controladores de API (Users, Customers, Products, etc.)
│   ├── Models/                     # Modelos con relaciones
│   └── ...
│
├── public/
│   └── storage/                    # Enlace simbólico a storage/app/public
│
├── storage/
│   └── app/public/
│       ├── users/                  # Fotos de usuarios
│       ├── suppliers/              # Fotos de proveedores
│       ├── customers/              # Fotos de clientes
│       ├── products/               # Imágenes de productos
│       ├── barcodes/               # Códigos de barras en PNG
│       └── qrcodes/                # Códigos QR en SVG
│
├── routes/
│   └── api.php                     # Rutas protegidas con Sanctum
│
├── config/
│   └── l5-swagger.php              # Configuración Swagger personalizada
│
└── README.md
```

---

## ⚙️ Instalación y configuración

### 1️⃣ Clonar el repositorio

```bash
git clone https://github.com/tuusuario/compra-venta-api-v2.git
cd compra-venta-api-v2
```

### 2️⃣ Instalar dependencias

```bash
composer install
npm install && npm run dev
```

### 3️⃣ Configurar el entorno

Copia el archivo `.env.example` y actualiza las variables necesarias:

```bash
cp .env.example .env
php artisan key:generate
```

Asegúrate de configurar correctamente tu conexión MySQL:

```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=compra_venta_v2
DB_USERNAME=root
DB_PASSWORD=
```

Y agrega las variables para Swagger:

```env
L5_SWAGGER_CONST_HOST=http://localhost:8000
```

---

## 🧠 Instalaciones iniciales

### 🔹 Laravel Breeze (Frontend y autenticación básica)

```bash
composer require laravel/breeze --dev
php artisan breeze:install api
npm install && npm run dev
```

### 🔹 Swagger (documentación automática)

```bash
composer require "darkaonline/l5-swagger"
php artisan vendor:publish --provider "L5Swagger\L5SwaggerServiceProvider"
php artisan l5-swagger:generate
```

### 🔹 Códigos QR y de barras

```bash
composer require simplesoftwareio/simple-qrcode
composer require picqer/php-barcode-generator
```

---

## 🔐 Autenticación

La API utiliza **Laravel Sanctum**.
Cada usuario obtiene un **token personal** tras iniciar sesión en `/api/login`,
y debe incluirlo en el encabezado de las solicitudes protegidas:

```bash
Authorization: Bearer TU_TOKEN_AQUI
```

---

## 📚 Endpoints principales

| Entidad                  | Ruta Base            | Descripción                                                               |
| ------------------------ | -------------------- | ------------------------------------------------------------------------- |
| 👨‍💼 **Usuarios**           | `/api/users`         | CRUD completo de usuarios con subida de foto y roles                      |
| 🧩 **Roles**              | `/api/roles`         | Gestión de roles del sistema                                              |
| 📄 **Tipos de documento** | `/api/tipodocumento` | Tipos de documentos usados en compras y ventas                            |
| 👥 **Clientes**           | `/api/customers`     | CRUD completo de clientes con foto                                        |
| 🏢 **Proveedores**        | `/api/suppliers`     | CRUD completo de proveedores con foto                                     |
| 📦 **Productos**          | `/api/products`      | CRUD completo + generación automática de código de barras y QR            |
| 🛒 **Compras**            | `/api/purchases`     | Registro de compras con PDF automático y detalle asociado                 |
| 💰 **Ventas**             | `/api/sales`         | Registro de ventas con PDF automático y detalle asociado                  |
| 📊 **Inventario**         | `/api/inventories`   | Listado y detalle de movimientos de inventario (con filtro por fechas)    |
| 💸 **Transacciones**      | `/api/transactions`  | Registro de movimientos financieros (compras y ventas) + detalle asociado |
| 📈 **Dashboard**          | `/api/dashboard/...` | Estadísticas globales y datos para gráficos (ventas, compras, top, etc.)  |

---

### 🔹 Subrutas del Dashboard

| Endpoint                                       | Descripción                                                  |
| ---------------------------------------------- | ------------------------------------------------------------ |
| `/api/dashboard/chart-data`                    | Totales de ventas y compras de los últimos 6 meses           |
| `/api/dashboard/stats`                         | Indicadores generales (categorías, productos, ventas, etc.)  |
| `/api/dashboard/product-distribution`          | Top 5 productos más vendidos y más comprados                 |
| `/api/dashboard/top-customers-suppliers`       | Top 5 clientes y proveedores por monto total                 |
                          |

---

## 📞 Documentación API (Swagger)

Generar documentación:

```bash
php artisan l5-swagger:generate
```

Luego abrir en el navegador:

```
http://localhost:8000/api/documentation
```

Allí encontrarás todos los endpoints documentados con ejemplos, parámetros y respuestas.

---

## 📦 Generación de códigos QR y de barras

Cada producto nuevo genera automáticamente:

* 📊 **Código de barras**:
  Guardado como imagen PNG en `storage/app/public/barcodes/{id}.png`.

* 🔳 **Código QR**:
  Guardado como archivo SVG en `storage/app/public/qrcodes/{id}.svg`.

Ambos archivos se registran automáticamente en los campos `barcode` y `qrcode` de la tabla `products`.

---

## 🧮 Comandos útiles

```bash
php artisan migrate          # Ejecutar migraciones
php artisan db:seed          # Poblar base de datos
php artisan storage:link     # Crear enlace público para archivos
php artisan serve            # Iniciar servidor local
php artisan l5-swagger:generate  # Actualizar documentación Swagger
```

---

## 🧠 Buenas prácticas

✅ Mantén las rutas dentro de grupos `auth:sanctum`.
✅ Usa logs para seguimiento de errores (`storage/logs/laravel.log`).
✅ No expongas claves API ni tokens en el repositorio.
✅ Usa `php artisan config:cache` y `php artisan route:cache` para optimizar rendimiento.

---

## ✨ Créditos

Proyecto desarrollado por **AnderCode** 🧠
Integrando tecnologías modernas para APIs profesionales con Laravel.
📧 Contacto: [davisanderson87@gmail.com](mailto:davisanderson87@gmail.com)

---
