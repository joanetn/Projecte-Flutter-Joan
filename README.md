# Espacios Demo

Aplicación Flutter para la consulta de espacios comunitarios y la gestión de reservas simuladas. Proyecto desarrollado para la asignatura de Programación Multimedia y Dispositivos Móviles (PMDM).

## Descripción del proyecto

La aplicación permite explorar un catálogo de espacios disponibles, consultar su información detallada (aforo, tarifas, horarios, equipamiento, actividades y opiniones) y realizar reservas simuladas con cálculo dinámico de precios.

Para preparar la entrevista, consulta la [guía del proyecto y sus funciones](./GUIA_ENTREVISTA.md).

### Funcionalidades principales

- **Autenticación simulada**: Inicio de sesión y registro de nuevos usuarios en memoria, con validación de formularios y gestión de sesión compartida.
- **Catálogo y detalle de espacios**: Listado con búsqueda en tiempo real y vista de detalle con galería de imágenes, servicios extras y opiniones.
- **Gestión de reservas**: Formulario de reserva con selección de fecha, franja horaria, número de asistentes y servicios adicionales, además de una pantalla de revisión previa antes de confirmar.
- **Mis reservas**: Listado de reservas asociadas al usuario autenticado y vista de detalle de cada reserva.
- **Perfil y accesibilidad**: Ajustes de modo oscuro, tamaño de texto dinámico y cierre de sesión.

## Arquitectura y estructura de `lib/`

El proyecto sigue una arquitectura **MVVM** dividida en tres capas principales (`domain`, `data` y `ui`):

```text
lib/
├── main.dart                          # Punto de entrada, tema global y MaterialApp.router
├── domain/
│   └── models/                        # Entidades de dominio puras
│       ├── espacio.dart               # Modelo de espacio (aforo, tarifa, horario, servicios)
│       ├── reserva.dart               # Modelo de reserva y estados (pendiente, confirmada, cancelada)
│       ├── servicio_extra.dart        # Servicios adicionales contratables
│       └── usuario.dart               # Modelo de usuario
├── data/
│   ├── models/                        # DTOs (Data Transfer Objects)
│   │   ├── espacio_dto.dart
│   │   ├── reserva_dto.dart
│   │   ├── servicio_extra_dto.dart
│   │   └── usuario_dto.dart
│   ├── services/                      # Fuentes de datos locales en memoria
│   │   ├── datos_simulados_service.dart
│   │   ├── espacios_local_service.dart
│   │   ├── reservas_local_service.dart
│   │   └── usuarios_local_service.dart
│   └── repositories/                  # Repositorios que mapean DTOs a modelos de dominio
│       ├── espacios_repository.dart
│       ├── reservas_repository.dart
│       └── usuarios_repository.dart
└── ui/
    ├── acceso/
    │   └── ui/                        # Pantallas de inicio de sesión y registro
    │       ├── components/
    │       │   ├── login/
    │       │   │   ├── login_acciones.dart
    │       │   │   ├── login_ayuda_demo.dart
    │       │   │   ├── login_campos.dart
    │       │   │   └── login_identidad.dart
    │       │   ├── registro/
    │       │   │   ├── registro_acciones.dart
    │       │   │   ├── registro_campos.dart
    │       │   │   └── registro_condiciones.dart
    │       │   └── shared/
    │       │       └── mensaje_formulario.dart
    │       ├── login_screen.dart
    │       └── registro_screen.dart
    ├── components/                    # Componentes reutilizables de formularios
    │   └── selector.dart
    ├── core/                          # Infraestructura común de la interfaz
    │   ├── app_contenedor.dart        # Contenedor singleton de servicios y repositorios
    │   ├── app_router.dart            # Configuración de GoRouter, rutas y redirecciones
    │   ├── sesion_viewmodel.dart      # ViewModel compartido de sesión (ChangeNotifier)
    │   └── ui/                        # Widgets y estilos base
    │       ├── components/
    │       │   ├── navigation/
    │       │   │   └── main_navigation_bar.dart
    │       │   └── not_found/
    │       │       └── not_found_content.dart
    │       ├── button.dart
    │       ├── dialogo_confirmacion.dart
    │       ├── espacio_tarjeta.dart
    │       ├── main_shell_screen.dart # Shell principal con NavigationBar
    │       ├── not_found_screen.dart
    │       ├── reserva_tarjeta.dart
    │       └── tema_app.dart          # Paleta de colores y ThemeData
    ├── espacios/
    │   ├── ui/                        # Catálogo y detalle de espacios
    │   │   ├── components/
    │   │   │   ├── catalogo/
    │   │   │   │   ├── catalogo_busqueda.dart
    │   │   │   │   ├── catalogo_cabecera.dart
    │   │   │   │   └── catalogo_vacio.dart
    │   │   │   └── detalle/
    │   │   │       ├── espacio_barra_reserva.dart
    │   │   │       ├── espacio_condiciones_card.dart
    │   │   │       ├── espacio_descripcion_card.dart
    │   │   │       ├── espacio_disponibilidad_card.dart
    │   │   │       ├── espacio_equipamiento_card.dart
    │   │   │       ├── espacio_galeria.dart
    │   │   │       ├── espacio_opiniones_card.dart
    │   │   │       ├── espacio_resumen.dart
    │   │   │       └── espacio_servicios_card.dart
    │   │   ├── espacios_screen.dart
    │   │   └── espacio_detalle_screen.dart
    │   └── viewmodel/
    │       ├── espacios_viewmodel.dart
    │       └── espacio_detalle_viewmodel.dart
    ├── perfil/
    │   ├── ui/
    │   │   ├── components/
    │   │   │   └── perfil/
    │   │   │       ├── perfil_cerrar_sesion_button.dart
    │   │   │       ├── perfil_identidad.dart
    │   │   │       ├── perfil_informacion_card.dart
    │   │   │       └── perfil_preferencias_card.dart
    │   │   └── perfil_screen.dart     # Ajustes de accesibilidad y cierre de sesión
    │   └── viewmodel/
    │       └── perfil_viewmodel.dart
    └── reservas/
        ├── ui/                        # Flujo de reserva, revisión y listado
        │   ├── components/            # Componentes de formularios, revisión y detalle
        │   │   ├── detalle/
        │   │   │   ├── reserva_confirmacion_banner.dart
        │   │   │   ├── reserva_detalle_acciones.dart
        │   │   │   ├── reserva_estado_badge.dart
        │   │   │   ├── reserva_informacion_card.dart
        │   │   │   ├── reserva_servicios_card.dart
        │   │   │   └── reserva_total_card.dart
        │   │   ├── listado/
        │   │   │   └── mis_reservas_contenido.dart
        │   │   ├── nueva_reserva/
        │   │   │   ├── nueva_reserva_acciones.dart
        │   │   │   ├── nueva_reserva_conflicto.dart
        │   │   │   ├── nueva_reserva_datos_form.dart
        │   │   │   ├── nueva_reserva_encabezado.dart
        │   │   │   ├── nueva_reserva_extras.dart
        │   │   │   ├── nueva_reserva_horario_card.dart
        │   │   │   └── nueva_reserva_precio_card.dart
        │   │   └── revision/
        │   │       ├── revision_acciones.dart
        │   │       ├── revision_banner.dart
        │   │       ├── revision_contacto_card.dart
        │   │       ├── revision_datos_card.dart
        │   │       └── revision_desglose_card.dart
        │   ├── mis_reservas_screen.dart
        │   ├── nueva_reserva_screen.dart
        │   ├── reserva_confirmada_screen.dart
        │   └── reserva_detalle_screen.dart
        └── viewmodel/
            ├── mis_reservas_viewmodel.dart
            └── nueva_reserva_viewmodel.dart
```

