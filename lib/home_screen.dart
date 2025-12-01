import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

// Features
import '../features/weather.dart';
import '../features/sound_meter.dart';
import '../features/health_data.dart';
import '../features/map_view.dart';

// Screens
import '../info/user_info_screen.dart';
import '../info/panic_info.dart';
import '../info/panic_test.dart';
import '../info/data.dart';
import '../info/logout_screen.dart';
import '../emergency_screen.dart';
import '../emergency_trigger.dart';
import 'stability/stability.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedMood = "😊";
  String _selectedCaffeine = "1잔";

  int _currentIndex = 0;
  String _displayName = "사용자";
  String _currentAddress = "";
  String _latestDiary = "";
  DateTime? _latestDiaryTime;

  String _panicLevel = "낮음"; // 발작 가능성 초기값

  @override
  void initState() {
    super.initState();
    _loadUserName();
    _getCurrentAddress();
    _loadLatestDiary();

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
      if (doc.exists && mounted) {
        setState(() {
          _displayName = doc.data()!['name'] ?? "사용자";
          _selectedMood = doc.data()!['mood'] ?? "😊";
          _selectedCaffeine = doc.data()!['caffeine'] ?? "1잔";
        });
      }
    }
  }

  Future<void> _updateMood(String mood) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final docRef = FirebaseFirestore.instance.collection('users').doc(uid);
    await docRef.set({'mood': mood}, SetOptions(merge: true));
  }

  Future<void> _updateCaffeine(String caffeine) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final docRef = FirebaseFirestore.instance.collection('users').doc(uid);
    await docRef.set({'caffeine': caffeine}, SetOptions(merge: true));
  }

  Future<void> _getCurrentAddress() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) return;

      final position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      final placemarks =
      await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        _currentAddress =
        "${placemark.street}, ${placemark.locality}, ${placemark.country}";
      }
    } catch (e) {
      _currentAddress = "위치 조회 오류";
    }
  }

  Future<void> _loadLatestDiary() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('diaries')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (snap.docs.isNotEmpty) {
        final d = snap.docs.first.data();
        _latestDiary = (d['content'] ?? d['title'] ?? '').toString();
        _latestDiaryTime = (d['timestamp'] as Timestamp).toDate();
      }
    } catch (_) {
      _latestDiary = "";
      _latestDiaryTime = null;
    }
  }

  String formatTimestamp(DateTime dt) {
    final weekday = ["월","화","수","목","금","토","일"][dt.weekday-1];
    final ampm = dt.hour >= 12 ? "오후" : "오전";
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2,'0');
    return "${dt.year}-${dt.month.toString().padLeft(2,'0')}-${dt.day.toString().padLeft(2,'0')}($weekday) $ampm $hour:$minute";
  }

  // 발작 가능성 계산 예시 (간단)
  void _calculatePanicLevel(int steps, double sleepHours, double soundDb) {
    if (sleepHours < 4 || soundDb > 80 || steps < 2000) {
      _panicLevel = "높음";
    } else if (sleepHours < 6 || soundDb > 60 || steps < 5000) {
      _panicLevel = "보통";
    } else {
      _panicLevel = "낮음";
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

    _calculatePanicLevel(steps, sleepHours, soundDb);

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
            const Text(
              "Panic Guard",
              style: TextStyle(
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
              accountEmail: Text(FirebaseAuth.instance.currentUser?.email ?? ""),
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
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const UserInfoScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text("Panic Info"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PanicInfoScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.quiz),
              title: const Text("Panic Test"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PanicTestScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.dataset),
              title: const Text("내 데이터"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const DataScreen()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("로그아웃"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const LogoutScreen()));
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
          await _getCurrentAddress();
          await _loadLatestDiary();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // 오늘 상태
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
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
                      children: [
                        const Text(
                          "Today's Condition",
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87),
                        ),
                        const Spacer(),
                        Text(
                          "발작 가능성: $_panicLevel",
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.red),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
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
                                  value: (steps / 20000).clamp(0.0, 1.0),
                                  strokeWidth: 14,
                                  backgroundColor: Colors.grey.shade200,
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                      Color(0xFF4CAF50)),
                                ),
                              ),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("$steps",
                                      style: const TextStyle(
                                          fontSize: 30,
                                          fontWeight: FontWeight.w800)),
                                  const Text("걸음",
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.grey)),
                                  const SizedBox(height: 6),
                                  Text("${calories.toStringAsFixed(0)} kcal",
                                      style: const TextStyle(fontSize: 12)),
                                ],
                              )
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                  color: const Color(0xFF5E4FA3).withOpacity(0.1),
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.nightlight_round,
                                  size: 46, color: Color(0xFF5E4FA3)),
                            ),
                            const SizedBox(height: 8),
                            Text("${sleepHours.toStringAsFixed(1)} h"),
                            const Text("수면시간",
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoBox(
                            icon: Icons.thermostat,
                            value: weather != null ? "${weather.temperature}°C" : "━",
                            label: "온도"),
                        _buildInfoBox(
                            icon: Icons.cloud,
                            value: weather != null ? weather.description : "━",
                            label: "날씨"),
                        _buildInfoBox(
                            icon: Icons.water_drop,
                            value: weather != null ? "${weather.humidity}%" : "━",
                            label: "습도"),
                        _buildInfoBox(
                            icon: Icons.volume_up,
                            value: "${soundDb.toStringAsFixed(0)} dB",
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
                              options: ["😊","😐","😢","😡"],
                              onChanged: (v) async {
                                setState(() => _selectedMood = v ?? _selectedMood);
                                try { await _updateMood(_selectedMood); } catch(_) {}
                              }),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDropdownBox(
                              label: "카페인",
                              value: _selectedCaffeine,
                              options: ["0잔","1잔","2잔","3잔"],
                              onChanged: (v) async {
                                setState(() => _selectedCaffeine = v ?? _selectedCaffeine);
                                try { await _updateCaffeine(_selectedCaffeine); } catch(_) {}
                              }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // 지도
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
              const SizedBox(height: 60),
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
                  setState(() => _currentIndex = index);
                  switch (index) {
                    case 0:
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      break;
                    case 2:
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const StabilityScreen()));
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
            Positioned(
              bottom: 55 * (2 / 3),
              left: 0,
              right: 0,
              child: Center(
                child: GestureDetector(
                  onTap: () async {
                    await EmergencyTrigger.collectAndSave(
                      context,
                      mood: _selectedMood,
                      caffeine: _selectedCaffeine,
                      currentAddress: _currentAddress,
                      latestDiary: _latestDiary,
                      latestDiaryTime: _latestDiaryTime != null
                          ? formatTimestamp(_latestDiaryTime!)
                          : "",
                    );
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const EmergencyScreen()));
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
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
              onChanged: onChanged),
        ],
      ),
    );
  }
}
