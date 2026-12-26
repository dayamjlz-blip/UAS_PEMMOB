import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Card hero bergaya ilustrasi hangat DapurKos.
/// Semua elemen dekorasi bergerak halus, sedangkan teks di dalam [child] tetap diam.
class AnimatedHeroCard extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final bool isDark;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final bool showCornerBadge;
  final bool showCloche;

  const AnimatedHeroCard({
    super.key,
    required this.child,
    required this.baseColor,
    this.isDark = false,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding = EdgeInsets.zero,
    this.margin,
    this.showCornerBadge = true,
    this.showCloche = true,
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
      duration: const Duration(milliseconds: 5600),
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
        ? const Color(0xFF5D4030)
        : Colors.white.withValues(alpha: 0.82);

    return Container(
      margin: widget.margin,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: widget.baseColor,
              borderRadius: widget.borderRadius,
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color:
                      (widget.isDark ? Colors.black : const Color(0xFF944E2B))
                          .withValues(alpha: widget.isDark ? 0.28 : 0.09),
                  blurRadius: 18,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: widget.borderRadius,
              child: Stack(
                children: [
                  // Latar gradasi hangat, bintik bokeh, ombak bawah & sheen lembut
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

                  // Tudung saji metalik beranimasi di pojok kiri bawah
                  if (widget.showCloche)
                    Positioned(
                      left: 4,
                      bottom: 4,
                      child: IgnorePointer(
                        child: RepaintBoundary(
                          child: SizedBox(
                            width: 56,
                            height: 44,
                            child: CustomPaint(
                              painter: _ClochePainter(
                                animation: _controller,
                                isDark: widget.isDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Isi card (teks & tombol berada di sini agar tetap statis dan tajam)
                  Padding(padding: widget.padding, child: widget.child),
                ],
              ),
            ),
          ),

          // Bubble bulat bintang emas di sudut kanan atas
          if (widget.showCornerBadge)
            Positioned(
              top: -6,
              right: -4,
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: SizedBox(
                    width: 44,
                    height: 44,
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
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // 1. Gradasi lembut krem-peach (atau cokelat hangat saat dark mode)
    final gradient = isDark
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              baseColor,
              const Color(0xFF34221A),
              const Color(0xFF281A14),
            ],
          )
        : const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF3E6), Color(0xFFFDE4CE), Color(0xFFFBD9BC)],
          );
    canvas.drawRect(rect, Paint()..shader = gradient.createShader(rect));

    // 2. Bintik/oval lembut mengambang di latar belakang
    final spotColor = isDark
        ? const Color(0xFF6B4834).withValues(alpha: 0.24)
        : const Color(0xFFF5C99E).withValues(alpha: 0.34);
    final spotPaint = Paint()..color = spotColor;
    final spots =
        <
          (double x, double y, double rx, double ry, double angle, double phase)
        >[
          (0.11, 0.24, 18, 9, -0.35, 0.0),
          (0.32, 0.09, 15, 7, 0.20, 1.1),
          (0.49, 0.14, 12, 6, -0.45, 2.2),
          (0.42, 0.36, 16, 8, 0.25, 3.0),
          (0.55, 0.56, 14, 7, -0.25, 4.1),
          (0.24, 0.72, 13, 6.5, 0.35, 5.0),
          (0.68, 0.12, 11, 5.5, -0.20, 1.8),
          (0.82, 0.80, 16, 7.5, -0.30, 3.7),
        ];
    for (final s in spots) {
      final dx = math.sin(t * 2 * math.pi + s.$6) * 4.5;
      final dy = math.cos(t * 2 * math.pi + s.$6 * 1.3) * 3.5;
      canvas.save();
      canvas.translate(w * s.$1 + dx, h * s.$2 + dy);
      canvas.rotate(s.$5);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: s.$3 * 2, height: s.$4 * 2),
        spotPaint,
      );
      canvas.restore();
    }

    // 3. Kilau diagonal sangat lembut pada background (di bawah teks)
    if (t < 0.36) {
      final progress = t / 0.36;
      final sx = -w * 0.35 + progress * w * 1.75;
      canvas.save();
      canvas.translate(sx, h / 2);
      canvas.rotate(0.28);
      final sheenRect = Rect.fromCenter(
        center: Offset.zero,
        width: 72,
        height: h * 1.7,
      );
      final sheenPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: isDark ? 0.05 : 0.20),
            Colors.white.withValues(alpha: 0.0),
          ],
        ).createShader(sheenRect);
      canvas.drawRect(sheenRect, sheenPaint);
      canvas.restore();
    }

    // 4. Ombak emas lembut di sudut kiri bawah & kanan bawah (bergerak pelan)
    final waveShift = math.sin(t * 2 * math.pi) * 6.0;
    final waveShift2 = math.cos(t * 2 * math.pi + 0.8) * 5.0;

    final leftWaveBack = Path()
      ..moveTo(0, h * 0.56 + waveShift * 0.5)
      ..cubicTo(
        w * 0.09,
        h * 0.58 + waveShift,
        w * 0.14,
        h * 0.82 + waveShift2,
        w * 0.34,
        h,
      )
      ..lineTo(0, h)
      ..close();

    final leftWaveFront = Path()
      ..moveTo(0, h * 0.66 - waveShift * 0.4)
      ..cubicTo(
        w * 0.08,
        h * 0.72 + waveShift2 * 0.6,
        w * 0.15,
        h * 0.87 - waveShift * 0.5,
        w * 0.28,
        h,
      )
      ..lineTo(0, h)
      ..close();

    final rightWaveBack = Path()
      ..moveTo(w, h * 0.48 - waveShift * 0.5)
      ..cubicTo(
        w * 0.89,
        h * 0.56 + waveShift2,
        w * 0.86,
        h * 0.79 - waveShift,
        w * 0.60,
        h,
      )
      ..lineTo(w, h)
      ..close();

    final rightWaveFront = Path()
      ..moveTo(w, h * 0.62 + waveShift2 * 0.5)
      ..cubicTo(
        w * 0.90,
        h * 0.70 - waveShift * 0.6,
        w * 0.82,
        h * 0.86 + waveShift2 * 0.5,
        w * 0.66,
        h,
      )
      ..lineTo(w, h)
      ..close();

    final waveBackPaint = Paint()
      ..color = isDark
          ? const Color(0xFF7D4929).withValues(alpha: 0.45)
          : const Color(0xFFF6BD76).withValues(alpha: 0.72);
    final waveFrontPaint = Paint()
      ..color = isDark
          ? const Color(0xFF945630).withValues(alpha: 0.36)
          : const Color(0xFFEE9F4F).withValues(alpha: 0.55);

    canvas.drawPath(leftWaveBack, waveBackPaint);
    canvas.drawPath(rightWaveBack, waveBackPaint);
    canvas.drawPath(leftWaveFront, waveFrontPaint);
    canvas.drawPath(rightWaveFront, waveFrontPaint);

    // 5. Pita melengkung lembut di tepi atas-bawah untuk kesan glossy
    canvas.drawLine(
      Offset(w * 0.08, 1.5),
      Offset(w * 0.92, 1.5),
      Paint()
        ..color = Colors.white.withValues(alpha: isDark ? 0.10 : 0.65)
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

  _CornerSparkleBadgePainter({required this.animation, required this.isDark})
    : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final pulse = 1.0 + math.sin(t * 2 * math.pi * 2) * 0.06;
    final starSpin = math.sin(t * 2 * math.pi) * 0.18;
    final starScale = 0.88 + 0.18 * math.sin(t * 2 * math.pi * 2);

    canvas.save();
    canvas.scale(size.width / 44.0, size.height / 44.0);
    canvas.translate(22, 22);
    canvas.scale(pulse);
    canvas.translate(-22, -22);

    // Bayangan halus bubble putih
    final bubblePath = Path()
      ..addOval(Rect.fromCircle(center: const Offset(22, 21), radius: 17.5))
      ..moveTo(9, 29)
      ..lineTo(12, 36.5)
      ..lineTo(19, 32.5)
      ..close();

    canvas.drawPath(
      bubblePath.shift(const Offset(0, 2.2)),
      Paint()
        ..color = const Color(0xFF944E2B).withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      bubblePath,
      Paint()..color = isDark ? const Color(0xFF4B3327) : Colors.white,
    );
    canvas.drawCircle(
      const Offset(22, 21),
      17.0,
      Paint()
        ..color = (isDark ? const Color(0xFF6B4834) : const Color(0xFFF3E2D2))
            .withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Bintang 4-sudut emas berputar & berkedip halus
    canvas.save();
    canvas.translate(22, 21);
    canvas.rotate(starSpin);
    canvas.scale(starScale);
    _drawFourPointStar(
      canvas,
      Offset.zero,
      10.2,
      const Color(0xFFFAB72C),
      const Color(0xFFE08C1B),
    );
    canvas.restore();

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CornerSparkleBadgePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _ClochePainter extends CustomPainter {
  final Animation<double> animation;
  final bool isDark;

  _ClochePainter({required this.animation, required this.isDark})
    : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final bob = math.sin(t * 2 * math.pi * 2) * 1.4;
    final tilt = math.sin(t * 2 * math.pi * 2 + 0.5) * 0.032;

    canvas.save();
    canvas.scale(size.width / 58.0, size.height / 46.0);

    // Bayangan alas
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(29, 40.5), width: 46, height: 6.5),
      Paint()..color = const Color(0xFF5D3220).withValues(alpha: 0.16),
    );

    // Uap hangat tipis keluar saat tudung sedikit bergoyang
    for (int i = 0; i < 2; i++) {
      final p = (t * 2 + i * 0.48) % 1.0;
      final alpha = math.sin(p * math.pi) * (isDark ? 0.35 : 0.65);
      final sx = 22.0 + i * 13.0;
      final sy = 12.0 - p * 9.0;
      final path = Path()
        ..moveTo(sx, sy + 5)
        ..quadraticBezierTo(sx - 2, sy + 2.5, sx + 1.5, sy);
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.translate(29, 36);
    canvas.rotate(tilt);
    canvas.translate(-29, -36 + bob * 0.7);

    final outline = Paint()
      ..color = isDark ? const Color(0xFF5B5554) : const Color(0xFF6E6765)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeJoin = StrokeJoin.round;

    // Knop bulat di puncak tudung saji
    canvas.drawRect(
      const Rect.fromLTWH(26.8, 11.5, 4.4, 4.0),
      Paint()..color = const Color(0xFF9C9694),
    );
    canvas.drawCircle(
      const Offset(29, 9.6),
      3.8,
      Paint()
        ..shader =
            const RadialGradient(
              center: Alignment(-0.35, -0.35),
              colors: [Color(0xFFF3F0EE), Color(0xFFABA4A2)],
            ).createShader(
              Rect.fromCircle(center: const Offset(29, 9.6), radius: 4),
            ),
    );
    canvas.drawCircle(const Offset(29, 9.6), 3.8, outline);

    // Kubah tudung saji metalik
    final domePath = Path()
      ..moveTo(9.5, 34)
      ..cubicTo(9.5, 19.5, 18.5, 14.0, 29.0, 14.0)
      ..cubicTo(39.5, 14.0, 48.5, 19.5, 48.5, 34.0)
      ..close();

    canvas.drawPath(
      domePath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEBE7E6), Color(0xFFB7B1AF), Color(0xFF8C8583)],
        ).createShader(const Rect.fromLTWH(9, 14, 40, 20)),
    );

    // Kilau metalik berjalan lembut di kubah
    canvas.save();
    canvas.clipPath(domePath);
    final glintX = 6.0 + ((t * 1.6) % 1.0) * 52.0;
    canvas.drawLine(
      Offset(glintX - 8, 36),
      Offset(glintX + 4, 12),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.34)
        ..strokeWidth = 6.0,
    );
    // Pantulan lengkung putih di sisi kiri kubah
    canvas.drawArc(
      const Rect.fromLTWH(13.5, 18, 22, 24),
      math.pi * 1.07,
      math.pi * 0.38,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
    canvas.drawPath(domePath, outline);

    // Piring alas bawah
    final plateRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(5.0, 33.4, 48.0, 4.8),
      const Radius.circular(3.0),
    );
    canvas.drawRRect(
      plateRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDCDBD9), Color(0xFF938C8A)],
        ).createShader(plateRect.outerRect),
    );
    canvas.drawRRect(plateRect, outline);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ClochePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Ikon tangan melambai 2D bergaya hangat (dipasang tepat di sebelah teks sapaan).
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
      duration: const Duration(milliseconds: 1800),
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
        child: CustomPaint(painter: _WavingHandPainter(_controller)),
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
    // Melambai 2x cepat di awal siklus lalu berhenti sejenak seperti gerakan alami
    double angle = 0.0;
    double rayAlpha = 0.0;
    if (t < 0.65) {
      final p = t / 0.65;
      angle = math.sin(p * math.pi * 4) * 0.28 * (1 - p * 0.25);
      rayAlpha = math.sin(p * math.pi) * 0.85;
    }

    canvas.save();
    canvas.scale(size.width / 32.0, size.height / 32.0);

    // Garis gerak kecil di kiri atas tangan saat melambai
    if (rayAlpha > 0.08) {
      final rayPaint = Paint()
        ..color = const Color(0xFFE08D1C).withValues(alpha: rayAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(16, 19), radius: 13),
        math.pi * 1.12,
        0.34,
        false,
        rayPaint,
      );
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(16, 19), radius: 10.5),
        math.pi * 1.18,
        0.26,
        false,
        rayPaint,
      );
    }

    canvas.translate(18, 26);
    canvas.rotate(angle - 0.16);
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
        colors: [Color(0xFFFFD863), Color(0xFFF3A62A)],
      ).createShader(const Rect.fromLTWH(5, 4, 22, 24));

    // Siluet jari & telapak tangan bergaya chibi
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

    // Garis lekukan telapak
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(17.5, 20.5),
        width: 7.0,
        height: 6.5,
      ),
      math.pi * 0.15,
      math.pi * 0.65,
      false,
      Paint()
        ..color = const Color(0xFFB36319).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WavingHandPainter oldDelegate) => false;
}

