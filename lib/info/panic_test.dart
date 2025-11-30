import 'package:flutter/material.dart';

class PanicTestScreen extends StatefulWidget {
  const PanicTestScreen({super.key});

  @override
  State<PanicTestScreen> createState() => _PanicTestScreenState();
}

class _PanicTestScreenState extends State<PanicTestScreen> {
  final List<String> questions = [
    "심각하게 심장이 두근거리고 맥박이 빨라진다.",
    "몸이 떨리거나 전율을 느낀다.",
    "질식할 것 같다.",
    "토할 것 같거나 복부가 불편하다.",
    "주위가 비현실적인 것 같고 자신에서 분리되는 듯 하다.",
    "죽을 것 같은 느낌이 든다.",
    "오한이 나고 얼굴이 화끈 달아오른다.",
    "심하게 땀을 흘린다.",
    "숨이 가쁘고 숨 막히는 느낌이 든다.",
    "가슴이 아프고 답답하다.",
    "현기증, 불안정감, 머리 띵함 또는 어지럼증이 있다.",
    "자제력이 상실되거나 미칠 것 같아서 두려운 느낌이 든다.",
    "실수에 대해 지나치게 집착한다.",
  ];

  final Map<int, bool> answers = {};

  void _showResult() {
    int selectedCount = answers.values.where((v) => v).length;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("설문 결과"),
        content: Text(selectedCount >= 5
            ? "공황장애 의심됨"
            : "공황장애 의심되지 않음"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("확인"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("공황장애 자가진단"),
        backgroundColor: const Color(0xFF7B68EE),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  return CheckboxListTile(
                    title: Text(questions[index]),
                    value: answers[index] ?? false,
                    onChanged: (val) {
                      setState(() {
                        answers[index] = val ?? false;
                      });
                    },
                  );
                },
              ),
            ),
            GestureDetector(
              onTap: _showResult,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF7B68EE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "설문 완료",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
