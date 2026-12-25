import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Card hero bergaya ilustrasi hangat DapurKos.
/// Semua elemen dekorasi bergerak halus dengan irama terpisah,
/// sedangkan teks di dalam [child] tetap diam.
class AnimatedHeroCard extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final bool isDark;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final bool showCornerBadge;

  const AnimatedHeroCard({
    super.key,
    required this.child,
    required this.baseColor,
    this.isDark = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding = EdgeInsets.zero,
    this.margin,
    this.showCornerBadge = true,
  });

  @override
  State<AnimatedHeroCard> createState() => _AnimatedHeroCardState();
}

class _AnimatedHeroCardState extends State<AnimatedHeroCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.isDark
        ? const Color(0xFF5F4131)
        : Colors.white.withValues(alpha: 0.88);

    return Container(
      margin: widget.margin,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: widget.baseColor,
              borderRadius: widget.borderRadius,
              border: Border.all(color: borderColor, width: 1.7),
              boxShadow: [
                BoxShadow(
                  color: (widget.isDark
                          ? Colors.black
                          : const Color(0xFF964F2A))
                      .withValues(alpha: widget.isDark ? 0.30 : 0.11),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: widget.borderRadius,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _HeroBackdropPainter(
                            animation: _controller,
                            isDark: widget.isDark,
                            baseColor: widget.baseColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: widget.padding,
                    child: widget.child,
                  ),
                ],
              ),
            ),
          ),

          // Bubble bulat bintang emas di sudut kanan atas (di luar ClipRRect)
          if (widget.showCornerBadge)
            Positioned(
              top: -8,
              right: -5,
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: CustomPaint(
                      painter: _CornerSparkleBadgePainter(
                        animation: _controller,
                        isDark: widget.isDark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroBackdropPainter extends CustomPainter {
  final Animation<double> animation;
  final bool isDark;
  final Color baseColor;

  _HeroBackdropPainter({
    required this.animation,
    required this.isDark,
    required this.baseColor,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final omega = t * 2 * math.pi;
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // 1. Gradasi lembut krem-peach hangat
    final gradient = isDark
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              baseColor,
              const Color(0xFF332119),
              const Color(0xFF261812),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFF5EA),
              Color(0xFFFEE5CE),
              Color(0xFFFAD7B8),
            ],
          );
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));

    // 2. Bokeh oval halus bergerak paralaks
    final spotColor = isDark
        ? const Color(0xFF704A35).withValues(alpha: 0.25)
        : const Color(0xFFF4C598).withValues(alpha: 0.34);
    final spotPaint = Paint()..color = spotColor;
    const spots = <(double x, double y, double rx, double ry, double angle, double phase)>[
      (0.11, 0.22, 18, 8.5, -0.35, 0.0),
      (0.32, 0.10, 15, 7, 0.22, 1.2),
      (0.50, 0.15, 13, 6, -0.45, 2.3),
      (0.41, 0.37, 17, 8, 0.28, 3.1),
      (0.54, 0.56, 15, 7, -0.24, 4.0),
      (0.24, 0.72, 14, 6.5, 0.34, 5.1),
      (0.68, 0.11, 11, 5.5, -0.18, 1.9),
      (0.84, 0.78, 16, 7.5, -0.28, 3.8),
    ];
    for (final s in spots) {
      final dx = math.sin(omega + s.$6) * 5.0;
      final dy = math.cos(omega + s.$6 * 1.3) * 3.8;
      canvas.save();
      canvas.translate(w * s.$1 + dx, h * s.$2 + dy);
      canvas.rotate(s.$5);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: s.$3 * 2, height: s.$4 * 2),
        spotPaint,
      );
      canvas.restore();
    }

    // 3. Kilau cahaya lembut melintas perlahan
    if (t < 0.34) {
      final p = Curves.easeInOut.transform(t / 0.34);
      final sx = -w * 0.35 + p * w * 1.75;
      canvas.save();
      canvas.translate(sx, h / 2);
      canvas.rotate(0.28);
      final sheenRect = Rect.fromCenter(
        center: Offset.zero,
        width: 78,
        height: h * 1.75,
      );
      canvas.drawRect(
        sheenRect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.white.withValues(alpha: 0.0),
              Colors.white.withValues(alpha: isDark ? 0.05 : 0.22),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(sheenRect),
      );
      canvas.restore();
    }

    // 4. Ombak emas lembut di sudut kiri bawah & kanan bawah (mengalun berlawanan)
    final wave1 = math.sin(omega) * 6.5;
    final wave2 = math.cos(omega + 0.9) * 5.0;

    final leftWaveBack = Path()
      ..moveTo(0, h * 0.57 + wave1 * 0.45)
      ..cubicTo(
        w * 0.09,
        h * 0.60 + wave1,
        w * 0.14,
        h * 0.83 + wave2,
        w * 0.35,
        h,
      )
      ..lineTo(0, h)
      ..close();

    final leftWaveFront = Path()
      ..moveTo(0, h * 0.67 - wave1 * 0.35)
      ..cubicTo(
        w * 0.08,
        h * 0.72 + wave2 * 0.6,
        w * 0.15,
        h * 0.88 - wave1 * 0.4,
        w * 0.27,
        h,
      )
      ..lineTo(0, h)
      ..close();

    final rightWaveBack = Path()
      ..moveTo(w, h * 0.48 - wave1 * 0.45)
      ..cubicTo(
        w * 0.89,
        h * 0.56 + wave2,
        w * 0.85,
        h * 0.80 - wave1,
        w * 0.59,
        h,
      )
      ..lineTo(w, h)
      ..close();

    final rightWaveFront = Path()
      ..moveTo(w, h * 0.61 + wave2 * 0.45)
      ..cubicTo(
        w * 0.90,
        h * 0.69 - wave1 * 0.55,
        w * 0.82,
        h * 0.86 + wave2 * 0.5,
        w * 0.67,
        h,
      )
      ..lineTo(w, h)
      ..close();

    final backPaint = Paint()
      ..color = isDark
          ? const Color(0xFF834C2B).withValues(alpha: 0.46)
          : const Color(0xFFF7BC72).withValues(alpha: 0.78);
    final frontPaint = Paint()
      ..color = isDark
          ? const Color(0xFF9E5D34).withValues(alpha: 0.36)
          : const Color(0xFFEF9E49).withValues(alpha: 0.58);

    canvas.drawPath(leftWaveBack, backPaint);
    canvas.drawPath(rightWaveBack, backPaint);
    canvas.drawPath(leftWaveFront, frontPaint);
    canvas.drawPath(rightWaveFront, frontPaint);

    // 5. Highlight tepi atas bergaya glossy
    canvas.drawLine(
      Offset(w * 0.08, 1.4),
      Offset(w * 0.92, 1.4),
      Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.12 : 0.72)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroBackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.baseColor != baseColor;
}