/// Efek gerakan kecil untuk ikon tombol (teks di sebelah ikon tetap diam).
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
      duration: const Duration(milliseconds: 2200),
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

/// Adegan karakter koki chibi 2D lengkap: sendok kayu, wajan, tomat, bawang putih,
/// 3 daun melayang, sinar kuning, dan kilau bintang (tanpa bingkai lingkaran).
class AnimatedChefScene extends StatefulWidget {
  final double width;
  final double height;

  const AnimatedChefScene({super.key, this.width = 166, this.height = 148});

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
      duration: const Duration(milliseconds: 3400),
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
        child: CustomPaint(painter: _ChefScenePainter(_controller)),
      ),
    );
  }
}

/// Alias agar pemanggilan [AnimatedChefBadge] lama tetap berfungsi jika diperlukan.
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

  _ChefScenePainter(this.animation) : super(repaint: animation);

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

    final bodyBob = math.sin(omega) * 2.5;
    final headTilt = math.sin(omega + 0.3) * 0.045;
    final hatBounce = math.sin(omega - 0.5) * 1.4;
    final spoonSwing = math.sin(omega + 0.6) * 0.14;
    final panTilt = math.sin(omega * 2) * 0.12;
    final rayPulse = 0.72 + 0.28 * math.sin(omega * 2);

    canvas.save();
    canvas.scale(size.width / 186.0, size.height / 158.0);

    // 1. Sinar kuning ceria di kiri atas topi koki
    _drawExcitementRays(canvas, rayPulse);

    // 2. Daun hijau melayang (3 posisi seperti referensi)
    _drawLeaf(
      canvas,
      Offset(139, 20 + math.sin(omega + 1.0) * 3.0),
      0.95,
      -0.68 + math.sin(omega + 0.6) * 0.16,
    );
    _drawLeaf(
      canvas,
      Offset(20, 128 + math.sin(omega + 2.2) * 3.2),
      0.92,
      0.42 + math.cos(omega + 1.4) * 0.16,
    );
    _drawLeaf(
      canvas,
      Offset(143, 139 + math.cos(omega + 0.8) * 2.6),
      0.85,
      -0.55 + math.sin(omega + 2.4) * 0.14,
    );

    // 3. Tomat segar merah di kanan atas
    _drawTomato(
      canvas,
      Offset(153, 40 + math.sin(omega + 0.4) * 4.0),
      math.sin(omega + 0.9) * 0.10,
    );

    // 4. Bawang putih di kanan tengah
    _drawGarlic(
      canvas,
      Offset(166, 74 + math.cos(omega + 0.7) * 3.6),
      -math.sin(omega + 1.3) * 0.08,
    );

    // 5. Bintang kecil emas berkedip di sekitar karakter
    _drawFourPointStar(
      canvas,
      Offset(33, 81 + math.sin(omega + 1.6) * 1.8),
      4.8 * (0.7 + 0.35 * math.sin(omega * 2 + 0.5)),
      const Color(0xFFF6B72C),
      const Color(0xFFD98718),
    );
    _drawFourPointStar(
      canvas,
      Offset(169, 98 + math.cos(omega + 2.1) * 2.0),
      5.8 * (0.72 + 0.32 * math.cos(omega * 2 + 0.9)),
      const Color(0xFFF9BE34),
      const Color(0xFFDC891A),
    );

    // 6. Karakter koki chibi 2D
    canvas.save();
    canvas.translate(0, bodyBob);

    // --- Tangan kiri (penonton) + sendok kayu ---
    canvas.save();
    canvas.translate(65, 106);
    canvas.rotate(spoonSwing);
    canvas.translate(-65, -106);

    // Lengan baju putih
    final leftSleeve = Path()
      ..moveTo(71, 100)
      ..quadraticBezierTo(56, 104, 49, 109)
      ..lineTo(54, 118)
      ..quadraticBezierTo(62, 113, 74, 112)
      ..close();
    canvas.drawPath(leftSleeve, Paint()..color = const Color(0xFFFDF8F4));
    canvas.drawPath(leftSleeve, _stroke(2.0));

    // Gagang & kepala sendok kayu
    canvas.save();
    canvas.translate(45, 108);
    canvas.rotate(-0.40);
    final spoonHandle = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-3.6, -42, 7.2, 47),
      const Radius.circular(3.5),
    );
    canvas.drawRRect(spoonHandle, Paint()..color = const Color(0xFFC07040));
    canvas.drawRRect(spoonHandle, _stroke(1.9));

    final spoonBowl = Rect.fromCenter(
      center: const Offset(0, -49),
      width: 21,
      height: 29,
    );
    canvas.drawOval(spoonBowl, Paint()..color = const Color(0xFFC67746));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -48.5), width: 13.5, height: 20),
      Paint()..color = const Color(0xFF9C542C),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-4.5, -52), width: 4.5, height: 9.5),
      Paint()..color = const Color(0xFFE19E6F).withValues(alpha: 0.7),
    );
    canvas.drawOval(spoonBowl, _stroke(2.0));
    canvas.restore();

    // Tangan peach menggenggam sendok
    canvas.drawCircle(
      const Offset(46, 108),
      7.2,
      Paint()..color = const Color(0xFFFDD6B8),
    );
    canvas.drawCircle(const Offset(46, 108), 7.2, _stroke(2.0));
    canvas.restore();

    // --- Badan / jaket koki putih ---
    final coat = Path()
      ..moveTo(65, 160)
      ..quadraticBezierTo(65, 106, 75, 95)
      ..lineTo(106, 95)
      ..quadraticBezierTo(116, 106, 116, 160)
      ..close();
    canvas.drawPath(
      coat,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFF4E6DC)],
        ).createShader(const Rect.fromLTWH(64, 95, 53, 65)),
    );
    // Garis lipatan jaket
    canvas.drawLine(
      const Offset(90.5, 106),
      const Offset(90.5, 160),
      _stroke(1.4, const Color(0xFFD8BEB0)),
    );
    canvas.drawPath(coat, _stroke(2.1));

    // 4 kancing cokelat khas koki
    final btnFill = Paint()..color = const Color(0xFF8C4928);
    for (final pt in const [
      Offset(80.5, 121),
      Offset(98.5, 121),
      Offset(80.5, 134),
      Offset(98.5, 134),
    ]) {
      canvas.drawCircle(pt, 2.7, btnFill);
      canvas.drawCircle(pt, 2.7, _stroke(0.9));
    }

    // Syal / neckerchief terakota
    final scarfLeft = Path()
      ..moveTo(76, 94)
      ..quadraticBezierTo(82, 105, 89, 100)
      ..lineTo(82, 112)
      ..quadraticBezierTo(73, 106, 76, 94)
      ..close();
    final scarfRight = Path()
      ..moveTo(105, 94)
      ..quadraticBezierTo(99, 105, 92, 100)
      ..lineTo(98, 112)
      ..quadraticBezierTo(108, 106, 105, 94)
      ..close();
    final scarfFill = Paint()..color = const Color(0xFFAA5731);
    canvas.drawPath(scarfLeft, scarfFill);
    canvas.drawPath(scarfLeft, _stroke(1.8));
    canvas.drawPath(scarfRight, scarfFill);
    canvas.drawPath(scarfRight, _stroke(1.8));
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(90.5, 101.5),
        width: 10.5,
        height: 8.5,
      ),
      Paint()..color = const Color(0xFFC56B41),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(90.5, 101.5),
        width: 10.5,
        height: 8.5,
      ),
      _stroke(1.8),
    );

    // --- Tangan kanan (penonton) + wajan mini ---
    canvas.save();
    canvas.translate(111, 112);
    canvas.rotate(panTilt);
    canvas.translate(-111, -112);

    final rightSleeve = Path()
      ..moveTo(107, 102)
      ..quadraticBezierTo(118, 107, 122, 115)
      ..lineTo(114, 121)
      ..quadraticBezierTo(109, 114, 105, 112)
      ..close();
    canvas.drawPath(rightSleeve, Paint()..color = const Color(0xFFFDF8F4));
    canvas.drawPath(rightSleeve, _stroke(2.0));

    // Gagang wajan
    canvas.drawLine(
      const Offset(115, 117),
      const Offset(131, 110),
      Paint()
        ..color = _outline
        ..strokeWidth = 7.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(115, 117),
      const Offset(131, 110),
      Paint()
        ..color = const Color(0xFF4D3933)
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );

    // Badan wajan 3D
    canvas.save();
    canvas.translate(145, 113);
    canvas.rotate(-0.22);
    // Sisi luar bawah wajan
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 3.2), width: 41, height: 17.5),
      Paint()..color = const Color(0xFF43312B),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 3.2), width: 41, height: 17.5),
      _stroke(1.9, const Color(0xFF3A2823)),
    );
    // Mulut atas & dasar dalam wajan
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 41, height: 15.5),
      Paint()..color = const Color(0xFF6A544B),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 0.8), width: 34.5, height: 11.2),
      Paint()..color = const Color(0xFF4B3730),
    );
    // Pantulan kilau hangat kecil di dalam wajan
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(-4, 0.2), width: 22, height: 7.5),
      math.pi * 0.9,
      math.pi * 0.45,
      false,
      _stroke(1.6, Colors.white.withValues(alpha: 0.45)),
    );
    canvas.drawCircle(
      const Offset(-3, 2.0),
      1.6,
      Paint()..color = const Color(0xFFF3AA48).withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      const Offset(5, -0.4),
      1.2,
      Paint()..color = const Color(0xFFF3AA48).withValues(alpha: 0.72),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 41, height: 15.5),
      _stroke(1.8, const Color(0xFF3A2823)),
    );
    canvas.restore();

    // Tangan peach memegang gagang wajan
    canvas.drawCircle(
      const Offset(115, 117),
      6.8,
      Paint()..color = const Color(0xFFFDD6B8),
    );
    canvas.drawCircle(const Offset(115, 117), 6.8, _stroke(2.0));
    canvas.restore();

    // --- Kepala, rambut, ekspresi, dan topi koki ---
    canvas.save();
    canvas.translate(90.5, 92);
    canvas.rotate(headTilt);
    canvas.translate(-90.5, -92);

    // Telinga kiri & kanan
    for (final cx in const [61.5, 119.5]) {
      canvas.drawCircle(
        Offset(cx, 73),
        6.8,
        Paint()..color = const Color(0xFFFDD6B8),
      );
      canvas.drawCircle(Offset(cx, 73), 6.8, _stroke(2.0));
      canvas.drawCircle(
        Offset(cx, 73),
        3.2,
        Paint()..color = const Color(0xFFF1B392).withValues(alpha: 0.7),
      );
    }

    // Rambut cokelat sisi belakang
    final hairBack = Path()
      ..addOval(
        Rect.fromCenter(center: const Offset(90.5, 65), width: 64, height: 42),
      );
    canvas.drawPath(hairBack, Paint()..color = const Color(0xFF6A3D27));
    canvas.drawPath(hairBack, _stroke(2.0));

    // Wajah chibi bulat hangat
    final faceRect = Rect.fromCenter(
      center: const Offset(90.5, 72.5),
      width: 55,
      height: 43,
    );
    canvas.drawOval(
      faceRect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.35),
          radius: 0.9,
          colors: [Color(0xFFFFE5CF), Color(0xFFF9C8A6)],
        ).createShader(faceRect),
    );
    canvas.drawOval(faceRect, _stroke(2.0));

    // Poni rambut cokelat melengkung
    final bangs = Path()
      ..moveTo(62, 65)
      ..quadraticBezierTo(62, 46, 90.5, 46)
      ..quadraticBezierTo(119, 46, 119, 65)
      ..quadraticBezierTo(112, 57, 105, 61.5)
      ..quadraticBezierTo(99, 55, 92, 62.5)
      ..quadraticBezierTo(84, 54.5, 76, 61.5)
      ..quadraticBezierTo(69, 56, 62, 65)
      ..close();
    canvas.drawPath(bangs, Paint()..color = const Color(0xFF6F422B));
    // Highlight halus di poni
    canvas.drawArc(
      const Rect.fromLTWH(74, 49, 18, 9),
      math.pi * 1.05,
      math.pi * 0.55,
      false,
      _stroke(1.8, const Color(0xFF935A3C)),
    );
    canvas.drawPath(bangs, _stroke(1.9));

    // Pipi merona
    final cheek = Paint()
      ..color = const Color(0xFFF29682).withValues(alpha: 0.62);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(72.5, 77.5),
        width: 10.5,
        height: 6.2,
      ),
      cheek,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(108.5, 77.5),
        width: 10.5,
        height: 6.2,
      ),
      cheek,
    );

    // Mata tersenyum melengkung (^ ^)
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(78, 72.5), width: 9.8, height: 8.5),
      math.pi * 1.08,
      math.pi * 0.84,
      false,
      _stroke(2.7),
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(103, 72.5), width: 9.8, height: 8.5),
      math.pi * 1.08,
      math.pi * 0.84,
      false,
      _stroke(2.7),
    );

    // Mulut senyum lebar + lidah merah muda
    final mouthPath = Path()
      ..moveTo(84.2, 76.5)
      ..quadraticBezierTo(90.5, 78.2, 96.8, 76.5)
      ..quadraticBezierTo(96.0, 86.2, 90.5, 86.2)
      ..quadraticBezierTo(85.0, 86.2, 84.2, 76.5)
      ..close();
    canvas.drawPath(mouthPath, Paint()..color = const Color(0xFFAE402F));
    canvas.save();
    canvas.clipPath(mouthPath);
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(90.5, 85.0),
        width: 9.8,
        height: 6.2,
      ),
      Paint()..color = const Color(0xFFF38F7B),
    );
    canvas.restore();
    canvas.drawPath(mouthPath, _stroke(1.7));

    // Topi koki mengembang dengan lipatan & pita
    canvas.save();
    canvas.translate(0, hatBounce);

    void drawHatCloud(Paint p, double grow) {
      canvas.drawCircle(Offset(68, 32), 14.5 + grow, p);
      canvas.drawCircle(Offset(113, 32), 14.5 + grow, p);
      canvas.drawCircle(Offset(90.5, 25), 18.0 + grow, p);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(64 - grow, 30, 53 + grow * 2, 16),
          const Radius.circular(6),
        ),
        p,
      );
    }

    // Pass 1: garis luar hangat menyatu
    drawHatCloud(Paint()..color = _outline, 2.0);
    // Pass 2: isi putih-krem halus
    drawHatCloud(Paint()..color = const Color(0xFFFFFCF9), 0.0);

    // Bayangan halus lipatan topi
    canvas.drawArc(
      const Rect.fromLTWH(76, 20, 12, 16),
      math.pi * 0.9,
      math.pi * 0.5,
      false,
      _stroke(1.5, const Color(0xFFDCC9BE)),
    );
    canvas.drawArc(
      const Rect.fromLTWH(94, 20, 12, 16),
      -math.pi * 0.4,
      math.pi * 0.5,
      false,
      _stroke(1.5, const Color(0xFFDCC9BE)),
    );

    // Pita topi melengkung di atas poni
    final bandPath = Path()
      ..moveTo(66.5, 42.5)
      ..quadraticBezierTo(90.5, 39.2, 114.5, 42.5)
      ..lineTo(114.5, 51.0)
      ..quadraticBezierTo(90.5, 47.4, 66.5, 51.0)
      ..close();
    canvas.drawPath(
      bandPath,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFF0E2D9)],
        ).createShader(const Rect.fromLTWH(66, 39, 49, 13)),
    );
    canvas.drawPath(bandPath, _stroke(1.9));

    canvas.restore(); // akhir hat bounce
    canvas.restore(); // akhir head tilt
    canvas.restore(); // akhir body bob
    canvas.restore(); // akhir scale
  }

  void _drawExcitementRays(Canvas canvas, double pulse) {
    final fill = Paint()
      ..color = const Color(0xFFFAB527).withValues(alpha: pulse);
    final edge = _stroke(1.0, const Color(0xFFD98718).withValues(alpha: pulse));

    const rays = <(double cx, double cy, double angle, double len)>[
      (31.0, 31.0, -2.55, 16.0),
      (36.0, 23.0, -2.18, 18.0),
      (27.0, 41.0, -2.92, 14.5),
    ];

    for (final r in rays) {
      final length = r.$4 * (0.86 + 0.16 * pulse);
      canvas.save();
      canvas.translate(r.$1, r.$2);
      canvas.rotate(r.$3);
      final pill = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, -2.3, length, 4.6),
        const Radius.circular(2.3),
      );
      canvas.drawRRect(pill, fill);
      canvas.drawRRect(pill, edge);
      canvas.restore();
    }
  }

  void _drawTomato(Canvas canvas, Offset center, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    // Tubuh tomat bulat
    final rect = Rect.fromCenter(center: Offset.zero, width: 24, height: 22);
    canvas.drawOval(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [Color(0xFFFF7A45), Color(0xFFE04523), Color(0xFFB92E14)],
        ).createShader(rect),
    );
    // Pantulan cahaya
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(-5.5, -3.5),
        width: 6.5,
        height: 4.0,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.42),
    );
    canvas.drawOval(rect, _stroke(1.6));

    // Kelopak daun hijau + tangkai
    final calyx = Path()
      ..moveTo(0, -9)
      ..lineTo(-5, -13)
      ..lineTo(-1.8, -10.5)
      ..lineTo(-8, -7)
      ..lineTo(-1.2, -7.8)
      ..lineTo(0, -15)
      ..lineTo(1.5, -8.5)
      ..lineTo(8, -7.5)
      ..lineTo(2.2, -10.5)
      ..lineTo(5.5, -13.5)
      ..close();
    canvas.drawPath(calyx, Paint()..color = const Color(0xFF5FA338));
    canvas.drawPath(calyx, _stroke(1.15, const Color(0xFF3E6B24)));

    canvas.restore();
  }

  void _drawGarlic(Canvas canvas, Offset center, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final garlic = Path()
      ..moveTo(-2.2, -14.5)
      ..quadraticBezierTo(-3.2, -8.5, -8.2, -4.5)
      ..cubicTo(-13.8, 0.2, -13.0, 9.8, -5.5, 11.2)
      ..quadraticBezierTo(0, 12.6, 5.5, 11.2)
      ..cubicTo(13.0, 9.8, 13.8, 0.2, 8.2, -4.5)
      ..quadraticBezierTo(3.2, -8.5, 2.2, -14.5)
      ..close();

    canvas.drawPath(
      garlic,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF3E9DE), Color(0xFFE0D1C3)],
        ).createShader(const Rect.fromLTWH(-14, -15, 28, 28)),
    );

    // Garis siung bawang putih
    canvas.drawArc(
      const Rect.fromLTWH(-6, -9, 10, 20),
      math.pi * 0.52,
      math.pi * 0.90,
      false,
      _stroke(1.15, const Color(0xFFCBB8AA)),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-4, -9, 10, 20),
      -math.pi * 0.42,
      math.pi * 0.90,
      false,
      _stroke(1.15, const Color(0xFFCBB8AA)),
    );
    canvas.drawPath(garlic, _stroke(1.5, const Color(0xFF8C7263)));

    // Ujung akar kecil di bawah
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, 11.5), width: 6.5, height: 3.5),
      0,
      math.pi,
      false,
      _stroke(1.4, const Color(0xFF8C7263)),
    );

    canvas.restore();
  }

  void _drawLeaf(Canvas canvas, Offset center, double scale, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.scale(scale);

    final leaf = Path()
      ..moveTo(-9.5, 0)
      ..quadraticBezierTo(0, -7.8, 9.5, 0)
      ..quadraticBezierTo(0, 7.8, -9.5, 0)
      ..close();

    canvas.drawPath(
      leaf,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8CD14E), Color(0xFF4F9632)],
        ).createShader(const Rect.fromLTWH(-10, -8, 20, 16)),
    );
    canvas.drawLine(
      const Offset(-8.5, 0),
      const Offset(8.5, 0),
      _stroke(1.1, const Color(0xFF396D20)),
    );
    canvas.drawPath(leaf, _stroke(1.25, const Color(0xFF3D7524)));

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ChefScenePainter oldDelegate) => false;
}

void _drawFourPointStar(
  Canvas canvas,
  Offset center,
  double radius,
  Color fillColor,
  Color strokeColor,
) {
  if (radius <= 0.2) return;
  final inner = radius * 0.34;
  final path = Path()
    ..moveTo(center.dx, center.dy - radius)
    ..quadraticBezierTo(
      center.dx + inner,
      center.dy - inner,
      center.dx + radius,
      center.dy,
    )
    ..quadraticBezierTo(
      center.dx + inner,
      center.dy + inner,
      center.dx,
      center.dy + radius,
    )
    ..quadraticBezierTo(
      center.dx - inner,
      center.dy + inner,
      center.dx - radius,
      center.dy,
    )
    ..quadraticBezierTo(
      center.dx - inner,
      center.dy - inner,
      center.dx,
      center.dy - radius,
    )
    ..close();
  canvas.drawPath(path, Paint()..color = fillColor);
  canvas.drawPath(
    path,
    Paint()
      ..color = strokeColor.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85,
  );
}
