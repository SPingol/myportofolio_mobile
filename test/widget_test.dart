import 'dart:convert';

import 'package:flutter/material.dart' as fl;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail_screen.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

void main() {
  final sampleEducationJson = <String, dynamic>{
    'id': '11111111-1111-1111-1111-111111111111',
    'degree': 'S1 Ilmu Komputer KKI',
    'institution': 'Universitas Indonesia',
    'date_range': '2025 – Present',
    'description_header': 'Coursework:',
    'coursework': 'Data Structures\nAlgorithms',
    'location': 'Depok, Indonesia',
    'coursework_list': <String>['Data Structures', 'Algorithms'],
    'star_count': 2,
    'is_starred': false,
    'starred_by_names': 'serafin, reviewer',
  };

  http.Response jsonResponse(Object body, [int statusCode = 200]) {
    return http.Response(
      jsonEncode(body),
      statusCode,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  }

  Widget buildTestableScreen({
    required ApiClient apiClient,
    required Widget child,
    String? initialToken,
  }) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        ChangeNotifierProvider<AuthState>(
          create: (_) => AuthState(apiClient, initialToken: initialToken),
        ),
      ],
      child: fl.MaterialApp(
        localizationsDelegates: const [DefaultMaterialLocalizations.delegate],
        builder: (context, innerChild) {
          return ScaffoldMessenger(
            child: innerChild ?? const SizedBox.shrink(),
          );
        },
        home: child,
      ),
    );
  }

  group('Education model & ApiClient', () {
    test('Education fromJson and toJson map snake_case fields properly', () {
      final education = Education.fromJson(sampleEducationJson);

      expect(education.id, '11111111-1111-1111-1111-111111111111');
      expect(education.degree, 'S1 Ilmu Komputer KKI');
      expect(education.institution, 'Universitas Indonesia');
      expect(education.dateRange, '2025 – Present');
      expect(education.descriptionHeader, 'Coursework:');
      expect(education.coursework, 'Data Structures\nAlgorithms');
      expect(education.location, 'Depok, Indonesia');
      expect(education.courseworkList, ['Data Structures', 'Algorithms']);
      expect(education.starCount, 2);

      final encoded = education.toJson();
      expect(encoded.containsKey('id'), isFalse);
      expect(encoded.containsKey('coursework_list'), isFalse);
      expect(encoded.containsKey('star_count'), isFalse);
      expect(encoded['degree'], 'S1 Ilmu Komputer KKI');
      expect(encoded['date_range'], '2025 – Present');
    });

    test(
      'ApiClient.getEducations fetches without Authorization header',
      () async {
        final mockHttp = MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/v1/education/');
          expect(request.headers.containsKey('Authorization'), isFalse);
          return jsonResponse([sampleEducationJson]);
        });

        final client = ApiClient(client: mockHttp);
        final results = await client.getEducations();

        expect(results, hasLength(1));
        expect(results.first.degree, 'S1 Ilmu Komputer KKI');
      },
    );
  });

  group('Home & Education screens', () {
    testWidgets('Home screen renders portfolio menu including Education', (
      WidgetTester tester,
    ) async {
      final mockHttp = MockClient((request) async => jsonResponse([]));

      await tester.pumpWidget(MyApp(apiClient: ApiClient(client: mockHttp)));

      expect(find.text('MYPORTFOLIO'), findsOneWidget);
      expect(find.text('Welcome to MyPortfolio Mobile!'), findsOneWidget);
      expect(find.text('View Projects'), findsOneWidget);
      expect(find.text('Add Project'), findsOneWidget);
      expect(find.text('View Education'), findsOneWidget);
      expect(find.text('Add Education'), findsOneWidget);
    });

    testWidgets(
      'EducationListScreen displays entries and opens EducationDetailScreen',
      (WidgetTester tester) async {
        final mockHttp = MockClient((request) async {
          if (request.method == 'GET' &&
              request.url.path == '/api/v1/education/') {
            return jsonResponse([sampleEducationJson]);
          }
          return http.Response('Not Found', 404);
        });

        await tester.pumpWidget(
          buildTestableScreen(
            apiClient: ApiClient(client: mockHttp),
            child: const EducationListScreen(),
          ),
        );

        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        await tester.pumpAndSettle();

        expect(find.text('S1 Ilmu Komputer KKI'), findsOneWidget);
        expect(find.text('Universitas Indonesia'), findsOneWidget);
        expect(find.text('2025 – Present • Depok, Indonesia'), findsOneWidget);

        await tester.tap(find.text('S1 Ilmu Komputer KKI'));
        await tester.pumpAndSettle();

        expect(find.byType(EducationDetailScreen), findsOneWidget);
        expect(find.text('COURSEWORK:'), findsOneWidget);
        expect(find.text('• Data Structures'), findsOneWidget);
        expect(find.text('• Algorithms'), findsOneWidget);
        expect(
          find.text('2 star(s) • Starred by: serafin, reviewer'),
          findsOneWidget,
        );
      },
    );

    testWidgets('EducationListScreen shows empty state when no entries exist', (
      WidgetTester tester,
    ) async {
      final mockHttp = MockClient((request) async => jsonResponse([]));

      await tester.pumpWidget(
        buildTestableScreen(
          apiClient: ApiClient(client: mockHttp),
          child: const EducationListScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No education entries found.'), findsOneWidget);
    });

    testWidgets('EducationListScreen handles error state and retries', (
      WidgetTester tester,
    ) async {
      var attempts = 0;
      final mockHttp = MockClient((request) async {
        attempts++;
        if (attempts == 1) {
          return http.Response('Server Error', 500);
        }
        return jsonResponse([sampleEducationJson]);
      });

      await tester.pumpWidget(
        buildTestableScreen(
          apiClient: ApiClient(client: mockHttp),
          child: const EducationListScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Failed to load education'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('S1 Ilmu Komputer KKI'), findsOneWidget);
    });

    testWidgets(
      'EducationFormPage redirects to LoginScreen when unauthenticated',
      (WidgetTester tester) async {
        final mockHttp = MockClient((request) async => jsonResponse([]));

        await tester.pumpWidget(
          buildTestableScreen(
            apiClient: ApiClient(client: mockHttp),
            child: const EducationFormPage(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LoginScreen), findsOneWidget);
      },
    );

    testWidgets(
      'EducationFormPage submits POST with Token auth when logged in',
      (WidgetTester tester) async {
        Map<String, dynamic>? postedBody;
        String? authHeader;

        final mockHttp = MockClient((request) async {
          if (request.method == 'POST' &&
              request.url.path == '/api/v1/education/') {
            authHeader = request.headers['Authorization'];
            postedBody = jsonDecode(request.body) as Map<String, dynamic>;
            return jsonResponse(sampleEducationJson, 201);
          }
          return jsonResponse([]);
        });

        await tester.pumpWidget(
          buildTestableScreen(
            apiClient: ApiClient(client: mockHttp),
            initialToken: 'test-token-123',
            child: const EducationFormPage(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byType(TextFormField).at(0),
          'S1 Ilmu Komputer KKI',
        );
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'Universitas Indonesia',
        );
        await tester.enterText(
          find.byType(TextFormField).at(2),
          '2025 – Present',
        );
        await tester.enterText(
          find.byType(TextFormField).at(4),
          'Data Structures\nAlgorithms',
        );
        await tester.enterText(
          find.byType(TextFormField).at(5),
          'Depok, Indonesia',
        );

        final saveButton = find.text('Save');
        await tester.ensureVisible(saveButton);
        await tester.tap(saveButton);


        await tester.pump();
        await tester.pump(
          const Duration(milliseconds: 100),
        ); 
        await tester.pump(
          const Duration(milliseconds: 400),
        ); 

        expect(authHeader, 'Token test-token-123');
        expect(postedBody, isNotNull);
        expect(postedBody!.containsKey('id'), isFalse);
        expect(postedBody!['degree'], 'S1 Ilmu Komputer KKI');
        expect(postedBody!['institution'], 'Universitas Indonesia');
        expect(postedBody!['date_range'], '2025 – Present');
        expect(postedBody!['description_header'], 'Coursework:');
        expect(postedBody!['coursework'], 'Data Structures\nAlgorithms');
        expect(postedBody!['location'], 'Depok, Indonesia');
        expect(find.text('Education added successfully!'), findsOneWidget);

        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
      },
    );

    testWidgets('EducationFormPage clears session and prompts login on 401', (
      WidgetTester tester,
    ) async {
      final mockHttp = MockClient((request) async {
        if (request.method == 'POST' &&
            request.url.path == '/api/v1/education/') {
          return jsonResponse(<String, String>{
            'detail': 'Invalid token.',
          }, 401);
        }
        if (request.method == 'POST' &&
            request.url.path == '/api/v1/auth/logout/') {
          return http.Response('', 204);
        }
        return jsonResponse([]);
      });

      await tester.pumpWidget(
        buildTestableScreen(
          apiClient: ApiClient(client: mockHttp),
          initialToken: 'expired-token',
          child: const EducationFormPage(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'S1 Ilmu Komputer KKI',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Universitas Indonesia',
      );
      await tester.enterText(
        find.byType(TextFormField).at(2),
        '2025 – Present',
      );
      await tester.enterText(find.byType(TextFormField).at(4), 'Algorithms');

      final saveButton = find.text('Save');
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });
  });
}
