import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen>
    with SingleTickerProviderStateMixin {
  String _currentAddress = "불러오는 중...";

  // 호흡 애니메이션
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _inhale = true;
  Timer? _breathTimer;

  // 저장된 연락처 리스트
  List<Map<String, String>> _contacts = [];

  // 포그라운딩 단계
  int _groundingStep = -1;
  final List<String> _groundingTexts = [
    "👀 주변을 둘러보고 눈에 보이는 5가지 사물을 \n찾아보세요.",
    "✋ 손, 발, 옷 등 몸에 닿는 4가지 감각을 느껴보세요.",
    "👂 주변에서 들리는 3가지 소리에 귀 기울이세요.",
    "👃 맡을 수 있는 2가지 냄새에 집중해보세요.",
    "👄 현재 느끼는 1가지 맛을 인식해보세요.",
    "완료!"
  ];

  @override
  void initState() {
    super.initState();
    _determinePosition();

    _animationController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3));

    _scaleAnimation =
        Tween<double>(begin: 1.0, end: 1.4).animate(CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeInOut,
        ));

    // 화면 진입 시 바로 호흡 애니메이션 시작
    _startBreathing();

    _loadContacts();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _breathTimer?.cancel();
    super.dispose();
  }

  CollectionReference<Map<String, dynamic>> _emergencyCollection() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return FirebaseFirestore.instance.collection('emergency_contacts');
    }
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('emergency_contacts');
  }

  Future<void> _loadContacts() async {
    final snapshot = await _emergencyCollection().get();
    final contacts = snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        "id": doc.id,
        "name": data['name']?.toString() ?? "",
        "phone": data['phone']?.toString() ?? ""
      };
    }).toList();
    setState(() {
      _contacts = contacts;
    });
  }

  Future<void> _addContact(String name, String phone) async {
    if (name.isEmpty || phone.isEmpty) return;
    try {
      await _emergencyCollection().add({'name': name, 'phone': phone});
      _loadContacts();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('저장 실패: $e')));
    }
  }

  Future<void> _deleteContact(String id) async {
    try {
      await _emergencyCollection().doc(id).delete();
      _loadContacts();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('삭제 실패: $e')));
    }
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _currentAddress = "위치 서비스 비활성화";
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _currentAddress = "위치 권한 거부";
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _currentAddress = "위치 권한 영구 거부";
      });
      return;
    }

    Position position = await Geolocator.getCurrentPosition();
    try {
      List<Placemark> placemarks =
      await placemarkFromCoordinates(position.latitude, position.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        List<String> parts = [
          place.subLocality ?? "",
          place.street ?? "",
          place.locality ?? "",
          place.administrativeArea ?? ""
        ].where((e) => e.isNotEmpty).toList();

        // 연속된 중복 제거
        for (int i = parts.length - 1; i > 0; i--) {
          if (parts[i] == parts[i - 1]) {
            parts.removeAt(i);
          }
        }

        setState(() {
          _currentAddress = parts.join(", ");
        });
      } else {
        setState(() {
          _currentAddress = "주소를 불러올 수 없음";
        });
      }
    } catch (e) {
      setState(() {
        _currentAddress = "주소를 불러올 수 없음";
      });
    }
  }

  void _showAddContactDialog() {
    final _nameController = TextEditingController();
    final _phoneController = TextEditingController();

    showDialog(
        context: context,
        builder: (_) {
          return AlertDialog(
            title: const Text('연락처 추가'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: '이름'),
                ),
                TextField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: '전화번호'),
                  keyboardType: TextInputType.phone,
                ),
              ],
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소')),
              ElevatedButton(
                  onPressed: () {
                    _addContact(
                        _nameController.text, _phoneController.text);
                    Navigator.pop(context);
                  },
                  child: const Text('저장')),
            ],
          );
        });
  }

  void _callPhone(String phone) async {
    final uri = Uri.parse("tel:$phone");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _sendSMS(String phone) async {
    final uri = Uri.parse("sms:$phone");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _startBreathing() {
    _inhale = true;
    _animationController.repeat(reverse: true);

    _breathTimer?.cancel();
    _breathTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      setState(() {
        _inhale = !_inhale;
      });
    });
  }

  void _nextGroundingStep() {
    setState(() {
      if (_groundingStep < _groundingTexts.length - 1) _groundingStep++;
    });
  }

  void _endGrounding() {
    setState(() {
      _groundingStep = -1;
      _breathTimer?.cancel();
      _animationController.stop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('로그인 후 이용해주세요.')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        centerTitle: true,
        title: const Text('Emergency',
            style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
              onPressed: _showAddContactDialog,
              icon: const Icon(Icons.contacts))
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const SizedBox(height: 80), // 상단 공간 충분히 확보

            // 호흡 애니메이션
            AnimatedBuilder(
                animation: _scaleAnimation,
                builder: (context, child) {
                  String emoji = _inhale ? "🌬️" : "💨";
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Column(
                      children: [
                        Image.asset(
                          'assets/heart.png',
                          width: 160,
                          height: 160,
                        ),
                        const SizedBox(height: 32), // 애니메이션-위치 간격 넓힘
                        Text(
                          "$emoji ${_inhale ? "들이마시기" : "내쉬기"}",
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.redAccent),
                        ),
                      ],
                    ),
                  );
                }),

            const SizedBox(height: 40), // 애니메이션-위치 간격

            // 위치 정보
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.redAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _currentAddress,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _determinePosition,
                ),
              ],
            ),

            const SizedBox(height: 24), // 위치-주소록 간격 넓힘

            // 연락처 리스트
            Expanded(
              child: ListView.builder(
                itemCount: _contacts.length,
                itemBuilder: (context, index) {
                  final contact = _contacts[index];
                  return Card(
                    color: Colors.grey.shade100,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text(contact['name'] ?? '',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      subtitle: Text(contact['phone'] ?? ''),
                      trailing: Wrap(
                        spacing: 4,
                        children: [
                          IconButton(
                              icon:
                              const Icon(Icons.phone, color: Colors.green),
                              onPressed: () {
                                if (contact['phone'] != null) {
                                  _callPhone(contact['phone']!);
                                }
                              }),
                          IconButton(
                              icon: const Icon(Icons.message,
                                  color: Colors.blue),
                              onPressed: () {
                                if (contact['phone'] != null) {
                                  _sendSMS(contact['phone']!);
                                }
                              }),
                          IconButton(
                              icon:
                              const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                if (contact['id'] != null) {
                                  _deleteContact(contact['id']!);
                                }
                              }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // 포그라운딩 텍스트
            if (_groundingStep >= 0)
              Card(
                color: Colors.grey.shade100,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    _groundingTexts[_groundingStep],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // 포그라운딩 시작 / 다음 단계 / 완료 버튼
            ElevatedButton(
              onPressed: _groundingStep == -1
                  ? _nextGroundingStep
                  : _groundingStep < _groundingTexts.length - 1
                  ? _nextGroundingStep
                  : _endGrounding,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
              ),
              child: Text(
                _groundingStep == -1
                    ? '포그라운딩 시작'
                    : _groundingStep < _groundingTexts.length - 1
                    ? '다음 단계'
                    : '완료',
                style: const TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
