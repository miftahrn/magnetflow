import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/download_controller.dart';
import '../data/models/download_item.dart';
import '../utils/formatters.dart';
import '../widgets/page_theme.dart';

class DownloadDetailPage extends StatelessWidget {
  const DownloadDetailPage({required this.downloadId, super.key});
  final String downloadId;

  static const _accentColor = Color(0xFF00B8D9);

  @override
  Widget build(BuildContext context) {
    return PageTheme(
      accentColor: _accentColor,
      child: Builder(
        builder: (context) {
          final controller = Get.find<DownloadController>();
          return Scaffold(
            appBar: AppBar(title: const Text('Detail simulasi')),
            body: Obx(() {
              final item = controller.findById(downloadId);
              if (item == null) {
                return const Center(child: Text('Item tidak ditemukan.'));
              }
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Icon(
                        Icons.insert_drive_file_outlined,
                        size: 46,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    item.name,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    item.description.isEmpty
                        ? 'Ini adalah simulasi, bukan file yang diunduh.'
                        : item.description,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          LinearProgressIndicator(
                            value: item.progress,
                            minHeight: 8,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${(item.progress * 100).round()}% · ${_status(item)}',
                          ),
                          const Divider(height: 28),
                          _DetailRow(
                            'Ukuran contoh',
                            formatFileSize(item.fileSize),
                          ),
                          _DetailRow(
                            'Kecepatan simulasi',
                            item.status == DownloadStatus.downloading
                                ? formatSpeed(item.speed)
                                : '-',
                          ),
                          _DetailRow('Sumber / referensi', item.source),
                          _DetailRow('Mulai', formatDateTime(item.createdAt)),
                          _DetailRow(
                            'Selesai',
                            formatDateTime(item.completedAt),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _Actions(item: item, controller: controller),
                ],
              );
            }),
          );
        },
      ),
    );
  }

  String _status(DownloadItem item) => switch (item.status) {
    DownloadStatus.queued => 'Menunggu antrean',
    DownloadStatus.downloading => 'Berjalan',
    DownloadStatus.paused => 'Dijeda',
    DownloadStatus.completed => 'Selesai',
    DownloadStatus.cancelled => 'Dibatalkan',
    DownloadStatus.failed => 'Gagal',
  };
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 14),
        Flexible(child: Text(value, textAlign: TextAlign.end)),
      ],
    ),
  );
}

class _Actions extends StatelessWidget {
  const _Actions({required this.item, required this.controller});
  final DownloadItem item;
  final DownloadController controller;
  @override
  Widget build(BuildContext context) {
    if (item.status == DownloadStatus.downloading) {
      return FilledButton.icon(
        onPressed: () => controller.pauseDownload(item.id),
        icon: const Icon(Icons.pause),
        label: const Text('Jeda simulasi'),
      );
    }
    if (item.status == DownloadStatus.queued ||
        item.status == DownloadStatus.paused) {
      return FilledButton.icon(
        onPressed: () => controller.resumeDownload(item.id),
        icon: const Icon(Icons.play_arrow),
        label: const Text('Lanjutkan simulasi'),
      );
    }
    if (item.status == DownloadStatus.failed ||
        item.status == DownloadStatus.cancelled) {
      return FilledButton.icon(
        onPressed: () => controller.retryDownload(item.id),
        icon: const Icon(Icons.refresh),
        label: const Text('Coba lagi'),
      );
    }
    return const SizedBox.shrink();
  }
}
