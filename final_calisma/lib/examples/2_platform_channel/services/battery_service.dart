import 'package:flutter/services.dart';

/// ============================================
/// BATTERY SERVICE - METHODCHANNEL ÖRNEĞİ
/// ============================================
/// 
/// Native platform'dan batarya bilgisi almak için
/// MethodChannel kullanımı

class BatteryService {
  // Channel tanımla - benzersiz isim kullan (reverse domain notation)
  static const MethodChannel _channel = 
      MethodChannel('com.example.final_calisma/battery');

  /// Batarya seviyesini al (0-100 arası)
  Future<int> getBatteryLevel() async {
    try {
      // Native metodu çağır
      final int result = await _channel.invokeMethod('getBatteryLevel');
      return result;
    } on PlatformException catch (e) {
      // Platform hatası - örn: metod bulunamadı
      print('Platform hatası: ${e.message}');
      throw 'Batarya seviyesi alınamadı: ${e.message}';
    } on MissingPluginException catch (e) {
      // Plugin eksik - native kod implement edilmemiş
      print('Plugin hatası: $e');
      throw 'Native kod implement edilmemiş';
    } catch (e) {
      // Diğer hatalar
      print('Genel hata: $e');
      throw 'Bilinmeyen hata: $e';
    }
  }

  /// Batarya şarj durumu kontrolü
  Future<bool> isCharging() async {
    try {
      final bool result = await _channel.invokeMethod('isCharging');
      return result;
    } catch (e) {
      print('Şarj durumu alınamadı: $e');
      return false;
    }
  }

  /// Batarya sağlık durumu
  Future<String> getBatteryHealth() async {
    try {
      final String result = await _channel.invokeMethod('getBatteryHealth');
      return result;
    } catch (e) {
      return 'Bilinmiyor';
    }
  }

  /// Batarya teknolojisi (Li-ion, Li-poly, vb.)
  Future<String> getBatteryTechnology() async {
    try {
      final String result = await _channel.invokeMethod('getBatteryTechnology');
      return result;
    } catch (e) {
      return 'Bilinmiyor';
    }
  }

  /// Batarya sıcaklığı (Celsius)
  Future<double> getBatteryTemperature() async {
    try {
      final double result = await _channel.invokeMethod('getBatteryTemperature');
      return result;
    } catch (e) {
      return 0.0;
    }
  }

  /// Batarya voltajı
  Future<double> getBatteryVoltage() async {
    try {
      final double result = await _channel.invokeMethod('getBatteryVoltage');
      return result;
    } catch (e) {
      return 0.0;
    }
  }
}

/// ============================================
/// BATTERY EVENT SERVICE - EVENTCHANNEL ÖRNEĞİ
/// ============================================
/// 
/// Batarya seviyesindeki değişiklikleri stream olarak dinle

class BatteryEventService {
  // EventChannel tanımla
  static const EventChannel _eventChannel = 
      EventChannel('com.example.final_calisma/batteryStream');

  /// Batarya seviyesi stream'i
  /// Her değişiklikte yeni değer yayınlanır
  Stream<int> get batteryLevelStream {
    return _eventChannel.receiveBroadcastStream().map((dynamic event) {
      return event as int;
    });
  }
}

