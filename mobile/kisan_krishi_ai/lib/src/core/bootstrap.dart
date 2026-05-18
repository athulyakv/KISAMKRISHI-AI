import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// App bootstrap: initialize storage/services before UI starts.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Core boxes (offline-first caches + sync queue)
  await Hive.openBox<Map>('cache');
  await Hive.openBox<Map>('sync_queue');
  await Hive.openBox<String>('prefs');
}

