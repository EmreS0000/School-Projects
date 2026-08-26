import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MainApp());
}


class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}


class _MainAppState extends State<MainApp> {
      String _cameraOpenResult = '';

      Future<void> _openCamera() async {
        try {
          final bool result = await platform.invokeMethod('openCamera');
          setState(() {
            _cameraOpenResult = result ? 'Kamera açıldı.' : 'Kamera açılamadı.';
          });
        } on PlatformException catch (e) {
          setState(() {
            _cameraOpenResult = "Hata: '${e.message}'.";
          });
        }
      }
    String _cameraStatus = '';
    String _bluetoothStatus = '';
    String _wifiStatus = '';

    Future<void> _isCameraAvailable() async {
      try {
        final bool result = await platform.invokeMethod('isCameraAvailable');
        setState(() {
          _cameraStatus = result ? 'Kamera mevcut.' : 'Kamera yok.';
        });
      } on PlatformException catch (e) {
        setState(() {
          _cameraStatus = "Hata: '${e.message}'.";
        });
      }
    }

    Future<void> _isBluetoothAvailable() async {
      try {
        final bool result = await platform.invokeMethod('isBluetoothAvailable');
        setState(() {
          _bluetoothStatus = result ? 'Bluetooth mevcut.' : 'Bluetooth yok.';
        });
      } on PlatformException catch (e) {
        setState(() {
          _bluetoothStatus = "Hata: '${e.message}'.";
        });
      }
    }

    Future<void> _isWifiAvailable() async {
      try {
        final bool result = await platform.invokeMethod('isWifiAvailable');
        setState(() {
          _wifiStatus = result ? 'WiFi mevcut.' : 'WiFi yok.';
        });
      } on PlatformException catch (e) {
        setState(() {
          _wifiStatus = "Hata: '${e.message}'.";
        });
      }
    }
  static const platform = MethodChannel('samples.flutter.dev/native_services');

  String _batteryLevel = 'Pil seviyesi bilinmiyor.';
  String _accelerometer = 'Sensör durumu bilinmiyor.';
  String _location = 'Konum alınmadı.';
  String _callResult = '';
  String _externalDir = '';
  String _keystoreResult = '';
  String _systemInfo = '';
  String _customSdkResult = '';

  Future<void> _getBatteryLevel() async {
    try {
      final int result = await platform.invokeMethod('getBatteryLevel');
      setState(() {
        _batteryLevel = 'Pil seviyesi: $result%';
      });
    } on PlatformException catch (e) {
      setState(() {
        _batteryLevel = "Hata: '${e.message}'.";
      });
    }
  }

  Future<void> _getAccelerometer() async {
    try {
      final bool result = await platform.invokeMethod('getAccelerometer');
      setState(() {
        _accelerometer = result ? 'İvmeölçer mevcut.' : 'İvmeölçer yok.';
      });
    } on PlatformException catch (e) {
      setState(() {
        _accelerometer = "Hata: '${e.message}'.";
      });
    }
  }

  Future<void> _getLocation() async {
    try {
      final Map result = await platform.invokeMethod('getLocation');
      setState(() {
        _location = 'Lat: ${result['lat']}, Lng: ${result['lng']}';
      });
    } on PlatformException catch (e) {
      setState(() {
        _location = "Hata: '${e.message}'.";
      });
    }
  }

  Future<void> _makePhoneCall(String number) async {
    try {
      final bool result = await platform.invokeMethod('makePhoneCall', {'number': number});
      setState(() {
        _callResult = result ? 'Arama başlatıldı.' : 'Arama başlatılamadı.';
      });
    } on PlatformException catch (e) {
      setState(() {
        _callResult = "Hata: '${e.message}'.";
      });
    }
  }

