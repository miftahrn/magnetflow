import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../data/models/download_item.dart';
import '../data/services/database_service.dart';
import '../data/services/notification_service.dart';

class DownloadController extends GetxController {
  DownloadController({
    DatabaseService? database,
    NotificationService? notifications,
  }) : _database = database ?? Get.find<DatabaseService>(),
       _notifications = notifications ?? Get.find<NotificationService>();

  static const maxConcurrentDownloads = 2;
  static int _idSequence = 0;
  final DatabaseService _database;
  final NotificationService _notifications;
  final downloads = <DownloadItem>[].obs;
  final searchQuery = ''.obs;
  final isLoading = true.obs;
  final initializationError = ''.obs;
  final Map<String, Timer> _timers = {};
  final Set<String> _activeIds = {};

  List<DownloadItem> get visibleDownloads {
    return searchDownloads(searchQuery.value);
  }

  List<DownloadItem> searchDownloads(String query) {
    query = query.trim().toLowerCase();
    if (query.isEmpty) return downloads.toList();
    return downloads
        .where((item) => item.name.toLowerCase().contains(query))
        .toList();
  }

  List<DownloadItem> get history => downloads
      .where(
        (item) => const {
          DownloadStatus.completed,
          DownloadStatus.cancelled,
          DownloadStatus.failed,
        }.contains(item.status),
      )
      .toList();

  int get completedCount =>
      downloads.where((item) => item.status == DownloadStatus.completed).length;
  int get activeCount => downloads
      .where((item) => item.status == DownloadStatus.downloading)
      .length;
  int get failedCount =>
      downloads.where((item) => item.status == DownloadStatus.failed).length;
  int get totalDownloadedBytes => downloads
      .where((item) => item.status == DownloadStatus.completed)
      .fold(0, (total, item) => total + item.fileSize);
  int get totalSpeed => downloads
      .where((item) => item.status == DownloadStatus.downloading)
      .fold(0, (total, item) => total + item.speed);

  @override
  void onInit() {
    super.onInit();
    unawaited(initialize());
    unawaited(_initializeNotifications());
  }