class _CornerSparkleBadgePainter extends CustomPainter {
  final Animation<double> animation;
  final bool isDark;

  _CornerSparkleBadgePainter({
    required this.animation,
    required this.isDark,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final omega = t * 2 * math.pi;
    final bob = math.sin(omega * 2) * 1.8;
    final pulse = 1.0 + math.sin(omega * 2) * 0.055;
    final starSpin = math.sin(omega) * 0.22;
    final starPop = 0.86 + 0.20 * math.sin(omega * 2 + 0.5);

    canvas.save();
    canvas.scale(size.width / 46.0, size.height / 46.0);
    canvas.translate(23, 23 + bob);
    canvas.scale(pulse);
    canvas.translate(-23, -23);

    final bubble = Path()
      ..addOval(Rect.fromCircle(center: const Offset(23, 22), radius: 18.0))
      ..moveTo(9.5, 30.5)
      ..lineTo(12.2, 38.0)
      ..lineTo(19.5, 34.0)
      ..close();

    canvas.drawPath(
      bubble.shift(const Offset(0, 2.4)),
      Paint()
        ..color = const Color(0xFF944E2B).withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );
    canvas.drawPath(
      bubble,
      Paint()..color = isDark ? const Color(0xFF4B3327) : Colors.white,
    );
    canvas.drawCircle(
      const Offset(23, 22),
      17.4,
      Paint()
        ..color = (isDark ? const Color(0xFF6B4834) : const Color(0xFFF3E2D2))
            .withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    canvas.save();
    canvas.translate(23, 22);
    canvas.rotate(starSpin);
    canvas.scale(starPop);
    _drawFourPointStar(
      canvas,
      Offset.zero,
      10.6,
      const Color(0xFFFFC12D),
      const Color(0xFFDF8914),
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CornerSparkleBadgePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Tudung saji metalik berdiri sendiri untuk diletakkan di dalam Row bawah
/// agar tidak pernah tertutup tombol "Cari Resep Sekarang".
/// Dilengkapi animasi tutup terangkat (*peek-a-boo*), uap aroma, dan kilau metalik.
class AnimatedCloche extends StatefulWidget {
  final double width;
  final double height;
  final bool isDark;

  const AnimatedCloche({
    super.key,
    this.width = 56,
    this.height = 46,
    this.isDark = false,
  });

  @override
  State<AnimatedCloche> createState() => _AnimatedClocheState();
}

class _AnimatedClocheState extends State<AnimatedCloche>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: CustomPaint(
          painter: _ClochePainter(
            animation: _controller,
            isDark: widget.isDark,
          ),
        ),
      ),
    );
  }
}

class _ClochePainter extends CustomPainter {
  final Animation<double> animation;
  final bool isDark;

  _ClochePainter({
    required this.animation,
    required this.isDark,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;

    // Fase tutup terangkat halus (peek-a-boo) di 0.10..0.52 siklus, sisanya duduk manis
    double lift = 0.0;
    double tilt = 0.0;
    double steamBoost = 0.0;
    if (t >= 0.10 && t <= 0.52) {
      final p = (t - 0.10) / 0.42;
      final bell = math.sin(p * math.pi);
      final eased = Curves.easeInOutCubic.transform(bell);
      lift = eased * 5.8;
      tilt = math.sin(p * math.pi * 2) * 0.065 * bell;
      steamBoost = bell;
    }

    canvas.save();
    canvas.scale(size.width / 62.0, size.height / 50.0);

    // Bayangan alas piring
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(31, 44.5), width: 49, height: 6.8),
      Paint()..color = const Color(0xFF5A3120).withValues(alpha: 0.22),
    );

    // Celah cahaya hangat & uap tipis saat tutup sedikit terangkat
    if (steamBoost > 0.06) {
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(31, 37.2),
          width: 34,
          height: 4.5,
        ),
        Paint()
          ..color = const Color(0xFFFFD88A).withValues(alpha: steamBoost * 0.65)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      );
      for (int i = 0; i < 2; i++) {
        final sp = ((t - 0.08) * 2.2 + i * 0.35).clamp(0.0, 1.0);
        final alpha = math.sin(sp * math.pi) * steamBoost * (isDark ? 0.55 : 0.85);
        final sx = 23.0 + i * 16.0;
        final sy = 31.0 - sp * 18.0;
        final wisp = Path()
          ..moveTo(sx, sy + 7)
          ..cubicTo(sx - 3.5, sy + 4, sx + 3.5, sy + 1, sx - 1.0, sy - 3);
        canvas.drawPath(
          wisp,
          Paint()
            ..color = Colors.white.withValues(alpha: alpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.7
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    final outline = Paint()
      ..color = isDark ? const Color(0xFF5A5352) : const Color(0xFF685F5D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.55
      ..strokeJoin = StrokeJoin.round;

    // Piring alas bawah (tetap di tempat)
    final plateRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(5.5, 36.8, 51.0, 5.2),
      const Radius.circular(3.0),
    );
    canvas.drawRRect(
      plateRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE5E2E0), Color(0xFF938C8A)],
        ).createShader(plateRect.outerRect),
    );
    canvas.drawRRect(plateRect, outline);

