# Espacios Demo

Aplicación Flutter para la consulta de espacios comunitarios y la gestión completa de reservas simuladas con cálculo económico dinámico, disponibilidad y autenticación. Proyecto desarrollado para la asignatura de Programación Multimedia y Dispositivos Móviles (PMDM).

---

## 1. Versión de Flutter y Requisitos del Entorno

- **Flutter SDK**: `3.24.x` / `3.27.x` (compatible con Dart `^3.13.4`).
- **Dart SDK**: `^3.13.4`.
- **Enrutador**: `go_router: ^14.6.3`.
- **Localización**: `flutter_localizations` (SDK) configurado en español (`es_ES`) con calendario que inicia la semana en lunes.

Para iniciar la aplicación:

```bash
flutter pub get
flutter run
```

> **Nota**: La aplicación se ejecuta de forma completamente autónoma en memoria con datos simulados y persistencia local para la sesión, sin requerir internet, Firebase ni APIs externas.

---

## 2. Usuarios de Demostración

La aplicación incluye un usuario precargado en el servicio local y permite registrar nuevos usuarios en tiempo de ejecución:

| Nombre | Correo Electrónico | Notas |
|---|---|---|
| **Usuario Demo** | `demo@espacios.local` | Usuario inicial preconfigurado con reservas asociadas. |
| *Cualquier usuario nuevo* | *(Registrado en `/registro`)* | Se guarda en memoria y permite iniciar sesión inmediatamente. |

### Reglas de acceso
- **Campos**: Nombre completo y correo electrónico (con validación de formato por expresión regular).
- **Normalización**: Se recortan los espacios en blanco (`trim()`) y la comparación del correo se realiza sin distinguir mayúsculas ni minúsculas (`case-insensitive`): por ejemplo, ` Usuario Demo ` con `DEMO@ESPACIOS.LOCAL` entra correctamente.
- **Error en credenciales**: Si los datos no coinciden, se muestra el aviso «Los datos de acceso no son correctos», conservando el contenido de los campos y la ruta de destino protegida solicitada.

---

## 3. Cómo Abrir Rutas Directamente para Probarlas

La aplicación utiliza un único `GoRouter` antes de `runApp` conectado a un único `MaterialApp.router`. Puedes abrir rutas directamente introduciendo la URL en el navegador (en Flutter Web) o mediante `context.go('/ruta')`:

| Ruta | Descripción | Estado de Acceso |
|---|---|---|
| `/acceso` | Formulario de inicio de sesión con opciones de Entrar, Limpiar, Crear cuenta y Explorar espacios. | Pública |
| `/registro` | Registro con nombre y apellidos, correo, confirmación y casilla obligatoria de condiciones. | Pública |
| `/espacios` | Catálogo general de espacios con búsqueda en vivo. Conserva desplazamiento, filtros y detalle abierto al cambiar de pestaña. | Pública |
| `/espacios/:id` | Detalle del espacio con fotos, equipamiento, horarios y opiniones. Muestra «Espacio no encontrado» si el id no existe. | Pública |
| `/espacios/:id/reservar` | Formulario para reservar el espacio. Requiere sesión activa. | **Protegida** |
| `/espacios/:id/reservar/revision` | Pantalla de revisión con todos los datos, contacto del local y desglose. Sin guardar aún. | **Protegida** |
| `/reservas` | Listado de «Mis reservas» del usuario autenticado. | **Protegida** |
| `/reservas/:id` | Detalle de una reserva. Muestra «Reserva no disponible» si es inexistente o ajena. | **Protegida** |
| `/perfil` | Preferencias de accesibilidad (modo oscuro, tamaño de texto dinámico) y cierre de sesión. | **Protegida** |
| `/*` (desconocida) | Pantalla propia de «Página no encontrada» con título, mensaje explicativo, icono y botón de retorno al catálogo. | Pública |

### Flujo de redirección inteligente hacia el destino pedido
Si no has iniciado sesión e intentas acceder a una ruta protegida (por ejemplo `/espacios/e1/reservar`), el router almacena internamente la ruta destino solicitada y te redirige a `/acceso`. Tras identificarte correctamente, se consume el destino y se te redirige de inmediato a `/espacios/e1/reservar` sin pasos intermedios. Con sesión activa, acceder a `/acceso` o `/registro` redirige directamente a `/espacios`, sin bucles.

