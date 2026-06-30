

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:eventos_app/main.dart';
import 'package:eventos_app/services/api_service.dart';

void main() {
  testWidgets('Mostra estado vazio de eventos com mock HTTP', (WidgetTester tester) async {
    final client = MockClient((request) async {
      if (request.method == 'GET' && request.url.path.contains('/api/eventos')) {
        return http.Response('[]', 200, headers: {'content-type': 'application/json'});
      }
      return http.Response('[]', 200, headers: {'content-type': 'application/json'});
    });

    await tester.pumpWidget(MyApp(api: ApiService(baseUrl: 'http://localhost:8080', client: client)));
    await tester.pumpAndSettle();

    // Verify that the Eventos page is shown with the mocked empty response.
    expect(find.text('Nenhum evento encontrado'), findsOneWidget);
  });
}
