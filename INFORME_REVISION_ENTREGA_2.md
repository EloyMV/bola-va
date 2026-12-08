# Bola Va — revisión orientativa de la Entrega 2

**Fecha:** 8 de diciembre de 2026.

**Proyecto:** aplicación Flutter de reservas de pistas de pádel, versión `1.1.0+2`.

**Estado revisado:** directorio de trabajo en la rama `main`, basado en el commit `63af8eb8c5d0fb2ede2c887757a42787d0f49917` (`Actualiza enlace PWA para iPhone`). Al comenzar había únicamente una modificación local de `AGENTS.md`: actualiza el enlace de referencia del curso. No se ha revisado una entrega subida a Aules ni se presupone que coincida con este directorio.

## Seguimiento de las correcciones — 8 de diciembre de 2026

Después de la revisión, el usuario solicitó aplicar las correcciones. Se ha
trabajado en **ELOY**, partiendo del estado revisado. Los apartados que siguen
a este seguimiento conservan el diagnóstico original; sus observaciones describen
la versión anterior a estas modificaciones.

| Observación | Resultado de la implementación |
| --- | --- |
| R1: correspondencia entre URL y recurso | Detalle, formulario y confirmación se identifican por recurso; los estados privados también distinguen usuario. Cambiar de ID renueva el estado sin arrastrar selecciones ni borradores. |
| R2: arranque y navegación | Dependencias y router creados antes de `runApp`. Pantallas y pruebas utilizan GoRouter; `Navigator.pop` solo cierra diálogos. |
| A1: obtención de recursos | Los ViewModels resuelven pistas y reservas por identificador. El router elige el destino y comprueba la sesión y el borrador, sin consultar repositorios. Estados de ausencia y permisos conservados. |
| A2: estado mutable | Fecha, selección, asistentes, errores, confirmación y destinos pendientes quedan privados, con getters y acciones. Las colecciones editables se exponen mediante copias de solo lectura. |
| A3: sesión y preferencias | `SesionViewModel` posee la identidad activa y su instancia de preferencias. UsuariosRepository conserva las cuentas; ReservasRepository consulta el usuario mediante una función recibida al crearse. Se conservan las preferencias de cada cuenta durante la ejecución. |
| U1: estados de reservas | Pendientes y canceladas muestran su estado real. Mis reservas conserva el historial y los tickets cancelados; las pasadas y canceladas se consultan sin acción de cancelar. El detalle conserva contacto y desglose de extras. |
| Controladores | Acceso, Registro y Nueva reserva los crean en `initState`, los sincronizan y los liberan en `dispose`. |

También se corrigió una salida del formulario: después de aceptar descartar y
pulsar una sección, la navegación utiliza el contenedor que sigue montado,
en lugar del contexto del formulario que acaba de retirarse.

**Decisiones conservadas:** el usuario ha confirmado mantener **usuario o correo
y contraseña**, con un único correo en Registro (F1/F2). Se conserva el Inicio
general y Perfil en la cabecera solicitados previamente (R3). Estas adaptaciones
siguen pendientes de aceptación docente; no se afirma que coincidan con el
contrato literal del enunciado público ni con una rúbrica autenticada.

**Validación de esta fase de implementación:**

- `flutter analyze --no-pub`: sin problemas en el proyecto completo.
- `dart format --output=none --set-exit-if-changed lib test`: 116 archivos, sin cambios pendientes.
- `flutter test --reporter expanded`: **130 pruebas superadas**. Incluyen cinco
  regresiones nuevas para cambio de pista y borrador por ID, descarte al cambiar
  de sección, consulta sucesiva de reservas/permisos y aislamiento entre instancias.
  Las pruebas existentes cubren registro, revisión, guardado único, Atrás,
  cierre de sesión, accesibilidad y preferencias por usuario.
- Compilación web release con base `/bola-va/app/`: correcta.
- Recorrido automatizado en Chrome, escritorio 1440 × 1000 y móvil 390 × 844:
  acceso, apertura/regreso de Registro, Inicio, Explorar, detalle, siete días,
  información, opiniones, tema oscuro, Perfil y Mis reservas. Sin errores de
  JavaScript, respuestas HTTP fallidas ni recursos externos solicitados.
- Git sigue sin versionar APK, `build/`, `.dart_tool/`, `entrega/` ni copias
  compiladas de publicación. README actualizado con arquitectura y decisiones.

No se han añadido dependencias, persistencia ni autenticación externa. La
compilación y los recorridos web son locales; no se ha publicado ni fusionado
esta corrección con `main`. No se ha validado una instalación nativa Android/iOS,
la tarea privada de Aules ni el ZIP que finalmente se entregue. Para un ZIP manual,
excluir las carpetas generadas citadas; las exclusiones de Git no filtran un ZIP
creado seleccionando toda la carpeta desde el explorador.