/// ============================================
/// NATIVE KOD ÖRNEK - ANDROID (Kotlin)
/// ============================================
/// 
/// android/app/src/main/kotlin/.../MainActivity.kt dosyasına ekleyin:
/// 
/// ```kotlin
/// import io.flutter.embedding.android.FlutterActivity
/// import io.flutter.embedding.engine.FlutterEngine
/// import io.flutter.plugin.common.MethodChannel
/// import io.flutter.plugin.common.EventChannel
/// import android.content.Context
/// import android.content.ContextWrapper
/// import android.content.Intent
/// import android.content.IntentFilter
/// import android.os.BatteryManager
/// import android.os.Build.VERSION
/// import android.os.Build.VERSION_CODES
/// 
/// class MainActivity: FlutterActivity() {
///     private val BATTERY_CHANNEL = "com.example.final_calisma/battery"
///     private val BATTERY_EVENT_CHANNEL = "com.example.final_calisma/batteryStream"
/// 
///     override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
///         super.configureFlutterEngine(flutterEngine)
///         
///         // MethodChannel setup
///         MethodChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_CHANNEL)
///             .setMethodCallHandler { call, result ->
///                 when (call.method) {
///                     "getBatteryLevel" -> {
///                         val batteryLevel = getBatteryLevel()
///                         if (batteryLevel != -1) {
///                             result.success(batteryLevel)
///                         } else {
///                             result.error("UNAVAILABLE", "Batarya seviyesi okunamadı.", null)
///                         }
///                     }
///                     "isCharging" -> {
///                         result.success(isCharging())
///                     }
///                     "getBatteryHealth" -> {
///                         result.success(getBatteryHealth())
///                     }
///                     "getBatteryTechnology" -> {
///                         result.success(getBatteryTechnology())
///                     }
///                     "getBatteryTemperature" -> {
///                         result.success(getBatteryTemperature())
///                     }
///                     "getBatteryVoltage" -> {
///                         result.success(getBatteryVoltage())
///                     }
///                     else -> {
///                         result.notImplemented()
///                     }
///                 }
///             }
///         
///         // EventChannel setup
///         EventChannel(flutterEngine.dartExecutor.binaryMessenger, BATTERY_EVENT_CHANNEL)
///             .setStreamHandler(object : EventChannel.StreamHandler {
///                 override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
///                     // Stream başlat
///                     batteryLevelStreamHandler(events)
///                 }
/// 
///                 override fun onCancel(arguments: Any?) {
///                     // Stream durdur
///                 }
///             })
///     }
/// 
///     private fun getBatteryLevel(): Int {
///         val batteryLevel: Int
///         if (VERSION.SDK_INT >= VERSION_CODES.LOLLIPOP) {
///             val batteryManager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
///             batteryLevel = batteryManager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
///         } else {
///             val intent = ContextWrapper(applicationContext).registerReceiver(
///                 null, IntentFilter(Intent.ACTION_BATTERY_CHANGED)
///             )
///             batteryLevel = intent!!.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) * 100 /
///                 intent.getIntExtra(BatteryManager.EXTRA_SCALE, -1)
///         }
///         return batteryLevel
///     }
/// 
///     private fun isCharging(): Boolean {
///         val batteryManager = getSystemService(Context.BATTERY_SERVICE) as BatteryManager
///         return batteryManager.isCharging
///     }
/// 
///     private fun getBatteryHealth(): String {
///         val intent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
///         val health = intent?.getIntExtra(BatteryManager.EXTRA_HEALTH, -1) ?: -1
///         return when (health) {
///             BatteryManager.BATTERY_HEALTH_GOOD -> "İyi"
///             BatteryManager.BATTERY_HEALTH_OVERHEAT -> "Aşırı Isınma"
///             BatteryManager.BATTERY_HEALTH_DEAD -> "Ölü"
///             BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE -> "Aşırı Voltaj"
///             BatteryManager.BATTERY_HEALTH_COLD -> "Soğuk"
///             else -> "Bilinmiyor"
///         }
///     }
/// 
///     private fun getBatteryTechnology(): String {
///         val intent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
///         return intent?.getStringExtra(BatteryManager.EXTRA_TECHNOLOGY) ?: "Bilinmiyor"
///     }
/// 
///     private fun getBatteryTemperature(): Double {
///         val intent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
///         val temp = intent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, -1) ?: -1
///         return temp / 10.0 // Celsius'a çevir
///     }
/// 
///     private fun getBatteryVoltage(): Double {
///         val intent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
///         val voltage = intent?.getIntExtra(BatteryManager.EXTRA_VOLTAGE, -1) ?: -1
///         return voltage / 1000.0 // Volt'a çevir
///     }
/// 
///     private fun batteryLevelStreamHandler(events: EventChannel.EventSink?) {
///         // Her 5 saniyede bir batarya seviyesini gönder
///         android.os.Handler().post(object : Runnable {
///             override fun run() {
///                 val level = getBatteryLevel()
///                 events?.success(level)
///                 android.os.Handler().postDelayed(this, 5000)
///             }
///         })
///     }
/// }
/// ```

/// ============================================
/// NATIVE KOD ÖRNEK - iOS (Swift)
/// ============================================
/// 
/// ios/Runner/AppDelegate.swift dosyasına ekleyin:
/// 
/// ```swift
/// import UIKit
/// import Flutter
/// 
/// @UIApplicationMain
/// @objc class AppDelegate: FlutterAppDelegate {
///   override func application(
///     _ application: UIApplication,
///     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
///   ) -> Bool {
///     
///     let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
///     let batteryChannel = FlutterMethodChannel(
///       name: "com.example.final_calisma/battery",
///       binaryMessenger: controller.binaryMessenger
///     )
///     
///     batteryChannel.setMethodCallHandler({
///       (call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
///       
///       switch call.method {
///       case "getBatteryLevel":
///         self.receiveBatteryLevel(result: result)
///       case "isCharging":
///         self.isCharging(result: result)
///       default:
///         result(FlutterMethodNotImplemented)
///       }
///     })
///     
///     GeneratedPluginRegistrant.register(with: self)
///     return super.application(application, didFinishLaunchingWithOptions: launchOptions)
///   }
///   
///   private func receiveBatteryLevel(result: FlutterResult) {
///     let device = UIDevice.current
///     device.isBatteryMonitoringEnabled = true
///     
///     if device.batteryState == UIDevice.BatteryState.unknown {
///       result(FlutterError(code: "UNAVAILABLE",
///                          message: "Batarya bilgisi mevcut değil",
///                          details: nil))
///     } else {
///       let batteryLevel = Int(device.batteryLevel * 100)
///       result(batteryLevel)
///     }
///   }
///   
///   private func isCharging(result: FlutterResult) {
///     let device = UIDevice.current
///     device.isBatteryMonitoringEnabled = true
///     let isCharging = device.batteryState == .charging || device.batteryState == .full
///     result(isCharging)
///   }
/// }
/// ```
