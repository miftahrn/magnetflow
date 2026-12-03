import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:magnetflow/controllers/download_controller.dart';
import 'package:magnetflow/data/models/download_item.dart';
import 'package:magnetflow/data/services/database_service.dart';
import 'package:magnetflow/data/services/notification_service.dart';
import 'package:magnetflow/pages/download_detail_page.dart';

class _MemoryDatabase extends DatabaseService {
  _MemoryDatabase(this.item);

  final DownloadItem item;

  @override
  Future<List<DownloadItem>> getDownloads() async => [item];

  @override
  Future<void> saveDownload(DownloadItem item) async {}
}

class _NoopNotifications extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> showComplete(String fileName) async {}
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('opens download detail through GetX navigation', (tester) async {
    final item = DownloadItem(
      id: 'download-detail-test',
      name: 'sample.iso',
      description: 'Sample download for the navigation test.',
      fileSize: 1024,
      progress: 0.5,
      status: DownloadStatus.paused,
      speed: 0,
      source: 'Test',
      createdAt: DateTime(2026),
    );
    final controller = DownloadController(
      database: _MemoryDatabase(item),
      notifications: _NoopNotifications(),
    );
    Get.put(controller);
    await controller.initialize();
    expect(controller.findById(item.id), isNotNull);

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () =>
                  Get.to(() => DownloadDetailPage(downloadId: item.id)),
              child: const Text('Open detail'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Open detail'));
    await tester.pumpAndSettle();

    expect(find.text('Detail simulasi'), findsOneWidget);
    expect(find.text(item.name), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    Get.reset();
  });
}
