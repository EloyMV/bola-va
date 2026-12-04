import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto/main.dart';
import 'package:proyecto/ui/acceso/ui/login_screen.dart';
import 'package:proyecto/ui/core/theme/app_colores.dart';
import 'package:proyecto/ui/core/theme/app_tema.dart';
import 'package:proyecto/ui/core/ui/navegacion_principal.dart';
import 'package:proyecto/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:proyecto/ui/espacios/ui/espacios_screen.dart';
import 'package:proyecto/ui/inicio/ui/inicio_screen.dart';
import 'package:proyecto/ui/perfil/ui/perfil_screen.dart';
import 'package:proyecto/ui/reservas/ui/mis_reservas_screen.dart';
import 'package:proyecto/ui/reservas/ui/nueva_reserva_screen.dart';

void vistaMovil(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

void main() {
  setUp(prepararDatos);

  testWidgets('Cabecera y barra inferior permanecen visibles al desplazar', (
    tester,
  ) async {
    vistaMovil(tester);
    const finalContenido = Key('final-contenido');
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: EspaciosScreen(
          contenido: Column(
            children: [
              const SizedBox(height: 1400, child: Text('Contenido largo')),
              FilledButton(
                key: finalContenido,
                onPressed: () {},
                child: const Text('Final del contenido'),
              ),
            ],
          ),
        ),
      ),
    );
    final cabecera = tester.getRect(find.byType(AppBar));
    final barra = tester.getRect(find.byKey(const Key('barra-inferior')));
    await tester.ensureVisible(find.byKey(finalContenido));
    await tester.pumpAndSettle();

    expect(tester.getRect(find.byType(AppBar)), cabecera);
    expect(tester.getRect(find.byKey(const Key('barra-inferior'))), barra);
    expect(find.text('Perfil').hitTestable(), findsOneWidget);
    expect(find.text('Inicio').hitTestable(), findsOneWidget);
    expect(find.text('Explorar').hitTestable(), findsOneWidget);
    expect(find.text('Mis reservas').hitTestable(), findsOneWidget);
    expect(
      tester.getRect(find.byKey(finalContenido)).bottom,
      lessThanOrEqualTo(barra.top),
    );
    expect(find.text('Cerrar sesión'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cabecera y barra inferior usan degradado en tema claro', (
    tester,
  ) async {
    vistaMovil(tester);
    await pumpApp(
      tester,
      MaterialApp(
        theme: AppTema.claro,
        home: const EspaciosScreen(contenido: SizedBox.shrink()),
      ),
    );

    final cabecera = tester.widget<AppBar>(find.byType(AppBar));
    final botonPerfil = tester.widget<TextButton>(
      find.byKey(const Key('abrir-perfil')),
    );
    final barraInferior = tester.widget<Container>(
      find.byKey(const Key('barra-inferior')),
    );

    expect(
      (cabecera.flexibleSpace! as DecoratedBox).decoration,
      const BoxDecoration(gradient: AppColores.degradadoBarras),
    );
    expect(
      (barraInferior.decoration! as BoxDecoration).gradient,
      AppColores.degradadoBarras,
    );
    expect(
      botonPerfil.style!.backgroundColor!.resolve({}),
      AppColores.verdeSuave,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'La barra descarta el formulario y conserva el detalle de la otra sección',
    (tester) async {
      vistaMovil(tester);
      datosPrueba.sesion.cerrar();
      await pumpApp(tester, const MyApp());
      expect(find.byType(NavegacionPrincipal), findsNothing);
      expect(find.byType(AccesoPerfil), findsNothing);
      await rellenarAcceso(tester);
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();
      expect(find.byType(InicioScreen), findsOneWidget);
      expect(find.text('Perfil').hitTestable(), findsOneWidget);
      expect(
        find.widgetWithText(TextButton, 'Inicio').hitTestable(),
        findsOneWidget,
      );
      expect(find.text('Explorar').hitTestable(), findsOneWidget);
      expect(find.text('Mis reservas').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Explorar'));
      await tester.pumpAndSettle();
      datosPrueba.espacios.seleccionarTurno(
        datosPrueba.espacios.turnos.indexWhere((f) => f.libre),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const ValueKey('espacio-card-central')),
      );
      await tester.tap(find.byKey(const ValueKey('espacio-card-central')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Reservar').first);
      await tester.tap(find.text('Reservar').first);
      await tester.pumpAndSettle();
      expect(find.byType(NuevaReservaScreen), findsOneWidget);

      final asistentes = find.byKey(const Key('asistentes'));
      await tester.ensureVisible(asistentes);
      await tester.enterText(asistentes, '2');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mis reservas'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('Seguir editando'));
      await tester.pumpAndSettle();
      expect(find.byType(NuevaReservaScreen), findsOneWidget);
      expect(tester.widget<TextFormField>(asistentes).controller!.text, '2');
      await tester.tap(find.text('Mis reservas'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Descartar cambios'));
      await tester.pumpAndSettle();
      expect(find.byType(MisReservasScreen), findsOneWidget);
      expect(
        find.byType(NuevaReservaScreen, skipOffstage: false),
        findsNothing,
      );
      expect(
        find.byType(EspacioDetalleScreen, skipOffstage: false),
        findsOneWidget,
      );
      expect(
        Navigator.of(tester.element(find.byType(MisReservasScreen))).canPop(),
        isFalse,
      );

      await tester.tap(find.text('Inicio'));
      await tester.pumpAndSettle();
      expect(find.byType(InicioScreen), findsOneWidget);
      expect(find.byType(EspacioDetalleScreen), findsNothing);
      await tester.tap(find.text('Explorar'));
      await tester.pumpAndSettle();
      expect(find.byType(EspacioDetalleScreen), findsOneWidget);
      expect(
        find.byType(NuevaReservaScreen, skipOffstage: false),
        findsNothing,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(EspaciosScreen), findsOneWidget);
      await tester.tap(find.text('Explorar'));
      await tester.pumpAndSettle();
      expect(find.byType(EspaciosScreen, skipOffstage: false), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.byType(EspaciosScreen))).canPop(),
        isFalse,
      );
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Cerrar sesión'));
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(find.byType(PerfilScreen), findsOneWidget);
      expect(datosPrueba.usuariosRepository.actual, isNotNull);
      await tester.tap(find.text('Cerrar sesión'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(datosPrueba.usuariosRepository.actual, isNull);
      expect(find.byType(PerfilScreen, skipOffstage: false), findsNothing);
      expect(find.byType(NavegacionPrincipal), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Los accesos fijos admiten texto ampliado en claro y oscuro', (
    tester,
  ) async {
    vistaMovil(tester);
    tester.view.physicalSize = const Size(320, 568);
    for (final oscuro in [false, true]) {
      await pumpApp(
        tester,
        MaterialApp(
          key: ValueKey(oscuro),
          theme: oscuro ? AppTema.oscuro : AppTema.claro,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(2.4)),
            child: child!,
          ),
          home: const EspaciosScreen(contenido: SizedBox(height: 900)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Perfil').hitTestable(), findsOneWidget);
      expect(find.text('Inicio').hitTestable(), findsOneWidget);
      expect(find.text('Explorar').hitTestable(), findsOneWidget);
      expect(find.text('Mis reservas').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
