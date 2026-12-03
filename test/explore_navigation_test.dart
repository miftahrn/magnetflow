import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:magnetflow/data/services/catalog_service.dart';
import 'package:magnetflow/pages/explore_page.dart';

void main() {
  testWidgets('opens the catalog page as a standalone route', (tester) async {
    final service = CatalogService(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({
            'response': {'docs': []},
          }),
          200,
        ),
      ),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () =>
                  Get.to(() => ExplorePage(catalogService: service)),
              child: const Text('Open catalog'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open catalog'));
    await tester.pumpAndSettle();

    expect(find.text('Jelajah'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    Get.reset();
  });
}