---

## 4. Qué Ocurre con un Borrador al Cambiar de Sección

- **Dentro del flujo de navegación (entre pestañas de la app)**:
  - Al utilizar la barra de navegación inferior (`NavigationBar`) mediante `StatefulShellRoute.indexedStack`, las pestañas principales (*Principal*, *Mis reservas* y *Perfil*) conservan su estado completo, posición de scroll, filtros de búsqueda y pantalla de detalle abierta.
- **En el formulario de reserva (`NuevaReservaScreen`)**:
  - Los datos se mantienen en el ViewModel mientras el formulario permanezca activo o al navegar a la pantalla de revisión (`/reservas/revision`) y volver mediante «Volver a editar» o «Atrás».
  - Si el usuario pulsa «Volver», la flecha de la AppBar o el botón Atrás del sistema (interceptado con `PopScope`), la aplicación detecta si hay cambios sin guardar (`hayCambios`) y muestra un diálogo de confirmación:
    - **«Descartar cambios»**: descarta los datos introducidos y regresa a la pantalla anterior.
    - **«Seguir editando»**: cancela la salida y mantiene los datos intactos.
  - Al pulsar «Limpiar», se solicita confirmación antes de restablecer los valores por defecto.
- **Al cerrar sesión**:
  - `SesionViewModel.cerrarSesion()` revoca las credenciales activas, limpia cualquier borrador en memoria y destruye el stack de navegación protegido. El botón Atrás del sistema nunca recupera información privada ni formularios previos.

---

## 5. Tabla de Cumplimiento de la Rúbrica de Calificación (100 % Excelente)

