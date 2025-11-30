import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Features
import '../features/weather.dart';
import '../features/sound_meter.dart';
import '../features/health_data.dart';
import '../features/map_view.dart';

// Screens
import '../info/user_info_screen.dart';
import '../info/panic_info.dart';
import '../info/panic_test.dart';
import '../info/logout_screen.dart';
import '../emergency_screen.dart';
import 'stability/stability.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedMood = "😊";
  String _selectedCaffeine = "1잔";
  final List<String> _moodOptions = ["😊", "😐", "😢", "😡"];
  final List<String> _caffeineOptions = ["1잔", "2잔", "3잔"];

  int _currentIndex = 0;
  String _displayName = "사용자";

  @override
  void initState() {
    super.initState();
    _loadUserName();
    Future.microtask(() {
      Provider.of<SoundMeterProvider>(context, listen: false).start();
      Provider.of<HealthDataProvider>(context, listen: false).fetchHealthData();
      Provider.of<WeatherProvider>(context, listen: false).loadWeather();
    });
  }

  Future<void> _loadUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc =
      await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        if (mounted) {
          setState(() {
            _displayName = data['name'] ?? "사용자";
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final sound = Provider.of<SoundMeterProvider>(context);
    final health = Provider.of<HealthDataProvider>(context);

    final int steps = health.steps;
    final double calories = health.calories;
    final double sleepHours = health.sleepHours;
    final double soundDb = sound.db;
    final weather = weatherProvider.weatherData;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF7B68EE),
        elevation: 0,
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/heart.png', height: 24),
            const SizedBox(width: 8),
            Text(
              "Panic Guard",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(_displayName),
              accountEmail:
              Text(FirebaseAuth.instance.currentUser?.email ?? ""),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.deepPurple),
              ),
              decoration: const BoxDecoration(color: Color(0xFF7B68EE)),
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text("내 정보"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UserInfoScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text("Panic Info"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PanicInfoScreen()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.quiz),
              title: const Text("Panic Test"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PanicTestScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("로그아웃"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LogoutScreen()),
                );
              },
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Provider.of<WeatherProvider>(context, listen: false).loadWeather();
          await Provider.of<HealthDataProvider>(context, listen: false).fetchHealthData();
          await Provider.of<SoundMeterProvider>(context, listen: false).start();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // Condition Card
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8), // 아래 간격 좁힘
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          "Today's Condition",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Steps & Calories
                        SizedBox(
                          width: 160,
                          height: 160,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 160,
                                height: 160,
                                child: CircularProgressIndicator(
                                  value: (20000 > 0)
                                      ? (steps / 20000).clamp(0.0, 1.0)
                                      : 0.0,
                                  strokeWidth: 14,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                      Color(0xFF4CAF50)),
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(steps.toString(),
                                      style: const TextStyle(
                                          fontSize: 30,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.black87)),
                                  const Text("걸음",
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey)),
                                  const SizedBox(height: 6),
                                  Text("${calories.toStringAsFixed(0)} kcal",
                                      style: const TextStyle(
                                          fontSize: 12, color: Colors.black54)),
                                ],
                              )
                            ],
                          ),
                        ),
                        // Sleep
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                  color:
                                  const Color(0xFF5E4FA3).withOpacity(0.1),
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.nightlight_round,
                                  size: 46, color: Color(0xFF5E4FA3)),
                            ),
                            const SizedBox(height: 8),
                            Text("${sleepHours.toStringAsFixed(1)} h",
                                style: const TextStyle(
                                    fontSize: 14, color: Colors.black87)),
                            const SizedBox(height: 4),
                            const Text("수면시간",
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoBox(
                            icon: Icons.thermostat,
                            value: weather != null
                                ? "${weather.temperature.toStringAsFixed(1)}°C"
                                : "━",
                            label: "온도"),
                        _buildInfoBox(
                            icon: Icons.cloud,
                            value: weather != null ? weather.description : "━",
                            label: "날씨"),
                        _buildInfoBox(
                            icon: Icons.water_drop,
                            value: weather != null
                                ? "${weather.humidity}%"
                                : "━",
                            label: "습도"),
                        _buildInfoBox(
                            icon: Icons.volume_up,
                            value: "${soundDb.toStringAsFixed(0)}dB",
                            label: "소음도"),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownBox(
                              label: "기분",
                              value: _selectedMood,
                              options: _moodOptions,
                              onChanged: (v) =>
                                  setState(() => _selectedMood = v ?? _selectedMood)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDropdownBox(
                              label: "카페인",
                              value: _selectedCaffeine,
                              options: _caffeineOptions,
                              onChanged: (v) => setState(
                                      () => _selectedCaffeine = v ?? _selectedCaffeine)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Map Card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), // 간격 좁힘
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4))
                    ]),
                child: const MapView(),
              ),
              const SizedBox(height: 60), // 하단 버튼 공간 확보
            ],
          ),
        ),
      ),
      bottomNavigationBar: SizedBox(
        height: 90,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });

                  switch (index) {
                    case 0:
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      break;
                    case 2:
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const StabilityScreen()));
                      break;
                  }
                },
                items: const [
                  BottomNavigationBarItem(icon: Icon(Icons.home), label: '홈'),
                  BottomNavigationBarItem(icon: SizedBox.shrink(), label: ''),
                  BottomNavigationBarItem(
                      icon: Icon(Icons.self_improvement), label: '안정'),
                ],
              ),
            ),
            // 위급 버튼 중앙, 버튼 높이의 1/3만 바깥으로 튀어나오도록
            Positioned(
              bottom: 55 * (2 / 3), // 버튼 높이의 1/3만 튀어나오도록
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const EmergencyScreen()));
                  },
                  child: Container(
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 4))
                      ],
                    ),
                    child: const Icon(Icons.warning,
                        color: Colors.white, size: 28),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBox(
      {required IconData icon, required String value, required String label}) {
    return Column(children: [
      Icon(icon, size: 20, color: Colors.black54),
      const SizedBox(height: 4),
      Text(value,
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w700, color: Colors.black87)),
      Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey))
    ]);
  }

  Widget _buildDropdownBox(
      {required String label,
        required String value,
        required List<String> options,
        required ValueChanged<String?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
          color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("$label: ",
              style: const TextStyle(fontSize: 13, color: Colors.black54)),
          DropdownButton<String>(
              value: value,
              underline: const SizedBox(),
              items: options
                  .map((o) =>
                  DropdownMenuItem(value: o, child: Text(o, style: const TextStyle(fontSize: 14))))
                  .toList(),
              onChanged: onChanged),
        ],
      ),
    );
  }
}
