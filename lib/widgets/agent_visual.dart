import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/assistant_controller.dart';
import 'dart:math' as math;

class AgentVisual extends StatefulWidget {
  const AgentVisual({super.key});

  @override
  State<AgentVisual> createState() => _AgentVisualState();
}

class _AgentVisualState extends State<AgentVisual> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10), // Base duration for smooth rotation
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.select((AssistantController c) => c.state);
    final color = _getCyberColor(state);

    // Dynamic animation parameters based on state
    double rotationSpeed = 1.0;
    double pulseIntensity = 1.0;
    double jitterScale = 0.0;

    switch (state) {
      case AssistantState.speaking:
        rotationSpeed = 3.0; // Calmer rotation for speech
        pulseIntensity = 1.2; // Subtler pulse
        jitterScale = 0.0; // No jitter for a more composed look
        break;
      case AssistantState.listening:
        rotationSpeed = 3.0;
        pulseIntensity = 2.0;
        jitterScale = 1.5;
        break;
      case AssistantState.processing:
        rotationSpeed = 8.0;
        pulseIntensity = 1.5;
        break;
      case AssistantState.error:
        rotationSpeed = 0.5;
        pulseIntensity = 0.5;
        jitterScale = 4.0;
        break;
      case AssistantState.idle:
      default:
        rotationSpeed = 1.0;
        pulseIntensity = 1.0;
        jitterScale = 0.0;
    }

    return GestureDetector(
      onTap: () {
        if (state == AssistantState.speaking) {
          context.read<AssistantController>().stopSpeaking();
        }
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          final pulse = (math.sin(t * 2 * math.pi * 5 * pulseIntensity) + 1) / 2;
          
          // Intensity jitter effect (vibration)
          double offsetX = 0;
          double offsetY = 0;
          if (jitterScale > 0) {
            offsetX = (_random.nextDouble() - 0.5) * jitterScale;
            offsetY = (_random.nextDouble() - 0.5) * jitterScale;
          }

          return Transform.translate(
            offset: Offset(offsetX, offsetY),
            child: SizedBox(
              height: 280,
              width: 280,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Cyberpunk Outer Glow
                  _buildGlow(color, pulse, pulseIntensity),
                  
                  // Concentric Technical Rings (Jarvis/HUD style)
                  _buildRing(
                    size: 260,
                    angle: t * 2 * math.pi * rotationSpeed,
                    color: color.withOpacity(0.15),
                    strokeWidth: 1.5,
                    dashes: [10, 25],
                  ),
                  _buildRing(
                    size: 230,
                    angle: -t * 2 * math.pi * rotationSpeed * 0.7,
                    color: color.withOpacity(0.3),
                    strokeWidth: 3,
                    dashes: [40, 15],
                  ),
                  _buildRing(
                    size: 195,
                    angle: t * 2 * math.pi * rotationSpeed * 1.8,
                    color: color.withOpacity(0.5),
                    strokeWidth: 2,
                    dashes: [5, 8],
                  ),
                  _buildRing(
                    size: 170,
                    angle: -t * 2 * math.pi * rotationSpeed * 3.0,
                    color: color.withOpacity(0.7),
                    strokeWidth: 4,
                    dashes: [2, 12],
                  ),
                  
                  // Central Power Core
                  _buildCore(color, pulse, state, pulseIntensity),

                  // Center visual indicator (Sound waves or Icons)
                  _buildCenterContent(state, color, pulse, pulseIntensity, t),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGlow(Color color, double pulse, double intensity) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.25 * intensity),
            blurRadius: 40 + (25 * pulse),
            spreadRadius: 5 + (15 * pulse),
          ),
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 100,
            spreadRadius: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildRing({
    required double size,
    required double angle,
    required Color color,
    required double strokeWidth,
    required List<double> dashes,
  }) {
    return Transform.rotate(
      angle: angle,
      child: CustomPaint(
        size: Size(size, size),
        painter: TechnicalRingPainter(
          color: color,
          strokeWidth: strokeWidth,
          dashes: dashes,
        ),
      ),
    );
  }

  Widget _buildCore(Color color, double pulse, AssistantState state, double intensity) {
    double scale = 1.0 + (0.15 * pulse * (state == AssistantState.speaking ? 1.2 : 1.0));
    
    return Transform.scale(
      scale: scale,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withOpacity(0.9),
              color.withOpacity(0.4),
              color.withOpacity(0.1),
              Colors.transparent,
            ],
            stops: const [0.0, 0.5, 0.8, 1.0],
          ),
          border: Border.all(
            color: color.withOpacity(0.8),
            width: 2,
          ),
        ),
      ),
    );
  }

  Widget _buildCenterContent(AssistantState state, Color color, double pulse, double intensity, double t) {
    switch (state) {
      case AssistantState.speaking:
        // Harmonious sine-wave bars for a calmer speech visual
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(7, (i) {
            // Calculate a smooth height based on time and index
            final waveValue = (math.sin(t * 2 * math.pi * 4 + (i * 0.8)) + 1) / 2;
            final waveHeight = 15 + (35 * waveValue * intensity);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 5,
              height: waveHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(color: color, blurRadius: 10, spreadRadius: 1),
                ],
              ),
            );
          }),
        );
      case AssistantState.listening:
        return Icon(
          Icons.mic_rounded, 
          size: 60, 
          color: Colors.white.withOpacity(0.8 + (0.2 * pulse))
        );
      case AssistantState.processing:
        return SizedBox(
          width: 55,
          height: 55,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 4,
            backgroundColor: color.withOpacity(0.2),
          ),
        );
      case AssistantState.error:
        return const Icon(Icons.bolt_rounded, size: 70, color: Colors.white);
      case AssistantState.idle:
      default:
        return Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: color, blurRadius: 20, spreadRadius: 2),
            ],
          ),
        );
    }
  }

  Color _getCyberColor(AssistantState state) {
    switch (state) {
      case AssistantState.listening:
        return const Color(0xFFFF0055); // Neon Pink
      case AssistantState.processing:
        return const Color(0xFF00F0FF); // Cyber Cyan
      case AssistantState.speaking:
        return const Color(0xFF00FF41); // Matrix Green (Code/Speaking)
      case AssistantState.error:
        return const Color(0xFFFFCC00); // Alert Yellow
      case AssistantState.idle:
      default:
        return const Color(0xFF00F0FF).withOpacity(0.8);
    }
  }
}

class TechnicalRingPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final List<double> dashes;

  TechnicalRingPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final radius = size.width / 2;
    
    double startAngle = 0;
    while (startAngle < 2 * math.pi) {
      final dashAngle = dashes[0] / radius;
      final spaceAngle = dashes[1] / radius;
      
      canvas.drawArc(rect, startAngle, dashAngle, false, paint);
      startAngle += dashAngle + spaceAngle;
    }
  }

  @override
  bool shouldRepaint(TechnicalRingPainter oldDelegate) => 
    oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
