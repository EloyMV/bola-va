import '../../../soporte/aplicacion_prueba.dart';

import 'package:flutter/material.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:proyecto/data/services/datos_demo.dart';

import 'package:proyecto/domain/models/espacio.dart';

import 'package:proyecto/ui/core/theme/app_tema.dart';

import 'package:proyecto/ui/espacios/ui/opiniones_espacio.dart';

final pistaCentral = DatosDemo.espacios[0];
final pistaExterior = DatosDemo.espacios[2];

Widget appDeOpiniones() => MaterialApp(
  theme: AppTema.claro,

  home: Builder(
    builder: (context) => Scaffold(
      body: Column(
        children: [
          for (final espacio in [pistaCentral, pistaExterior])
            TextButton(
              onPressed: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: Text(espacio.nombre)),

                    body: SingleChildScrollView(
                      child: OpinionesEspacio(espacio: espacio),
                    ),
                  ),
                ),
              ),

              child: Text(espacio.nombre),
            ),
        ],
      ),
    ),
  ),
);

Future<void> abrirPista(WidgetTester tester, Espacio espacio) async {
  await tester.tap(find.text(espacio.nombre));

  await tester.pumpAndSettle();
}

Future<void> publicarOpinion(WidgetTester tester, String texto) async {
  await tester.enterText(find.byType(TextField), texto);

  final publicar = find.text('Publicar opinión');

  await tester.ensureVisible(publicar);

  await tester.tap(publicar);

  await tester.pumpAndSettle();
}

void main() {
  setUp(prepararDatos);

  testWidgets(
    'La opinión y la media se conservan al salir y reabrir la pista',

    (tester) async {
      await pumpApp(tester, appDeOpiniones());

      await abrirPista(tester, pistaCentral);

      await publicarOpinion(tester, 'Volveremos a jugar aquí.');

      await tester.pageBack();

      await tester.pumpAndSettle();

      await abrirPista(tester, pistaCentral);

      expect(find.text('Volveremos a jugar aquí.'), findsOneWidget);

      expect(
        find.text('La pista estaba muy cuidada y la iluminación fue perfecta.'),
        findsOneWidget,
      );

      expect(find.text('4.7'), findsOneWidget);

      expect(find.text('· 3 valoraciones'), findsOneWidget);

      expect(pistaCentral.opiniones, hasLength(2));

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Publicar en una pista no cambia las opiniones de otra', (
    tester,
  ) async {
    await pumpApp(tester, appDeOpiniones());

    await abrirPista(tester, pistaCentral);

    await publicarOpinion(tester, 'Una partida estupenda.');

    await tester.pageBack();

    await tester.pumpAndSettle();

    await abrirPista(tester, pistaExterior);

    expect(find.text('Una partida estupenda.'), findsNothing);

    expect(
      find.text('La pista estaba muy cuidada y la iluminación fue perfecta.'),
      findsOneWidget,
    );

    expect(
      find.text('Buena atención y un horario cómodo para jugar.'),
      findsOneWidget,
    );

    expect(find.text('4.5'), findsOneWidget);

    expect(find.text('· 2 valoraciones'), findsOneWidget);

    expect(pistaExterior.opiniones, hasLength(2));

    expect(tester.takeException(), isNull);
  });
}