    // Kubah tudung saji (terangkat & sedikit miring!)
    canvas.save();
    canvas.translate(31, 36.8 - lift);
    canvas.rotate(tilt);
    canvas.translate(-31, -36.8);

    // Leher & knop bulat puncak
    canvas.drawRect(
      const Rect.fromLTWH(28.6, 14.0, 4.8, 4.2),
      Paint()..color = const Color(0xFF9E9795),
    );
    canvas.drawCircle(
      const Offset(31, 11.8),
      4.2,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [Color(0xFFF7F4F2), Color(0xFFB7B0AE), Color(0xFF8C8482)],
        ).createShader(Rect.fromCircle(center: const Offset(31, 11.8), radius: 4.5)),
    );
    canvas.drawCircle(const Offset(31, 11.8), 4.2, outline);

    // Kubah metalik
    final dome = Path()
      ..moveTo(10.0, 36.8)
      ..cubicTo(10.0, 21.8, 19.5, 16.5, 31.0, 16.5)
      ..cubicTo(42.5, 16.5, 52.0, 21.8, 52.0, 36.8)
      ..close();

    canvas.drawPath(
      dome,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEFECED), Color(0xFFC0BAB8), Color(0xFF8E8785)],
        ).createShader(const Rect.fromLTWH(10, 16, 42, 21)),
    );

    canvas.save();
    canvas.clipPath(dome);
    // Sapuan kilau metalik diagonal
    final glintX = 4.0 + ((t * 1.4) % 1.0) * 58.0;
    canvas.drawLine(
      Offset(glintX - 10, 40),
      Offset(glintX + 4, 14),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.36)
        ..strokeWidth = 6.5,
    );
    // Pantulan lengkung putih di kiri kubah
    canvas.drawArc(
      const Rect.fromLTWH(14.0, 20.5, 24, 24),
      math.pi * 1.08,
      math.pi * 0.42,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
    canvas.drawPath(dome, outline);

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ClochePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Ikon tangan melambai 2D bergaya hangat (di sebelah teks sapaan).
class AnimatedWavingHand extends StatefulWidget {
  final double size;

  const AnimatedWavingHand({super.key, this.size = 24});

  @override
  State<AnimatedWavingHand> createState() => _AnimatedWavingHandState();
}

class _AnimatedWavingHandState extends State<AnimatedWavingHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2100),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(
          painter: _WavingHandPainter(_controller),
        ),
      ),
    );
  }
}

class _WavingHandPainter extends CustomPainter {
  final Animation<double> animation;

  _WavingHandPainter(this.animation) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    double angle = 0.0;
    double rayAlpha = 0.0;
    if (t < 0.62) {
      final p = t / 0.62;
      final env = math.sin(p * math.pi);
      angle = math.sin(p * math.pi * 4) * 0.30 * env;
      rayAlpha = env * 0.90;
    }

    canvas.save();
    canvas.scale(size.width / 32.0, size.height / 32.0);

    if (rayAlpha > 0.08) {
      final rayPaint = Paint()
        ..color = const Color(0xFFE08C1B).withValues(alpha: rayAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(16, 19), radius: 13.5),
        math.pi * 1.12,
        0.36,
        false,
        rayPaint,
      );
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(16, 19), radius: 10.6),
        math.pi * 1.18,
        0.28,
        false,
        rayPaint,
      );
    }

    canvas.translate(18, 26);
    canvas.rotate(angle - 0.14);
    canvas.translate(-18, -26);

    final outline = Paint()
      ..color = const Color(0xFF6B3923)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFDE6B), Color(0xFFF3A529)],
      ).createShader(const Rect.fromLTWH(5, 4, 22, 24));

    final hand = Path()
      ..moveTo(12, 24)
      ..lineTo(8.5, 17.5)
      ..quadraticBezierTo(6.8, 15.0, 9.0, 14.0)
      ..quadraticBezierTo(10.8, 13.5, 12.2, 16.0)
      ..lineTo(10.2, 9.8)
      ..quadraticBezierTo(9.8, 7.2, 12.0, 6.8)
      ..quadraticBezierTo(14.0, 6.5, 14.8, 9.5)
      ..lineTo(15.0, 6.0)
      ..quadraticBezierTo(15.3, 3.6, 17.6, 3.8)
      ..quadraticBezierTo(19.6, 4.0, 19.6, 6.8)
      ..lineTo(19.6, 10.2)
      ..lineTo(21.2, 7.6)
      ..quadraticBezierTo(22.4, 5.6, 24.2, 6.8)
      ..quadraticBezierTo(25.6, 8.0, 24.5, 10.5)
      ..lineTo(22.5, 16.5)
      ..lineTo(24.6, 14.4)
      ..quadraticBezierTo(26.4, 13.0, 27.4, 14.8)
      ..quadraticBezierTo(28.0, 16.4, 26.2, 18.8)
      ..quadraticBezierTo(23.5, 24.8, 18.2, 26.2)
      ..quadraticBezierTo(14.4, 27.0, 12.0, 24.0)
      ..close();

    canvas.drawPath(hand, fill);
    canvas.drawPath(hand, outline);

    canvas.drawArc(
      Rect.fromCenter(center: const Offset(17.5, 20.5), width: 7.0, height: 6.5),
      math.pi * 0.15,
      math.pi * 0.65,
      false,
      Paint()
        ..color = const Color(0xFFB36319).withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WavingHandPainter oldDelegate) => false;
}

/// Efek gerakan kecil hanya untuk ikon tombol (teks di sebelah ikon tetap diam).
class AnimatedIconNudge extends StatefulWidget {
  final Widget child;
  final double slideX;
  final bool pulseScale;

  const AnimatedIconNudge({
    super.key,
    required this.child,
    this.slideX = 0.0,
    this.pulseScale = false,
  });

