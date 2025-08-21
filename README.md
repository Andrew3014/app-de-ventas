# App de Ventas (flu_ventas)

Aplicación Flutter para la gestión de ventas con catálogo de productos, carrito de compras, pedidos e historial, conectada a una base de datos PocketBase.

## Características principales
- Visualización de productos de supermercado.
- Añadir productos a un carrito de compras (manejo de estado local).
- Realizar pedidos y guardarlos en la base de datos remota.
- Ver historial de pedidos por usuario.
- Administración de productos y pedidos (CRUD completo).
- Sincronización robusta con PocketBase.

---

## Requisitos previos
- [Flutter](https://docs.flutter.dev/get-started/install) (recomendado 3.10+)
- [Dart](https://dart.dev/get-dart) (recomendado 3.0+)
- [PocketBase](https://pocketbase.io/) (recomendado 0.18+)
- Tener PocketBase descargado y descomprimido en tu PC.

---

## Instalación y configuración

### 1. Clona el repositorio

```bash
git clone https://github.com/Andrew3014/app-de-ventas.git
cd app-de-ventas
```

### 2. Instala las dependencias de Flutter

```bash
flutter pub get
```

### 3. Inicia PocketBase

Abre una terminal en la carpeta donde descomprimiste PocketBase y ejecuta:

```bash
./pocketbase serve
```

Esto iniciará PocketBase en `http://127.0.0.1:8090`.

> **Nota:** Si quieres acceder desde otro dispositivo o red, usa:
> ```
> ./pocketbase serve --http=0.0.0.0:8090
> ```
> y cambia la URL en el código por la IP de tu PC.

### 4. Crea un usuario de prueba en PocketBase

1. Ingresa al dashboard de PocketBase: [http://127.0.0.1:8090/_/](http://127.0.0.1:8090/_/)
2. Ve a la colección `users` y crea un usuario (puedes usar cualquier email y contraseña).
3. Copia el ID generado para ese usuario.
4. En el código, reemplaza el ID de usuario de prueba en:
   - `lib/screens/carrito_screen.dart`
   - `lib/screens/historial_screen.dart`
   - `lib/screens/pedidos_screen.dart` (si es necesario)

### 5. Poblado de la base de datos con productos de ejemplo

Ejecuta el script para poblar la base de datos con productos de supermercado (desde la PC donde corre PocketBase):

```bash
dart lib/scripts/poblar_db.dart
```

Esto eliminará los productos y pedidos existentes y cargará productos de ejemplo.

### 6. Configura la URL de PocketBase en la app y scripts

- Si usas **emulador Android**, asegúrate que en `lib/services/pocketbase_service.dart` la URL sea:
  ```dart
  final PocketBase pb = PocketBase('http://10.0.2.2:8090');
  ```
- Si usas **dispositivo físico** o accedes desde otra red, usa la IP de tu PC y asegúrate de iniciar PocketBase con `--http=0.0.0.0:8090`:
  ```dart
  final PocketBase pb = PocketBase('http://TU_IP_LOCAL:8090');
  ```
- En el script `lib/scripts/poblar_db.dart`, usa la misma URL que corresponda a tu entorno.

---

## Ejecución de la app

```bash
flutter run
```

La app abrirá en el menú principal. Puedes:
- Ver productos
- Añadir al carrito
- Realizar pedidos
- Ver historial de pedidos
- Administrar productos y pedidos (pantalla de administración)

---

## Notas importantes y solución de problemas
- Si cambias de red y tu IP cambia, actualiza la URL en el código y scripts.
- El usuario de prueba para pedidos debe existir en PocketBase y su ID debe estar en el código.
- Si la app no muestra productos:
  - Verifica que PocketBase esté corriendo y la URL sea correcta.
  - Ejecuta el script de poblar la base de datos.
  - Revisa que el emulador use `10.0.2.2` y el dispositivo físico la IP local.
- Si el emulador/dispositivo no conecta:
  - Verifica que estén en la misma red que la PC.
  - Desactiva el firewall de Windows o permite el puerto 8090.
  - PocketBase debe estar iniciado con `--http=0.0.0.0:8090` para acceso externo.
- Si necesitas cambiar el ID de usuario de prueba, edítalo en los archivos mencionados arriba.

---

## Estructura del proyecto
- `lib/` Código fuente principal (pantallas, modelos, servicios)
- `lib/scripts/poblar_db.dart` Script para poblar la base de datos
- `README.md` Esta guía

---

## Créditos
- Proyecto desarrollado por Andrew Elliot Aguila Vocal
- Basado en Flutter y PocketBase

---

¡Listo! Ahora puedes subir este README a tu repositorio y compartir tu app de ventas.
