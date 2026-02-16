# Pruebas en Postman

## 1. Requisitos previos

### Base de datos MySQL
- MySQL en ejecución (por defecto `localhost:3306`).
- Base de datos creada, por ejemplo: `vet_inventory`.

### Variables de entorno
En la raíz del proyecto debe existir un archivo `.env` con:

```env
DATABASE_URL="mysql://usuario:contraseña@localhost:3306/vet_inventory"
PORT=3000
```

Sustituye `usuario` y `contraseña` por los de tu MySQL.

### Prisma
Si es la primera vez o cambiaste el schema:

```bash
npm run prisma:generate
npm run prisma:push
```

(O `npm run prisma:migrate` si usas migraciones.)

### Arrancar el servidor

**En local:**
```bash
npm run dev
```

**Con Docker:**
```bash
docker build -t veterinaria .
docker run -p 3000:3000 -e DATABASE_URL="mysql://user:pass@host:3306/vet_inventory" veterinaria
```

El servidor quedará en **http://localhost:3000**.

---

## 2. Importar la colección en Postman

1. Abre Postman.
2. **Import** → **Upload Files** → selecciona:
   - `postman/Veterinaria_API.postman_collection.json`
3. La colección **Veterinaria API** aparecerá en el panel izquierdo.

La variable `baseUrl` está definida en la colección como `http://localhost:3000`. Si usas otro puerto o la API en Docker, edita la variable en la colección (Collection → Variables).

---

## 3. Endpoints disponibles

| Método | Ruta | Descripción |
|--------|------|-------------|
| GET | `/health` | Estado del servidor |
| GET | `/categories` | Listar categorías |
| GET | `/categories/:id` | Una categoría |
| POST | `/categories` | Crear categoría |
| PUT | `/categories/:id` | Actualizar categoría |
| DELETE | `/categories/:id` | Borrar categoría |
| GET | `/products` | Listar productos (`?categoryId=1` opcional) |
| GET | `/products/:id` | Un producto (con categoría y últimos movimientos) |
| POST | `/products` | Crear producto |
| PUT | `/products/:id` | Actualizar producto (no permite cambiar stock) |
| DELETE | `/products/:id` | Borrar producto |
| GET | `/movements` | Listar movimientos (`?productId=1` y `?type=ENTRY` opcionales) |
| GET | `/movements/:id` | Un movimiento |
| POST | `/movements` | Crear movimiento (ENTRY, EXIT, ADJUSTMENT) |
| GET | `/entry-invoices` | Listar facturas de entrada |
| GET | `/entry-invoices/:id` | Una factura con ítems y movimientos |
| POST | `/entry-invoices` | Crear factura de entrada (genera movimientos ENTRY y actualiza stock) |

---

## 4. Orden sugerido para probar

1. **Health** → `GET /health` (comprobar que el servidor responde).
2. **Categories** → Crear una categoría (ej. "Medicamentos").
3. **Products** → Crear un producto con `categoryId` de la categoría creada.
4. **Movements** → Crear un movimiento ENTRY o EXIT para ese producto.
5. **Entry Invoices** → Crear una factura con ítems que referencien productos existentes.

En **Create product** y **Create entry invoice** sustituye los IDs (`categoryId`, `productId`) por IDs reales que existan en tu base de datos.
