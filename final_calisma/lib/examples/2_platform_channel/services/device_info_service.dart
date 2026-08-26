import 'package:flutter/services.dart';
import 'dart:io';

/// ============================================
/// DEVICE INFO SERVICE - CİHAZ BİLGİLERİ
/// ============================================

class DeviceInfoService {
  static const MethodChannel _channel = 
      MethodChannel('com.example.final_calisma/device');

  /// Cihaz modelini al
  Future<String> getDeviceModel() async {
    try {
      final String result = await _channel.invokeMethod('getDeviceModel');
      return result;
    } catch (e) {
      return 'Bilinmiyor';
    }
  }

  /// İşletim sistemi versiyonunu al
  Future<String> getOSVersion() async {
    try {
      final String result = await _channel.invokeMethod('getOSVersion');
      return result;
    } catch (e) {
      return Platform.operatingSystemVersion;
    }
  }

  /// Cihaz üreticisini al
  Future<String> getManufacturer() async {
    try {
      final String result = await _channel.invokeMethod('getManufacturer');
      return result;
    } catch (e) {
      return 'Bilinmiyor';
    }
  }

  /// Ekran çözünürlüğü
  Future<String> getScreenResolution() async {
    try {
      final String result = await _channel.invokeMethod('getScreenResolution');
      return result;
    } catch (e) {
      return 'Bilinmiyor';
    }
  }

  /// Cihaz benzersiz ID'si
  Future<String> getDeviceId() async {
    try {
      final String result = await _channel.invokeMethod('getDeviceId');
      return result;
    } catch (e) {
      return 'Erişim yok';
    }
  }

  /// Tüm cihaz bilgilerini al
  Future<Map<String, String>> getAllDeviceInfo() async {
    return {
      'Model': await getDeviceModel(),
      'İşletim Sistemi': await getOSVersion(),
      'Üretici': await getManufacturer(),
      'Ekran': await getScreenResolution(),
      'Platform': Platform.operatingSystem,
    };
  }
}

/// ============================================
/// VIBRATION SERVICE - TİTREŞİM
/// ============================================

class VibrationService {
  static const MethodChannel _channel = 
      MethodChannel('com.example.final_calisma/vibration');

  /// Kısa titreşim (50ms)
  Future<void> vibrateShort() async {
    try {
      await _channel.invokeMethod('vibrateShort');
    } catch (e) {
      print('Titreşim hatası: $e');
    }
  }

  /// Uzun titreşim (500ms)
  Future<void> vibrateLong() async {
    try {
      await _channel.invokeMethod('vibrateLong');
    } catch (e) {
      print('Titreşim hatası: $e');
    }
  }

  /// Özel süre ile titreşim
  Future<void> vibrate(int milliseconds) async {
    try {
      await _channel.invokeMethod('vibrate', {'duration': milliseconds});
    } catch (e) {
      print('Titreşim hatası: $e');
    }
  }

  /// Pattern ile titreşim (Android)
  /// Örnek: [0, 200, 100, 200] - bekle, titre, bekle, titre
  Future<void> vibratePattern(List<int> pattern) async {
    try {
      await _channel.invokeMethod('vibratePattern', {'pattern': pattern});
    } catch (e) {
      print('Pattern titreşim hatası: $e');
    }
  }

  /// Titreşimi iptal et
  Future<void> cancel() async {
    try {
      await _channel.invokeMethod('cancelVibration');
    } catch (e) {
      print('Titreşim iptal hatası: $e');
    }
  }

  /// Titreşim desteği var mı?
  Future<bool> hasVibrator() async {
    try {
      final bool result = await _channel.invokeMethod('hasVibrator');
      return result;
    } catch (e) {
      return false;
    }
  }
}

/// ============================================
/// TOAST SERVICE - TOAST MESAJ (Android)
/// ============================================

class ToastService {
  static const MethodChannel _channel = 
      MethodChannel('com.example.final_calisma/toast');

  /// Kısa toast mesajı göster
  Future<void> showShort(String message) async {
    try {
      await _channel.invokeMethod('showToast', {
        'message': message,
        'duration': 'short',
      });
    } catch (e) {
      print('Toast hatası: $e');
    }
  }

  /// Uzun toast mesajı göster
  Future<void> showLong(String message) async {
    try {
      await _channel.invokeMethod('showToast', {
        'message': message,
        'duration': 'long',
      });
    } catch (e) {
      print('Toast hatası: $e');
    }
  }
}

/// ============================================
/// NATIVE KOD - ANDROID (MainActivity.kt'ye ekleyin)
/// ============================================
/// 
/// ```kotlin
/// // Device Info
/// private val DEVICE_CHANNEL = "com.example.final_calisma/device"
/// 
/// MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
///     .setMethodCallHandler { call, result ->
///         when (call.method) {
///             "getDeviceModel" -> {
///                 result.success(Build.MODEL)
///             }
///             "getOSVersion" -> {
///                 result.success("Android ${Build.VERSION.RELEASE}")
///             }
///             "getManufacturer" -> {
///                 result.success(Build.MANUFACTURER)
///             }
///             "getScreenResolution" -> {
///                 val displayMetrics = resources.displayMetrics
///                 val width = displayMetrics.widthPixels
///                 val height = displayMetrics.heightPixels
///                 result.success("${width}x${height}")
///             }
///             "getDeviceId" -> {
///                 val deviceId = Settings.Secure.getString(
///                     contentResolver,
///                     Settings.Secure.ANDROID_ID
///                 )
///                 result.success(deviceId)
///             }
///             else -> result.notImplemented()
///         }
///     }
/// 
/// // Vibration
/// private val VIBRATION_CHANNEL = "com.example.final_calisma/vibration"
/// 
/// MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VIBRATION_CHANNEL)
///     .setMethodCallHandler { call, result ->
///         val vibrator = getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
///         
///         when (call.method) {
///             "vibrateShort" -> {
///                 vibrator.vibrate(50)
///                 result.success(null)
///             }
///             "vibrateLong" -> {
///                 vibrator.vibrate(500)
///                 result.success(null)
///             }
///             "vibrate" -> {
///                 val duration = call.argument<Int>("duration") ?: 200
///                 vibrator.vibrate(duration.toLong())
///                 result.success(null)
///             }
///             "vibratePattern" -> {
///                 val pattern = call.argument<List<Int>>("pattern")
///                 pattern?.let {
///                     vibrator.vibrate(it.map { it.toLong() }.toLongArray(), -1)
///                 }
///                 result.success(null)
///             }
///             "cancelVibration" -> {
///                 vibrator.cancel()
///                 result.success(null)
///             }
///             "hasVibrator" -> {
///                 result.success(vibrator.hasVibrator())
///             }
///             else -> result.notImplemented()
///         }
///     }
/// 
/// // Toast
/// private val TOAST_CHANNEL = "com.example.final_calisma/toast"
/// 
/// MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TOAST_CHANNEL)
///     .setMethodCallHandler { call, result ->
///         when (call.method) {
///             "showToast" -> {
///                 val message = call.argument<String>("message") ?: ""
///                 val duration = call.argument<String>("duration") ?: "short"
///                 val toastDuration = if (duration == "long") Toast.LENGTH_LONG else Toast.LENGTH_SHORT
///                 
///                 Toast.makeText(applicationContext, message, toastDuration).show()
///                 result.success(null)
///             }
///             else -> result.notImplemented()
///         }
///     }
/// 
/// // Gerekli import'lar:
/// import android.os.Build
/// import android.os.Vibrator
/// import android.provider.Settings
/// import android.widget.Toast
/// ```
