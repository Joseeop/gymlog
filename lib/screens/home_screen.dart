import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../providers/workout_provider.dart';
import 'session_screen.dart';
import 'history_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<Map<String, dynamic>> _groups = [
    {
      'name': 'PECHO & HOMBROS',
      'label': 'Chest & Shoulders',
      'icon': '💪',
      'color': Color(0xFFFF4E4E),
      'colorDark': Color(0xFF8B0000),
    },
    {
      'name': 'ESPALDA',
      'label': 'Back',
      'icon': '🏋️',
      'color': Color(0xFF4E9BFF),
      'colorDark': Color(0xFF003580),
    },
    {
      'name': 'BRAZOS',
      'label': 'Arms',
      'icon': '💥',
      'color': Color(0xFF39FF14),
      'colorDark': Color(0xFF006600),
    },
    {
      'name': 'PIERNAS',
      'label': 'Legs',
      'icon': '🦵',
      'color': Color(0xFFBB6EFF),
      'colorDark': Color(0xFF4B0082),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: Stack(
        children: [
          // Fondo textura carbono
          const _CarbonBackground(),
          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'OÑAS GYM',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 28,
                              letterSpacing: 6,
                              color: Color(0xFFE8FF47),
                            ),
                          ),
                          Text(
                            'SELECT YOUR SESSION',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.3),
                              fontSize: 10,
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.history, color: Colors.white54),
                        onPressed: () => Navigator.push(
                          context,
                          _slideRoute(const HistoryScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
                // Frase motivacional
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE8FF47).withOpacity(0.2)),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.white.withOpacity(0.03),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '"Everybody wanna be a bodybuilder, but nobody wanna lift no heavy-ass weight."',
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                            height: 1.5,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          '— Ronnie Coleman',
                          style: TextStyle(
                            color: Color(0xFFE8FF47),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Tarjetas
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: _groups.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final group = _groups[index];
                      return _AnimatedGroupCard(
                        name: group['name'] as String,
                        label: group['label'] as String,
                        icon: group['icon'] as String,
                        color: group['color'] as Color,
                        colorDark: group['colorDark'] as Color,
                        index: index,
                        onTap: () {
                          context.read<WorkoutProvider>().loadExercisesForDay(
                            group['name'] as String,
                          );
                          Navigator.push(
                            context,
                            _slideRoute(SessionScreen(
                              dayName: group['name'] as String,
                              dayLabel: group['label'] as String,
                              accentColor: group['color'] as Color,
                            )),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PageRouteBuilder _slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}

// Fondo textura carbono pintado con Canvas
class _CarbonBackground extends StatelessWidget {
  const _CarbonBackground();

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(painter: _CarbonPainter()),
    );
  }
}

class _CarbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.fill;

    final paint2 = Paint()
      ..color = const Color(0xFF202020)
      ..style = PaintingStyle.fill;

    const tileSize = 8.0;
    for (double y = 0; y < size.height; y += tileSize) {
      for (double x = 0; x < size.width; x += tileSize) {
        final isEven = ((x / tileSize).toInt() + (y / tileSize).toInt()) % 2 == 0;
        canvas.drawRect(
          Rect.fromLTWH(x, y, tileSize, tileSize),
          isEven ? paint1 : paint2,
        );
      }
    }

    // Viñeta oscura en los bordes
    final vignette = Paint()
      ..shader = RadialGradient(
        colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
        stops: const [0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), vignette);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AnimatedGroupCard extends StatefulWidget {
  final String name;
  final String label;
  final String icon;
  final Color color;
  final Color colorDark;
  final int index;
  final VoidCallback onTap;

  const _AnimatedGroupCard({
    required this.name,
    required this.label,
    required this.icon,
    required this.color,
    required this.colorDark,
    required this.index,
    required this.onTap,
  });

  @override
  State<_AnimatedGroupCard> createState() => _AnimatedGroupCardState();
}

class _AnimatedGroupCardState extends State<_AnimatedGroupCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    // Entrada escalonada por índice
    Future.delayed(Duration(milliseconds: 80 * widget.index), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            height: 90,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [widget.colorDark.withOpacity(0.8), const Color(0xFF1A1A1A)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: widget.color.withOpacity(0.4), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Franja de color izquierda
                Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: widget.color,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Icono grande
                Text(widget.icon, style: const TextStyle(fontSize: 40)),
                const SizedBox(width: 16),
                // Texto
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name,
                        style: TextStyle(
                          color: widget.color,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.35),
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: widget.color.withOpacity(0.5),
                  size: 16,
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}