  Future<void> initialize() async {
    isLoading.value = true;
    initializationError.value = '';
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _activeIds.clear();
    try {
      final saved = await _database.getDownloads();
      downloads.assignAll(
        saved.map(
          (item) => item.status == DownloadStatus.downloading
              ? item.copyWith(status: DownloadStatus.queued, speed: 0)
              : item,
        ),
      );
      for (final item in downloads) {
        if (item.status == DownloadStatus.queued) {
          await _persist(item);
        }
      }
      _pumpQueue();
    } catch (error) {
      debugPrint('Gagal memuat data download: $error');
      initializationError.value =
          'Data lokal tidak dapat dibuka. Periksa penyimpanan lalu coba lagi.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _initializeNotifications() async {
    try {
      await _notifications.initialize();
    } catch (error) {
      debugPrint('Inisialisasi notifikasi gagal: $error');
    }
  }

  Future<DownloadItem> addDownload({
    required String name,
    required String description,
    required String source,
    int? fileSize,
  }) async {
    final item = DownloadItem(
      id: '${DateTime.now().microsecondsSinceEpoch}-${_idSequence++}',
      name: name,
      description: description,
      fileSize: fileSize ?? (20 + Random().nextInt(181)) * 1024 * 1024,
      progress: 0,
      status: DownloadStatus.queued,
      speed: 0,
      source: source,
      createdAt: DateTime.now(),
    );
    try {
      await _persist(item);
      downloads.insert(0, item);
      _pumpQueue();
      return item;
    } catch (error) {
      debugPrint('Gagal menyimpan item antrean: $error');
      rethrow;
    }
  }

  Future<void> pauseDownload(String id) async {
    _cancelTimer(id);
    await _changeStatus(id, DownloadStatus.paused, speed: 0);
    _pumpQueue();
  }

  Future<void> resumeDownload(String id) async {
    await _changeStatus(id, DownloadStatus.queued, speed: 0);
    _pumpQueue();
  }

  Future<void> cancelDownload(String id) async {
    _cancelTimer(id);
    await _changeStatus(
      id,
      DownloadStatus.cancelled,
      speed: 0,
      completedAt: DateTime.now(),
    );
    _pumpQueue();
  }

  Future<void> retryDownload(String id) async {
    _cancelTimer(id);
    _replace(
      id,
      (item) => item.copyWith(
        status: DownloadStatus.queued,
        progress: 0,
        speed: 0,
        clearCompletedAt: true,
      ),
    );
    await _saveById(id);
    _pumpQueue();
  }

  Future<void> removeDownload(String id) async {
    _cancelTimer(id);
    try {
      await _database.deleteDownload(id);
      downloads.removeWhere((item) => item.id == id);
    } catch (error) {
      debugPrint('Gagal menghapus download: $error');
      Get.snackbar('Gagal menghapus', 'Data belum berhasil dihapus.');
    }
    _pumpQueue();
  }

  Future<void> clearCompletedDownloads() async {
    try {
      await _database.deleteCompleted();
      downloads.removeWhere(
        (item) => const {
          DownloadStatus.completed,
          DownloadStatus.cancelled,
          DownloadStatus.failed,
        }.contains(item.status),
      );
    } catch (error) {
      debugPrint('Gagal menghapus riwayat: $error');
      Get.snackbar('Gagal menghapus', 'Riwayat belum berhasil dihapus.');
    }
  }

  void setSearch(String value) => searchQuery.value = value;

  DownloadItem? findById(String id) {
    for (final item in downloads) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> _changeStatus(
    String id,
    DownloadStatus status, {
    int? speed,
    DateTime? completedAt,
  }) async {
    _replace(
      id,
      (item) =>
          item.copyWith(status: status, speed: speed, completedAt: completedAt),
    );
    await _saveById(id);
  }

  void _pumpQueue() {
    final available = maxConcurrentDownloads - _activeIds.length;
    if (available <= 0) return;
    final queued =
        downloads.where((item) => item.status == DownloadStatus.queued).toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    for (final item in queued.take(available)) {
      startSimulation(item.id);
    }
  }

  void startSimulation(String id) {
    if (_timers.containsKey(id) ||
        _activeIds.length >= maxConcurrentDownloads) {
      return;
    }
    _activeIds.add(id);
    _replace(id, (item) => item.copyWith(status: DownloadStatus.downloading));
    _timers[id] = Timer.periodic(
      const Duration(seconds: 1),
      (_) => unawaited(updateProgress(id)),
    );
  }

  Future<void> updateProgress(String id) async {
    final item = findById(id);
    if (item == null || item.status != DownloadStatus.downloading) {
      _cancelTimer(id);
      return;
    }
    final progress = (item.progress + 0.025).clamp(0, 1).toDouble();
    final complete = progress >= 1;
    final updated = item.copyWith(
      progress: progress,
      speed: complete ? 0 : (item.fileSize * 0.025).round(),
      status: complete ? DownloadStatus.completed : DownloadStatus.downloading,
      completedAt: complete ? DateTime.now() : null,
    );
    _replace(id, (_) => updated);
    try {
      await _persist(updated);
      if (complete) {
        _cancelTimer(id);
        try {
          await _notifications.showComplete(updated.name);
        } catch (error) {
          debugPrint('Notifikasi selesai tidak terkirim: $error');
          Get.snackbar('Download selesai', '${updated.name} selesai.');
        }
        _pumpQueue();
      }
    } catch (error) {
      debugPrint('Gagal menyimpan progres simulasi: $error');
      _cancelTimer(id);
      _replace(
        id,
        (current) => current.copyWith(
          status: DownloadStatus.failed,
          speed: 0,
          completedAt: DateTime.now(),
        ),
      );
      Get.snackbar('Penyimpanan gagal', 'Simulasi dihentikan agar data aman.');
      _pumpQueue();
    }
  }

  void _replace(String id, DownloadItem Function(DownloadItem) transform) {
    final index = downloads.indexWhere((item) => item.id == id);
    if (index < 0) return;
    downloads[index] = transform(downloads[index]);
  }

  Future<void> _saveById(String id) async {
    final item = findById(id);
    if (item == null) return;
    try {
      await _persist(item);
    } catch (error) {
      debugPrint('Gagal memperbarui status download: $error');
      Get.snackbar(
        'Penyimpanan gagal',
        'Perubahan hanya berlaku selama aplikasi terbuka.',
      );
    }
  }

  Future<void> _persist(DownloadItem item) => _database.saveDownload(item);

  void _cancelTimer(String id) {
    _timers.remove(id)?.cancel();
    _activeIds.remove(id);
  }

  @override
  void onClose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _activeIds.clear();
    super.onClose();
  }
}