## Alcance, fuentes y diagnóstico

Se han leído `AGENTS.md`, el encargo de revisión, el README, las dependencias y el código de aplicación de `lib/`. Se han consultado el enunciado público de la Entrega 2 y sus apartados de rutas, formularios y ampliaciones. El acceso a Aules devuelve su formulario de inicio de sesión: **no se ha podido consultar la tarea autenticada ni los descriptores completos de la rúbrica**.

La revisión es estática, complementada con análisis y comprobación de formato. No se han leído ni ejecutado pruebas automatizadas. Tampoco se ha realizado una sesión manual de la aplicación en dispositivo o navegador. Cuando se indica «comprobado en código», se describe la implementación, no un recorrido ejecutado. Los riesgos y las comprobaciones pendientes se identifican expresamente.

**Aspectos bien planteados:** existen ViewModels de formularios, repositorios compartidos y DTO separados de los modelos de dominio; los datos viven en memoria; el precio utiliza céntimos enteros y una regla común; el borrador se comparte con la revisión; las rutas distinguen recursos inexistentes y reservas ajenas; los diálogos de descarte se reutilizan. Hay temas, componentes comunes, recursos gráficos locales y consideración del texto ampliado y la reducción de movimiento.

**Diagnóstico:** el mayor desajuste demostrado está en el contrato de Acceso y Registro: la aplicación pide usuario o correo y contraseña, mientras el enunciado público pide nombre y correo, sin contraseña, y confirmación de correo en Registro. Esto coincide con peticiones anteriores de este proyecto, por lo que debe contrastarse con el profesorado, sin atribuirlo a un error de autoría. La otra prioridad funcional es comprobar la coherencia entre el identificador de ruta y el ViewModel cuando se abre otro recurso reutilizando una pantalla. Después conviene corregir los saltos de capa y proteger el estado mutable.

No se asignan nota ni niveles. Los criterios 1 a 7 suman 85 puntos en la referencia facilitada; se mantienen sus ponderaciones. La entrevista no puede valorarse desde el código y queda fuera de la tabla de cobertura. Esta revisión no sustituye la evaluación del profesorado.

## 1. Rutas, parámetros y navegación entre secciones — 12,75 puntos

**Comprobado en código:** hay un solo `MaterialApp.router`, un mapa de destinos para acceso, registro, inicio, catálogo, detalle, reserva, revisión, reservas propias y perfil, y estados propios de recurso inexistente y página desconocida. Los estados de error incluyen título, mensaje, icono y salida. El README documenta `RUTA_INICIAL` para abrir direcciones durante el desarrollo. Las ramas utilizan `StatefulShellRoute.indexedStack` y `goBranch` para conservar recorridos.

### R1. Correspondencia entre identificador, pantalla y ViewModel al abrir otro recurso

- **Prioridad:** alta por su posible impacto sobre la pista reservada.
- **Tipo:** comprobación pendiente; riesgo deducido del código, no fallo de ejecución demostrado.
- **Criterios relacionados:** 1; también 5 y 6.
- **Ubicación:** `lib/ui/espacios/ui/espacio_detalle_screen.dart:38`, `lib/ui/reservas/ui/nueva_reserva_screen.dart:49`, `lib/ui/reservas/ui/confirmacion_reserva_screen.dart:36`; construcción de pantallas en `lib/ui/core/app_rutas.dart:105`, `:124` y `:169`.
- **Observación y evidencia:** Detalle y Confirmación crean el ViewModel una vez con `??=`; Nueva reserva utiliza `_inicializado`. No contemplan una actualización del identificador en `didUpdateWidget`. Los builders tampoco diferencian explícitamente sus pantallas por identificador. Si se conserva el `State` al cambiar el parámetro de la misma ruta, el ViewModel puede seguir asociado al recurso anterior. En Detalle, imagen y nombre proceden de `widget.espacio`, mientras disponibilidad y turno proceden del ViewModel conservado.
- **Por qué importa:** una cabecera de una pista y unos horarios de otra resultarían inconsistentes. El mismo riesgo debe descartarse en el formulario y en la consulta de otra reserva propia; no se ha demostrado una filtración entre usuarios.
- **Sugerencia y resultado esperado:** revisar el ciclo de vida de estas pantallas y la identidad de su ViewModel. Comprobar manualmente el recorrido Inicio → pista A → Inicio → pista B y el cambio directo entre identificadores. Toda información, borrador y acción debe corresponder al identificador vigente, sin reutilizar datos de otro recurso.

### R2. El arranque y las alternativas de navegación no siguen íntegramente la pauta solicitada