  @override
  State<AnimatedIconNudge> createState() => _AnimatedIconNudgeState();
}

class _AnimatedIconNudgeState extends State<AnimatedIconNudge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final wave = math.sin(_controller.value * 2 * math.pi);
        final scale = widget.pulseScale ? 1.0 + wave * 0.08 : 1.0;
        final dx = widget.slideX * (wave * 0.5 + 0.5);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: widget.child,
    );
  }
}

/// Adegan karakter koki chibi 2D lengkap dengan sendok kayu, wajan ber-uap,
/// tomat, bawang putih, 3 daun, sinar kuning berurutan, dan kilau bintang.
///
/// Jika suatu saat ingin memakai potongan PNG transparan dari gambar referensi,
/// cukup simpan di `assets/icons/chef_mascot.png` lalu kirim parameter [mascotAsset].
class AnimatedChefScene extends StatefulWidget {
  final double width;
  final double height;
  final String? mascotAsset;

  const AnimatedChefScene({
    super.key,
    this.width = 166,
    this.height = 148,
    this.mascotAsset,
  });

  @override
  State<AnimatedChefScene> createState() => _AnimatedChefSceneState();
}

class _AnimatedChefSceneState extends State<AnimatedChefScene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _ChefScenePainter(
                  animation: _controller,
                  drawCharacter: widget.mascotAsset == null,
                ),
              ),
            ),
            if (widget.mascotAsset != null)
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final omega = _controller.value * 2 * math.pi;
                  final dy = math.sin(omega) * 3.0;
                  final tilt = math.sin(omega + 0.5) * 0.025;
                  final sy = 1.0 + math.sin(omega) * 0.02;
                  final sx = 1.0 - math.sin(omega) * 0.015;
                  return Transform.translate(
                    offset: Offset(0, dy),
                    child: Transform.rotate(
                      angle: tilt,
                      child: Transform.scale(scaleX: sx, scaleY: sy, child: child),
                    ),
                  );
                },
                child: Image.asset(
                  widget.mascotAsset!,
                  width: widget.width * 0.78,
                  height: widget.height * 0.96,
                  fit: BoxFit.contain,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Alias agar pemanggilan [AnimatedChefBadge] lama tetap aman jika dipakai.
class AnimatedChefBadge extends StatelessWidget {
  final double size;

  const AnimatedChefBadge({super.key, this.size = 148});

  @override
  Widget build(BuildContext context) {
    return AnimatedChefScene(width: size * 1.12, height: size);
  }
}

class _ChefScenePainter extends CustomPainter {
  final Animation<double> animation;
  final bool drawCharacter;

  _ChefScenePainter({
    required this.animation,
    this.drawCharacter = true,
  }) : super(repaint: animation);

  static const Color _outline = Color(0xFF6B3923);

  Paint _stroke(double width, [Color color = _outline]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final omega = t * 2 * math.pi;

    canvas.save();
    canvas.scale(size.width / 200.0, size.height / 176.0);

    // 1. Sinar kuning ceria berdenyut bergiliran di kiri atas topi koki
    _drawExcitementRays(canvas, t);

    // 2. Daun hijau melayang dengan frekuensi berbeda (terlihat alami)
    _drawLeaf(
      canvas,
      Offset(146, 20 + math.sin(omega + 0.9) * 3.8),
      0.98,
      -0.70 + math.sin(omega * 2 + 0.5) * 0.14,
    );
    _drawLeaf(
      canvas,
      Offset(22, 142 + math.sin(omega + 2.3) * 4.0),
      0.95,
      0.40 + math.cos(omega * 2 + 1.3) * 0.16,
    );
    _drawLeaf(
      canvas,
      Offset(158, 157 + math.cos(omega + 0.7) * 3.4),
      0.88,
      -0.54 + math.sin(omega + 2.6) * 0.18,
    );

    // 3. Tomat merah segar mengapung kanan atas
    _drawTomato(
      canvas,
      Offset(165, 45 + math.sin(omega + 0.3) * 4.5),
      math.sin(omega + 1.0) * 0.12,
    );

    // 4. Bawang putih mengapung kanan tengah
    _drawGarlic(
      canvas,
      Offset(179, 86 + math.cos(omega + 0.8) * 4.0),
      -math.sin(omega + 1.4) * 0.10,
    );

    // 5. Kilau bintang 4-sudut berkedip bergiliran
    _drawFourPointStar(
      canvas,
      Offset(35, 92 + math.sin(omega + 1.5) * 2.2),
      5.4 * (0.68 + 0.40 * math.sin(omega * 2 + 0.4)),
      const Color(0xFFFFC12D),
      const Color(0xFFDD8816),
    );
    _drawFourPointStar(
      canvas,
      Offset(182, 113 + math.cos(omega + 2.0) * 2.4),
      6.4 * (0.70 + 0.38 * math.cos(omega * 2 + 1.0)),
      const Color(0xFFFFC534),
      const Color(0xFFDF8B18),
    );
    _drawFourPointStar(
      canvas,
      Offset(15, 58 + math.sin(omega + 2.8) * 1.8),
      3.4 * (0.55 + 0.48 * math.sin(omega * 3)),
      const Color(0xFFFFD863),
      const Color(0xFFE09724),
    );

    // 6. Karakter koki chibi 2D dengan squash-stretch & secondary motion
    if (drawCharacter) {
      final breath = math.sin(omega);
      final scaleY = 1.0 + breath * 0.026;
      final scaleX = 1.0 - breath * 0.018;
      final bodyBob = breath * 2.2;
      final headTilt = math.sin(omega - 0.35) * 0.048;
      final hatLag = math.sin(omega - 0.90) * 0.042;
      final hatBounce = math.sin(omega - 0.85) * 2.2;

      // Gerakan sendok: lambaian aktif berayun lalu jeda sebentar
      final spoonWave = math.sin(omega * 2) * 0.16 * (0.65 + 0.35 * math.cos(omega));
      // Gerakan wajan: double toss cepat lalu tenang
      final panToss = t < 0.55
          ? math.sin((t / 0.55) * math.pi * 2) * 0.16 * math.sin((t / 0.55) * math.pi)
          : 0.0;

      // Kedipan mata senang singkat
      final isBlink = t >= 0.74 && t <= 0.81;

      canvas.save();
      // Pivot squash & stretch tepat di dasar tubuh koki
      canvas.translate(96, 174 + bodyBob);
      canvas.scale(scaleX, scaleY);
      canvas.translate(-96, -174);

      // --- Lengan kiri (penonton) + sendok kayu chunky ---
      canvas.save();
      canvas.translate(71, 118);
      canvas.rotate(spoonWave);
      canvas.translate(-71, -118);

      final leftSleeve = Path()
        ..moveTo(77, 112)
        ..cubicTo(64, 110, 52, 111, 45, 116)
        ..lineTo(50, 126)
        ..cubicTo(58, 122, 68, 122, 78, 124)
        ..close();
      canvas.drawPath(leftSleeve, Paint()..color = const Color(0xFFFFFCF9));
      canvas.drawPath(leftSleeve, _stroke(2.1));

      // Sendok kayu besar bergaya ilustrasi
      canvas.save();
      canvas.translate(46, 115);
      canvas.rotate(-0.28);

      final handle = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-4.2, -48, 8.4, 62),
        const Radius.circular(4.2),
      );
      canvas.drawRRect(
        handle,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [Color(0xFFD9844A), Color(0xFFB56031)],
          ).createShader(handle.outerRect),
      );
      canvas.drawRRect(handle, _stroke(2.0));

      final spoonOuter = Rect.fromCenter(
        center: const Offset(0, -56),
        width: 26,
        height: 35,
      );
      canvas.drawOval(
        spoonOuter,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFD9864C), Color(0xFFA75428)],
          ).createShader(spoonOuter),
      );
      // Cekungan dalam sendok
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0.5, -55.5), width: 17, height: 24),
        Paint()..color = const Color(0xFF8B4420),
      );
      // Rim light hangat di sisi kiri cekungan
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(-1.5, -56), width: 19, height: 27),
        math.pi * 0.72,
        math.pi * 0.62,
        false,
        _stroke(2.2, const Color(0xFFF0AD79).withValues(alpha: 0.78)),
      );
      canvas.drawOval(spoonOuter, _stroke(2.1));
      canvas.restore();

      // Tangan chubby memegang gagang sendok
      canvas.drawCircle(
        const Offset(46, 115),
        8.0,
        Paint()..color = const Color(0xFFFCD6B6),
      );
      canvas.drawCircle(const Offset(46, 115), 8.0, _stroke(2.1));
      canvas.restore();

      // --- Badan / jaket koki putih-krem ---
      final coat = Path()
        ..moveTo(64, 178)
        ..cubicTo(65, 134, 69, 112, 79, 106)
        ..lineTo(113, 106)
        ..cubicTo(123, 112, 127, 134, 128, 178)
        ..close();
      canvas.drawPath(
        coat,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFFFFF), Color(0xFFF9ECE2), Color(0xFFEAD4C4)],
          ).createShader(const Rect.fromLTWH(64, 106, 64, 72)),
      );
      // Bayangan halus samping kanan jaket
      canvas.save();
      canvas.clipPath(coat);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(127, 148), width: 22, height: 74),
        Paint()..color = const Color(0xFFD9BEAC).withValues(alpha: 0.36),
      );
      canvas.restore();

      // Lipatan double-breasted
      canvas.drawLine(
        const Offset(96, 119),
        const Offset(96, 178),
        _stroke(1.5, const Color(0xFFD6B9A6)),
      );
      canvas.drawPath(coat, _stroke(2.2));

      // 4 kancing bulat cokelat khas koki + kilau kecil
      final btnFill = Paint()..color = const Color(0xFF8E4926);
      final btnDot = Paint()..color = const Color(0xFFC97B50);
      for (final pt in const [
        Offset(85.5, 134),
        Offset(106.5, 134),
        Offset(85.5, 149),
        Offset(106.5, 149),
      ]) {
        canvas.drawCircle(pt, 3.3, btnFill);
        canvas.drawCircle(pt + const Offset(-1.0, -1.0), 1.0, btnDot);
        canvas.drawCircle(pt, 3.3, _stroke(1.0));
      }

      // Syal / neckerchief terakota
      final scarfLeft = Path()
        ..moveTo(79, 105)
        ..quadraticBezierTo(86, 116, 94, 112)
        ..lineTo(86, 125)
        ..quadraticBezierTo(75, 118, 79, 105)
        ..close();
      final scarfRight = Path()
        ..moveTo(113, 105)
        ..quadraticBezierTo(106, 116, 98, 112)
        ..lineTo(106, 125)
        ..quadraticBezierTo(117, 118, 113, 105)
        ..close();
      final scarfPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFC8693E), Color(0xFF964222)],
        ).createShader(const Rect.fromLTWH(75, 105, 42, 22));
      canvas.drawPath(scarfLeft, scarfPaint);
      canvas.drawPath(scarfLeft, _stroke(1.9));
      canvas.drawPath(scarfRight, scarfPaint);
      canvas.drawPath(scarfRight, _stroke(1.9));

      final knotRect = Rect.fromCenter(
        center: const Offset(96, 112),
        width: 12.0,
        height: 9.8,
      );
      canvas.drawOval(knotRect, Paint()..color = const Color(0xFFD07447));
      canvas.drawOval(knotRect, _stroke(1.9));

      // --- Lengan kanan (penonton) + wajan besi & uap ---
      canvas.save();
      canvas.translate(120, 120);
      canvas.rotate(panToss);
      canvas.translate(-120, -120);

      final rightSleeve = Path()
        ..moveTo(115, 113)
        ..quadraticBezierTo(128, 118, 134, 128)
        ..lineTo(125, 135)
        ..quadraticBezierTo(119, 126, 113, 124)
        ..close();
      canvas.drawPath(rightSleeve, Paint()..color = const Color(0xFFFFFCF9));
      canvas.drawPath(rightSleeve, _stroke(2.1));

      // Gagang wajan
      canvas.drawLine(
        const Offset(128, 131),
        const Offset(146, 123),
        Paint()
          ..color = const Color(0xFF3E2A24)
          ..strokeWidth = 8.4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawLine(
        const Offset(128, 131),
        const Offset(146, 123),
        Paint()
          ..color = const Color(0xFF5A433B)
          ..strokeWidth = 4.6
          ..strokeCap = StrokeCap.round,
      );

      // Badan wajan 3D miring ke penonton
      canvas.save();
      canvas.translate(162, 126);
      canvas.rotate(-0.23);

      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 4.2), width: 47, height: 21),
        Paint()..color = const Color(0xFF3D2C26),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 4.2), width: 47, height: 21),
        _stroke(2.0, const Color(0xFF34231D)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 47, height: 18),
        Paint()..color = const Color(0xFF725A50),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 1.0), width: 39.5, height: 13.0),
        Paint()..color = const Color(0xFF47332C),
      );
      // Pantulan hangat + percikan minyak kecil
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(-5, 0.2), width: 25, height: 8.5),
        math.pi * 0.88,
        math.pi * 0.48,
        false,
        _stroke(1.7, Colors.white.withValues(alpha: 0.48)),
      );
      final sizzle = 0.65 + 0.35 * math.sin(omega * 3);
      canvas.drawCircle(
        Offset(-4, 2.0 - sizzle * 1.2),
        1.9,
        Paint()..color = const Color(0xFFFFB74D).withValues(alpha: sizzle),
      );
      canvas.drawCircle(
        Offset(6, -0.5 - (1 - sizzle) * 1.2),
        1.4,
        Paint()..color = const Color(0xFFFFD180).withValues(alpha: 0.85),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 47, height: 18),
        _stroke(1.9, const Color(0xFF34231D)),
      );
      canvas.restore();

      // Uap halus mengepul dari wajan
      for (int i = 0; i < 2; i++) {
        final sp = (t * 2 + i * 0.46) % 1.0;
        final alpha = math.sin(sp * math.pi) * 0.72;
        final sx = 156.0 + i * 11.0;
        final sy = 114.0 - sp * 18.0;
        final steam = Path()
          ..moveTo(sx, sy + 6)
          ..cubicTo(sx - 3, sy + 3, sx + 3, sy, sx - 0.5, sy - 3);
        canvas.drawPath(
          steam,
          Paint()
            ..color = Colors.white.withValues(alpha: alpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.65
            ..strokeCap = StrokeCap.round,
        );
      }

      // Tangan chubby memegang gagang wajan
      canvas.drawCircle(
        const Offset(128, 131),
        7.4,
        Paint()..color = const Color(0xFFFCD6B6),
      );
      canvas.drawCircle(const Offset(128, 131), 7.4, _stroke(2.1));
      canvas.restore();

      // --- Kepala chibi mochi + rambut berlapis + topi koki mengembang ---
      canvas.save();
      canvas.translate(96, 102);
      canvas.rotate(headTilt);
      canvas.translate(-96, -102);

      // Telinga kiri & kanan
      for (final cx in const [61.0, 131.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, 82), width: 12.5, height: 15.0),
          Paint()..color = const Color(0xFFFBD2B1),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, 82), width: 5.5, height: 7.5),
          Paint()..color = const Color(0xFFEDA682).withValues(alpha: 0.75),
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, 82), width: 12.5, height: 15.0),
          _stroke(2.0),
        );
      }

      // Rambut cokelat sisi belakang
      final hairBack = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(61, 49, 70, 44),
            const Radius.circular(24),
          ),
        );
      canvas.drawPath(hairBack, Paint()..color = const Color(0xFF633722));
      canvas.drawPath(hairBack, _stroke(2.1));

      // Bentuk wajah mochi berpipi tembem (bukan oval datar)
      final facePath = Path()
        ..moveTo(96, 54)
        ..cubicTo(118, 54, 129, 66, 130, 81)
        ..cubicTo(131, 96, 118, 105, 96, 105)
        ..cubicTo(74, 105, 61, 96, 62, 81)
        ..cubicTo(63, 66, 74, 54, 96, 54)
        ..close();
      canvas.drawPath(
        facePath,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0, -0.25),
            radius: 0.85,
            colors: [Color(0xFFFFECDE), Color(0xFFFBC9A4), Color(0xFFF3B38D)],
          ).createShader(const Rect.fromLTWH(60, 54, 72, 52)),
      );

      // Bayangan lembut poni jatuh ke dahi (efek 2.5D)
      canvas.save();
      canvas.clipPath(facePath);
      final bangShadow = Path()
        ..moveTo(62, 72)
        ..quadraticBezierTo(73, 67, 81, 74)
        ..quadraticBezierTo(90, 66, 98, 75)
        ..quadraticBezierTo(108, 67, 117, 73)
        ..quadraticBezierTo(124, 68, 130, 72)
        ..lineTo(130, 52)
        ..lineTo(62, 52)
        ..close();
      canvas.drawPath(
        bangShadow,
        Paint()
          ..color = const Color(0xFFE09F7C).withValues(alpha: 0.42)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
      );
      canvas.restore();
      canvas.drawPath(facePath, _stroke(2.1));

      // Poni rambut tebal bergelombang + highlight
      final bangs = Path()
        ..moveTo(61, 72)
        ..cubicTo(60, 52, 78, 46, 96, 46)
        ..cubicTo(114, 46, 132, 52, 131, 72)
        ..quadraticBezierTo(124, 62, 116, 68)
        ..quadraticBezierTo(108, 60, 99, 70)
        ..quadraticBezierTo(90, 60, 81, 69)
        ..quadraticBezierTo(72, 61, 61, 72)
        ..close();
      canvas.drawPath(
        bangs,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF814C32), Color(0xFF5C321E)],
          ).createShader(const Rect.fromLTWH(60, 46, 72, 27)),
      );
      canvas.drawArc(
        const Rect.fromLTWH(76, 51, 20, 10),
        math.pi * 1.05,
        math.pi * 0.56,
        false,
        _stroke(2.1, const Color(0xFFA76B4C)),
      );
      canvas.drawArc(
        const Rect.fromLTWH(102, 53, 14, 8),
        math.pi * 1.10,
        math.pi * 0.48,
        false,
        _stroke(1.7, const Color(0xFFA76B4C).withValues(alpha: 0.78)),
      );
      canvas.drawPath(bangs, _stroke(2.0));

      // Pipi merona lembut (soft blush blur)
      final blush = Paint()
        ..color = const Color(0xFFF38B76).withValues(alpha: 0.62)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(75, 89), width: 13.5, height: 8.0),
        blush,
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(117, 89), width: 13.5, height: 8.0),
        blush,
      );

      // Mata tersenyum melengkung (^ ^) tebal + kedipan senang singkat
      if (isBlink) {
        canvas.drawLine(
          const Offset(74.5, 83),
          const Offset(86.5, 83),
          _stroke(3.2, const Color(0xFF421F12)),
        );
        canvas.drawLine(
          const Offset(105.5, 83),
          const Offset(117.5, 83),
          _stroke(3.2, const Color(0xFF421F12)),
        );
      } else {
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(80.5, 82.5), width: 12.2, height: 10.6),
          math.pi * 1.07,
          math.pi * 0.86,
          false,
          _stroke(3.4, const Color(0xFF421F12)),
        );
        canvas.drawArc(
          Rect.fromCenter(center: const Offset(111.5, 82.5), width: 12.2, height: 10.6),
          math.pi * 1.07,
          math.pi * 0.86,
          false,
          _stroke(3.4, const Color(0xFF421F12)),
        );
      }

      // Senyum lebar ceria + lidah merah muda lembut
      final mouth = Path()
        ..moveTo(88.5, 87.0)
        ..quadraticBezierTo(96.0, 89.2, 103.5, 87.0)
        ..quadraticBezierTo(102.6, 99.0, 96.0, 99.0)
        ..quadraticBezierTo(89.4, 99.0, 88.5, 87.0)
        ..close();
      canvas.drawPath(mouth, Paint()..color = const Color(0xFFC13D29));
      canvas.save();
      canvas.clipPath(mouth);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(96, 97.6), width: 12.0, height: 7.5),
        Paint()..color = const Color(0xFFF69380),
      );
      canvas.restore();
      canvas.drawPath(mouth, _stroke(1.85));

      // --- Topi koki mengembang besar (lagged secondary motion!) ---
      canvas.save();
      canvas.translate(96, 52 + hatBounce);
      canvas.rotate(-0.04 + hatLag);
      canvas.translate(-96, -52);

      void drawToqueSilhouette(Paint p, double grow) {
        canvas.drawCircle(Offset(69, 34), 16.5 + grow, p);
        canvas.drawCircle(Offset(123, 34), 17.0 + grow, p);
        canvas.drawCircle(Offset(84, 21), 17.2 + grow, p);
        canvas.drawCircle(Offset(105, 20), 19.8 + grow, p);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(64 - grow, 30, 64 + grow * 2, 19),
            const Radius.circular(8),
          ),
          p,
        );
      }

      // Pass 1: garis luar hangat menyatu
      drawToqueSilhouette(Paint()..color = _outline, 2.2);
      // Pass 2: isi putih-krem bersih
      final toqueClip = Path()
        ..addOval(Rect.fromCircle(center: const Offset(69, 34), radius: 16.5))
        ..addOval(Rect.fromCircle(center: const Offset(123, 34), radius: 17.0))
        ..addOval(Rect.fromCircle(center: const Offset(84, 21), radius: 17.2))
        ..addOval(Rect.fromCircle(center: const Offset(105, 20), radius: 19.8))
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(64, 30, 64, 19),
            const Radius.circular(8),
          ),
        );
      drawToqueSilhouette(Paint()..color = const Color(0xFFFFFDFA), 0.0);

      // Shading volume krem-abu lembut + lipatan kain + kilau putih
      canvas.save();
      canvas.clipPath(toqueClip);
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(115, 43), width: 68, height: 28),
        Paint()
          ..color = const Color(0xFFE6D6CB).withValues(alpha: 0.72)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawArc(
        const Rect.fromLTWH(76, 20, 14, 23),
        math.pi * 0.85,
        math.pi * 0.55,
        false,
        _stroke(1.7, const Color(0xFFD8C2B4)),
      );
      canvas.drawArc(
        const Rect.fromLTWH(98, 20, 15, 24),
        -math.pi * 0.45,
        math.pi * 0.55,
        false,
        _stroke(1.7, const Color(0xFFD8C2B4)),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(82, 13), width: 16, height: 7),
        Paint()..color = Colors.white.withValues(alpha: 0.9),
      );
      canvas.restore();

      // Pita topi melengkung pas di atas poni
      final band = Path()
        ..moveTo(67, 45.5)
        ..quadraticBezierTo(96, 41.0, 125, 45.5)
        ..lineTo(125, 56.0)
        ..quadraticBezierTo(96, 51.0, 67, 56.0)
        ..close();
      canvas.drawPath(
        band,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFFFFF), Color(0xFFEFE0D5)],
          ).createShader(const Rect.fromLTWH(67, 41, 58, 16)),
      );
      canvas.drawPath(band, _stroke(2.0));

      canvas.restore(); // akhir hat
      canvas.restore(); // akhir head
      canvas.restore(); // akhir body squash-stretch
    }

    canvas.restore(); // akhir scale 200x176
  }

  void _drawExcitementRays(Canvas canvas, double t) {
    const rays = <(double cx, double cy, double angle, double len)>[
      (31.0, 32.0, -2.55, 19.0),
      (39.0, 22.0, -2.18, 21.0),
      (24.0, 44.0, -2.92, 17.0),
    ];

    for (int i = 0; i < rays.length; i++) {
      final r = rays[i];
      // Pop bergiliran berurutan (efek ceria!)
      final phase = (t * 2 + i * 0.22) % 1.0;
      final pop = 0.62 + 0.42 * math.sin(phase * math.pi);
      final alpha = (0.55 + 0.45 * math.sin(phase * math.pi)).clamp(0.0, 1.0);
      final length = r.$4 * pop;

      canvas.save();
      canvas.translate(r.$1, r.$2);
      canvas.rotate(r.$3);
      final pill = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, -2.7, length, 5.4),
        const Radius.circular(2.7),
      );
      canvas.drawRRect(
        pill,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFFFCA36).withValues(alpha: alpha),
              const Color(0xFFF39C1A).withValues(alpha: alpha),
            ],
          ).createShader(pill.outerRect),
      );
      canvas.drawRRect(
        pill,
        _stroke(1.1, const Color(0xFFD58315).withValues(alpha: alpha)),
      );
      canvas.restore();
    }
  }

  void _drawTomato(Canvas canvas, Offset center, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final rect = Rect.fromCenter(center: Offset.zero, width: 29, height: 26);
    canvas.drawOval(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.32, -0.34),
          colors: [Color(0xFFFF8347), Color(0xFFE04120), Color(0xFFAE230E)],
        ).createShader(rect),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-6.5, -4.0), width: 8.5, height: 5.0),
      Paint()..color = Colors.white.withValues(alpha: 0.48),
    );
    canvas.drawOval(rect, _stroke(1.75));

    final calyx = Path()
      ..moveTo(0, -10)
      ..lineTo(-6, -15)
      ..lineTo(-2.2, -12)
      ..lineTo(-9.5, -8.2)
      ..lineTo(-1.4, -9.0)
      ..lineTo(0, -17.5)
      ..lineTo(1.8, -9.8)
      ..lineTo(9.5, -8.8)
      ..lineTo(2.6, -12.2)
      ..lineTo(6.5, -15.6)
      ..close();
    canvas.drawPath(calyx, Paint()..color = const Color(0xFF62AB3A));
    canvas.drawPath(calyx, _stroke(1.25, const Color(0xFF3E6F22)));

    canvas.restore();
  }

  void _drawGarlic(Canvas canvas, Offset center, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final garlic = Path()
      ..moveTo(-2.6, -16.8)
      ..quadraticBezierTo(-3.8, -9.6, -9.6, -5.0)
      ..cubicTo(-16.0, 0.4, -15.2, 11.4, -6.5, 13.0)
      ..quadraticBezierTo(0, 14.8, 6.5, 13.0)
      ..cubicTo(15.2, 11.4, 16.0, 0.4, 9.6, -5.0)
      ..quadraticBezierTo(3.8, -9.6, 2.6, -16.8)
      ..close();

    canvas.drawPath(
      garlic,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF5ECE3), Color(0xFFDECFC2)],
        ).createShader(const Rect.fromLTWH(-16, -17, 32, 32)),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-7.2, -10.5, 11.5, 23),
      math.pi * 0.52,
      math.pi * 0.90,
      false,
      _stroke(1.25, const Color(0xFFCBB6A6)),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-4.5, -10.5, 11.5, 23),
      -math.pi * 0.42,
      math.pi * 0.90,
      false,
      _stroke(1.25, const Color(0xFFCBB6A6)),
    );
    canvas.drawPath(garlic, _stroke(1.65, const Color(0xFF8C7263)));
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 13.2), width: 7.5, height: 4.0),
      0,
      math.pi,
      false,
      _stroke(1.5, const Color(0xFF8C7263)),
    );

    canvas.restore();
  }

  void _drawLeaf(Canvas canvas, Offset center, double scale, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.scale(scale);

    final leaf = Path()
      ..moveTo(-10.5, 0)
      ..quadraticBezierTo(0, -8.8, 10.5, 0)
      ..quadraticBezierTo(0, 8.8, -10.5, 0)
      ..close();

    canvas.drawPath(
      leaf,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF93D652), Color(0xFF4F9632)],
        ).createShader(const Rect.fromLTWH(-11, -9, 22, 18)),
    );
    canvas.drawLine(
      const Offset(-9.2, 0),
      const Offset(9.2, 0),
      _stroke(1.15, const Color(0xFF396D20)),
    );
    canvas.drawLine(
      const Offset(-2.5, 0),
      const Offset(1.5, -3.5),
      _stroke(0.95, const Color(0xFF3F7726)),
    );
    canvas.drawLine(
      const Offset(1.5, 0),
      const Offset(4.8, 3.0),
      _stroke(0.95, const Color(0xFF3F7726)),
    );
    canvas.drawPath(leaf, _stroke(1.35, const Color(0xFF3D7524)));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChefScenePainter oldDelegate) =>
      oldDelegate.drawCharacter != drawCharacter;
}

void _drawFourPointStar(
  Canvas canvas,
  Offset center,
  double radius,
  Color fillColor,
  Color strokeColor,
) {
  if (radius <= 0.2) return;
  final inner = radius * 0.32;
  final path = Path()
    ..moveTo(center.dx, center.dy - radius)
    ..quadraticBezierTo(center.dx + inner, center.dy - inner, center.dx + radius, center.dy)
    ..quadraticBezierTo(center.dx + inner, center.dy + inner, center.dx, center.dy + radius)
    ..quadraticBezierTo(center.dx - inner, center.dy + inner, center.dx - radius, center.dy)
    ..quadraticBezierTo(center.dx - inner, center.dy - inner, center.dx, center.dy - radius)
    ..close();
  canvas.drawPath(path, Paint()..color = fillColor);
  canvas.drawPath(
    path,
    Paint()
      ..color = strokeColor.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9,
  );
}