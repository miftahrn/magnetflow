import 'package:flutter/material.dart';

import '../data/models/download_item.dart';
import '../utils/formatters.dart';

class DownloadCard extends StatelessWidget {
  const DownloadCard({
    required this.item,
    required this.onOpen,
    required this.onPause,
    required this.onResume,
    required this.onCancel,
    required this.onRetry,
    required this.onRemove,
    super.key,
  });

  final DownloadItem item;
  final VoidCallback onOpen;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onCancel;
  final VoidCallback onRetry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = item.status == DownloadStatus.downloading;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _fileIcon(item.name),
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${formatFileSize(item.fileSize)} · ${_statusLabel(item.status)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Detail',
                    onPressed: onOpen,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: item.progress,
                        minHeight: 8,
                        backgroundColor:
                            theme.colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('${(item.progress * 100).round()}%'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      active && item.speed > 0
                          ? '${formatSpeed(item.speed)} · ${formatRemaining(((1 - item.progress) * item.fileSize / item.speed).round())}'
                          : active
                          ? 'Menyiapkan simulasi'
                          : item.source,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (active)
                    IconButton(
                      tooltip: 'Jeda',
                      visualDensity: VisualDensity.compact,
                      onPressed: onPause,
                      icon: const Icon(Icons.pause_circle_outline),
                    ),
                  if (item.status == DownloadStatus.paused ||
                      item.status == DownloadStatus.queued)
                    IconButton(
                      tooltip: 'Lanjutkan',
                      visualDensity: VisualDensity.compact,
                      onPressed: onResume,
                      icon: const Icon(Icons.play_circle_outline),
                    ),
                  if (item.status == DownloadStatus.failed ||
                      item.status == DownloadStatus.cancelled)
                    IconButton(
                      tooltip: 'Coba lagi',
                      visualDensity: VisualDensity.compact,
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh),
                    ),
                  if (item.status == DownloadStatus.downloading ||
                      item.status == DownloadStatus.queued ||
                      item.status == DownloadStatus.paused)
                    IconButton(
                      tooltip: 'Batalkan',
                      visualDensity: VisualDensity.compact,
                      onPressed: onCancel,
                      icon: const Icon(Icons.close),
                    ),
                  if (!active && item.status != DownloadStatus.queued)
                    IconButton(
                      tooltip: 'Hapus',
                      visualDensity: VisualDensity.compact,
                      onPressed: onRemove,
                      icon: const Icon(Icons.delete_outline),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _fileIcon(String name) {
    final extension = name.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'png' || 'jpeg' => Icons.image_outlined,
      'pdf' || 'doc' || 'docx' => Icons.description_outlined,
      'mp4' || 'mp3' => Icons.movie_outlined,
      'zip' || 'rar' => Icons.folder_zip_outlined,
      _ => Icons.insert_drive_file_outlined,
    };
  }

  String _statusLabel(DownloadStatus status) => switch (status) {
    DownloadStatus.queued => 'Menunggu',
    DownloadStatus.downloading => 'Mengunduh',
    DownloadStatus.paused => 'Dijeda',
    DownloadStatus.completed => 'Selesai',
    DownloadStatus.cancelled => 'Dibatalkan',
    DownloadStatus.failed => 'Gagal',
  };
}
