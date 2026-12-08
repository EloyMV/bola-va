# Bola Va

App de reservas de pistas de pádel en Flutter, con una base visual compartida para desarrollar entre dos personas.
En Flutter, los estilos se definen en Dart mediante temas y widgets.

Versión del proyecto: **1.1.1+3**, igual que `pubspec.yaml`.

Entorno utilizado: **Flutter 3.47.5 y Dart 3.13.4**. Desde la raíz del proyecto,
ejecuta `flutter pub get` y `flutter run` para abrir la aplicación.

## Estilos compartidos

El tema se aplica a toda la aplicación desde `lib/main.dart`. En Perfil se puede
elegir apariencia clara, oscura o del sistema. Se mantienen los colores del club:
verde, azul de pista y lima. Las fuentes se incluyen en el proyecto. Botones,
campos, tarjetas, navegación y selectores de fecha y hora reciben sus estilos
automáticamente.

| Archivo en `lib/ui/core/theme/` | Qué se define aquí |
| --- | --- |
| `app_colores.dart` | Paleta y colores para estados y errores. |
| `app_espaciado.dart` | Separaciones, márgenes y anchos máximos. |
| `app_bordes.dart` | Radios de esquinas. |
| `app_tema.dart` | Tipografía y apariencia de los componentes Material. |
| `app_preferencias.dart` | Apariencia, accesibilidad, avisos y horario favorito durante la ejecución. |

El login y el registro públicos utilizan `AppTema.acceso`: fondo menta con
motivos de pista, texto verde tinta y campos claros. El azul de pista y la lima
aportan contraste. Al entrar se recupera la apariencia del usuario para el resto
de pantallas.
`PaginaAcceso`, en `lib/ui/acceso/ui/`, comparte esta composición entre las dos
pantallas con un formulario de ancho limitado y desplazamiento propio.
En escritorio añade un panel editorial con una pista de pádel dibujada con
widgets. En móvil, o al ampliar mucho el texto, prioriza el formulario.

