import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:video_player/video_player.dart';

import 'diary_screen.dart';
import 'bottle_message.dart'; // 기존 FloatingBallMessage

class StabilityScreen extends StatefulWidget {
  const StabilityScreen({super.key});

  @override
  State<StabilityScreen> createState() => _StabilityScreenState();
}

class _StabilityScreenState extends State<StabilityScreen> {
  final Color _accentColor = const Color(0xFF7B68EE);

  final List<Map<String, String>> _videos = [
    {
      "asset": "assets/videos/video1.mp4",
      "title": "수면 명상 가이드",
      "desc": "공황장애와 불안장애 치유를 돕는 수면 명상 영상"
    },
  ];

  final Map<String, VideoPlayerController> _controllers = {};

  @override
  void initState() {
    super.initState();
    for (var v in _videos) {
      final controller = VideoPlayerController.asset(v["asset"]!);
      controller.setLooping(true);
      controller.setVolume(0.5);
      _controllers[v["asset"]!] = controller;
      controller.initialize().then((_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _openDiary() async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const DiaryScreen()));
    setState(() {});
  }

  void _openCareBot() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const CareBotScreen()));
  }

  void _toggleVideoFullScreen(String asset) {
    final controller = _controllers[asset]!;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
              title: const Text("영상 재생"), backgroundColor: _accentColor),
          backgroundColor: Colors.black,
          body: Center(
            child: controller.value.isInitialized
                ? AspectRatio(
              aspectRatio: controller.value.aspectRatio,
              child: VideoPlayer(controller),
            )
                : const CircularProgressIndicator(),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: _accentColor,
            onPressed: () {
              setState(() {
                controller.value.isPlaying
                    ? controller.pause()
                    : controller.play();
              });
            },
            child: Icon(
                controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
          ),
        ),
      ),
    );
    controller.play();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("마음 챙김 콘텐츠"),
        backgroundColor: _accentColor,
        centerTitle: true,
      ),
      backgroundColor: Colors.grey.shade200,
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            children: [
              // 오늘의 일기
              GestureDetector(
                onTap: _openDiary,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.edit, size: 20, color: Colors.black87),
                      SizedBox(width: 12),
                      Text("오늘의 일기 쓰러가기",
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87)),
                      Spacer(),
                      Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                    ],
                  ),
                ),
              ),

              // 케어봇 도움받기
              GestureDetector(
                onTap: _openCareBot,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2))
                    ],
                    border: Border.all(color: _accentColor.withOpacity(0.12)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: _accentColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.smart_toy,
                            color: _accentColor, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text("케어봇 도움받기",
                                style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black87)),
                            SizedBox(height: 4),
                            Text("정보 제공 · 심리 상담을 도와드립니다.",
                                style:
                                TextStyle(fontSize: 13, color: Colors.grey)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios,
                          size: 16, color: Colors.grey),
                    ],
                  ),
                ),
              ),

              // 영상 리스트
              Column(
                children: _videos
                    .map(
                      (v) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(v["title"]!,
                          style:
                          const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(v["desc"]!),
                      trailing: const Icon(Icons.play_circle_fill,
                          color: Colors.deepPurple),
                      onTap: () => _toggleVideoFullScreen(v["asset"]!),
                    ),
                  ),
                )
                    .toList(),
              ),
              const SizedBox(height: 150),
            ],
          ),

          // 유리병
          const FloatingBallMessage(),
        ],
      ),
    );
  }
}

/// -----------------------------
/// 케어봇 전용 화면 (Groq API 기반 채팅)
/// -----------------------------
class CareBotScreen extends StatefulWidget {
  const CareBotScreen({super.key});
  @override
  State<CareBotScreen> createState() => _CareBotScreenState();
}

class _CareBotScreenState extends State<CareBotScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _chatScrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  final Color _accentColor = const Color(0xFF7B68EE);
  bool _isRequesting = false;

  void _scrollChatToBottom() {
    if (!_chatScrollController.hasClients) return;
    _chatScrollController.animateTo(
      _chatScrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  Future<String> _callGroq(String input) async {
    final apiKey = dotenv.env["GROQ_API_KEY"] ?? "";
    if (apiKey.isEmpty) throw Exception("GROQ_API_KEY가 없습니다.");
    final url = Uri.parse("https://api.groq.com/openai/v1/chat/completions");
    final body = {
      "model": "llama-3.3-70b-versatile",
      "messages": [
        {
          "role": "system",
          "content":
          "너는 불안한 사용자를 차분하게 안정시키는 상담사다. 친절하고 구체적인 호흡법과 간단한 안심 팁을 제공해줘."
        },
        {"role": "user", "content": input}
      ],
    };
    final response = await http.post(
      url,
      headers: {
        "Authorization": "Bearer $apiKey",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["choices"]?[0]?["message"]?["content"] ?? "응답 없음";
    } else {
      throw Exception("오류 발생: ${response.statusCode} ${response.body}");
    }
  }

  Future<void> _sendMessage() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isRequesting) return;

    setState(() {
      _messages.add({"role": "user", "content": text});
      _messages.add({"role": "assistant", "content": "...", "loading": true});
      _isRequesting = true;
    });

    _inputController.clear();
    Future.delayed(const Duration(milliseconds: 120), _scrollChatToBottom);

    try {
      final reply = await _callGroq(text);
      setState(() {
        for (int i = _messages.length - 1; i >= 0; i--) {
          if (_messages[i]["role"] == "assistant" &&
              (_messages[i]["loading"] ?? false) == true) {
            _messages[i] = {"role": "assistant", "content": reply, "loading": false};
            break;
          }
        }
      });
    } catch (e) {
      setState(() {
        for (int i = _messages.length - 1; i >= 0; i--) {
          if (_messages[i]["role"] == "assistant" &&
              (_messages[i]["loading"] ?? false) == true) {
            _messages[i] = {
              "role": "assistant",
              "content": "네트워크 오류: $e",
              "loading": false
            };
            break;
          }
        }
      });
    } finally {
      setState(() {
        _isRequesting = false;
      });
      Future.delayed(const Duration(milliseconds: 120), _scrollChatToBottom);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
      AppBar(title: const Text("케어봇 상담"), backgroundColor: _accentColor),
      backgroundColor: Colors.grey.shade200,
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _chatScrollController,
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg["role"] == "user";
                final loading = msg["loading"] ?? false;

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment:
                    isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (!isUser)
                        Container(
                          margin: const EdgeInsets.only(right: 8),
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.smart_toy, color: _accentColor),
                        ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isUser
                                ? _accentColor.withOpacity(0.12)
                                : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(12),
                              topRight: const Radius.circular(12),
                              bottomLeft: Radius.circular(isUser ? 12 : 4),
                              bottomRight: Radius.circular(isUser ? 4 : 12),
                            ),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.03),
                                  blurRadius: 6)
                            ],
                          ),
                          child: loading
                              ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Text("...", style: TextStyle(fontSize: 18)),
                              SizedBox(width: 8),
                              SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2))
                            ],
                          )
                              : Text(msg["content"] ?? "",
                              style: const TextStyle(fontSize: 14)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: "지금 느끼는 감정을 적어보세요.",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: _accentColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _isRequesting
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                          : const Icon(Icons.send, color: Colors.white),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