- **Prioridad:** media.
- **Tipo:** requisito incumplido respecto a la pauta técnica del encargo; no implica que falle el recorrido habitual.
- **Criterio relacionado:** 1.
- **Ubicación:** `lib/main.dart:11` y `:30`; `lib/ui/core/ui/navegacion_principal.dart:84`, `:130`, `:161` y `:190`; alternativas semejantes en Login, Registro, Reserva, Revisión y Confirmación.
- **Observación y evidencia:** `main` ejecuta `runApp` y el router se crea posteriormente en `didChangeDependencies`. Se conserva una sola instancia con `??=` y se libera correctamente, pero no se crea antes de `runApp`, como pide el encargo. Además, siguen existiendo recorridos con `Navigator` y `MaterialPageRoute` cuando no se encuentra `GoRouter`.
- **Por qué importa:** hay dos contratos de navegación que mantener y razonar. El README explica que las alternativas permiten montar pantallas aisladas; no se afirma que la aplicación normal las esté ejecutando.
- **Sugerencia y resultado esperado:** alinear el arranque y los puntos de navegación con el contrato único exigido para la entrega. Conservar la apertura directa de destinos sin que las pantallas tengan que mantener un segundo recorrido completo.

### R3. Aceptación docente del nuevo Inicio y de Perfil fuera del control inferior

- **Prioridad:** media.
- **Tipo:** comprobación pendiente de aceptación de una adaptación documentada.
- **Criterios relacionados:** 1 y 2.
- **Ubicación:** `lib/ui/core/ui/navegacion_principal.dart:256` y `:340`; `lib/ui/core/destinos_app.dart:26`; `lib/ui/core/app_rutas.dart:36`; README, apartados Rutas y navegación y Perfil y ajustes.
- **Observación y evidencia:** Perfil se abre desde la cabecera; Inicio, Explorar y Mis reservas están en el control inferior. El encargo de revisión pide un único control para las secciones obligatorias. Además, el destino sin retorno pendiente es `/inicio`, una portada de carruseles, y no el catálogo completo `/espacios` indicado por el enunciado. No es únicamente una diferencia en la grafía de la URL: son pantallas distintas.
- **Por qué importa:** es necesario saber si esta adaptación cumple el recorrido evaluable. Los apuntes permiten distintas soluciones coherentes de navegación, y el historial del proyecto solicitó expresamente la portada y Perfil en la cabecera. La rúbrica autenticada podría precisar su aceptación.
- **Sugerencia y resultado esperado:** contrastar estas dos decisiones con el profesorado y reflejar la equivalencia aceptada en la documentación. Mantener el acceso público y las pilas de las secciones; no presentar estas diferencias como un fallo de permisos.

## 2. Sesión, rutas protegidas y permisos — 12,75 puntos

**Comprobado en código:** `app_rutas.dart:24` escucha `SesionViewModel` con `refreshListenable`. Catálogo y detalle son públicos; formulario, revisión, Mis reservas, detalle de reserva y Perfil están protegidos por las familias de rutas de `destinos_app.dart:21`. El retorno descarta esquemas, autoridades y fragmentos externos y solo admite familias internas conocidas.

`ReservasRepository.delUsuarioActual` y `buscarPropia` filtran por usuario (`reservas_repository.dart:31`). El router trata igual una reserva ajena y una inexistente (`app_rutas.dart:165`), sin mostrar su titular o sus importes. La revisión rechaza un ViewModel de otro espacio o sesión antes de presentarlo (`app_rutas.dart:54`). La reserva guardada utiliza al usuario actual del repositorio como autor (`reservas_repository.dart:101` y `:123`).

El cierre limpia destino y turno pendientes, cierra la sesión y dirige al acceso. No se ha encontrado una filtración demostrada por la lectura del código. **Queda pendiente comprobar manualmente** Atrás/Adelante después de salir, la entrada con otra cuenta, y que no aparezcan datos privados durante las transiciones. El reparto de la responsabilidad de sesión entre repositorio y ViewModel se recoge en A3; el destino por defecto, en R3.

## 3. Formulario de acceso — 8,5 puntos

### F1. Acceso con un contrato diferente del que exige la entrega

- **Prioridad:** alta.
- **Tipo:** requisito incumplido respecto al enunciado público consultado; discrepancia con peticiones anteriores del proyecto.
- **Criterio relacionado:** 3. Comparte causa con F2, sin duplicar la observación como otro defecto arquitectónico.
- **Ubicación:** `lib/ui/acceso/ui/login_screen.dart:149`; `lib/ui/acceso/view_models/login_view_model.dart:58` y `:77`; `lib/data/repositories/usuarios_repository.dart:29` y `:65`; README, apartado Login.
- **Observación y evidencia:** la pantalla solicita «Usuario o correo» y «Contraseña», y el ViewModel consulta `autenticar`. No solicita ni comprueba conjuntamente nombre y correo del mismo usuario. El repositorio conserva una consulta para esa pareja de datos, pero el acceso actual no la utiliza. Tras un alta se precarga el identificador y se deja la contraseña vacía, en lugar de precargar nombre y correo.
- **Por qué importa:** no puede realizarse el caso de acceso definido en el [apartado de formularios](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/formularios/). Añadir una contraseña no sustituye esa comprobación exigida.
- **Sugerencia y resultado esperado:** aclarar qué contrato acepta el profesorado y alinear con él campos, validación, consulta y precarga. Si se mantiene una adaptación autorizada, documentarla expresamente. No se propone cambiar el código sin resolver esa discrepancia.