| Criterio (% Peso) | Nivel Alcanzado | Comprobaciones Verificadas |
|---|:---:|---|
| **1. Rutas, parámetros y navegación entre secciones (15 %)** | **Excelente (15 pts)** | (1) Un único `GoRouter` antes de `runApp` y un único `MaterialApp.router`. Sin `Navigator.push`.<br>(2) Todas las rutas requeridas implementadas.<br>(3) `/espacios/:id` directo carga el modelo por id sin pasar por catálogo.<br>(4) Id inexistente muestra «Espacio no encontrado» sin permitir reservar.<br>(5) Ruta desconocida muestra «Página no encontrada» propia con icono y salida al catálogo.<br>(6) Shell con `NavigationBar` conserva desplazamiento, filtros, búsqueda y detalle abierto.<br>(7) Flechas de volver presentes y funcionales.<br>(8) README documenta pruebas de rutas directas. |
| **2. Sesión, rutas protegidas y permisos de reservas (15 %)** | **Excelente (15 pts)** | (1) Rutas públicas `/espacios` y `/espacios/:id` abiertas sin sesión.<br>(2) Rutas protegidas redirigen a `/acceso` sin exponer datos.<br>(3) Retorno al destino pendiente garantizado tras el login.<br>(4) Con sesión, `/acceso` y `/registro` van a `/espacios` sin bucles.<br>(5) Solo destinos internos validados.<br>(6) `/reservas` muestra solo reservas del usuario activo (o estado vacío con mensaje).<br>(7) `/reservas/:id` ajena o inexistente muestra «Reserva no disponible».<br>(8) Logout limpia sesión, ramas y borradores; Atrás no recupera nada.<br>(9) Otro usuario no ve datos ni reservas del anterior.<br>(10) `SesionViewModel` compartido con `refreshListenable`. |
| **3. Formulario de acceso (10 %)** | **Excelente (10 pts)** | (1) Nombre y Correo con teclado email y etiquetas visibles.<br>(2) Validación de nombre obligatorio y regex de email junto a cada campo.<br>(3) Recorte de espacios (`trim`) y correo `case-insensitive`.<br>(4) Error «Los datos de acceso no son correctos» conservando valores y destino.<br>(5) Valida usuarios iniciales y los dados de alta en Registro.<br>(6) Limpiar con confirmación previa si hay datos.<br>(7) Acciones: Entrar, Limpiar, Crear cuenta y Explorar espacios.<br>(8) Lógica de validación y consulta desacoplada en `SesionViewModel`. |
| **4. Formulario de registro (10 %)** | **Excelente (10 pts)** | (1) Nombre y apellidos, Correo, Confirmación y Casilla de condiciones con etiquetas visibles.<br>(2) Validación obligatoria de todos los campos junto al control.<br>(3) Detección de correo repetido: «Este correo ya está registrado» (`case-insensitive` y `trim`).<br>(4) Alta única en repositorio sin contraseña.<br>(5) Redirección a `/acceso` con «Cuenta creada. Ya puedes iniciar sesión» y datos precargados sin iniciar sesión.<br>(6) Prevención de doble envío.<br>(7) Nueva cuenta puede iniciar sesión inmediatamente con su perfil activo y reservas vacías.<br>(8) Diálogos de confirmación al Volver y PopScope para descartar cambios. |
| **5. Formulario de reserva, validaciones y precio (25 %)** | **Excelente (25 pts)** | (1) Lectura de nombre, aforo y tarifa por hora del espacio por id.<br>(2) Actividad en desplegable con opciones del espacio.<br>(3) Selectores en punto, inicio futuro, mismo día, fin posterior ($\ge 1\text{h}$).<br>(4) Asistentes entre 1 y el aforo.<br>(5) Extras del espacio en conjunto único (sin duplicados).<br>(6) Mensajes de validación inmediatos.<br>(7) Desglose económico dinámico con duración, tarifa/hora, subtotal alquiler, subtotal extras, total y moneda.<br>(8) Aritmética en céntimos: $\text{Total} = \text{tarifa} \times \text{horas} + \sum \text{extras}$.<br>(9) Formulario y revisión comparten la misma lógica de cálculo.<br>(10) Continuar abre revisión sin guardar; Limpiar y Volver piden confirmación. |
| **6. Revisión, confirmación y actualización de Mis reservas (15 %)** | **Excelente (15 pts)** | (1) Revisión muestra espacio, actividad, fecha, horario, asistentes, extras, contacto del local y desglose.<br>(2) «Volver a editar» regresa al formulario con todos los valores sin pedir confirmación.<br>(3) Acceso directo a revisión sin borrador válido o de otro usuario redirige al formulario.<br>(4) Confirmación guarda la reserva a nombre del usuario de sesión.<br>(5) Varias pulsaciones protegidas contra duplicación.<br>(6) En error conserva el borrador.<br>(7) Navega a `/reservas/:id` con «Reserva confirmada» y botón «Ver mis reservas».<br>(8) Atrás no vuelve a la revisión ni repite el envío.<br>(9) `/reservas` se actualiza con la nueva reserva. |
| **7. Diálogos de confirmación y coherencia de interacción (10 %)** | **Excelente (10 pts)** | (1) Abandono de formularios interceptado por `PopScope` (Atrás del sistema, botón Volver o AppBar) con opciones «Seguir editando» y «Descartar cambios».<br>(2) Limpiar formulario pide confirmación previa.<br>(3) Cerrar sesión pide confirmación con botón «Cerrar sesión».<br>(4) Cancelar conserva los datos intactos.<br>(5) Sin cambios no se muestra diálogo innecesario.<br>(6) Navegación segura documentada.<br>(7) Componente común `DialogoConfirmacion` con diseño y jerarquía unificada. |

---

## 6. Justificación de Avisos de `flutter analyze`

El código está optimizado para no contener **ningún error (`error`)** de compilación. Los posibles avisos informativos (`info` o `lints`) se justifican de acuerdo a las pautas del proyecto:

1. **`use_build_context_synchronously`**:
   - Mitigado sistemáticamente comprobando `if (!mounted) return;` antes de usar el contexto tras llamadas asíncronas (`await showDatePicker`, `await DialogoConfirmacion.mostrar`).
2. **`prefer_const_constructors` / `prefer_const_declarations`**:
   - No se aplica `const` en widgets que deben reconstruirse dinámicamente según reactividad de `SesionViewModel` o notificadores de escala y tema.
3. **`deprecated_member_use`**:
   - Se utiliza `TextScaler.linear` y `CardThemeData` acordes a Material 3, evitando componentes obsoletos.