## Ejecución

```bash
flutter pub get
flutter run -d chrome
```

Para ejecutar la aplicación en el dispositivo disponible, se puede sustituir
`-d chrome` por `flutter run`.

## Requisitos y versiones

- Flutter **3.47.5** (canal stable) y Dart **3.13.4**: versiones usadas para
  verificar esta entrega.
- `pubspec.yaml` declara el requisito de Dart `^3.13.4`.

## Acceso de demostración

La aplicación inicia en la pantalla de acceso. Para entrar con los datos
precargados, usa:

| Nombre | Correo |
|---|---|
| Usuario Demo | `demo@espacios.local` |

En esta demo solo se comprueban el nombre y el correo; la contraseña es
opcional y no se almacena ni se valida. También se puede crear otra cuenta
desde **Crear cuenta**. Las cuentas nuevas y las reservas se guardan únicamente
en memoria durante la ejecución.

## Abrir rutas directamente

Con la app web en ejecución, se puede cambiar la ruta después de `/#` en la URL
del navegador. Por ejemplo:

```text
http://localhost:PORT/#/espacios/e1
```

Rutas útiles para probar:

| Ruta | Acceso y comportamiento |
|---|---|
| `/acceso`, `/registro` | Acceso y creación de cuenta; no requieren sesión. |
| `/espacios`, `/espacios/e1` | Catálogo y detalle; son públicos. `e1` es un espacio de demostración. |
| `/espacios/e1/reservar` | Formulario protegido; si no hay sesión, redirige al acceso y, tras entrar, vuelve a la ruta solicitada. |
| `/espacios/e1/reservar/revision` | Requiere el borrador enviado desde el formulario. Si se abre directamente sin ese dato, vuelve al formulario. |
| `/reservas`, `/reservas/r1`, `/perfil` | Requieren sesión; el detalle solo está disponible para su usuario propietario. |

Los identificadores de los datos de demostración pueden consultarse en el
catálogo y en **Mis reservas**. Al cerrar la aplicación, la sesión, las cuentas
registradas y los cambios de demostración se pierden.

## Borrador de reserva y navegación

El formulario mantiene la reserva en estado local y la pasa a la pantalla de
revisión; todavía no la añade al listado. Solo se registra al confirmar. Al
cambiar a **Mis reservas** o **Perfil**, el navegador con pestañas conserva
temporalmente la rama del formulario. Sin embargo, al volver a **Principal**,
esa pestaña se restablece al catálogo: el formulario se descarta y el borrador
no se puede recuperar. Tampoco se conserva al cerrar la aplicación.

## Análisis estático

`dart analyze .` no encontró errores ni avisos de nivel `WARNING` o `ERROR`.
Quedan avisos informativos y sugerencias, que no impiden compilar ni ejecutar
la demo:

- **`prefer_initializing_formals`** (13 casos) y
  **`curly_braces_in_flow_control_structures`** (1 caso): recomendaciones de
  estilo para simplificar constructores y añadir llaves a un `if`; no cambian
  el comportamiento.
- **`deprecated_member_use`** (2 casos): `withOpacity` en
  `reserva_tarjeta.dart` y `value` en `nueva_reserva_datos_form.dart`. Son APIs
  aún funcionales, pero conviene migrarlas en una actualización posterior de
  Flutter.

En este entorno, `flutter analyze` se interrumpe antes de emitir diagnósticos
porque el servidor de análisis lanza un `FormatException` al leer un mensaje
JSON incompleto. Por eso se verificó el código con `dart analyze .`, que sí
finalizó correctamente.

Para repetir las comprobaciones:

```bash
dart format lib
flutter analyze
```
