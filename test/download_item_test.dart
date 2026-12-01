import 'package:flutter_test/flutter_test.dart';
import 'package:magnetflow/data/models/download_item.dart';
import 'package:magnetflow/utils/formatters.dart';

void main() {
  group('DownloadItem', () {
    final createdAt = DateTime.utc(2025, 1, 2, 3, 4);
    final item = DownloadItem(
      id: 'item-1',
      name: 'contoh.pdf',
      description: 'Contoh',
      fileSize: 1024,
      progress: 0.4,
      status: DownloadStatus.queued,
      speed: 0,
      source: 'praktikum',
      createdAt: createdAt,
    );

    test('serializes and restores persisted fields', () {
      final restored = DownloadItem.fromMap(item.toMap());
      expect(restored.id, item.id);
      expect(restored.progress, item.progress);
      expect(restored.status, item.status);
      expect(restored.createdAt, createdAt);
    });

    test('copyWith keeps progress within valid bounds', () {
      expect(item.copyWith(progress: 1.5).progress, 1);
      expect(item.copyWith(progress: -0.5).progress, 0);
    });

    test('unknown stored status is marked failed', () {
      final map = item.toMap()..['status'] = 'unknown';
      expect(DownloadItem.fromMap(map).status, DownloadStatus.failed);
    });
  });

  test('formats byte sizes and remaining time', () {
    expect(formatFileSize(0), '0 B');
    expect(formatFileSize(1024), '1.0 KB');
    expect(formatFileSize(1536), '1.5 KB');
    expect(formatRemaining(0), 'Hampir selesai');
    expect(formatRemaining(125), '2m 5d');
  });
}
