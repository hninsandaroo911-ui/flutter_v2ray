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
        scaffoldBackgroundColor: const Color(0xFF0D1321),
        primaryColor: const Color(0xFF4FC3F7),
      ),
      home: const HomeScreen(),
    );
  }
}

class ServerItem {
  final String name;
  final String configLink;
  final bool isPremium;

  ServerItem({
    required this.name,
    required this.configLink,
    this.isPremium = false,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final FlutterV2ray flutterV2ray = FlutterV2ray(
    onStatusChanged: (status) {
      if (mounted) {
        setState(() {
          v2rayStatus = status;
        });
      }
    },
  );

  V2RayStatus v2rayStatus = V2RayStatus();
  int selectedServerIndex = 0;
  String selectedTab = 'အားလုံး';

  final List<ServerItem> servers = [
    ServerItem(
      name: 'Sayar Khant Free 1',
      configLink: 'vless://REPLACE_WITH_YOUR_CONFIG_LINK',
      isPremium: false,
    ),
    ServerItem(
      name: 'Sayar Khant Premium 1',
      configLink: 'vless://REPLACE_WITH_YOUR_CONFIG_LINK',
      isPremium: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    flutterV2ray.initializeV2Ray();
  }

  Future<void> toggleConnection(ServerItem server) async {
    if (v2rayStatus.state == 'CONNECTED') {
      await flutterV2ray.stopV2Ray();
    } else {
      bool hasPermission = await flutterV2ray.requestPermission();
      if (!hasPermission) return;

      V2RayURL parser = FlutterV2ray.parseFromURL(server.configLink);
      String jsonConfig = parser.getFullConfiguration();

      await flutterV2ray.startV2Ray(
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
                    ),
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
                    Text(
                      isConnected ? 'ချိတ်ဆက်ထားသည်' : 'ချိတ်ဆက်ရန်',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'အခြေအနေ: ${v2rayStatus.state}',
              style: TextStyle(
                color: isConnected ? Colors.greenAccent : Colors.white70,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: filteredServers.length,
                itemBuilder: (context, index) {
                  final server = filteredServers[index];
                  final isSelected = servers[selectedServerIndex] == server;
                  return Card(
                    color: isSelected
                        ? const Color(0xFF1F2A44)
                        : const Color(0xFF151C2C),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF4FC3F7)
                            : Colors.transparent,
                      ),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.dns, color: Color(0xFF4FC3F7)),
                      title: Text(
                        server.name,
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        server.isPremium ? 'PREMIUM' : 'အခမဲ့',
                        style: const TextStyle(color: Colors.white54),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle, color: Color(0xFF4FC3F7))
                          : null,
                      onTap: () {
                        setState(() {
                          selectedServerIndex = servers.indexOf(server);
                        });
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
