import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/download_controller.dart';
import '../data/models/download_item.dart';
import '../widgets/download_card.dart';
import '../widgets/page_theme.dart';
import 'download_detail_page.dart';
import 'history_page.dart';

class DownloadsPage extends StatelessWidget {
  const DownloadsPage({super.key});

  static const _accentColor = Color(0xFF00B8D9);

  @override
  Widget build(BuildContext context) {
    return PageTheme(
      accentColor: const Color.fromARGB(255, 199, 143, 30),
      child: Builder(
        builder: (context) {
          final controller = Get.find<DownloadController>();
          return Obx(() {
            final items = controller.visibleDownloads;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Unduhan',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Riwayat',
                        onPressed: () => Get.to(() => const HistoryPage()),
                        icon: const Icon(Icons.history),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    onChanged: controller.setSearch,
                    decoration: const InputDecoration(
                      hintText: 'Cari nama file',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Text(
                    '${items.length} item · maks. ${DownloadController.maxConcurrentDownloads} simulasi bersamaan',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: items.isEmpty
                      ? _EmptySearch(
                          isSearching: controller.searchQuery.isNotEmpty,
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return DownloadCard(
                              item: item,
                              onOpen: () => Get.to(
                                () => DownloadDetailPage(downloadId: item.id),
                              ),
                              onPause: () => controller.pauseDownload(item.id),
                              onResume: () =>
                                  controller.resumeDownload(item.id),
                              onCancel: () =>
                                  _confirmCancel(context, item, controller),
                              onRetry: () => controller.retryDownload(item.id),
                              onRemove: () =>
                                  _confirmRemove(context, item, controller),
                            );
                          },
                        ),
                ),
              ],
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
    final accepted = await showDialog<bool>(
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
    if (accepted == true) await controller.cancelDownload(item.id);
  }

  Future<void> _confirmRemove(
    BuildContext context,
    DownloadItem item,
    DownloadController controller,
  ) async {
    final accepted = await showDialog<bool>(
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
    if (accepted == true) await controller.removeDownload(item.id);
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.isSearching});
  final bool isSearching;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSearching ? Icons.search_off : Icons.cloud_download_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(isSearching ? 'Tidak ada hasil pencarian' : 'Belum ada unduhan'),
          const SizedBox(height: 4),
          const Text('Mulai simulasi dari halaman Jelajah.'),
        ],
      ),
    ),
  );
}
