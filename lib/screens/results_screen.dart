import 'package:flutter/material.dart';
import '../models/ph_result.dart';
import 'home_screen.dart';

class ResultsScreen extends StatefulWidget {
  final PhResult result;

  const ResultsScreen({super.key, required this.result});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with TickerProviderStateMixin {
  late AnimationController _entryController;
  late AnimationController _phController;
  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;
  late Animation<double> _phScale;
  late Animation<double> _phValue;

  @override
  void initState() {
    super.initState();

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _phController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeIn = CurvedAnimation(parent: _entryController, curve: Curves.easeOut);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entryController, curve: Curves.easeOut));

    _phScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _phController, curve: Curves.elasticOut),
    );

    _phValue = Tween<double>(begin: 0, end: widget.result.value).animate(
      CurvedAnimation(
        parent: _phController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
      ),
    );

    _entryController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _phController.forward();
    });
  }

  @override
  void dispose() {
    _entryController.dispose();
    _phController.dispose();
    super.dispose();
  }

  void _newAnalysis() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: SlideTransition(
            position: _slideUp,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),
                  _buildTopBar(),
                  const SizedBox(height: 32),
                  _buildPhDisplay(),
                  const SizedBox(height: 28),
                  _buildStatusBar(),
                  const SizedBox(height: 28),
                  _buildStatusBadge(),
                  const SizedBox(height: 20),
                  _buildInterpretation(),
                  const SizedBox(height: 20),
                  _buildPhScale(),
                  const SizedBox(height: 32),
                  _buildNewAnalysisButton(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF30363D)),
          ),
          child: const Icon(Icons.biotech, color: Color(0xFF00BCD4), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Resultado del Análisis',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                widget.result.patientName,
                style: const TextStyle(
                  color: Color(0xFF8B949E),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF66BB6A).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF66BB6A).withValues(alpha: 0.3)),
          ),
          child: const Row(
            children: [
              Icon(Icons.check_circle, color: Color(0xFF66BB6A), size: 12),
              SizedBox(width: 4),
              Text(
                'Completado',
                style: TextStyle(
                  color: Color(0xFF66BB6A),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPhDisplay() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.result.statusColor.withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.result.statusColor.withValues(alpha: 0.08),
            blurRadius: 24,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'NIVEL DE pH SALIVAL',
            style: TextStyle(
              fontSize: 11,
              color: const Color(0xFF8B949E),
              letterSpacing: 2.0,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          ScaleTransition(
            scale: _phScale,
            child: AnimatedBuilder(
              animation: _phValue,
              builder: (_, _) {
                return Text(
                  _phValue.value.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 96,
                    fontWeight: FontWeight.w800,
                    color: widget.result.statusColor,
                    height: 1.0,
                    letterSpacing: -2,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'pH (potencial de hidrógeno)',
            style: TextStyle(
              fontSize: 12,
              color: const Color(0xFF8B949E),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBar() {
    // pH scale: 5.5 to 8.5 range displayed
    const minPh = 5.5;
    const maxPh = 8.5;
    final normalizedPosition =
        ((widget.result.value - minPh) / (maxPh - minPh)).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ESCALA DE pH',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF8B949E),
            letterSpacing: 1.8,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Gradient bar
            Container(
              height: 14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFEF5350), // acidic - red
                    Color(0xFFFFB300), // slightly acidic - amber
                    Color(0xFF66BB6A), // normal - green
                    Color(0xFF42A5F5), // alkaline - blue
                  ],
                  stops: [0.0, 0.35, 0.65, 1.0],
                ),
              ),
            ),
            // Indicator line
            AnimatedBuilder(
              animation: _phController,
              builder: (_, _) {
                final animatedPos = normalizedPosition * _phController.value;
                return Positioned(
                  left: (animatedPos *
                          (MediaQuery.of(context).size.width - 48 - 4))
                      .clamp(0.0, double.infinity),
                  top: -5,
                  child: Container(
                    width: 4,
                    height: 24,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('5.5', style: TextStyle(color: Color(0xFF8B949E), fontSize: 11)),
            Text('6.5', style: TextStyle(color: Color(0xFF8B949E), fontSize: 11)),
            Text('7.4', style: TextStyle(color: Color(0xFF8B949E), fontSize: 11)),
            Text('8.5', style: TextStyle(color: Color(0xFF8B949E), fontSize: 11)),
          ],
        ),
        const SizedBox(height: 2),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ácido',
              style: TextStyle(color: Color(0xFFEF5350), fontSize: 10, fontWeight: FontWeight.w500),
            ),
            Text(
              'Normal',
              style: TextStyle(color: Color(0xFF66BB6A), fontSize: 10, fontWeight: FontWeight.w500),
            ),
            Text(
              'Alcalino',
              style: TextStyle(color: Color(0xFF42A5F5), fontSize: 10, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: widget.result.statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: widget.result.statusColor.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _categoryIcon(),
            color: widget.result.statusColor,
            size: 22,
          ),
          const SizedBox(width: 12),
          Text(
            widget.result.statusLabel,
            style: TextStyle(
              color: widget.result.statusColor,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  IconData _categoryIcon() {
    switch (widget.result.category) {
      case PhCategory.acidic:
        return Icons.warning_amber_rounded;
      case PhCategory.normal:
        return Icons.check_circle_outline_rounded;
      case PhCategory.alkaline:
        return Icons.info_outline_rounded;
    }
  }

  Widget _buildInterpretation() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.medical_information_outlined,
                  color: Color(0xFF00BCD4), size: 16),
              SizedBox(width: 8),
              Text(
                'INTERPRETACIÓN CLÍNICA',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF8B949E),
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.result.interpretation,
            style: const TextStyle(
              color: Color(0xFFCFD8DC),
              fontSize: 14,
              height: 1.65,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhScale() {
    final ranges = [
      _PhRangeInfo('< 6.5', 'Acidez elevada', const Color(0xFFEF5350)),
      _PhRangeInfo('6.5 – 7.4', 'Rango normal', const Color(0xFF66BB6A)),
      _PhRangeInfo('> 7.4', 'Alcalinidad elevada', const Color(0xFF42A5F5)),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF30363D)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RANGOS DE REFERENCIA',
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF8B949E),
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          ...ranges.map((r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: r.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 72,
                      child: Text(
                        r.range,
                        style: const TextStyle(
                          color: Color(0xFFB0BEC5),
                          fontSize: 13,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    Text(
                      r.label,
                      style: TextStyle(
                        color: r.color,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildNewAnalysisButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _newAnalysis,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF161B22),
          foregroundColor: const Color(0xFF00BCD4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFF00BCD4), width: 1.5),
          ),
          elevation: 0,
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.refresh_rounded, size: 22),
            SizedBox(width: 10),
            Text(
              'Nuevo Análisis',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhRangeInfo {
  final String range;
  final String label;
  final Color color;
  const _PhRangeInfo(this.range, this.label, this.color);
}