**Bien resuelto en la implementación actual:** `Form`, clave, `TextFormField` y `ListenableBuilder`; errores de campo; normalización del identificador; mensaje de credenciales incorrectas sin crear usuario; conservación de valores y destino pendiente; acciones de limpieza, registro y exploración pública. El ViewModel no navega ni abre diálogos. Las conclusiones son de lectura, no de interacción ejecutada.

## 4. Formulario de registro — 8,5 puntos

### F2. Registro sin confirmación de correo y con contraseña obligatoria

- **Prioridad:** alta.
- **Tipo:** requisito incumplido respecto al enunciado público consultado; misma discrepancia de requisitos que F1.
- **Criterio relacionado:** 4.
- **Ubicación:** `lib/ui/acceso/ui/registro_screen.dart:203`; `lib/ui/acceso/view_models/registro_view_model.dart:12` y `:93`; README, apartado Registro.
- **Observación y evidencia:** el alta recoge nombre, nombre de usuario, un único correo, contraseña y condiciones. No hay campo ni valor de confirmación de correo ni regla para comparar ambos correos. La contraseña es obligatoria. El historial pidió que el correo no se repitiera y que existiera contraseña; el comportamiento actual coincide con esa petición, pero difiere del [enunciado público](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/formularios/).
- **Por qué importa:** no permite demostrar el rechazo de confirmaciones de correo distintas ni el alta con los datos estipulados para esta entrega.
- **Sugerencia y resultado esperado:** resolver junto a F1 la adaptación aceptada por el docente y mantener un único contrato para registro y acceso. Conservar la unicidad, el identificador propio, el retorno sin sesión y la conservación del destino, que ya están previstos.

**Bien resuelto en código:** nombre no vacío, formato y normalización de correo, condiciones obligatorias, comprobación de correos y nombres de usuario duplicados, guardia frente a altas repetidas y creación en el mismo repositorio del acceso. Se muestra «Este correo ya está registrado» y el retorno incluye el mensaje de cuenta creada sin iniciar sesión automáticamente. Las credenciales añadidas viven en un mapa separado en memoria: `Usuario` y `UsuarioDto` no contienen contraseñas.

## 5. Formulario de reserva, validaciones y precio — 21,25 puntos

No se ha encontrado por inspección otro incumplimiento funcional obligatorio demostrado en este bloque. Sí deben atenderse R1 y las pautas arquitectónicas A1 y A2.

- `ReglasReserva.validar` centraliza actividad del espacio, asistentes enteros y aforo, inicio futuro, horas sin minutos/segundos/fracciones, fin posterior en el mismo día, duración mínima y extras del espacio sin duplicados (`lib/domain/validaciones/reglas_reserva.dart:15`). Los controles no son la única barrera: el estado se vuelve a validar.
- El formulario utiliza selectores y presenta nombre, aforo y tarifa como información del espacio. El presupuesto deja de estar disponible si hay errores (`nueva_reserva_view_model.dart:135`); el componente lo distingue como provisional.
- `PresupuestoReserva` trabaja con enteros, comparte el cálculo con el dominio y suma los extras contratados sin multiplicarlos por asistentes (`lib/domain/models/presupuesto_reserva.dart:17`). No hay cálculo «tarifa × 2» en la vista. La misma regla es compatible con el ejemplo de 3000 céntimos por hora, dos horas y 1500 de extras: 7500 céntimos; no se ha ejecutado ese caso dentro de la aplicación.
- Continuar valida y conserva el presupuesto revisado, pero todavía no guarda. La pantalla pasa el mismo ViewModel a la revisión (`nueva_reserva_screen.dart:147`).

Queda pendiente verificar manualmente los mensajes junto a cada selector y el resultado al introducir valores inválidos, cambiar horario o marcar y desmarcar extras. Disponibilidad y solapamientos están implementados como ampliación; su ausencia no sería un incumplimiento del mínimo obligatorio.

## 6. Revisión, confirmación y Mis reservas — 12,75 puntos

**Comprobado en código:** revisión presenta espacio, actividad, fechas, horario, asistentes, extras, contacto y presupuesto. Volver a editar conserva el mismo borrador. El router redirige al formulario si la revisión recibe un borrador inexistente, de otra sesión o de otro espacio. Confirmar vuelve a comprobar sesión, datos y precio; el repositorio valida y asigna al usuario de sesión. Las guardias `confirmando` y `confirmada` evitan repetir el guardado con ese borrador, y los caminos de error conservan los datos (`nueva_reserva_view_model.dart:257`).

