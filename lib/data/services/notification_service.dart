import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(settings);
    _ready = true;
  }

  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ?? false;
  }

  Future<void> showComplete(String fileName) async {
    if (!_ready) await initialize();
    try {
      await _plugin.show(
        fileName.hashCode & 0x7fffffff,
        'Download selesai',
        fileName,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'downloads_complete',
            'Download selesai',
            channelDescription: 'Pemberitahuan saat simulasi selesai',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Gagal menampilkan notifikasi download: $error');
      rethrow;
    }
  }

  Future<void> showTest() => showComplete('Notifikasi MagnetFlow berhasil.');
}
