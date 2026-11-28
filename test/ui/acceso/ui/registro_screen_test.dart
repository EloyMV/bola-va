import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/acceso/ui/login_screen.dart';
import 'package:proyecto/ui/acceso/ui/registro_screen.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';
import 'package:proyecto/ui/espacios/ui/espacios_screen.dart';

Future<void> pulsar(WidgetTester tester, String texto) async {
  final coincidencia = find.text(texto).last;
  await tester.ensureVisible(coincidencia);
  await tester.tap(coincidencia);
  await tester.pumpAndSettle();
}

Future<void> abrirRegistro(WidgetTester tester) async {
  await pumpApp(tester, const MyApp());
  await pulsar(tester, 'Registrarse');
}

Future<void> rellenar(
  WidgetTester tester, {
  String nombre = 'María Pérez',
  String nombreUsuario = 'maria.perez',
  String correo = 'maria.perez@bolava.es',
  String contrasena = 'clave1234',
  bool aceptar = true,
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), nombre);
  await tester.enterText(find.byType(TextFormField).at(1), nombreUsuario);
  await tester.enterText(find.byType(TextFormField).at(2), correo);
  await tester.enterText(find.byType(TextFormField).at(3), contrasena);
  if (aceptar) {
    final casilla = find.byType(CheckboxListTile);
    await tester.ensureVisible(casilla);
    await tester.tap(casilla);
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() => prepararDatos(iniciarSesion: false));

  testWidgets(
    'Registro empieza vacío con usuario único, correo y contraseña oculta',
    (tester) async {
      await abrirRegistro(tester);
      for (final etiqueta in [
        'Nombre y apellidos',
        'Correo electrónico',
        'Nombre de usuario',
        'Contraseña',
        'Acepto las condiciones de uso',
      ]) {
        expect(find.text(etiqueta), findsOneWidget);
      }
      expect(find.byType(TextFormField), findsNWidgets(4));
      expect(find.text('Confirmación de correo'), findsNothing);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(3)).obscureText,
        isTrue,
      );
      for (final campo in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(campo.controller!.text, isEmpty);
      }
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isFalse,
      );
    },
  );

  testWidgets('Crear cuenta inválida muestra errores por campo y no registra', (
    tester,
  ) async {
    await abrirRegistro(tester);
    final iniciales = datosPrueba.usuariosRepository.todos.length;
    await rellenar(
      tester,
      nombre: '  ',
      correo: 'incorrecto',
      nombreUsuario: '',
      contrasena: '',
      aceptar: false,
    );
    await pulsar(tester, 'Crear cuenta');
    expect(find.text('Introduce tu nombre y apellidos'), findsOneWidget);
    expect(
      find.text('Introduce un correo con formato nombre@dominio.ext'),
      findsOneWidget,
    );
    expect(find.text('Introduce tu contraseña'), findsOneWidget);
    expect(
      find.text('Debes aceptar las condiciones para crear la cuenta'),
      findsOneWidget,
    );
    expect(find.byType(RegistroScreen), findsOneWidget);
    expect(datosPrueba.usuariosRepository.todos, hasLength(iniciales));
    expect(datosPrueba.sesion.iniciada, isFalse);
  });

  testWidgets(
    'El usuario muestra disponibilidad mientras se escribe sin enviar',
    (tester) async {
      await abrirRegistro(tester);
      final campo = find.byType(TextFormField).at(1);
      expect(find.text('Nombre de usuario disponible'), findsNothing);
      expect(find.text('Introduce tu nombre de usuario'), findsNothing);
      await tester.enterText(campo, ' ALEX ');
      await tester.pumpAndSettle();
      expect(
        find.text('Este nombre de usuario ya está registrado'),
        findsOneWidget,
      );
      expect(find.text('Nombre de usuario disponible'), findsNothing);
      await tester.enterText(campo, 'maria.perez');
      await tester.pumpAndSettle();
      expect(find.text('Nombre de usuario disponible'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      expect(
        find.text('Este nombre de usuario ya está registrado'),
        findsNothing,
      );
      await tester.enterText(campo, 'a');
      await tester.pumpAndSettle();
      expect(
        find.text('El nombre de usuario debe tener entre 3 y 20 caracteres'),
        findsOneWidget,
      );
      expect(find.text('Nombre de usuario disponible'), findsNothing);
      expect(datosPrueba.sesion.iniciada, isFalse);
    },
  );

  testWidgets(
    'Rechaza usuarios y correos duplicados ignorando mayúsculas y espacios',
    (tester) async {
      await abrirRegistro(tester);
      final correo = datosPrueba.usuariosRepository.inicial.correo;
      await rellenar(
        tester,
        correo: ' ${correo.toUpperCase()} ',
        nombreUsuario: ' ALEX ',
      );
      await pulsar(tester, 'Crear cuenta');
      expect(find.text('Este correo ya está registrado'), findsOneWidget);
      expect(
        find.text('Este nombre de usuario ya está registrado'),
        findsOneWidget,
      );
      expect(find.byType(RegistroScreen), findsOneWidget);
      expect(datosPrueba.sesion.iniciada, isFalse);
    },
  );

  testWidgets(
    'Alta normalizada retorna al login sin sesión y permite acceder con la nueva cuenta',
    (tester) async {
      await abrirRegistro(tester);
      datosPrueba.sesion.destinoPendiente = '/reservas';
      final iniciales = datosPrueba.usuariosRepository.todos.length;
      await rellenar(
        tester,
        nombre: ' María Pérez ',
        correo: ' MARIA.PEREZ@bolava.es ',
        nombreUsuario: ' MARIA.PEREZ ',
      );
      await pulsar(tester, 'Crear cuenta');
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(RegistroScreen), findsNothing);
      expect(
        find.text('Cuenta creada. Ya puedes iniciar sesión'),
        findsOneWidget,
      );
      expect(datosPrueba.sesion.iniciada, isFalse);
      expect(datosPrueba.sesion.destinoPendiente, '/reservas');
      expect(datosPrueba.usuariosRepository.todos, hasLength(iniciales + 1));
      final campos = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      expect(campos[0].controller!.text, 'maria.perez');
      expect(campos[1].controller!.text, isEmpty);
      // Este caso verifica el alta y el acceso; el retorno protegido se cubre en navegación.
      datosPrueba.sesion.limpiarDestino();
      await pulsar(tester, 'Entrar');
      expect(find.text('Introduce tu contraseña'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).at(1), 'clave1234');
      await pulsar(tester, 'Entrar');
      expect(find.byType(EspaciosScreen), findsOneWidget);
      expect(datosPrueba.sesion.usuario!.nombre, 'María Pérez');
      expect(datosPrueba.sesion.usuario!.correo, 'maria.perez@bolava.es');
    },
  );

  testWidgets(
    'Limpiar solicita confirmación y restablece campos, condiciones y errores',
    (tester) async {
      await abrirRegistro(tester);
      await rellenar(tester, nombreUsuario: 'alex');
      await pulsar(tester, 'Crear cuenta');
      await pulsar(tester, 'Limpiar');
      await pulsar(tester, 'Cancelar');
      expect(
        find.text('Este nombre de usuario ya está registrado'),
        findsOneWidget,
      );
      await pulsar(tester, 'Limpiar');
      await pulsar(tester, 'Limpiar');
      expect(find.byType(AlertDialog), findsNothing);
      for (final campo in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(campo.controller!.text, isEmpty);
      }
      expect(
        tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
        isFalse,
      );
      expect(
        find.text('Este nombre de usuario ya está registrado'),
        findsNothing,
      );
      expect(find.text('Nombre de usuario disponible'), findsNothing);
      expect(find.text('Introduce tu nombre y apellidos'), findsNothing);
    },
  );

  testWidgets('Atrás protege los cambios y solo descarta al aceptar', (
    tester,
  ) async {
    await abrirRegistro(tester);
    await tester.enterText(
      find.byType(TextFormField).first,
      'Nombre sin guardar',
    );
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await pulsar(tester, 'Seguir editando');
    expect(find.byType(RegistroScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await pulsar(tester, 'Descartar cambios');
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(RegistroScreen), findsNothing);
  });

  testWidgets(
    'Volver al acceso pide descarte sin registrar y reabrir muestra campos vacíos',
    (tester) async {
      await abrirRegistro(tester);
      final iniciales = datosPrueba.usuariosRepository.todos.length;
      await rellenar(tester);
      await pulsar(tester, 'Volver al inicio de sesión');
      expect(find.byType(AlertDialog), findsOneWidget);
      await pulsar(tester, 'Seguir editando');
      expect(find.byType(RegistroScreen), findsOneWidget);
      await pulsar(tester, 'Volver al inicio de sesión');
      await pulsar(tester, 'Descartar cambios');
      await pulsar(tester, 'Registrarse');
      for (final campo in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(campo.controller!.text, isEmpty);
      }
      expect(datosPrueba.usuariosRepository.todos, hasLength(iniciales));
    },
  );

  testWidgets(
    'Registro abierto directamente vuelve al acceso con la cuenta creada',
    (tester) async {
      await pumpApp(
        tester,
        MaterialApp(theme: AppTema.claro, home: const RegistroScreen()),
      );
      datosPrueba.sesion.destinoPendiente = '/reservas';
      await rellenar(tester);
      await pulsar(tester, 'Crear cuenta');
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(RegistroScreen), findsNothing);
      expect(
        find.text('Cuenta creada. Ya puedes iniciar sesión'),
        findsOneWidget,
      );
      final campos = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      expect(campos[0].controller!.text, 'maria.perez');
      expect(campos[1].controller!.text, isEmpty);
      expect(datosPrueba.sesion.iniciada, isFalse);
      expect(datosPrueba.sesion.destinoPendiente, '/reservas');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Atrás desde registro raíz intacto abre el acceso sin preguntar',
    (tester) async {
      await pumpApp(
        tester,
        MaterialApp(theme: AppTema.claro, home: const RegistroScreen()),
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(RegistroScreen), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(datosPrueba.sesion.iniciada, isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Registro y errores admiten teclado, móvil pequeño y texto grande',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 568);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await pumpApp(
        tester,
        MaterialApp(
          theme: AppTema.claro,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(2),
              viewInsets: const EdgeInsets.only(bottom: 240),
            ),
            child: child!,
          ),
          home: const LoginScreen(),
        ),
      );
      await pulsar(tester, 'Registrarse');
      await pulsar(tester, 'Crear cuenta');
      expect(find.text('Introduce tu contraseña'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await rellenar(tester);
      await pulsar(tester, 'Crear cuenta');
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