Tras guardar se navega por identificador a la confirmación y se sustituye el recorrido de edición (`revision_reserva_screen.dart:160`). Mis reservas escucha al repositorio compartido y filtra por usuario (`mis_reservas_view_model.dart:7`). La ejecución real, la doble pulsación y Atrás tras confirmar siguen pendientes de comprobación manual; no se deducen de un resultado de análisis estático. R1 también afecta a la consulta sucesiva de distintas reservas.

### U1. La presentación de estados existentes puede inducir a error

- **Prioridad:** baja; posterior a los requisitos de acceso y a la coherencia de identificadores.
- **Tipo:** mejora recomendada. La cancelación es una ampliación opcional, no un requisito obligatorio ausente.
- **Criterio relacionado:** 6 por coherencia de la consulta; sin ponderación adicional para la ampliación.
- **Ubicación:** `lib/ui/reservas/ui/confirmacion_reserva_screen.dart:90`; `lib/ui/reservas/ui/mis_reservas_screen.dart:103`; `lib/data/services/datos_demo.dart:348`; `lib/data/repositories/reservas_repository.dart:44`.
- **Observación y evidencia:** una reserva inicial está pendiente, pero todas las tarjetas abren una pantalla cuyo título fijo anuncia que está confirmada. Además, el listado consulta `proximas`, que excluye las canceladas: el dato se conserva, pero la tarjeta deja de pertenecer a la colección mostrada. La [ampliación publicada](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/ampliaciones/) indica conservar visible la tarjeta cancelada. Son conclusiones del código, no operaciones reproducidas.
- **Por qué importa:** el mensaje de éxito de un guardado nuevo no debe confundirse con el estado real de una consulta posterior. Conservar el registro en memoria no equivale a conservar su tarjeta en pantalla.
- **Sugerencia y resultado esperado:** distinguir la confirmación de una creación de la consulta de una reserva existente y hacer explícita la política del listado. Los textos y estados visibles deben corresponder al dato guardado.

## 7. Diálogos y coherencia de interacción — 8,5 puntos

No se ha demostrado un incumplimiento obligatorio por inspección. `proteccion_formulario.dart:8` comparte estilo y jerarquía de acciones. La confirmación de limpieza y descarte se consulta antes de alterar datos; cancelar devuelve sin ejecutar la acción. `PopScope` contempla Atrás y se evita abrir varias preguntas a la vez. Volver de revisión a edición permite regresar sin confirmar un descarte.

Los helpers de navegación consultan la protección antes de cambiar de sección y retiran el formulario cuando se acepta descartarlo. El README documenta esa política. El cierre de sesión utiliza la misma confirmación y solo cierra si se acepta (`cerrar_sesion.dart:10`).

Pendiente: comprobar manualmente flecha, botón Volver, Atrás del sistema/navegador, cambios de sección y limpieza con formularios intactos y modificados. Cancelar debe mantener exactamente los valores; aceptar debe ejecutar solo la acción anunciada. El funcionamiento no se da por validado únicamente porque aparezca `PopScope` en el código.

## Arquitectura y flujo de datos

Las siguientes pautas son transversales a los criterios anteriores. **No se les asigna un criterio ni una puntuación propios.** La separación entre DTO y dominio está presente, y los ViewModels principales reciben repositorios compartidos por constructor. No importan listas de demostración ni DTO para presentar los formularios.

