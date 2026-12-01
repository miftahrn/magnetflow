import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import 'app.dart';
import 'controllers/download_controller.dart';
import 'controllers/settings_controller.dart';
import 'data/services/database_service.dart';
import 'data/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(DatabaseService(), permanent: true);
  Get.put(NotificationService(), permanent: true);
  Get.put(DownloadController(), permanent: true);
  Get.put(SettingsController(), permanent: true);
  runApp(const MagnetFlowApp());
}
