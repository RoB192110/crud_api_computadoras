# CRUD API Computadoras con Categorías 🖥️📂

Aplicación Flutter que consume una API REST para gestionar un catálogo de **computadoras**.  
Permite realizar operaciones CRUD (Crear, Leer, Actualizar, Eliminar) y ahora incluye:

- **Asignación de categoría** a cada computadora.
- **Filtro por categoría** usando un `DropdownButtonFormField`.
- Interfaz adaptada para **Web** y **Emulador Android**.

---

## 🎯 Objetivo del proyecto

Ampliar la aplicación existente de CRUD para:

1. Asignar una **categoría** a cada producto.
2. Mostrar las categorías disponibles en un **dropdown** al crear/editar.
3. Permitir **filtrar productos por categoría** desde la pantalla principal.

---

## 🧱 Funcionalidades principales

- Listar todas las computadoras.
- Crear nuevas computadoras (nombre, marca, precio, categoría).
- Editar computadoras existentes.
- Eliminar computadoras.
- Seleccionar categoría desde un `DropdownButtonFormField`.
- Filtrar la lista por categoría seleccionada.
- Interfaz con tarjetas y estilo moderno.

---

## 🛠️ Tecnologías usadas

- **Flutter** 3.x
- **Dart**
- **Provider** para gestión de estado
- **HTTP** para consumo de API REST
- **Firebase Realtime Database** como backend (endpoint tipo REST)

---

## 📁 Estructura relevante del proyecto

```text
lib/
 ├─ main.dart
 ├─ core/
 │   └─ features/
 │       └─ computers/
 │           ├─ data/
 │           │   ├─ computer_model.dart
 │           │   ├─ computer_remote_data_source.dart
 │           │   └─ computer_repository_impl.dart
 │           ├─ domain/
 │           │   ├─ computer.dart
 │           │   ├─ category.dart
 │           │   └─ computer_repository.dart
 │           └─ presentation/
 │               ├─ pages/
 │               │   └─ computer_list_page.dart
 │               └─ state/
 │                   └─ computer_notifier.dart
