import 'package:flutter/material.dart';
import 'package:flutter_v2ray/flutter_v2ray.dart';

void main() {
  runApp(const SayarKhantApp());
}

class SayarKhantApp extends StatelessWidget {
  const SayarKhantApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sayar Khant',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A111F),
        primaryColor: const Color(0xFF1E88E5),
      ),
      home: const HomeScreen(),
    );
  }
}

class ServerItem {
  final String name;
  final String flag;
  final bool isPremium;
  final String configLink;

  ServerItem({
    required this.name,
    required this.flag,
    required this.isPremium,
    required this.configLink,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final FlutterV2ray flutterV2ray;
  V2RayStatus v2rayStatus = V2RayStatus();
  int selectedServerIndex = 0;
  String selectedTab = 'အားလုံး';

  // ဒီနေရာမှာ သင့်ဆီက v2box config link တွေကို အစားထိုးထည့်ပါ
  final List<ServerItem> servers = [
    ServerItem(
      name: 'Japan Starlink',
      flag: '🇯🇵',
      isPremium: false,
      configLink: 'vless://YOUR_UUID@YOUR_SERVER_IP:443?encryption=none&security=tls#Japan_Starlink',
    ),
    ServerItem(
      name: 'All Sim All WiFi',
      flag: '🇹🇭',
      isPremium: false,
      configLink: 'vmess://YOUR_BASE64_VMESS_CONFIG',
    ),
    ServerItem(
      name: 'Singapore Fast 5G',
      flag: '🇸🇬',
      isPremium: true,
      configLink: 'ss://YOUR_SHADOWSOCKS_CONFIG',
    ),
    ServerItem(
      name: 'US Outline VIP',
      flag: '🇺🇸',
      isPremium: true,
      configLink: 'vless://YOUR_UUID@YOUR_SERVER_IP:443?encryption=none&security=tls#US_VIP',
    ),
  ];

  @override
  void initState() {
    super.initState();
    flutterV2ray = FlutterV2ray(
      onStatusChanged: (status) {
        setState(() {
          v2rayStatus = status;
        });
      },
    );
    flutterV2ray.initializeV2Ray();
  }

  void toggleConnection(ServerItem server) async {
    if (v2rayStatus.state == 'CONNECTED') {
      flutterV2ray.stopV2Ray();
    } else {
      bool hasPermission = await flutterV2ray.requestPermission();
      if (!hasPermission) return;

      V2RayURL parser = FlutterV2ray.parseFromURL(server.configLink);
      String jsonConfig = parser.getFullConfiguration();

      flutterV2ray.startV2Ray(
        remark: server.name,
        config: jsonConfig,
        proxyOnly: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isConnected = v2rayStatus.state == 'CONNECTED';
    ServerItem currentServer = servers[selectedServerIndex];

    List<ServerItem> filteredServers = servers.where((s) {
      if (selectedTab == 'အခမဲ့') return !s.isPremium;
      if (selectedTab == 'PREMIUM') return s.isPremium;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: Color(0xFF4FC3F7)),
            SizedBox(width: 8),
            Text(
              'Sayar Khant',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            GestureDetector(
              onTap: () => toggleConnection(currentServer),
              child: Container(
                height: 150,
                width: 150,
                margin: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: isConnected
                        ? [const Color(0xFF00E676), const Color(0xFF0A3D2E)]
                        : [const Color(0xFF2979FF), const Color(0xFF0D2149)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isConnected
                          ? Colors.greenAccent.withOpacity(0.3)
                          : Colors.blueAccent.withOpacity(0.3),
                      blurRadius: 25,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isConnected ? Icons.power_settings_new : Icons.public,
                      size: 56,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 6),
                    Text