  Future<void> _getExternalFilesDir() async {
    try {
      final String result = await platform.invokeMethod('getExternalFilesDir');
      setState(() {
        _externalDir = 'Dizin: $result';
      });
    } on PlatformException catch (e) {
      setState(() {
        _externalDir = "Hata: '${e.message}'.";
      });
    }
  }

  Future<void> _keystoreGenerateKey() async {
    try {
      final bool result = await platform.invokeMethod('keystoreGenerateKey');
      setState(() {
        _keystoreResult = result ? 'Anahtar oluşturuldu.' : 'Anahtar oluşturulamadı.';
      });
    } on PlatformException catch (e) {
      setState(() {
        _keystoreResult = "Hata: '${e.message}'.";
      });
    }
  }

  Future<void> _getSystemInfo() async {
    try {
      final Map result = await platform.invokeMethod('getSystemInfo');
      setState(() {
        _systemInfo = 'Marka: ${result['brand']}, Model: ${result['model']}, Sürüm: ${result['version']}';
      });
    } on PlatformException catch (e) {
      setState(() {
        _systemInfo = "Hata: '${e.message}'.";
      });
    }
  }

  Future<void> _customNativeSdk() async {
    try {
      final String result = await platform.invokeMethod('customNativeSdk');
      setState(() {
        _customSdkResult = result;
      });
    } on PlatformException catch (e) {
      setState(() {
        _customSdkResult = "Hata: '${e.message}'.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    TextEditingController phoneController = TextEditingController();
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Yerel Servisler')), 
        body: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_batteryLevel),
                  ElevatedButton(
                    onPressed: _getBatteryLevel,
                    child: const Text('🔋 Pil Seviyesini Getir'),
                  ),
                  const SizedBox(height: 16),
                  Text(_accelerometer),
                  ElevatedButton(
                    onPressed: _getAccelerometer,
                    child: const Text('🧭 İvmeölçer Durumu'),
                  ),
                  const SizedBox(height: 16),
                  Text(_location),
                  ElevatedButton(
                    onPressed: _getLocation,
                    child: const Text('📍 Konum Al'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Telefon Numarası',
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _makePhoneCall(phoneController.text),
                    child: const Text('📞 Telefon Araması Başlat'),
                  ),
                  Text(_callResult),
                  const SizedBox(height: 16),
                  Text(_externalDir),
                  ElevatedButton(
                    onPressed: _getExternalFilesDir,
                    child: const Text('📂 Dizin Yolunu Al'),
                  ),
                  const SizedBox(height: 16),
                  Text(_keystoreResult),
                  ElevatedButton(
                    onPressed: _keystoreGenerateKey,
                    child: const Text('🔐 Keystore Anahtar Oluştur'),
                  ),
                  const SizedBox(height: 16),
                  Text(_systemInfo),
                  ElevatedButton(
                    onPressed: _getSystemInfo,
                    child: const Text('⚙️ Sistem Bilgisi Al'),
                  ),
                  const SizedBox(height: 16),
                  Text(_customSdkResult),
                  ElevatedButton(
                    onPressed: _customNativeSdk,
                    child: const Text('🧠 Native SDK Çağır'),
                  ),
                  const SizedBox(height: 16),
                  Text(_cameraStatus),
                  ElevatedButton(
                    onPressed: _isCameraAvailable,
                    child: const Text('📷 Kamera Durumu'),
                  ),
                  const SizedBox(height: 16),
                  Text(_cameraOpenResult),
                  ElevatedButton(
                    onPressed: _openCamera,
                    child: const Text('📸 Kamerayı Aç'),
                  ),
                  const SizedBox(height: 16),
                  Text(_bluetoothStatus),
                  ElevatedButton(
                    onPressed: _isBluetoothAvailable,
                    child: const Text('🔵 Bluetooth Durumu'),
                  ),
                  const SizedBox(height: 16),
                  Text(_wifiStatus),
                  ElevatedButton(
                    onPressed: _isWifiAvailable,
                    child: const Text('📶 WiFi Durumu'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}