import 'package:flutter_test/flutter_test.dart';
import 'package:magnetflow/controllers/download_controller.dart';
import 'package:magnetflow/data/models/download_item.dart';
import 'package:magnetflow/data/services/database_service.dart';
import 'package:magnetflow/data/services/notification_service.dart';

class _MemoryDatabase extends DatabaseService {
  final Map<String, DownloadItem> items = {};

  @override
  Future<List<DownloadItem>> getDownloads() async => items.values.toList();

  @override
  Future<void> saveDownload(DownloadItem item) async {
    items[item.id] = item;
  }

  @override
  Future<void> deleteDownload(String id) async {
    items.remove(id);
  }

  @override
  Future<void> deleteCompleted() async {
    items.removeWhere(
      (_, item) => const {
        DownloadStatus.completed,
        DownloadStatus.cancelled,
        DownloadStatus.failed,
      }.contains(item.status),
    );
  }
}

class _NoopNotifications extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> showComplete(String fileName) async {}
}

void main() {
  test('queue never runs more than two simulations concurrently', () async {
    final controller = DownloadController(
      database: _MemoryDatabase(),
      notifications: _NoopNotifications(),
    );
    await controller.initialize();

    final first = await controller.addDownload(
      name: 'satu.demo',
      description: '',
      source: 'test',
    );
    await controller.addDownload(
      name: 'dua.demo',
      description: '',
      source: 'test',
    );
    await controller.addDownload(
      name: 'tiga.demo',
      description: '',
      source: 'test',
    );
    expect(controller.activeCount, 2);
    expect(
      controller.downloads
          .where((item) => item.status == DownloadStatus.queued)
          .length,
      1,
    );

    await controller.pauseDownload(first.id);
    expect(controller.activeCount, 2);
    expect(
      controller.downloads
          .where((item) => item.status == DownloadStatus.queued)
          .length,
      0,
    );
    controller.onClose();
  });
}
