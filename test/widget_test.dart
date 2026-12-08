import 'dart:convert';

import 'package:diario_do_multiverso/data/notes_repository.dart';
import 'package:diario_do_multiverso/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  testWidgets('Busca, valida, cria, edita e exclui pela interface', (
    tester,
  ) async {
    sqfliteFfiInit();
    final repository = NotesRepository(
      databaseFactoryFfiNoIsolate,
      inMemoryDatabasePath,
    );

    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/character/');
      final searching = request.url.queryParameters['name'];
      return http.Response(
        jsonEncode({
          'info': {'next': null},
          'results': [
            if (searching == 'Morty')
              {
                'id': 2,
                'name': 'Morty Smith',
                'species': 'Human',
                'origin': {'name': 'Earth'},
                'image': 'https://example.com/morty.png',
              },
          ],
        }),
        200,
      );
    });
    addTearDown(client.close);

    await tester.pumpWidget(
      Provider<http.Client>.value(
        value: client,
        child: DiarioApp(repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Morty');
    await tester.tap(find.byTooltip('Buscar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morty Smith'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Salvar ficha'));
    await tester.pumpAndSettle();
    expect(find.text('Selecione uma nota.'), findsOneWidget);
    expect(find.text('Escreva uma anotação.'), findsOneWidget);

    await tester.tap(find.text('Nota'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('4 de 5').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Minha primeira ficha.');
    await tester.ensureVisible(find.text('Salvar ficha'));
    await tester.tap(find.text('Salvar ficha'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Minhas fichas'));
    await tester.pumpAndSettle();
    expect(find.text('Minha primeira ficha.'), findsOneWidget);
    expect(find.text('4/5'), findsOneWidget);

    await tester.tap(find.text('Morty Smith'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Anotação editada.');
    await tester.ensureVisible(find.text('Salvar ficha'));
    await tester.tap(find.text('Salvar ficha'));
    await tester.pumpAndSettle();
    expect(find.text('Anotação editada.'), findsOneWidget);

    await tester.tap(find.text('Morty Smith'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Excluir ficha'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhuma ficha salva'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    final closing = repository.close();
    await tester.pump();
    await closing;
  });
}
