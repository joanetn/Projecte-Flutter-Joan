# Espacios Demo

Aplicación Flutter de demostración para consultar espacios comunitarios y simular solicitudes de reserva con cálculo económico y disponibilidad. Proyecto desarrollado para la asignatura de Programación Multimedia y Dispositivos Móviles (PMDM).

## Requisitos y ejecución

- Flutter SDK (versión 3.x recomendada).
- Dart compatible con `sdk: ^3.13.4`.

Para ejecutar la aplicación localmente:

```bash
flutter pub get
flutter run
```

La aplicación funciona íntegramente con datos ficticios locales y servicios simulados, sin requerir conexión a internet, API remota, base de datos externa ni pasarelas de pago reales.

## Arquitectura y Estructura del Proyecto

El proyecto sigue una arquitectura por capas desacoplada según las directrices de la asignatura, complementada con el patrón **MVVM (Model - View - ViewModel)**:

- `lib/domain/models/`: Modelos de negocio inmutables e independientes (`Espacio`, `Reserva`, `ServicioExtra`, `Usuario`).
- `lib/data/models/`: Objetos de transferencia de datos (DTO) simulados.
- `lib/data/services/`: Servicios locales en memoria (`EspaciosLocalService`, `ReservasLocalService`, `UsuariosLocalService`).
- `lib/data/repositories/`: Repositorios encargados del mapeo de DTO a modelos de dominio y operaciones sobre los servicios.
- `lib/ui/`:
  - `core/`: Contenedor de dependencias (`AppContenedor`), configuración de tema y paleta oficial (`AppTema`, `AppColores`) y componentes visuales reutilizables (`Boton`, `EspacioTarjeta`, `ReservaTarjeta`, `MainShellScreen`).
  - `acceso/`: Pantallas de Login y Registro simulados.
  - `espacios/`: Catálogo (`EspaciosScreen`), Detalle (`EspacioDetalleScreen`) y sus ViewModels (`EspaciosViewModel`, `EspacioDetalleViewModel`).
  - `reservas/`: Formulario (`NuevaReservaScreen`), confirmación desglosada (`ReservaConfirmadaScreen`), listado (`MisReservasScreen`) y ViewModels (`NuevaReservaViewModel`, `MisReservasViewModel`).
  - `perfil/`: Pantalla de Perfil y Ajustes (`PerfilScreen`) con su ViewModel (`PerfilViewModel`).

### Flujo de Datos

```text
Vista (UI / Widgets) <---> ViewModel (ChangeNotifier) <---> Repositorio <---> Servicio Local (DTOs)
                                                                    ▲
                                                                    │ Mapea a
                                                              Modelos de Dominio
```

## Pantallas y Recorrido de Prueba

1. **Login (`LoginScreen`)**:
   - Introduce cualquier correo y contraseña no vacíos.
   - Acceso simulado: al pulsar «Entrar», sustituye la ruta raíz para que el botón Atrás del sistema no regrese a la pantalla de acceso.
2. **Registro (`RegistroScreen`)**:
   - Accesible mediante «Regístrate».
   - Formulario de registro con validaciones y confirmación simulada antes de volver al login.
3. **Principal / Catálogo (`EspaciosScreen`)**:
   - Catálogo desplazable con 6 espacios reales de demostración, renderizados mediante la tarjeta reutilizable `EspacioTarjeta`.
   - Muestra foto de muestra, aforo, ubicación y tarifa por hora.
4. **Detalle del espacio (`EspacioDetalleScreen`)**:
   - Galería de imágenes deslizable con indicador de página (dots).
   - Datos clave (aforo, ubicación, precio hora), horario y condiciones de uso.
   - Actividades sugeridas y equipamiento incluido mediante chips reutilizables.
   - Desglose de servicios adicionales disponibles.
   - Disponibilidad semanal de 7 días.
   - Opiniones de ejemplo con posibilidad de añadir una nueva reseña en tiempo real que se conserva en la memoria de la aplicación.
   - Acceso directo a «Nueva reserva» conservando el espacio seleccionado.
5. **Nueva reserva (`NuevaReservaScreen`)**:
   - Identifica el espacio seleccionado previamente.
   - Permite indicar actividad, asistentes (validando que no excedan el aforo máximo), fecha, hora de inicio dentro del horario hábil y duración exacta en horas.
   - Selección interactiva de servicios adicionales con recálculo dinámico e instantáneo del importe total.
   - Validación de franjas horarias válidas.
6. **Confirmación de reserva (`ReservaConfirmadaScreen`)**:
   - Pantalla dedicada tras completar la reserva (en sustitución de un diálogo simple).
   - Desglose detallado del alquiler por horas, servicios extra seleccionados, total económico y advertencia de simulación.
   - Registra de forma efectiva la reserva en el repositorio en memoria.
7. **Mis reservas (`MisReservasScreen`)**:
   - Muestra las reservas de ejemplo y las nuevas reservas creadas durante la sesión mediante el componente reutilizable `ReservaTarjeta`.
   - Distintivos de estado con colores temáticos (Confirmada, Pendiente, Cancelada).
8. **Perfil y Ajustes (`PerfilScreen`)**:
   - Datos del usuario ficticio (`Usuario Demo`).
   - Interruptor de Modo Oscuro con adaptación inmediata de colores y superficies.
   - Control deslizante y botones de incremento/decremento (`A-` / `A+`) para el tamaño de letra con 5 niveles (85% a 130%) y caja de previsualización en vivo.
   - Cierre de sesión que limpia el historial de navegación y devuelve al login.

## Criterios Visuales y Accesibilidad

Se implementa la paleta sobria acordada en las especificaciones:
- Fondo principal: `rgba(246, 243, 236, 1)` (crema claro).
- Superficies y tarjetas: `rgba(255, 255, 255, 1)` (blanco) y variantes oscuras correspondientes.
- Color principal: `rgba(54, 76, 92, 1)` (azul pizarra).
- Color principal oscuro: `rgba(35, 51, 62, 1)` (azul pizarra oscuro).
- Color secundario / acento: `rgba(190, 150, 82, 1)` (mostaza apagado).
- Textos: `rgba(43, 47, 50, 1)` (gris carbón) y `rgba(105, 111, 113, 1)` (gris medio).
- Éxito / Confirmación: `rgba(115, 155, 139, 1)` (verde salvia).
- Error / Advertencia: `rgba(157, 119, 78, 1)` (marrón suave).

Los widgets respetan el `ThemeData` global, permitiendo soporte nativo tanto para el modo claro como para el modo oscuro, y escalado tipográfico adaptativo accesible (`TextScaler`).

## Funcionalidades Simuladas y Limitaciones

- **Acceso y Registro**: Ficticios, cualquier credencial con formato básico es aceptada.
- **Persistencia**: Los datos residen en memoria durante la ejecución de la app (las reservas nuevas y opiniones añadidas se conservan mientras la app esté abierta).
- **Imágenes**: Marcadores visuales de demostración hasta incorporar los assets gráficos en `assets/images/`.
