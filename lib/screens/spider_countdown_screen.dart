import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/countdown_box.dart';
import '../widgets/released_text.dart';

class SpiderCountdownScreen extends StatefulWidget {
  const SpiderCountdownScreen({super.key});

  @override
  State<SpiderCountdownScreen> createState() => _SpiderCountdownScreenState();
}

class _SpiderCountdownScreenState extends State<SpiderCountdownScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _titleScale;
  late Animation<double> _titleOpacity;
  late Animation<double> _offsetAnimate;
  late Animation<double> _opacityAnimate;
  late Animation<double> _countdownOpacity;

  final DateTime _releaseDate = DateTime(2026, 07, 31);
  late Timer _timer;
  late Duration _remaining;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(vsync: this, duration: Duration(seconds: 2));

    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4)),
    );
    _titleScale = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4)),
    );

    _offsetAnimate = Tween<double>(begin: -200, end: 0).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.4, 1.0, curve: Curves.easeOut)),
    );

    _opacityAnimate = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.4, 1.0, curve: Curves.easeOut)),
    );

    _countdownOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.8, 1.0, curve: Curves.easeIn)));

    Future.delayed(Duration(milliseconds: 300), () {
      _controller.forward();
    });

    _remaining = _releaseDate.difference(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _remaining = _releaseDate.difference(DateTime.now());

        if (_remaining.isNegative) {
          _timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = _remaining.inDays.toString().padLeft(2, '0');
    final hours = (_remaining.inHours % 24).toString().padLeft(2, '0');
    final mins = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final secs = (_remaining.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
        Color(0xFFD72638),
        Color(0xFF1B3B6F),
      ], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              SizedBox(height: 60),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Opacity(
                  opacity: _titleOpacity.value,
                  child: Transform.scale(
                    scale: _titleScale.value,
                    child: child,
                  ),
                ),
                child: Image.asset(
                  "assets/spider_man_title.png",
                  fit: BoxFit.contain,
                  height: 150,
                ),
              ),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => Opacity(
                    opacity: _opacityAnimate.value,
                    child: Transform.translate(
                      offset: Offset(0, _offsetAnimate.value),
                      child: child,
                    )),
                child: Image.asset(
                  "assets/spider_man.png",
                ),
              ),
              const SizedBox(height: 40),
              AnimatedBuilder(
                  animation: _countdownOpacity,
                  builder: (context, child) => Opacity(
                      opacity: _countdownOpacity.value,
                      child: _remaining.isNegative
                          ? ScaleTransition(
                              scale:
                                  Tween<double>(begin: 0.8, end: 1.0).animate(
                                CurvedAnimation(
                                    parent: _controller,
                                    curve: Curves.elasticOut),
                              ),
                              child: const ReleasedText(),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CountdownBox(value: days, label: "DAY"),
                                CountdownBox(value: hours, label: "HR"),
                                CountdownBox(value: mins, label: "MIN"),
                                CountdownBox(value: secs, label: "SEC"),
                              ],
                            )))
            ],
          ),
        ),
      ),
    );
  }
}
