import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Initialize local cache (Hive) and open core boxes
  try {
    await Hive.initFlutter();
    await Hive.openBox('places');
    await Hive.openBox('place_photos');
  } catch (e) {
    // ignore - if already initialized or unsupported platform in tests
  }
  runApp(const ProviderScope(child: App()));
}
