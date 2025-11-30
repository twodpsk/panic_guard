import 'package:flutter/material.dart';

class PanicInfoScreen extends StatelessWidget {
  const PanicInfoScreen({super.key});

  Widget _buildCard(String title, String content) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(thickness: 1, height: 16),
            Text(content, style: const TextStyle(fontSize: 16, height: 1.6)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Panic Disorder"),
        backgroundColor: const Color(0xFF7B68EE),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Center(
              child: Image.asset(
                'assets/panic.png',
                height: 250, // 이전 180 → 250으로 키움
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 24), // 이미지와 카드 사이 여유 증가

            // 카드 형식으로 각 섹션
            _buildCard(
              "🌟 공황장애란?",
              "공황장애는 갑작스럽게 심한 공포와 불안이 몰려오는 '공황발작(Panic Attack)'이 반복적으로 발생하는 불안장애입니다. 일상생활에 지장을 줄 정도로 예기치 않게 나타납니다.",
            ),
            _buildCard(
              "⚡ 특징",
              "- 갑작스러운 심박수 증가 ❤️\n"
                  "- 호흡 곤란 🌬️\n"
                  "- 극심한 공포와 불안 😱\n"
                  "- 일상생활에서 작은 자극에도 발작 발생",
            ),
            _buildCard(
              "🛠️ 관리 방법",
              "- 심호흡으로 과호흡 완화 🌬️\n"
                  "- 규칙적인 수면과 생활 습관 🛏️\n"
                  "- 스트레스 관리 및 명상 🧘‍♀️\n"
                  "- 전문 상담 및 인지행동치료 💬\n"
                  "- 필요 시 약물 치료 💊",
            ),
            _buildCard(
              "⚠️ 주의사항",
              "- 공황발작 시 당황하지 않고 천천히 호흡하기\n"
                  "- 응급실보다 먼저 심호흡, 안정, 주변 도움"

            ),
          ],
        ),
      ),
    );
  }
}
