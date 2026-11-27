import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/acceso/ui/login_screen.dart';
import 'package:proyecto/ui/acceso/ui/registro_screen.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';
import 'package:proyecto/ui/espacios/ui/espacios_screen.dart';

Future<void> pulsar(WidgetTester tester, String texto) async {
  final boton = find.text(texto).last;
  await tester.ensureVisible(boton);
  await tester.tap(boton);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => prepararDatos(iniciarSesion: false));

  testWidgets(
    'Acceso muestra nombre y correo sin contraseña ni accesos alternativos',
    (tester) async {
      await pumpApp(tester, const MyApp());
      expect(find.text('Nombre'), findsOneWidget);
      expect(find.text('Correo electrónico'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('Contraseña'), findsNothing);
      expect(find.text('Continuar con Google'), findsNothing);
      expect(find.text('Continuar con Apple'), findsNothing);
      expect(datosPrueba.sesion.iniciada, isFalse);
    },
  );

  testWidgets(
    'Los campos vacíos y el correo incorrecto impiden iniciar sesión',
    (tester) async {
      await pumpApp(tester, const MyApp());
      await tester.enterText(find.byType(TextFormField).at(0), '   ');
      await tester.enterText(find.byType(TextFormField).at(1), '');
      await pulsar(tester, 'Entrar');
      expect(find.text('Introduce tu nombre y apellidos'), findsOneWidget);
      expect(find.text('Introduce tu correo electrónico'), findsOneWidget);
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'correo sin formato',
      );
      await pulsar(tester, 'Entrar');
      expect(
        find.text('Introduce un correo con formato nombre@dominio.ext'),
        findsOneWidget,
      );
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(datosPrueba.sesion.iniciada, isFalse);
    },
  );

  testWidgets(
    'Datos de personas distintas conservan campos y destino pendiente',
    (tester) async {
      await pumpApp(tester, const MyApp());
      datosPrueba.sesion.destinoPendiente = '/reservas';
      await tester.enterText(find.byType(TextFormField).at(0), 'Otra persona');
      await pulsar(tester, 'Entrar');
      expect(find.text('Los datos de acceso no son correctos'), findsOneWidget);
      expect(find.byType(EspaciosScreen), findsNothing);
      expect(datosPrueba.sesion.iniciada, isFalse);
      expect(datosPrueba.sesion.destinoPendiente, '/reservas');
      final campo = tester.widget<TextField>(find.byType(TextField).first);
      expect(campo.controller!.text, 'Otra persona');
    },
  );

  testWidgets(
    'Entrar normaliza espacios y correo y utiliza el usuario registrado',
    (tester) async {
      await pumpApp(tester, const MyApp());
      final usuario = datosPrueba.usuariosRepository.inicial;
      await tester.enterText(
        find.byType(TextFormField).at(0),
        '  ${usuario.nombre}  ',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        ' ${usuario.correo.toUpperCase()} ',
      );
      await pulsar(tester, 'Entrar');
      expect(find.byType(EspaciosScreen), findsOneWidget);
      expect(datosPrueba.sesion.usuario!.id, usuario.id);
      final navigator = Navigator.of(
        tester.element(find.byType(EspaciosScreen)),
      );
      expect(navigator.canPop(), isFalse);
      expect(await navigator.maybePop(), isFalse);
    },
  );

  testWidgets(
    'Limpiar confirma cambios y elimina valores y errores sin perder el destino',
    (tester) async {
      await pumpApp(tester, const MyApp());
      datosPrueba.sesion.destinoPendiente = '/reservas';
      await tester.enterText(find.byType(TextFormField).first, 'Otra persona');
      await pulsar(tester, 'Entrar');
      await pulsar(tester, 'Limpiar');
      expect(find.byType(AlertDialog), findsOneWidget);
      await pulsar(tester, 'Cancelar');
      expect(find.text('Los datos de acceso no son correctos'), findsOneWidget);
      await pulsar(tester, 'Limpiar');
      await pulsar(tester, 'Limpiar');
      for (final campo in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(campo.controller!.text, isEmpty);
      }
      expect(find.text('Los datos de acceso no son correctos'), findsNothing);
      expect(find.text('Introduce tu nombre y apellidos'), findsNothing);
      expect(datosPrueba.sesion.destinoPendiente, '/reservas');
      await pulsar(tester, 'Entrar');
      expect(find.text('Introduce tu nombre y apellidos'), findsOneWidget);
    },
  );

  testWidgets(
    'Registro conserva el formulario de acceso y el destino pendiente',
    (tester) async {
      await pumpApp(tester, const MyApp());
      datosPrueba.sesion.destinoPendiente = '/reservas';
      await tester.enterText(
        find.byType(TextFormField).first,
        'Mi nombre escrito',
      );
      await pulsar(tester, 'Registrarse');
      expect(find.byType(RegistroScreen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      final campo = tester.widget<TextField>(find.byType(TextField).first);
      expect(campo.controller!.text, 'Mi nombre escrito');
      expect(datosPrueba.sesion.destinoPendiente, '/reservas');
    },
  );

  testWidgets('Explorar con cambios pide descarte y abre catálogo sin sesión', (
    tester,
  ) async {
    await pumpApp(tester, const MyApp());
    await tester.enterText(find.byType(TextFormField).first, 'Otra persona');
    await pulsar(tester, 'Explorar espacios');
    expect(find.byType(AlertDialog), findsOneWidget);
    await pulsar(tester, 'Seguir editando');
    expect(find.byType(LoginScreen), findsOneWidget);
    await pulsar(tester, 'Explorar espacios');
    await pulsar(tester, 'Descartar cambios');
    expect(find.byType(EspaciosScreen), findsOneWidget);
    expect(datosPrueba.sesion.iniciada, isFalse);
  });

  testWidgets('Login admite teclado abierto, móvil pequeño y texto grande', (
    tester,
  ) async {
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
    await tester.ensureVisible(find.byType(TextFormField).last);
    await tester.showKeyboard(find.byType(TextFormField).last);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byType(EspaciosScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