La variante parte del tema común y cambia algunos estilos con `copyWith(...)`.
El widget `Theme` la aplica a sus descendientes. Así, el acceso tiene su propio
aspecto y las demás pantallas utilizan `AppTema.claro` o `AppTema.oscuro`.
Este uso de temas amplía la parte de decoración de los apuntes; la referencia
es la [documentación oficial de Theme](https://api.flutter.dev/flutter/material/Theme-class.html).

`FondoAcceso` compone pistas de pádel en las esquinas de la interfaz;
`PanelMarcaAcceso` combina una pista azul, una pelota lima y un panel verde tinta.
En móvil, `CabeceraMovilAcceso` conserva esa identidad en un bloque compacto.
`MotivoPistaPadel`, en `core/ui/`, reutiliza la ilustración entre los fondos y el
acceso. Se utilizan bordes, filas y capas, siguiendo las
[capas de los apuntes](https://jovisal1.github.io/ApuntesPMDM/widgets/contenedores/capas-con-stack/).
`EntradaAnimada` reutiliza `TweenAnimationBuilder` e introduce el contenido con una transición breve de
opacidad y desplazamiento. La animación termina, respeta la preferencia de reducir
movimiento y no se repite mientras se escribe. Los botones responden al foco, al
ratón y a las pulsaciones mediante los estados de Material.

`FondoClub` extiende el fondo menta y los motivos de pista al resto de pantallas.
Las tarjetas de pistas destacan imagen, disponibilidad y precio. La navegación
fija utiliza verde tinta y una selección lima.

En Mis reservas, `ReservaTarjeta` presenta la reserva como un ticket: cabecera
del club, fecha y horario, precio, estado, referencia real y línea perforada con
recortes laterales. El resumen se calcula con las reservas del usuario y las
entradas de los tickets se escalonan suavemente. Detalles y cancelación mantienen
su funcionamiento. Los datos se reorganizan en una columna con poco ancho o
texto ampliado; no se generan códigos QR ni códigos de acceso.

La animación amplía los ejemplos básicos del curso: `Tween` define el valor
inicial y final, `duration` su duración y el constructor reconstruye el efecto
durante la transición. Referencia: [TweenAnimationBuilder](https://api.flutter.dev/flutter/widgets/TweenAnimationBuilder-class.html).

## Icono de Bola Va

El original está en `assets/images/bola_va_icono.png` y su descripción de generación
en `assets/images/bola_va_icono.prompt.txt`. Se ha creado con la herramienta integrada
de imágenes: monograma geométrico BV verde tinta, punto lima y fondo marfil,
pensado para reconocerse a tamaño pequeño. La cabecera lo muestra con `Image.asset`,
registrado en `pubspec.yaml`.

El mismo diseño está preparado en los tamaños de los iconos existentes de Android,
iOS, macOS, Windows y web, incluido el favicon. Los tamaños son exportaciones del
original; no se han añadido paquetes de Flutter. Para ver el nuevo icono del lanzador
hay que recompilar e instalar la app; Hot Reload actualiza la interfaz.

Para mantener el diseño común:

1. Usad `Theme.of(context).textTheme` para los textos y
   `Theme.of(context).colorScheme` para los colores del tema.
2. Usad `AppEspaciado` y `AppBordes` para márgenes y esquinas. Evitad repetir
   valores de diseño dentro de las pantallas.
3. Reutilizad `PaginaBase`, `EspacioTarjeta`, `ReservaTarjeta` y `EstadoVacio`,
   que están en `lib/ui/core/ui/`.
4. Para cambiar un estilo general, modificad su archivo compartido; así el
   cambio se aplica en todas las pantallas que lo utilizan.

## Pantallas preparadas

El acceso, el registro y la reserva tienen formularios validados y ViewModels.
El catálogo público muestra las pistas con detalle, galería, disponibilidad y opiniones.
La revisión y la confirmación utilizan el mismo borrador y cálculo del precio.
Mis reservas y Perfil muestran los datos del usuario de la sesión en memoria.
Las pantallas principales conservan un parámetro opcional `contenido` para probar
una composición alternativa sin reconstruir el diseño exterior. El formulario de acceso ocupa hasta 460
píxeles lógicos en escritorio; la composición compacta llega a 480 y el contenido
general de otras pantallas, a 1100 píxeles
lógicos. La base adapta los márgenes al ancho disponible y permite desplazarse
cuando el contenido crece o se abre el teclado.

`PaginaBase` ya controla el desplazamiento. Dentro de `contenido`, usad `Column`
para contenido pequeño. Si añadís un `ListView` o `GridView`, configurad
`shrinkWrap: true` y `physics: const NeverScrollableScrollPhysics()` para que
desplace la página exterior. Evitad `Expanded` y `Spacer` verticales dentro de
ese contenido, porque el área desplazable no tiene una altura máxima.

Para probar un contenido alternativo en la base del login, por ejemplo desde un
archivo que esté en `lib/ui/acceso/ui/`:

```dart
import 'package:flutter/material.dart';

import '../../core/theme/app_espaciado.dart';
import 'login_screen.dart';

Widget ejemploAcceso() {
  return LoginScreen(
    contenido: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const TextField(
          decoration: InputDecoration(labelText: 'Usuario o correo'),
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: AppEspaciado.md),
        const TextField(
          decoration: InputDecoration(labelText: 'Contraseña'),
          obscureText: true,
        ),
      ],
    ),
  );
}
```

Los campos ya usan los bordes, colores y textos del tema.

## Rutas y navegación

La aplicación centraliza sus destinos con `go_router` y `MaterialApp.router`.
`/acceso` y `/registro` son públicos; Espacios y su detalle también se pueden
consultar sin sesión. Reservar, Mis reservas y Perfil requieren la sesión local
de un usuario registrado. Al intentar abrir una ruta protegida sin sesión,
el acceso conserva el destino y lo abre después de validar el identificador y
la contraseña. La query `from` conserva ese destino también al pasar por Registro.

`main` crea las dependencias y el router antes de `runApp`.
`app_rutas.dart` reúne la configuración y `DestinosApp` evita repetir las
direcciones. `SesionViewModel` es la única fuente del estado de sesión: el router
la escucha para proteger las rutas y las pantallas la utilizan para conocer al
usuario actual y recuperar sus preferencias.

Las secciones Inicio, Espacios, Mis reservas y Perfil usan `StatefulShellRoute` para
conservar su estado al cambiar de una a otra. Los identificadores de espacios y
reservas se leen de la ruta; cada ViewModel obtiene el modelo de su repositorio
en memoria. Al cambiar de identificador se crea el estado de ese recurso,
sin reutilizar la selección o el borrador de otro. Una
reserva inexistente o ajena muestra el mismo estado «Reserva no disponible».
Las direcciones desconocidas tienen su propia pantalla y un botón para volver a
Espacios.

Para iniciar la aplicación directamente en una ruta durante el desarrollo:

```sh
flutter run --dart-define=RUTA_INICIAL=/espacios
flutter run --dart-define=RUTA_INICIAL=/espacios/central
flutter run --dart-define=RUTA_INICIAL=/espacios/central/reservar
flutter run --dart-define=RUTA_INICIAL=/reservas
flutter run --dart-define=RUTA_INICIAL=/perfil
```

Los destinos protegidos llevan primero al acceso si no hay sesión. La ruta de
revisión `/espacios/:id/reservar/revision` recibe el mismo
`NuevaReservaViewModel` del formulario mediante `state.extra`; así se conserva
el borrador al volver a editar. Abrir esa dirección sin un borrador válido
redirige al formulario del espacio. La confirmación utiliza
`/reservas/:id` y solo permite consultar reservas del usuario actual.
Las partes 1 y 2 de la entrega están conectadas: rutas protegidas, formularios,
revisión y confirmación comparten sesión y datos temporales en memoria.

## Login

`LoginScreen` solicita **Usuario o correo** y **Contraseña**. Los dos campos
empiezan vacíos, también después de cerrar sesión. Se puede entrar con cualquiera
de los dos identificadores de la cuenta. Están disponibles Álex, Marta, la cuenta
de demostración del administrador y las cuentas creadas durante la ejecución:

| Nombre | Usuario | Correo | Contraseña inicial |
| --- | --- | --- | --- |
| Álex García | alex | alex.garcia@bolava.es | padel1234 |
| Marta Soler | marta | marta.soler@bolava.es | padel1234 |
| Administrador (demo) | admin | admin@bolava.es | admin |

Este contrato se mantiene por decisión del usuario tras la revisión: difiere del
enunciado público, que pide nombre y correo sin contraseña y repetir el correo
en Registro. La adaptación y el recorrido Inicio → Explorar, con Perfil en la
cabecera, siguen pendientes de aceptación docente; no se presentan como una
equivalencia ya aprobada.

`LoginViewModel` valida y consulta `UsuariosRepository`: el identificador y la
contraseña deben corresponder a la misma ficha. Se eliminan espacios exteriores
del identificador y se comparan usuarios y correos sin distinguir mayúsculas.
La contraseña se comprueba tal como se escribe, distinguiendo mayúsculas y
conservando sus espacios. Un fallo conserva lo escrito y muestra
«Los datos de acceso no son correctos».

`Form` y su `GlobalKey<FormState>` pertenecen a la pantalla. Los controladores
comunican las ediciones al ViewModel y se liberan en `dispose`. Los errores
aparecen junto a cada campo y se actualizan al corregir después del primer intento.
`CampoAcceso` comparte etiquetas, teclado, validadores y apariencia.

Registrarse abre `/registro` con `go_router`. Al volver al acceso se conserva
el formulario que ya estaba abierto; una cuenta creada devuelve su usuario al
login para completar allí el acceso.

Explorar espacios permite consultar catálogo y detalle sin sesión. Al intentar
reservar o abrir una sección personal se conserva el destino pendiente. Entrar
correctamente recupera ese destino; limpiar, un acceso fallido o pasar por
Registro no lo eliminan. La sesión se comparte con `SesionViewModel` y termina
al cerrar la aplicación o confirmar Cerrar sesión.

Perfil utiliza `cerrarSesion`, definida en `lib/ui/acceso/ui/cerrar_sesion.dart`.
Después de confirmar, limpia la sesión y sus destinos privados y vuelve a
`/acceso` con los campos vacíos y los ajustes públicos iniciales.

Referencias del curso: [TextFormField](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/controles-de-entrada/texto-y-edicion/),
[Navigator](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/navegacion/entre-pantallas/)
y [componentes del catálogo](https://jovisal1.github.io/ApuntesPMDM/widgets/configuracion-de-un-asistente-de-ia/el-proyecto-del-catalogo/).

## Registro

`RegistroScreen` comienza vacío y solicita nombre y apellidos, **nombre de
usuario**, un solo correo, contraseña y aceptación de las condiciones.
El nombre de usuario tiene entre 3 y 20 caracteres: letras sin tildes, números,
puntos o guiones bajos. Al escribir muestra si está disponible o ya ocupado,
sin esperar a pulsar Crear cuenta. El correo también debe ser único y la
contraseña requiere al menos 6 caracteres; se muestra oculta.

`RegistroViewModel` comprueba formato y duplicados tanto entre los usuarios
iniciales como entre las altas nuevas. El repositorio vuelve a comprobarlos al
crear la cuenta y utiliza el mismo criterio de normalización que el acceso.

Un alta válida crea una sola ficha con identificador propio y vuelve al acceso
con el nombre de usuario precargado y el mensaje «Cuenta creada. Ya puedes iniciar
sesión». La contraseña queda vacía para introducirla antes de entrar. No inicia
sesión automáticamente. Perfil muestra también el nombre de usuario con `@`.

Las cuentas y sus contraseñas existen únicamente en memoria durante esta
ejecución. El servicio conserva las claves en un mapa privado separado de los
datos públicos: **Usuario y su DTO no contienen contraseñas**. Al reiniciar se
restablecen los usuarios iniciales y se pierden las altas nuevas.

## Entrega 2, parte 2: reserva y borradores

Nueva reserva recibe el identificador del espacio y el ViewModel obtiene sus
datos mediante el repositorio. Muestra actividad, selector de fecha, horas de
inicio y fin, asistentes y extras. Valida horas en punto del mismo día, inicio
futuro, duración mínima de una hora, aforo y extras del catálogo sin duplicados.
Las reservas iniciales de 90 minutos se conservan como datos anteriores; las
nuevas solicitudes utilizan horas completas.

El desglose provisional se actualiza al editar. Si el formulario es inválido,
se pide corregirlo antes de mostrar un total. `PresupuestoReserva` comparte el
cálculo en céntimos entre formulario, revisión y reserva guardada: alquiler según
las horas más cada extra una sola vez; el número de asistentes no cambia el precio.

Continuar abre Revisión y todavía no guarda. La revisión muestra datos,
contacto y desglose. Volver a editar conserva **el mismo borrador**, incluidos
los errores que puedan corregirse. Confirmar revalida sesión, disponibilidad,
datos y precio; guarda una única reserva del usuario actual y sustituye el
recorrido de edición por la confirmación. Atrás no vuelve al envío. Una revisión
sin borrador válido vuelve al formulario, y una reserva ajena se trata como
inexistente. Mis reservas se actualiza al guardar y solo contiene reservas propias,
incluidas las pasadas y canceladas. Solo se pueden cancelar reservas futuras
activas; al cancelar se conserva el ticket con su estado y sin esa acción.
Consultar una reserva pendiente o cancelada muestra su estado real, junto al
desglose, los extras contratados y el contacto del espacio.

**Política de borradores:** volver de Revisión al formulario conserva los valores.
Cambiar de sección, salir de un formulario modificado o limpiarlo pide
confirmación; cancelar conserva todos los datos. Aceptar descartar y salir
elimina el borrador. Un formulario sin cambios no pregunta. `PopScope` protege
Atrás y la flecha; los botones y la navegación entre secciones consultan la misma
protección antes de navegar. `proteccion_formulario.dart` comparte estilo y
acciones de los diálogos de descarte, limpieza y cierre de sesión.

Los formularios utilizan las rutas de `go_router` de la parte 1, con los
identificadores en la dirección y el borrador temporal en `extra`. Las pruebas
de pantallas aisladas también montan ese router. `Navigator.pop` únicamente
cierra diálogos; no existe un segundo recorrido de pantallas con `MaterialPageRoute`.
Los controladores se crean en `initState`, se sincronizan con el ViewModel y se
liberan en `dispose`. No se añaden bases de datos ni servicios remotos.

Referencias consultadas: [Formularios de la entrega 2](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/formularios/),
[formulario con ViewModel](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/formulario-con-viewmodel/),
[controladores](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/formulario-con-viewmodel/controladores-y-cambios/)
y [cambios sin guardar con PopScope](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/navegacion-avanzada/cambios-sin-guardar/).

## Perfil y ajustes

`PerfilScreen`, en `lib/ui/perfil/ui/`, muestra la cuenta obtenida al iniciar
sesión, incluidas las creadas desde Registro. `Usuario`, en `domain/models/`,
contiene solo información pública. Los datos iniciales viven en `DatosDemo`.

`TarjetaUsuario` muestra la identidad con `CircleAvatar`. `SeccionContenido` agrupa
las preferencias y la información del proyecto con el tema común. `PreferenciasPerfil`
permite elegir Claro, Oscuro o Sistema, activar recomendaciones al preparar una
reserva y seleccionar Mañana, Tarde o Noche como horario favorito. La versión se genera desde `pubspec.yaml` con `node tool/generar_version.mjs`
y la muestra Perfil mediante `AppVersion`. El flujo de publicación ejecuta el generador antes de compilar.

`SesionViewModel` posee una instancia de `AppPreferencias`, sin ajustes estáticos
compartidos entre aplicaciones. Sus métodos actualizan `ValueNotifier` privados
y los componentes reciben `ValueListenable` de solo lectura para actualizar
la interfaz. Es una ampliación de los ejemplos básicos del
curso necesaria para comunicar los ajustes entre pantallas, sin añadir paquetes.
Referencias oficiales: [ValueNotifier](https://api.flutter.dev/flutter/foundation/ValueNotifier-class.html)
y [ValueListenableBuilder](https://api.flutter.dev/flutter/widgets/ValueListenableBuilder-class.html).

Los desplegables utilizan `DropdownButtonFormField` y la casilla de avisos,
`CheckboxListTile`, como en los [controles de selección de los apuntes](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/controles-de-entrada/seleccion-y-opciones/).
La apariencia se aplica a las pantallas de la sesión; Sistema sigue la apariencia
del dispositivo. El horario favorito se selecciona inicialmente en Nueva reserva:
cambiarlo para una partida no modifica la preferencia general. Activar los avisos
muestra una recomendación en esa pantalla; desactivarlos la oculta.

Los seis ajustes se conservan por usuario durante la ejecución. `SesionViewModel`
guarda una ficha `PreferenciasUsuario` al salir de un perfil y la recupera al
volver a entrar, usando el identificador de la cuenta. Cambiar de página no los
restablece y una cuenta nueva empieza con sus propios valores iniciales.

Cerrar sesión pide confirmación, borra el recorrido privado y aplica al acceso
los valores iniciales: Claro, texto al 100 %, sin apoyo de color ni reducción
adicional de efectos, avisos desactivados y Tarde. Los ajustes de accesibilidad
del dispositivo siguen respetándose. La ficha del usuario queda en memoria y
se recupera al volver a entrar; otra cuenta no hereda sus preferencias.
Al reiniciar la aplicación se pierden estas fichas. No se añade persistencia
ni se envían notificaciones fuera de la app.

La sección `AccesibilidadPerfil`, en su propio archivo, permite ajustar el texto
entre el 80 % y el 160 %. Esa escala se combina con la del dispositivo, también
si el sistema aplica un escalado no lineal. El apoyo para daltonismo rojo-verde
usa azul, naranja y morado para los estados, acompañados siempre por texto e
iconos. `ColoresEstado` concentra esa selección para que catálogo, horarios y
reservas utilicen el mismo criterio. El botón de restablecer solo modifica los
ajustes de accesibilidad de la app.

Reducir efectos evita las animaciones decorativas de entrada, indicadores de la
galería y cambio de tema. `ConfiguracionAccesible`, dentro de `core/ui/`, respeta
también la petición de reducir movimiento del sistema. `ListenableBuilder`
permite escuchar varios ajustes sin anidar un constructor por cada uno;
se conserva el contenido que no necesita reconstruirse. Es la misma idea de
los `ValueListenableBuilder` anteriores, aplicada a varias señales de cambio.
Referencia: [ListenableBuilder](https://api.flutter.dev/flutter/widgets/ListenableBuilder-class.html).

Las pantallas de la sesión comparten una cabecera fija con acceso a Perfil y
una barra inferior fija con Inicio, Explorar y Mis reservas. `PaginaBase`
coloca `NavegacionPrincipal` en `Scaffold.bottomNavigationBar`, fuera del
desplazamiento, reservando su espacio para que no tape el contenido. Los
botones usan el tema claro u oscuro, identifican la sección seleccionada y
admiten texto ampliado. Referencia: [bottomNavigationBar de Scaffold](https://api.flutter.dev/flutter/material/Scaffold/bottomNavigationBar.html).

Al cambiar entre secciones, `StatefulShellRoute.indexedStack` mantiene la pila y
la posición de cada una. Los detalles de espacios y el formulario se abren como
rutas secundarias. Al cerrar sesión se retiran las pantallas privadas; Atrás no
permite volver a ellas.

El acceso normal termina en `/inicio`. `InicioScreen`, en `lib/ui/inicio/ui/`,
reutiliza `EspaciosViewModel` para dar la bienvenida y presentar carruseles por
actividades del catálogo que agrupan varias pistas. No hay clasificaciones ni
recomendaciones añadidas. El botón Explorar pistas abre el listado completo en
`/espacios`; las direcciones de detalle y reserva se mantienen.
Los carruseles abren el detalle dentro de Explorar; Atrás vuelve al catálogo y
el botón Inicio recupera la portada con su posición de desplazamiento.
`EspacioTarjeta` comparte la presentación entre ambos recorridos, con imágenes
de proporción constante y contenido que puede crecer al ampliar el texto.

Se han consultado los apartados de
[listas y desplazamiento](https://jovisal1.github.io/ApuntesPMDM/widgets/contenedores/listas-cuadriculas-y-scroll/)
y [rutas y secciones](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/navegacion-avanzada/secciones/).

El perfil se organiza en dos columnas en escritorio y una en móvil o con texto
grande, usando `LayoutBuilder` y `MediaQuery`, dentro del desplazamiento de
`PaginaBase`. Referencias consultadas del curso:
[Card, ListTile y CircleAvatar](https://jovisal1.github.io/ApuntesPMDM/widgets/otros/tarjetas-y-elementos-material/)
y [operaciones de Navigator](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/navegacion/entre-pantallas/).

## Organización, datos y ViewModels

La aplicación conserva sus datos en memoria. Comprueba las credenciales mediante
el servicio local, sin base de datos, servicio de autenticación externo,
persistencia de reservas ni paquetes de gestión de estado externos.

| Carpeta | Responsabilidad |
| --- | --- |
| `lib/domain/models/` | Entidades tipadas y cálculo único del presupuesto. |
| `lib/data/models/` | Nueve DTO con conversión de mapas y modelos, incluidas fechas ISO. |
| `lib/data/services/` | Fuente simulada de DTO, catálogo y datos iniciales. |
| `lib/data/repositories/` | Instancias que transforman los DTO y gestionan consultas y acciones. |
| `lib/ui/<sección>/view_models/` | Estado, selecciones, presupuesto, confirmación y cancelación. |
| `lib/ui/<sección>/ui/` | Widgets que presentan datos y envían las acciones al ViewModel. |
| `lib/ui/core/` | Composición de dependencias, temas, formatos y widgets comunes. |

`AppDependencias` crea una instancia del servicio, de cada repositorio y de los
ViewModels compartidos. `AplicacionScope` los pone al alcance de las pantallas
mediante `InheritedWidget`; la raíz libera las instancias que crea. No hay
repositorios estáticos ni singletons. El montaje pertenece al punto de composición;
las vistas no importan repositorios ni consultan directamente `DatosDemo`.
`ListenableBuilder` escucha los `ChangeNotifier` de los ViewModels. Los ViewModels
de detalle, formulario y opiniones se crean por visita y se liberan en `dispose`.

`UsuariosRepository` consulta y registra cuentas; `SesionViewModel` conserva el
identificador del usuario activo, el retorno pendiente y sus preferencias.
`ReservasRepository` recibe una función para consultar ese usuario y una señal
de cambios de sesión: así comprueba la autoría sin guardar otra sesión ni
depender de widgets. Los ViewModels exponen sus valores mediante getters y sus
acciones realizan las validaciones y notificaciones; las colecciones editables
no se exponen directamente.

Referencias consultadas: [datos por capas de los apuntes](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/formulario-con-viewmodel/datos-por-capas/),
[vista y dependencias](https://jovisal1.github.io/ApuntesPMDM/formularis-i-navegacio/formulario-con-viewmodel/preparar-la-pantalla/)
y [InheritedWidget](https://api.flutter.dev/flutter/widgets/InheritedWidget-class.html).

## Precios, fechas y reservas

- Las tarifas y los importes se guardan como **céntimos enteros**. Por ejemplo,
  `2400` representa 24,00 €. `formatearPrecio` solo prepara su presentación.
- `PresupuestoReserva` calcula el alquiler proporcional a la duración real con
  aritmética entera y redondeo al céntimo. Tanto el formulario como `Reserva`
  utilizan esa misma regla. No hay una multiplicación fija por dos en la vista.
- Las fechas de comentarios y los límites de las franjas son `DateTime`. Las
  duraciones son `Duration`, y se muestran como «1 hora», «1 h 30 min» o «2 horas».
  Solo los DTO convierten las fechas de la fuente a texto ISO 8601.
- `ServicioContratado` conserva nombre, icono, precio unitario, cantidad y total
  como instantánea de lo contratado. La reserva guarda también usuario,
  actividad, tarifa contratada, asistentes, inicio, fin y estado.
- Confirmar revalida actividad, capacidad, extras de catálogo, fechas y
  solapamientos. Una segunda pulsación no duplica la reserva. Cancelar libera
  el turno; navegar entre secciones mantiene los cambios en memoria.

La disponibilidad conserva **siete días**, con estados Libre/Ocupada para los
turnos. Las solicitudes nuevas se hacen con horas completas; las reservas
iniciales pueden mostrar duraciones anteriores de 90 minutos. El detalle utiliza pestañas
**Reserva**, **Información** y **Opiniones**, cada una con su desplazamiento.
Reserva muestra primero la galería y el resumen de la pista; después, las
actividades y servicios existentes con sus precios, y los controles de fecha,
horario y disponibilidad. No se crean variantes de pista: las opciones siguen
siendo las actividades y extras que ya admite el formulario. La descripción,
condiciones y contacto se conservan en Información, sin repetir los servicios.
Se mantienen la galería, el indicador, la media de opiniones y su alta local.
Reservar abre el formulario del mismo espacio con un horario inicial sugerido.
Las opiniones nuevas guardan la fecha real como `DateTime`.

La cabecera con Perfil y la barra inferior con Inicio/Explorar/Mis reservas son fijas.
Las secciones del router conservan su pila con `StatefulShellRoute.indexedStack`.
Las pantallas aisladas usan un fundido breve al cambiar de sección con
`Navigator`; la preferencia Reducir efectos elimina esa transición.

## Recursos locales y compilaciones

Las fotografías viven en `assets/images/pistas/`, registradas en `pubspec.yaml`.
`EspacioImagen` utiliza `Image.asset`; no necesita consultar Unsplash al ejecutar
la app. Las fuentes y el icono también son recursos locales. El origen de las
fotografías está documentado en `assets/images/pistas/ORIGEN.md`.

Los temas se crean una vez y se reutilizan. La galería y las opiniones conservan
su propio estado, y los ViewModels notifican los cambios que afectan a cada vista.

Los APK y la web compilada son **artefactos generados**, no código fuente:
`build/`, `publicacion/public/app/`, `publicacion/public/apk/`, el informe PWA y
`publicacion/dist/` están excluidos de Git. Los archivos existentes se conservan
localmente. La web se vuelve a generar desde las fuentes en GitHub Actions.
Para distribuir Android, genera y verifica el APK y publícalo como artefacto o
en una Release; no lo añadas al repositorio. La página solo habilita la descarga
si el archivo indicado en `release.json` está disponible.

## Trabajar entre dos personas

Repartíos las pantallas y trabajad cada uno en su rama. Acordad los cambios de
`lib/ui/core/`, porque afectan al diseño común. Compartir el tema mantiene los
estilos al integrar los commits; Git todavía puede pedir resolver conflictos si
ambos editáis las mismas líneas. Sincronizad las ramas antes de empezar una tarea
y antes de integrarla.

Antes de integrar cambios:

```sh
node tool/generar_version.mjs
dart format lib test
flutter analyze
flutter test
```

## Preparar una publicación

La app mantiene reservas, opiniones y ajustes en memoria durante su ejecución.
No conserva esos cambios después de reiniciar. La PWA guarda
en caché los recursos estáticos para poder arrancar sin conexión, pero esa caché
no es una copia de datos ni sincroniza dispositivos.

Para generar los artefactos desde la raíz del proyecto:

```sh
node tool/generar_version.mjs
flutter build apk --release
flutter build web --base-href /app/ --no-web-resources-cdn --no-wasm-dry-run
node tool/package_pwa.mjs
node publicacion/scripts/prepare-apk.mjs <apk> --version <x.y.z> --build-number <n> --min-android <versión> --application-id <id> --certificate-sha256 <hash> --architectures <lista>
node publicacion/scripts/build.mjs
```

La carpeta `publicacion/dist/` es la raíz del sitio estático. Para GitHub Pages
de este repositorio, compila con `--base-href /bola-va/app/` y ejecuta el
empaquetador con `BOLA_PWA_SCOPE=/bola-va/app/`; en un dominio raíz se usa
`/app/`. Los metadatos de `release.json` deben salir del APK verificado con
`apksigner` y `aapt`, no de valores estimados.

El APK firmado se adjunta a la Release de GitHub `v<versión>`, con el nombre
indicado en `publicacion/public/release.json`. Antes de subir los cambios a
`main`, publica esa Release con su APK verificado. El workflow ejecuta
`node publicacion/scripts/fetch-apk.mjs`: recupera el archivo, comprueba su tamaño
y SHA-256 y lo incorpora a Pages. Si falta o no coincide, se detiene la publicación.
El binario y la firma privada siguen fuera de Git.

### Actualizar el enlace de GitHub Pages

El sitio se mantiene en https://eloymv.github.io/bola-va/ y la aplicación se abre
en https://eloymv.github.io/bola-va/app/.

Al subir a `main` cambios de `lib/`, `assets/`, `web/`, `pubspec`, el empaquetador
o los archivos de publicación, GitHub Actions recupera el APK de la Release,
compila de nuevo la web con Flutter 3.47.5 y publica ambos. Ya no depende de actualizar a mano la copia
compilada de `publicacion/public/app/`. También se puede ejecutar **Publish Bola
Va → Run workflow** desde la pestaña Actions del repositorio. Hay que esperar a
que termine correctamente el trabajo `deploy` para dar la página por actualizada.

La descarga de Android sigue utilizando `apk/<nombre>` en el mismo sitio. El
workflow recupera ese archivo en `publicacion/public/apk/`; no recompila Android
ni cambia su firma. Para publicar una nueva versión de Android hay que compilarla,
incrementar su versión y número de compilación y actualizar la Release y sus metadatos.

La firma release y su contraseña viven en `.private/android/`, excluida de Git.
Conserva una copia privada y segura de toda esa carpeta: las versiones futuras
deben usar el mismo certificado y keystore para poder actualizar la instalación.
`node tool/setup_android_signing.mjs` solo genera una clave cuando no existe una;
se niega a sobrescribir una firma previa.
