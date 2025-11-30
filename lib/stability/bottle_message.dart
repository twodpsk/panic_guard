import 'package:flutter/material.dart';
import 'dart:math';

class FloatingBallMessage extends StatefulWidget {
  const FloatingBallMessage({super.key});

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

    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 20))
      ..repeat();

    // 작은 공 초기화 (버튼 위로 안 올라가게)
    for (int i = 0; i < smallBallCount; i++) {
      _smallBalls.add(_Ball(
        x: _random.nextDouble(),
        y: 0.35 + _random.nextDouble() * 0.65,
        size: 6 + _random.nextDouble() * 6,
        color: Colors.primaries[_random.nextInt(Colors.primaries.length)]
            .withOpacity(0.3),
        dx: (_random.nextDouble() - 0.5) * 0.001,
        dy: (_random.nextDouble() - 0.5) * 0.001,
        message: "",
      ));
    }

    // 안내 메시지 (유리병 클릭 안내) 병 클릭 영역 아래쪽에 표시
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showOverlayMessage(
        "유리병을 클릭해보세요! 🏺✨",
        duration: 3,
        verticalFactor: 0.78, // 병 클릭 영역 바로 아래
        backgroundColor: Colors.white,
        textColor: Colors.black87,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showOverlayMessage(String text,
      {int duration = 2,
        double? left,
        double? top,
        double verticalFactor = 0.5,
        Color backgroundColor = Colors.white,
        Color textColor = Colors.black87}) {
    final overlay = Overlay.of(context);
    if (overlay == null) return;

    final overlayEntry = OverlayEntry(
      builder: (context) {
        final width = MediaQuery.of(context).size.width;
        final height = MediaQuery.of(context).size.height;
        return Positioned(
          left: left ?? 0,
          top: top ?? height * verticalFactor,
          width: width,
          child: Material(
            color: Colors.transparent,
            child: Center(
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: backgroundColor.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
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

  void _openBottle() {
    if (_isBottleOpen) return;

    setState(() {
      _isBottleOpen = true;
      _currentBottle = "assets/bottle1.png"; // 열린 병 이미지
    });

    // 응원/위로 메시지 5초간 표시 병 클릭 영역 아래쪽
    _showOverlayMessage(
      _messages[Random().nextInt(_messages.length)],
      duration: 5,
      verticalFactor: 0.78,
      backgroundColor: Colors.white,
      textColor: Colors.black87,
    );

    // 5초 후 원래 상태로 리셋
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isBottleOpen = false;
          _currentBottle = "assets/bottle.png";
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return LayoutBuilder(builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final maxHeight = constraints.maxHeight;

          List<Widget> widgets = [];

          // 작은 공
          for (var ball in _smallBalls) {
            ball.x += ball.dx;
            ball.y += ball.dy;

            if (ball.x > 1 || ball.x < 0) ball.dx = -ball.dx;
            if (ball.y > 1 || ball.y < 0.35) ball.dy = -ball.dy;

            widgets.add(Positioned(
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
            ));
          }

          // 유리병 이미지 (터치 무시)
          widgets.add(Positioned(
            left: maxWidth / 2 - 225,
            top: maxHeight * 0.2, // 화면 상단 쪽
            child: IgnorePointer(
              child: Image.asset(
                _currentBottle,
                width: 450,
                height: 660,
              ),
            ),
          ));

          // 유리병 클릭 영역 (화면 하단)
          widgets.add(Positioned(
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
          ));

          return Stack(children: widgets);
        });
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
  String message;

  _Ball({
    required this.x,
    required this.y,
    required this.size,
    required this.color,
    required this.dx,
    required this.dy,
    required this.message,
  });
}