| Funcionalidad | Obtención, transformación y escritura reales | Presentación y saltos de capa |
| --- | --- | --- |
| Acceso | El servicio conserva DTO y credenciales en memoria; `UsuariosRepository` obtiene `Usuario`; `LoginViewModel` valida y solicita la sesión. | La vista presenta campos, errores y diálogos, y navega. No usa DTO. El estado efectivo de sesión reside en el repositorio, observado en A3. |
| Registro | `RegistroViewModel` consulta el mismo repositorio; este normaliza, crea el dominio y lo transforma mediante `UsuarioDto` para guardarlo en el servicio. | La vista devuelve el resultado al acceso y no inicia sesión. Flujo por capas presente, con el contrato de campos distinto del enunciado. |
| Inicio y catálogo | `EspaciosViewModel` consulta repositorios; estos convierten DTO del servicio a modelos. Inicio agrupa actividades existentes en su vista. | `InicioScreen` y `EspaciosScreen` presentan `EspacioTarjeta`. Agrupar etiquetas para carruseles es presentación; no constituye por sí solo un salto al servicio. |
| Detalle | El router consulta `EspaciosRepository` y entrega un `Espacio` a la pantalla; esta crea `DetalleEspacioViewModel` para disponibilidad. | La resolución inicial del identificador evita al ViewModel de pantalla: A1. Componentes de galería, resumen y opciones muestran dominio. |
| Formulario de reserva | El router comprueba el espacio; `AppDependencias.crearNuevaReservaPorId` lo busca antes de construir el VM. Este valida, consulta repositorios y calcula con el dominio. | Vista con `Form`, controladores y componentes de precio. La resolución inicial está repartida entre router, composición y VM: A1. Estado público: A2. |
| Revisión | Recibe el mismo `NuevaReservaViewModel`; este solicita al repositorio la creación y el repositorio convierte la reserva a DTO para el servicio. | La vista presenta, abre diálogos y navega. El router vuelve a consultar el repositorio para comprobar el espacio: A1. |
| Confirmación | El router consulta `buscarPropia`; la pantalla crea `ConfirmacionReservaViewModel`, que vuelve a obtener la reserva por repositorio. | Hay una comprobación duplicada y acceso directo del router a datos: A1. La vista presenta el modelo guardado. |
| Mis reservas | Servicio y repositorio notifican; `MisReservasViewModel` consulta próximas propias. | La vista escucha y reconstruye tarjetas, sin consultar DTO o servicio. La política de estados se comenta en U1. |
| Perfil y ajustes | `PerfilViewModel` consulta usuarios, reservas y espacios compartidos. `SesionViewModel` conserva fichas de preferencias por usuario en memoria. | La identidad pasa por el VM; los controles de ajustes escriben directamente en notifiers estáticos: A3. |

### A1. La carga inicial de algunos recursos se resuelve fuera de su ViewModel

- **Prioridad:** media.
- **Tipo:** requisito incumplido de separación de responsabilidades.
- **Criterios relacionados:** 1, 5 y 6; sin peso arquitectónico independiente.
- **Ubicación:** `lib/ui/core/app_rutas.dart:102`, `:117`, `:136` y `:165`; `lib/ui/core/app_dependencias.dart:100`; `lib/ui/espacios/ui/espacio_detalle_screen.dart:38`.
- **Observación y evidencia:** el router llama directamente a repositorios para resolver o verificar pistas y reservas. Detalle recibe un modelo resuelto; la factoría de Reserva también busca el espacio antes de crear el ViewModel. Confirmación vuelve a consultar por ID en su VM después de que ya lo haya hecho el router.
- **Por qué importa:** las rutas directas sí cuentan con comprobaciones, pero la obtención y el estado de ausencia quedan repartidos. El recorrido Servicio → Repositorio → ViewModel → Vista no se mantiene íntegramente en esas entradas.
- **Sugerencia y resultado esperado:** reservar al router la elección del destino y dejar a cada ViewModel la obtención y el estado del recurso de su pantalla. Mantener los permisos y los estados de ausencia actuales, sin duplicar la resolución del mismo recurso.

### A2. Parte del estado del borrador y de otras pantallas sigue siendo público y mutable

- **Prioridad:** media.
- **Tipo:** requisito incumplido de encapsulación del estado.
- **Criterios relacionados:** 5 y 6; también 1 y 2 en los ViewModels de navegación y sesión.
- **Ubicación:** `lib/ui/reservas/view_models/nueva_reserva_view_model.dart:64` a `:80`; `lib/ui/espacios/view_models/espacios_view_model.dart:33`; `lib/ui/espacios/view_models/detalle_espacio_view_model.dart:44`; `lib/ui/core/sesion_view_model.dart:24`.
- **Observación y evidencia:** fecha, actividad, asistentes, mapa de errores y banderas de confirmación del borrador son modificables desde fuera. También lo son la selección del catálogo/detalle y los destinos pendientes de sesión. Existen métodos para realizar cambios, pero los campos permiten eludirlos.
- **Por qué importa:** una escritura externa podría saltarse validaciones, notificaciones o la invalidación del presupuesto revisado. No se afirma que las vistas actuales estén realizando todas esas escrituras: la exposición de la API es el incumplimiento observado.
- **Sugerencia y resultado esperado:** mantener el estado de cada pantalla bajo responsabilidad de su ViewModel y exponer lectura y acciones coherentes. Evitar que un consumidor pueda modificar un borrador sin activar sus reglas y avisos.

### A3. La sesión efectiva y los ajustes no tienen toda su responsabilidad en presentación

