import 'package:flutter/material.dart';

class TextWave extends StatefulWidget {
  final String text;
  final double fontSize;
  final Color color;
  final Duration speed;
  final bool pulse;

  const TextWave({
    super.key,
    required this.text,
    this.fontSize = 30,
    this.color = Colors.blue,
    this.speed = const Duration(milliseconds: 500),
    this.pulse = true,
  });

  @override
  State<TextWave> createState() => _TextWaveState();
}

class _TextWaveState extends State<TextWave> {
  bool _isVisible = true;
  late final Duration _blinkDuration;

  @override
  void initState() {
    super.initState();
    _blinkDuration = widget.speed;
    if (widget.pulse) {
      _startBlinking();
    }
  }

  void _startBlinking() {
    Future.delayed(_blinkDuration, () {
      if (mounted) {
        setState(() {
          _isVisible = !_isVisible;
        });
        _startBlinking();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: widget.pulse ? (_isVisible ? 1.0 : 0.0) : 1.0,
      duration: const Duration(milliseconds: 100),
      child: Text(
        widget.text,
        style: TextStyle(
          fontSize: widget.fontSize,
          fontWeight: FontWeight.bold,
          color: widget.color,
          shadows: [
            Shadow(
              color: widget.color.withOpacity(0.8),
              blurRadius: 20,
            ),
            Shadow(
              color: widget.color.withOpacity(0.5),
              blurRadius: 40,
            ),
          ],
        ),
      ),
    );
  }
}
