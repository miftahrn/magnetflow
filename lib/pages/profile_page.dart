import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../controllers/download_controller.dart';
import '../controllers/settings_controller.dart';
import '../data/services/notification_service.dart';
import '../widgets/page_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const _accentColor = Color(0xFF00B8D9);

  @override
  Widget build(BuildContext context) {
    return PageTheme(
      accentColor: _accentColor,
      child: Builder(
        builder: (context) {
          final settings = Get.find<SettingsController>();
          final downloads = Get.find<DownloadController>();
          return Obx(
            () => ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                Text(
                  'Profil & pengaturan',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 18),
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      radius: 28,
                      child: Text(_initials(settings.displayName.value)),
                    ),
                    title: Text(
                      settings.displayName.value,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text('MagnetFlow Lite · Praktikum'),
                    trailing: IconButton(
                      tooltip: 'Ubah nama',
                      onPressed: () => _editName(context, settings),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        secondary: const Icon(Icons.dark_mode_outlined),
                        title: const Text('Tema gelap'),
                        value: settings.isDark.value,
                        onChanged: settings.setDarkTheme,
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.notifications_active_outlined,
                        ),
                        title: const Text('Uji notifikasi'),
                        subtitle: const Text(
                          'Meminta izin notifikasi bila diperlukan',
                        ),
                        onTap: () => _testNotification(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.history),
                        title: const Text('Bersihkan riwayat'),
                        subtitle: const Text(
                          'Hapus item selesai, dibatalkan, dan gagal',
                        ),
                        onTap: () => _clearHistory(context, downloads),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: const Text('Tentang MagnetFlow Lite'),
                        subtitle: const Text(
                          'Versi 1.0.0 · Semua unduhan hanya simulasi',
                        ),
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'MagnetFlow Lite',
                          applicationVersion: '1.0.0',
                          applicationIcon: const Icon(Icons.bolt),
                          children: const [
                            Text(
                              'Aplikasi praktikum untuk belajar Flutter, state, API, database, notifikasi, dan lokasi. Tidak mengunduh file sungguhan.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Umpan balik praktikum',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text('${settings.feedbackEntries.length} tersimpan'),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Masukan disimpan lokal di perangkat, tidak dikirim ke server.',
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _feedbackDialog(context, settings),
                            icon: const Icon(Icons.rate_review_outlined),
                            label: const Text('Kirim masukan'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _initials(String value) {
    final parts = value.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'M';
    return parts.take(2).map((part) => part.isEmpty ? '' : part[0]).join();
  }

  Future<void> _editName(
    BuildContext context,
    SettingsController settings,
  ) async {
    final name = TextEditingController(text: settings.displayName.value);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nama tampilan'),
        content: TextField(
          controller: name,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nama'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (accepted == true) {
      final saved = await settings.updateName(name.text);
      if (saved && context.mounted) {
        Get.snackbar('Profil diperbarui', 'Nama tersimpan.');
      }
    }
    name.dispose();
  }

  Future<void> _testNotification(BuildContext context) async {
    final service = Get.find<NotificationService>();
    try {
      final allowed = await service.requestPermission();
      if (!allowed) {
        if (context.mounted) {
          Get.snackbar(
            'Izin belum diberikan',
            'Notifikasi tidak dapat dikirim.',
          );
        }
        return;
      }
      await service.showTest();
      if (context.mounted) {
        Get.snackbar(
          'Notifikasi dikirim',
          'Periksa panel notifikasi perangkat.',
        );
      }
    } catch (error) {
      debugPrint('Notifikasi uji gagal: $error');
      if (context.mounted) {
        Get.snackbar('Notifikasi gagal', 'Periksa izin notifikasi perangkat.');
      }
    }
  }

  Future<void> _clearHistory(
    BuildContext context,
    DownloadController downloads,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bersihkan riwayat?'),
        content: const Text(
          'Item yang sudah selesai dan berhenti akan dihapus.',
        ),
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
    if (confirmed == true) {
      await downloads.clearCompletedDownloads();
      if (context.mounted) {
        Get.snackbar('Riwayat dibersihkan', 'Data lokal dihapus.');
      }
    }
  }

  Future<void> _feedbackDialog(
    BuildContext context,
    SettingsController settings,
  ) async {
    final studentName = TextEditingController(text: settings.displayName.value);
    final feedback = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Umpan balik'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: studentName,
                decoration: const InputDecoration(labelText: 'Nama mahasiswa'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: feedback,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(labelText: 'Masukan'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Wajib diisi'
                    : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Simpan lokal'),
          ),
        ],
      ),
    );
    if (accepted == true) {
      final saved = await settings.saveFeedback(
        studentName.text,
        feedback.text,
      );
      if (saved && context.mounted) {
        Get.snackbar('Tersimpan', 'Masukan disimpan di perangkat ini.');
      }
    }
    studentName.dispose();
    feedback.dispose();
  }
}
