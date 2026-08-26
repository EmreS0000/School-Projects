import 'package:flutter/material.dart';
import '../services/battery_service.dart';
import '../services/device_info_service.dart';

/// ============================================
/// PLATFORM CHANNEL ANA EKRAN
/// ============================================

class PlatformHomeScreen extends StatelessWidget {
  const PlatformHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Platform Channel Örnekleri'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Bilgi kartı
          Card(
            color: Colors.teal[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.phonelink, size: 48, color: Colors.teal[700]),
                  const SizedBox(height: 8),
                  const Text(
                    'Platform Channel',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Flutter ile Native Platform Kod İletişimi',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Örnekler
          _ExampleCard(
            icon: Icons.battery_full,
            title: 'Batarya Bilgileri',
            description: 'MethodChannel ile batarya durumu',
            color: Colors.green,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BatteryScreen()),
            ),
          ),

          _ExampleCard(
            icon: Icons.phone_android,
            title: 'Cihaz Bilgileri',
            description: 'Native API\'den sistem bilgileri',
            color: Colors.blue,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const DeviceInfoScreen()),
            ),
          ),

          _ExampleCard(
            icon: Icons.vibration,
            title: 'Titreşim',
            description: 'Native vibration API',
            color: Colors.orange,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const VibrationScreen()),
            ),
          ),

          _ExampleCard(
            icon: Icons.message,
            title: 'Toast Mesajları',
            description: 'Android Toast gösterme',
            color: Colors.purple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ToastScreen()),
            ),
          ),

          const SizedBox(height: 16),

          // Açıklama
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Channel Türleri',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInfoItem(
                    'MethodChannel',
                    'Tek seferlik metod çağrıları',
                  ),
                  _buildInfoItem(
                    'EventChannel',
                    'Sürekli veri akışı (stream)',
                  ),
                  _buildInfoItem(
                    'BasicMessageChannel',
                    'İki yönlü mesajlaşma',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final VoidCallback onTap;

  const _ExampleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// Diğer ekranlar için placeholder'lar
class BatteryScreen extends StatefulWidget {
  const BatteryScreen({super.key});

  @override
  State<BatteryScreen> createState() => _BatteryScreenState();
}

class _BatteryScreenState extends State<BatteryScreen> {
  final _batteryService = BatteryService();
  int _batteryLevel = 0;
  bool _isCharging = false;
  String _batteryHealth = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadBatteryInfo();
  }

  Future<void> _loadBatteryInfo() async {
    setState(() => _isLoading = true);
    try {
      final level = await _batteryService.getBatteryLevel();
      final charging = await _batteryService.isCharging();
      final health = await _batteryService.getBatteryHealth();

      setState(() {
        _batteryLevel = level;
        _isCharging = charging;
        _batteryHealth = health;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Batarya Bilgileri'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBatteryInfo,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isCharging ? Icons.battery_charging_full : Icons.battery_std,
                    size: 100,
                    color: _batteryLevel > 20 ? Colors.green : Colors.red,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '%$_batteryLevel',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    _isCharging ? 'Şarj oluyor' : 'Şarj olmuyor',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Batarya Sağlığı: $_batteryHealth'),
                ],
              ),
            ),
    );
  }
}

class DeviceInfoScreen extends StatefulWidget {
  const DeviceInfoScreen({super.key});

  @override
  State<DeviceInfoScreen> createState() => _DeviceInfoScreenState();
}

class _DeviceInfoScreenState extends State<DeviceInfoScreen> {
  final _deviceService = DeviceInfoService();
  Map<String, String> _deviceInfo = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDeviceInfo();
  }

  Future<void> _loadDeviceInfo() async {
    setState(() => _isLoading = true);
    final info = await _deviceService.getAllDeviceInfo();
    setState(() {
      _deviceInfo = info;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cihaz Bilgileri'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: _deviceInfo.entries
                  .map((e) => Card(
                        child: ListTile(
                          title: Text(e.key),
                          subtitle: Text(e.value),
                        ),
                      ))
                  .toList(),
            ),
    );
  }
}

class VibrationScreen extends StatelessWidget {
  const VibrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vibrationService = VibrationService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Titreşim'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => vibrationService.vibrateShort(),
              child: const Text('Kısa Titreşim'),
            ),
            ElevatedButton(
              onPressed: () => vibrationService.vibrateLong(),
              child: const Text('Uzun Titreşim'),
            ),
          ],
        ),
      ),
    );
  }
}

class ToastScreen extends StatelessWidget {
  const ToastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final toastService = ToastService();

    return Scaffold(
      appBar: AppBar(title: const Text('Toast Mesajları')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => toastService.showShort('Kısa Toast!'),
              child: const Text('Kısa Toast'),
            ),
            ElevatedButton(
              onPressed: () => toastService.showLong('Uzun Toast Mesajı!'),
              child: const Text('Uzun Toast'),
            ),
          ],
        ),
      ),
    );
  }
}
