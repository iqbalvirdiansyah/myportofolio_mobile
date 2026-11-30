import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/experience_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

Widget _app(MockClientHandler handler) {
  final apiClient = ApiClient(
    baseUrl: 'http://test.local',
    client: MockClient(handler),
  );
  return MultiProvider(
    providers: [
      Provider.value(value: apiClient),
      ChangeNotifierProvider(create: (_) => AuthState(apiClient)),
    ],
    child: const MaterialApp(home: ExperienceListScreen()),
  );
}

void main() {
  testWidgets('shows experiences returned by the API', (tester) async {
    await tester.pumpWidget(
      _app(
        (_) async => http.Response(
          jsonEncode([
            {
              'id': 'exp-1',
              'title': 'Asisten Dosen PBP',
              'description': 'Membimbing mahasiswa.',
              'category': 'part-time',
              'is_ongoing': true,
            },
          ]),
          200,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Asisten Dosen PBP'), findsOneWidget);
  });

  testWidgets('shows empty state when the list is empty', (tester) async {
    await tester.pumpWidget(_app((_) async => http.Response('[]', 200)));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada pengalaman.'), findsOneWidget);
  });

  testWidgets('shows error with Retry that refetches', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      _app((_) async {
        calls++;
        return calls == 1
            ? http.Response('Server error', 500)
            : http.Response('[]', 200);
      }),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(find.text('Belum ada pengalaman.'), findsOneWidget);
  });
}
