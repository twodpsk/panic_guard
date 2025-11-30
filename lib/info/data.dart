import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class DataScreen extends StatelessWidget {
  const DataScreen({super.key});

  String formatTimestamp(Timestamp? ts) {
    if (ts == null) return "시간 없음";
    final dt = ts.toDate();
    return DateFormat('yyyy-MM-dd(E) a h:mm', 'ko').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text("로그인이 필요합니다.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("내 데이터 로그"),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(uid)
            .collection("panic_logs")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text("오류가 발생했습니다."));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text("아직 저장된 로그가 없습니다."));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (_, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("⏱ 시간: ${formatTimestamp(data['timestamp'])}",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                            if (data['temperature'] != null)
                              Text("🌡 온도: ${data['temperature']}°C"),
                            if (data['weather'] != null)
                              Text("☁️ 날씨: ${data['weather']}"),
                            if (data['humidity'] != null)
                              Text("💧 습도: ${data['humidity']}%"),
                            if (data['steps'] != null)
                              Text("🚶 걸음: ${data['steps']}"),
                            if (data['calories'] != null)
                              Text("🔥 칼로리: ${data['calories']} kcal"),
                            if (data['sleepHours'] != null)
                              Text("😴 수면시간: ${data['sleepHours']} h"),
                            if (data['soundDb'] != null)
                              Text("🔊 소음: ${data['soundDb']} dB"),
                            if (data['mood'] != null)
                              Text("😊 기분: ${data['mood']}"),
                            if (data['caffeine'] != null)
                              Text("☕ 카페인: ${data['caffeine']}"),
                            if (data['location'] != null)
                              Text("📍 위치: ${data['location']}"),
                            if (data['latestDiary'] != null)
                              Text("📓 최근 일기: ${data['latestDiary']}"),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () async {
                          try {
                            await doc.reference.delete();
                          } catch (e) {
                            debugPrint("로그 삭제 실패: $e");
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
