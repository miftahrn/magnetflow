import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/download_controller.dart';
import '../controllers/settings_controller.dart';
import '../data/models/download_item.dart';
import '../utils/formatters.dart';
import '../widgets/download_card.dart';
import '../widgets/page_theme.dart';
import 'download_detail_page.dart';
import 'downloads_page.dart';
import 'explore_page.dart';
import 'history_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _accentColor = Color(0xFF00B8D9);

  @override
  Widget build(BuildContext context) {
    return PageTheme(
      accentColor: _accentColor,
      child: Builder(
        builder: (context) {
          final downloads = Get.find<DownloadController>();
          final settings = Get.find<SettingsController>();
          final theme = Theme.of(context);
          return Obx(() {
            final recent = downloads.downloads.take(3).toList();
            return RefreshIndicator(
              onRefresh: downloads.initialize,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          Icons.bolt,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MagnetFlow',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Lite · Simulator unduhan',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Riwayat',
                        onPressed: () => Get.to(() => const HistoryPage()),
                        icon: const Icon(Icons.history),
                      ),
                    ],
                  ),
                  Text(
                    'Halo, ${settings.displayName.value.split(' ').first} 👋',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Pantau progres unduhan simulasi Anda.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _HeroPanel(downloads: downloads),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _StatisticCard(
                          icon: Icons.downloading,
                          label: 'Aktif',
                          value: '${downloads.activeCount}',
                          color: theme.colorScheme.primary,
                          backgroundColor: theme.colorScheme.primaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatisticCard(
                          icon: Icons.check_circle_outline,
                          label: 'Selesai',
                          value: '${downloads.completedCount}',
                          color: const Color(0xFF1E9B72),
                          backgroundColor: theme.colorScheme.tertiaryContainer,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatisticCard(
                          icon: Icons.error_outline,
                          label: 'Gagal',
                          value: '${downloads.failedCount}',
                          color: const Color(0xFFE56B5D),
                          backgroundColor: theme.colorScheme.errorContainer,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Aksi cepat',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: () =>
                              _addSampleDownload(context, downloads),
                          icon: const Icon(Icons.add_circle_outline),
                          label: const Text('Simulasi contoh'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Get.to(() => const ExplorePage()),
                          icon: const Icon(Icons.explore_outlined),
                          label: const Text('Jelajah katalog'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Terbaru',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Get.to(() => const HistoryPage()),
                        child: const Text('Riwayat'),
                      ),
                      TextButton(
                        onPressed: () => Get.to(() => const DownloadsPage()),
                        child: const Text('Semua'),
                      ),
                    ],
                  ),
                  if (downloads.initializationError.value.isNotEmpty)
                    _StorageError(
                      message: downloads.initializationError.value,
                      onRetry: downloads.initialize,
                    ),
                  if (recent.isEmpty)
                    const _EmptyDownloads()
                  else
                    ...recent.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: DownloadCard(
                          item: item,
                          onOpen: () => Get.to(
                            () => DownloadDetailPage(downloadId: item.id),
                          ),
                          onPause: () => downloads.pauseDownload(item.id),
                          onResume: () => downloads.resumeDownload(item.id),
                          onCancel: () =>
                              _confirmCancel(context, item, downloads),
                          onRetry: () => downloads.retryDownload(item.id),
                          onRemove: () =>
                              _confirmRemove(context, item, downloads),
                        ),
                      ),
                    ),
                ],
              ),
            );
          });
        },
      ),
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    DownloadItem item,
    DownloadController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan simulasi?'),
        content: Text('Simulasi untuk "${item.name}" akan dihentikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.cancelDownload(item.id);
  }

  Future<void> _confirmRemove(
    BuildContext context,
    DownloadItem item,
    DownloadController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus item?'),
        content: Text('"${item.name}" akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.removeDownload(item.id);
  }

  Future<void> _addSampleDownload(
    BuildContext context,
    DownloadController controller,
  ) async {
    try {
      final item = await controller.addDownload(
        name: 'contoh-praktikum.demo',
        description: 'Data contoh untuk demonstrasi simulasi MagnetFlow.',
        source: 'Simulasi lokal',
        fileSize: 64 * 1024 * 1024,
      );
      if (context.mounted) Get.snackbar('Masuk antrean', item.name);
    } on Exception catch (error) {
      debugPrint('Gagal membuat simulasi contoh: $error');
      if (context.mounted) {
        Get.snackbar('Gagal menambahkan', 'Penyimpanan lokal tidak tersedia.');
      }
    }
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.downloads});
  final DownloadController downloads;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Transfer terkumpul',
                  style: TextStyle(
                    color: theme.colorScheme.onPrimaryContainer.withValues(
                      alpha: 0.72,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatFileSize(downloads.totalDownloadedBytes),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.speed,
                      size: 17,
                      color: theme.colorScheme.onPrimaryContainer.withValues(
                        alpha: 0.72,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      downloads.totalSpeed == 0
                          ? 'Tidak ada simulasi aktif'
                          : formatSpeed(downloads.totalSpeed),
                      style: TextStyle(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Icon(
            Icons.cloud_download_outlined,
            size: 64,
            color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.72),
          ),
        ],
      ),
    );
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.backgroundColor,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _EmptyDownloads extends StatelessWidget {
  const _EmptyDownloads();
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Icon(
            Icons.cloud_queue_outlined,
            size: 42,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 8),
          const Text('Belum ada simulasi'),
          const Text(
            'Pilih item di Jelajah atau tambahkan unduhan contoh.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

class _StorageError extends StatelessWidget {
  const _StorageError({required this.message, required this.onRetry});
  final String message;
  final Future<void> Function() onRetry;
  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.errorContainer,
    child: ListTile(
      title: Text(message),
      trailing: IconButton(onPressed: onRetry, icon: const Icon(Icons.refresh)),
    ),
  );
}