- **Prioridad:** media para la sesión; menor para los ajustes opcionales.
- **Tipo:** requisito incumplido en la ubicación de la sesión; mejora recomendada en la gestión global de preferencias.
- **Criterio relacionado:** 2 para sesión. Los ajustes opcionales no reciben un criterio o peso adicional.
- **Ubicación:** `lib/data/repositories/usuarios_repository.dart:15`, `:107` y `:120`; `lib/ui/core/sesion_view_model.dart:21` y `:27`; `lib/ui/core/theme/app_preferencias.dart:8`; `lib/ui/perfil/ui/preferencias_perfil.dart:45`, `:62` y `:84`.
- **Observación y evidencia:** existe un `SesionViewModel` que comparte y notifica, pero la identidad de la sesión activa se almacena en `UsuariosRepository._usuarioId`; el VM delega allí iniciar y cerrar. Los ajustes son `ValueNotifier` estáticos modificados directamente por componentes, fuera de `PerfilViewModel`.
- **Por qué importa:** el repositorio mezcla datos de usuarios con estado de presentación, y las preferencias dependen de estado global accesible desde cualquier pantalla. Esto dificulta explicar una única responsabilidad para la sesión y los ajustes. El guardado de fichas por usuario y el restablecimiento al salir están previstos; no se deduce una mezcla de preferencias entre cuentas ya ejecutada.
- **Sugerencia y resultado esperado:** clarificar qué ViewModel es dueño de la sesión y de las preferencias activas, manteniendo el repositorio dedicado a consultar y guardar usuarios. Conservar las instancias compartidas y el comportamiento en memoria, sin añadir paquetes ni persistencia.

**Controladores:** pertenecen al `State`, se crean una sola vez mediante inicializadores de campos, se sincronizan y se liberan en `dispose`. El encargo pide situar la creación en `initState`, por lo que hay una diferencia de organización de prioridad baja. No es evidencia de fuga ni de recreación en cada `build`; no debe desplazar F1, F2, R1 o los problemas de responsabilidad anteriores.

## Entrega, documentación y calidad visual

El README contiene versión del proyecto, cuentas disponibles, mecanismo de rutas directas y política del borrador. La versión `1.1.0+2` coincide con `pubspec.yaml` y `AppVersion`. La versión Flutter `3.47.5` aparece en la explicación de publicación y coincide con el SDK local; sería más fácil localizarla junto a las instrucciones iniciales de ejecución. También conviene que la explicación de quién obtiene la pista describa la factoría y el router actuales hasta que se resuelva A1.

`build/`, `.dart_tool/`, `entrega/` y las copias compiladas de publicación están excluidos por `.gitignore`; la consulta de archivos versionados no encontró entradas en `build`, `.dart_tool`, `publicacion/public/app` o `publicacion/public/apk`. Esas carpetas sí existen localmente y `entrega/` contiene un APK. Esto **no demuestra que se hayan incluido en la entrega**, pero tampoco garantiza que un ZIP manual las excluya. Queda pendiente revisar el material que realmente se vaya a subir, conservando el proyecto fuente completo sin esas carpetas generadas. No se ha inspeccionado un paquete de entrega de Aules.

En el código se observan recursos locales, `SafeArea`, desplazamiento, límites de ancho y componentes reutilizados. No se atribuyen desbordamientos ni errores de contraste o teclado sin ver la aplicación en ejecución. La coherencia de estados se ha concretado en U1; no se proponen cambios estéticos por preferencia personal. Las ampliaciones ausentes, como búsqueda, filtros o edición del perfil, no se penalizan.

## Cobertura de los criterios de aplicación

«Comprobado» significa comprobado por lectura o por los comandos que se indican, no un nivel de la rúbrica. Un criterio puede contener evidencia favorable, un incumplimiento y cuestiones pendientes a la vez.

| Criterio y ponderación | Comprobado en código | Incumplimiento observado | Pendiente o limitación |
| --- | --- | --- | --- |
| 1. Rutas y navegación — 12,75 | Destinos por ID, errores propios, ramas con estado y mecanismo de rutas directas en README. | Arranque posterior a `runApp`, alternativas de navegación y resolución de datos en router: R2/A1. | Reutilización de ViewModels entre IDs: R1. Aceptación de Inicio y controles separados: R3. Desplazamiento y pila reales. |
| 2. Sesión y permisos — 12,75 | `refreshListenable`, protección de rutas, retorno interno y filtro de reservas propias. | Sesión efectiva ubicada en el repositorio: A3. | Atrás/Adelante tras salir, cambio de cuenta, transiciones sin datos ajenos y aceptación del destino de R3. |
| 3. Acceso — 8,5 | Formulario, VM, errores, conservación de campos/destino y limpieza protegida. | No utiliza nombre y correo conjuntamente; requiere contraseña: F1. | Adaptación autorizada y recorrido manual completo. |
| 4. Registro — 8,5 | Validación de nombre/correo/condiciones, duplicados, alta única y regreso sin sesión. | Falta confirmación de correo y precarga de nombre/correo; exige contraseña: F2/F1. | Aceptación de la adaptación y acceso de una cuenta nueva con perfil propio y reservas vacías. |
| 5. Reserva y precio — 21,25 | Reglas de dominio, controles, céntimos, extras una vez y bloqueo del precio inválido. | Resolución inicial fuera del VM y estado mutable público: A1/A2. | Coherencia por identificador R1; valores inválidos y cambios de horario/extras en interacción real. |
| 6. Revisión y confirmación — 12,75 | Mismo borrador, revisión sin guardar, revalidación, guardias de envío y actualización de reservas propias. | Consulta directa desde router y estado expuesto: A1/A2. | Vuelta a editar, doble pulsación, fallo de guardado y Atrás tras confirmar. R1 y mejora de estados U1. |
| 7. Diálogos — 8,5 | Helpers comunes, comparación con iniciales, `PopScope` y política de descarte documentada. | Ningún incumplimiento obligatorio demostrado en esta revisión estática. | Ejecutar manualmente cancelar/aceptar y las distintas salidas del formulario. |

