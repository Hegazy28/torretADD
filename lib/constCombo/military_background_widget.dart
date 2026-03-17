import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Military-themed animated background widget
/// Optimized for desktop performance with GPU-accelerated animations
class MilitaryBackgroundWidget extends StatefulWidget {
  const MilitaryBackgroundWidget({Key? key}) : super(key: key);

  @override
  State<MilitaryBackgroundWidget> createState() =>
      _MilitaryBackgroundWidgetState();
}

class _MilitaryBackgroundWidgetState extends State<MilitaryBackgroundWidget>
    with TickerProviderStateMixin {
  late AnimationController _scanController;
  late AnimationController _particleController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    // Scan line animation - slower, more tactical
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // Particle drift animation
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // Pulse animation for grid
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanController.dispose();
    _particleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _scanController,
          _particleController,
          _pulseController,
        ]),
        builder: (context, child) {
          return CustomPaint(
            painter: MilitaryBackgroundPainter(
              scanProgress: _scanController.value,
              particleProgress: _particleController.value,
              pulseProgress: _pulseController.value,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class MilitaryBackgroundPainter extends CustomPainter {
  final double scanProgress;
  final double particleProgress;
  final double pulseProgress;

  // Military color palette
  static const Color darkBase = Color(0xFF0A0E0D);
  static const Color darkSecondary = Color(0xFF0D1410);
  static const Color militaryGreen = Color(0xFF00FF41);
  static const Color militaryGreenDark = Color(0xFF00AA2B);
  static const Color accentGreen = Color(0xFF39FF14);

  MilitaryBackgroundPainter({
    required this.scanProgress,
    required this.particleProgress,
    required this.pulseProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Base gradient background
    _drawGradientBackground(canvas, size);

    // Grid system
    _drawTacticalGrid(canvas, size);

    // Corner brackets (HUD style)
    _drawCornerBrackets(canvas, size);

    // Floating particles
    _drawParticles(canvas, size);

    // Scanning line effect
    _drawScanLine(canvas, size);

    // Radial pulse from center
    _drawRadialPulse(canvas, size);

    // Noise overlay for texture
    _drawNoiseTexture(canvas, size);
  }

  void _drawGradientBackground(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        darkBase,
        darkSecondary,
        darkBase,
      ],
      stops: const [0.0, 0.5, 1.0],
    );

    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);
  }

  void _drawTacticalGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = militaryGreen.withOpacity(0.08 + pulseProgress * 0.04)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    const gridSpacing = 50.0;

    // Vertical lines
    for (double x = 0; x < size.width; x += gridSpacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += gridSpacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Accent lines (brighter, less frequent)
    final accentPaint = Paint()
      ..color = militaryGreen.withOpacity(0.15 + pulseProgress * 0.05)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (double x = 0; x < size.width; x += gridSpacing * 5) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        accentPaint,
      );
    }

    for (double y = 0; y < size.height; y += gridSpacing * 5) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        accentPaint,
      );
    }
  }

  void _drawCornerBrackets(Canvas canvas, Size size) {
    final bracketPaint = Paint()
      ..color = accentGreen.withOpacity(0.6)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    const bracketLength = 40.0;
    const bracketOffset = 20.0;

    // Top-left
    canvas.drawLine(
      const Offset(bracketOffset, bracketOffset),
      const Offset(bracketOffset + bracketLength, bracketOffset),
      bracketPaint,
    );
    canvas.drawLine(
      const Offset(bracketOffset, bracketOffset),
      const Offset(bracketOffset, bracketOffset + bracketLength),
      bracketPaint,
    );

    // Top-right
    canvas.drawLine(
      Offset(size.width - bracketOffset, bracketOffset),
      Offset(size.width - bracketOffset - bracketLength, bracketOffset),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(size.width - bracketOffset, bracketOffset),
      Offset(size.width - bracketOffset, bracketOffset + bracketLength),
      bracketPaint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(bracketOffset, size.height - bracketOffset),
      Offset(bracketOffset + bracketLength, size.height - bracketOffset),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(bracketOffset, size.height - bracketOffset),
      Offset(bracketOffset, size.height - bracketOffset - bracketLength),
      bracketPaint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(size.width - bracketOffset, size.height - bracketOffset),
      Offset(size.width - bracketOffset - bracketLength,
          size.height - bracketOffset),
      bracketPaint,
    );
    canvas.drawLine(
      Offset(size.width - bracketOffset, size.height - bracketOffset),
      Offset(size.width - bracketOffset,
          size.height - bracketOffset - bracketLength),
      bracketPaint,
    );
  }

  void _drawParticles(Canvas canvas, Size size) {
    final particlePaint = Paint()..style = PaintingStyle.fill;

    final random = math.Random(42); // Seeded for consistency
    const particleCount = 50;

    for (int i = 0; i < particleCount; i++) {
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final speed = 0.2 + random.nextDouble() * 0.3;

      // Drift effect
      final x = (baseX + particleProgress * size.width * speed) % size.width;
      final y = baseY;

      final particleSize = 1.0 + random.nextDouble() * 2.0;
      final opacity = 0.1 + random.nextDouble() * 0.3;

      particlePaint.color = militaryGreen.withOpacity(opacity);

      canvas.drawCircle(
        Offset(x, y),
        particleSize,
        particlePaint,
      );
    }
  }

  void _drawScanLine(Canvas canvas, Size size) {
    final scanY = size.height * scanProgress;

    // Main scan line
    final scanPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          militaryGreen.withOpacity(0.0),
          accentGreen.withOpacity(0.4),
          militaryGreen.withOpacity(0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, scanY - 30, size.width, 60));

    canvas.drawRect(
      Rect.fromLTWH(0, scanY - 30, size.width, 60),
      scanPaint,
    );

    // Sharp line at center
    final sharpLinePaint = Paint()
      ..color = accentGreen.withOpacity(0.8)
      ..strokeWidth = 1.5;

    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      sharpLinePaint,
    );
  }

  void _drawRadialPulse(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius =
        math.sqrt(size.width * size.width + size.height * size.height) / 2;
    final currentRadius = maxRadius * pulseProgress;

    final pulsePaint = Paint()
      ..color = militaryGreenDark.withOpacity(0.15 * (1 - pulseProgress))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, currentRadius, pulsePaint);

    // Secondary pulse
    final secondRadius = maxRadius * ((pulseProgress + 0.5) % 1.0);
    final secondPaint = Paint()
      ..color =
          militaryGreen.withOpacity(0.1 * (1 - ((pulseProgress + 0.5) % 1.0)))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas.drawCircle(center, secondRadius, secondPaint);
  }

  void _drawNoiseTexture(Canvas canvas, Size size) {
    final noisePaint = Paint()
      ..color = militaryGreen.withOpacity(0.02)
      ..style = PaintingStyle.fill;

    final random = math.Random(123);
    const noisePoints = 200;

    for (int i = 0; i < noisePoints; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5;

      canvas.drawCircle(Offset(x, y), radius, noisePaint);
    }
  }

  @override
  bool shouldRepaint(MilitaryBackgroundPainter oldDelegate) {
    return oldDelegate.scanProgress != scanProgress ||
        oldDelegate.particleProgress != particleProgress ||
        oldDelegate.pulseProgress != pulseProgress;
  }
}
