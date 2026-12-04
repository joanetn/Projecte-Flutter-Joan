# Espacios Demo

Aplicación Flutter para la consulta de espacios comunitarios y la gestión de reservas simuladas. Proyecto desarrollado para la asignatura de Programación Multimedia y Dispositivos Móviles (PMDM).

## Descripción del proyecto

La aplicación permite explorar un catálogo de espacios disponibles, consultar su información detallada (aforo, tarifas, horarios, equipamiento, actividades y opiniones) y realizar reservas simuladas con cálculo dinámico de precios.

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
flutter run
```