## Cinco prioridades de mejora

1. **Resolver la discrepancia del contrato de Acceso y Registro (F1/F2).** El enunciado público y la personalización anterior piden recorridos distintos. Acordar el válido para la entrega antes de dedicar más tiempo a ampliaciones.
2. **Comprobar la coherencia de ruta, modelo y ViewModel al cambiar de recurso (R1).** Es el riesgo con mayor posible impacto funcional sobre la pista y el borrador; todavía no está reproducido manualmente.
3. **Completar la separación de responsabilidades de datos y sesión (A1/A3).** Cada ViewModel debe poder explicar de dónde obtiene el recurso y qué estado gestiona, sin repartir esa carga entre router, composición y repositorio.
4. **Proteger el estado mutable expuesto (A2).** Mantener las validaciones, notificaciones y el presupuesto bajo control de las acciones del ViewModel.
5. **Alinear y verificar el recorrido exigido de navegación (R2/R3).** Aclarar las adaptaciones de Inicio y Perfil, simplificar el contrato técnico y comprobar conservación de pilas, descarte y privacidad al cambiar de cuenta. Dejar los matices opcionales de U1 para después.

## Comprobaciones realizadas y límites

| Comprobación | Resultado y alcance |
| --- | --- |
| Identificación de versión y cambios locales | `main`, commit `63af8eb8c5d0fb2ede2c887757a42787d0f49917`; inicialmente solo `AGENTS.md` modificado. No se ha inspeccionado un commit entregado a Aules. |
| Lectura de fuentes públicas | Los cuatro apartados de Entrega 2 respondieron HTTP 200 mediante consulta directa. El lector web inicial no pudo abrirlos; se completó su lectura con la alternativa de consulta. |
| Rúbrica de Aules | Respondió una página de inicio de sesión. No se conocen los descriptores completos ni posibles adaptaciones docentes. No se estiman niveles ni nota. |
| Entorno | Flutter `3.47.5` estable; Dart `3.13.4`. Dependencias ya disponibles; no se ha ejecutado una instalación o actualización. |
| `flutter analyze --no-pub lib` | Salida 0: **No issues found**. Se limita a `lib` para no inspeccionar las pruebas. No acredita ejecución, corrección funcional ni compilación de todas las plataformas. |
| `dart format --output=none --set-exit-if-changed lib` | Salida 0: **91 archivos, 0 cambios**. Comprobación sin aplicar formato. |
| Estado del material generado | Exclusiones de Git comprobadas; archivos generados presentes localmente. Contenido de la subida o ZIP final pendiente. |
| Ejecución de recorridos | No realizada en esta revisión. No se reutilizan capturas, resultados de ejecución o verificaciones de trabajos anteriores como evidencia del estado actual. |

No se ha modificado código, configuración o recursos del proyecto, ni se ha instalado ninguna dependencia. El único archivo creado para esta revisión es este informe. No se han inspeccionado ni ejecutado pruebas automatizadas.

Quedan pendientes, especialmente: el acceso directo con y sin sesión; los permisos de reservas ajenas; el destino conservado durante Registro y accesos fallidos; el cambio entre identificadores; volver a editar; errores de guardado y envío repetido; cierre y cambio de usuario con Atrás/Adelante; teclado, texto ampliado y controles en móvil. Son comprobaciones manuales del comportamiento solicitado, no resultados ya obtenidos.

## Fuentes

- [Enunciado y organización de la Entrega 2](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/): consultado.
- [Configuración de rutas](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/rutas/): consultado.
- [Formularios](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/formularios/): consultado.
- [Posibles ampliaciones](https://jovisal1.github.io/ApuntesPMDM/proyecto-integrador/entrega-2/ampliaciones/): consultado; separado de los mínimos obligatorios.
- [Tarea y rúbrica de Aules](https://aules.edu.gva.es/fp/mod/assign/view.php?id=12116869): contenido autenticado no accesible; se utiliza únicamente el resumen de criterios y ponderaciones facilitado en el encargo.
- Fuentes locales: `AGENTS.md`, `README.md`, `pubspec.yaml`, `analysis_options.yaml` y archivos de `lib/` citados en las observaciones.
