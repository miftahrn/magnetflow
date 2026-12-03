import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/download_controller.dart';
import '../data/models/download_item.dart';
import '../widgets/download_card.dart';
import '../widgets/page_theme.dart';
import 'download_detail_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  static const _accentColor = Color(0xFF00B8D9);

  DownloadStatus? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return PageTheme(
      accentColor: _accentColor,
      child: Builder(
        builder: (context) {
          final controller = Get.find<DownloadController>();
          return Scaffold(
            appBar: AppBar(
              title: const Text('Riwayat'),
              actions: [
                IconButton(
                  tooltip: 'Bersihkan riwayat',
                  onPressed: () => _confirmClear(context, controller),
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
              ],
            ),
            body: Obx(() {
              final items =
                  controller.history
                      .where(
                        (item) =>
                            (_filter == null || item.status == _filter) &&
                            item.name.toLowerCase().contains(
                              _query.toLowerCase(),
                            ),
                      )
                      .toList()
                    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
              return Column(
                children: [
                  SizedBox(
                    height: 56,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      scrollDirection: Axis.horizontal,
                      children: [
                        _filterChip('Semua', null),
                        _filterChip('Selesai', DownloadStatus.completed),
                        _filterChip('Dibatalkan', DownloadStatus.cancelled),
                        _filterChip('Gagal', DownloadStatus.failed),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: TextField(
                      onChanged: (value) => setState(() => _query = value),
                      decoration: const InputDecoration(
                        hintText: 'Cari riwayat',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  Expanded(
                    child: items.isEmpty
                        ? const Center(child: Text('Belum ada riwayat.'))
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return DownloadCard(
                                item: item,
                                onOpen: () => Get.to(
                                  () => DownloadDetailPage(downloadId: item.id),
                                ),
                                onPause: () {},
                                onResume: () {},
                                onCancel: () {},
                                onRetry: () =>
                                    controller.retryDownload(item.id),
                                onRemove: () =>
                                    controller.removeDownload(item.id),
                              );
                            },
                          ),
                  ),
                ],
              );
            }),
          );
        },
      ),
    );
  }

  Widget _filterChip(String label, DownloadStatus? status) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: _filter == status,
      onSelected: (_) => setState(() => _filter = status),
    ),
  );

  Future<void> _confirmClear(
    BuildContext context,
    DownloadController controller,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bersihkan riwayat?'),
        content: const Text('Unduhan selesai, dibatalkan, dan gagal dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Bersihkan'),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.clearCompletedDownloads();
  }
}
