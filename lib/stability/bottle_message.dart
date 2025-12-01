import 'package:flutter/material.dart';
import 'dart:math';

class FloatingBallMessage extends StatefulWidget {
  final bool isVisible; // 안정모드 on/off
  const FloatingBallMessage({super.key, required this.isVisible});

  @override
  State<FloatingBallMessage> createState() => _FloatingBallMessageState();
}

class _FloatingBallMessageState extends State<FloatingBallMessage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final Random _random = Random();

  final List<_Ball> _smallBalls = [];
  final int smallBallCount = 15;

  bool _isBottleOpen = false;
  String _currentBottle = "assets/bottle.png";

  final List<String> _messages = [
    "오늘도 힘내세요! 💜✨",
    "작은 성취도 큰 의미가 있어요! 🌸🌟",
    "숨을 깊게 들이쉬고 힘차게 내쉬세요! 🍃🌈",
    "지금 이 순간 충분히 괜찮아요! 🕊️💖",
    "모든 일이 천천히 풀릴 거예요! 🌱💫"
  ];

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // 작은 공 생성
    for (int i = 0; i < smallBallCount; i++) {
      _smallBalls.add(_Ball(
        x: _random.nextDouble(),
        y: 0.35 + _random.nextDouble() * 0.65,
        size: 6 + _random.nextDouble() * 6,
        color: Colors.primaries[_random.nextInt(Colors.primaries.length)]
            .withOpacity(0.3),
        dx: (_random.nextDouble() - 0.5) * 0.001,
        dy: (_random.nextDouble() - 0.5) * 0.001,
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openBottle() {
    if (_isBottleOpen) return;

    setState(() {
      _isBottleOpen = true;
      _currentBottle = "assets/bottle1.png";
    });

    // 5초간 메시지
    _showOverlayMessage(
      _messages[_random.nextInt(_messages.length)],
      duration: 5,
      verticalFactor: 0.78,
    );

    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      setState(() {
        _isBottleOpen = false;
        _currentBottle = "assets/bottle.png";
      });
    });
  }

  void _showOverlayMessage(
      String text, {
        int duration = 2,
        double verticalFactor = 0.5,
      }) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) {
        final width = MediaQuery.of(context).size.width;
        final height = MediaQuery.of(context).size.height;
        return Positioned(
          top: height * verticalFactor,
          width: width,
          child: Material(
            color: Colors.transparent,
            child: Center(
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(overlayEntry);
    Future.delayed(Duration(seconds: duration), () => overlayEntry.remove());
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;

        return Stack(
          children: [
            // ----------------------------------------------------------
            // 전체 애니메이션은 IgnorePointer로 터치 막지 않음 (아래 UI 클릭 가능)
            // ----------------------------------------------------------
            IgnorePointer(
              ignoring: true,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  List<Widget> paintBalls = [];

                  for (var ball in _smallBalls) {
                    ball.x += ball.dx;
                    ball.y += ball.dy;

                    if (ball.x > 1 || ball.x < 0) ball.dx = -ball.dx;
                    if (ball.y > 1 || ball.y < 0.35) ball.dy = -ball.dy;

                    paintBalls.add(
                      Positioned(
                        left: ball.x * maxWidth,
                        top: ball.y * maxHeight,
                        child: Container(
                          width: ball.size,
                          height: ball.size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ball.color,
                          ),
                        ),
                      ),
                    );
                  }

                  // 병
                  paintBalls.add(
                    Positioned(
                      left: maxWidth / 2 - 225,
                      top: maxHeight * 0.2,
                      child: Image.asset(
                        _currentBottle,
                        width: 450,
                        height: 660,
                      ),
                    ),
                  );

                  return Stack(children: paintBalls);
                },
              ),
            ),

            // ----------------------------------------------------------
            // 병 클릭 영역은 GestureDetector로 터치 허용
            // ----------------------------------------------------------
            Positioned(
              left: maxWidth / 2 - 50,
              top: maxHeight * 0.55,
              child: GestureDetector(
                onTap: _openBottle,
                child: Container(
                  width: 100,
                  height: 150,
                  color: Colors.transparent,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Ball {
  double x;
  double y;
  double size;
  Color color;
  double dx;
  double dy;

  _Ball({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    required this.dx,
    required this.dy,
  });
}
