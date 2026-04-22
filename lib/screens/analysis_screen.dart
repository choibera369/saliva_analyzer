import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/ph_result.dart';
import '../services/ph_server.dart';
import 'results_screen.dart';

class AnalysisScreen extends StatefulWidget {
  final String patientName;

  const AnalysisScreen({super.key, required this.patientName});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotateController;
  late AnimationController _pulseController;
  late AnimationController _progressController;
  late Animation<double> _pulseAnimation;

  static const int _durationSeconds = 5;
  int _elapsed = 0;
  late Timer _timer;
  StreamSubscription<double>? _phSubscription;

  final List<String> _steps = [
    'Inicializando sensor...',
    'Calibrando electrodo de pH...',
    'Procesando muestra salival...',
    'Analizando concentración de iones H⁺...',
    'Generando resultados...',
  ];

  @override
  void initState() {
    super.initState();

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _durationSeconds),
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_elapsed < _steps.length - 1) _elapsed++;
      });
    });

    _phSubscription = PhServer().phStream.listen(_onPhReceived);
  }

  void _onPhReceived(double ph) {
    _phSubscription?.cancel();
    _timer.cancel();
    if (!mounted) return;
    final result = PhResult(
      value: ph,
      patientName: widget.patientName,
      timestamp: DateTime.now(),
    );
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, _) => ResultsScreen(result: result),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _phSubscription?.cancel();
    _rotateController.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stepIndex = (_elapsed).clamp(0, _steps.length - 1);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              _buildPatientChip(),
              const SizedBox(height: 56),
              _buildAnimatedIndicator(),
              const SizedBox(height: 48),
              _buildProgressBar(),
              const SizedBox(height: 24),
              _buildStepText(_steps[stepIndex]),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPatientChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.person, color: Color(0xFF00BCD4), size: 16),
          const SizedBox(width: 8),
          Text(
            widget.patientName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedIndicator() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer rotating ring
        AnimatedBuilder(
          animation: _rotateController,
          builder: (_, _) {
            return Transform.rotate(
              angle: _rotateController.value * 2 * math.pi,
              child: CustomPaint(
                size: const Size(180, 180),
                painter: ArcPainter(
                  color: const Color(0xFF00BCD4).withValues(alpha: 0.3),
                  strokeWidth: 2,
                ),
              ),
            );
          },
        ),
        // Counter-rotating ring
        AnimatedBuilder(
          animation: _rotateController,
          builder: (_, _) {
            return Transform.rotate(
              angle: -_rotateController.value * 2 * math.pi * 0.7,
              child: CustomPaint(
                size: const Size(150, 150),
                painter: ArcPainter(
                  color: const Color(0xFF4DD0E1).withValues(alpha: 0.2),
                  strokeWidth: 1.5,
                  dashCount: 8,
                ),
              ),
            );
          },
        ),
        // Progress circle
        SizedBox(
          width: 130,
          height: 130,
          child: AnimatedBuilder(
            animation: _progressController,
            builder: (_, _) {
              return CircularProgressIndicator(
                value: _progressController.value,
                strokeWidth: 4,
                backgroundColor: const Color(0xFF1E2A30),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color.lerp(
                    const Color(0xFF00BCD4),
                    const Color(0xFF66BB6A),
                    _progressController.value,
                  )!,
                ),
                strokeCap: StrokeCap.round,
              );
            },
          ),
        ),
        // Center pulse
        ScaleTransition(
          scale: _pulseAnimation,
          child: Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF00BCD4).withValues(alpha: 0.08),
              border: Border.all(
                color: const Color(0xFF00BCD4).withValues(alpha: 0.4),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.biotech,
              color: Color(0xFF00BCD4),
              size: 38,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressBar() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Analizando muestra',
              style: TextStyle(
                color: Color(0xFF8B949E),
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
            const Text(
              'Esperando ESP32...',
              style: TextStyle(
                color: Color(0xFF00BCD4),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: AnimatedBuilder(
            animation: _progressController,
            builder: (_, _) {
              return LinearProgressIndicator(
                value: _progressController.value,
                minHeight: 6,
                backgroundColor: const Color(0xFF1E2A30),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color.lerp(
                    const Color(0xFF00BCD4),
                    const Color(0xFF66BB6A),
                    _progressController.value,
                  )!,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStepText(String step) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: Text(
        step,
        key: ValueKey(step),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF8B949E),
          fontSize: 13,
          height: 1.4,
        ),
      ),
    );
  }
}

class ArcPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final int dashCount;

  ArcPainter({
    required this.color,
    required this.strokeWidth,
    this.dashCount = 12,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final dashAngle = (2 * math.pi) / (dashCount * 2);

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * dashAngle * 2;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        dashAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
