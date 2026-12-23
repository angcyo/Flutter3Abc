import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter3_basics/flutter3_basics.dart';

import '../flutter3_abc.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/23
///
/// 粒子文字效果
class ParticleTextAbc extends StatefulWidget {
  const ParticleTextAbc({super.key});

  @override
  State<ParticleTextAbc> createState() => _ParticleTextAbcState();
}

class _ParticleTextAbcState extends State<ParticleTextAbc>
    with BaseAbcStateMixin {
  @override
  WidgetList buildBodyList(BuildContext context) {
    return [
      DotMatrixLogo(text: "中国人👿").size(height: 100),
      DotMatrixLogo(text: "atcode").size(height: 200),
      DotMatrixLogo(text: "angcyo").size(height: 300),
      ParticleTextWidget().size(height: 100),
      /* ParticleTextWidget(text: "angcyo").size(height: 300),*/
      InteractiveParticleText().size(height: 100),
      /*AtomicLogoPage().size(height: 300),*/
    ];
  }
}

//--

class ParticleTextWidget extends StatefulWidget {
  const ParticleTextWidget({
    super.key,
    this.text = 'atcode',
    this.backgroundColor = const Color(0xFF10130F),
    this.foregroundColor = const Color(0xFFB8C97A),
    this.dotColor = const Color(0xFF777D70),
    this.duration = const Duration(seconds: 8),
  });

  final String text;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color dotColor;
  final Duration duration;

  @override
  State<ParticleTextWidget> createState() => _ParticleTextWidgetState();
}

class _ParticleTextWidgetState extends State<ParticleTextWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      /*size: Size(100, 200),*/
      painter: _ParticlePainter(
        animation: controller,
        text: widget.text,
        backgroundColor: widget.backgroundColor,
        foregroundColor: widget.foregroundColor,
        dotColor: widget.dotColor,
      ),
      /*child: const SizedBox.expand(),*/
    );
  }
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter({
    required this.animation,
    required this.text,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.dotColor,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final String text;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color dotColor;

  final math.Random random = math.Random(2026);

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * math.pi * 2;

    //canvas.drawColor(backgroundColor, BlendMode.src);

    final center = Offset(size.width / 2, size.height / 2);

    // 1. 点阵文字
    _drawDottedText(canvas, size, center);

    // 2. 环绕粒子
    _drawParticles(canvas, size, center, t);

    // 3. 中心圆环
    _drawCenterCircle(canvas, center, size, t);
  }

  /// 绘制点阵文字
  void _drawDottedText(Canvas canvas, Size size, Offset center) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size.height * 0.73,
          fontWeight: FontWeight.w600,
          fontFamily: 'monospace',
          letterSpacing: 1.5,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    final scale = math.min(1.0, size.width * 0.94 / textPainter.width);

    final textOffset = Offset(
      center.dx - textPainter.width * scale / 2,
      center.dy - textPainter.height * scale / 2,
    );

    canvas.save();

    canvas.translate(textOffset.dx, textOffset.dy);
    canvas.scale(scale);

    // 使用离屏图层生成文字 Alpha Mask
    canvas.saveLayer(
      Rect.fromLTWH(0, 0, textPainter.width, textPainter.height),
      Paint(),
    );

    textPainter.paint(canvas, Offset.zero);

    // 在文字轮廓内部绘制点阵
    const spacing = 5.0;
    const radius = 1.35;

    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..blendMode = BlendMode.srcIn;

    for (double y = 0; y < textPainter.height; y += spacing) {
      for (double x = 0; x < textPainter.width; x += spacing) {
        final distance = (x - textPainter.width / 2).abs();

        dotPaint.color = distance < 40
            ? foregroundColor.withValues(alpha: 0.85)
            : dotColor.withValues(alpha: 0.75);

        canvas.drawCircle(Offset(x, y), radius, dotPaint);
      }
    }

    canvas.restore();
    canvas.restore();
  }

  /// 绘制中心圆环
  void _drawCenterCircle(Canvas canvas, Offset center, Size size, double t) {
    final radius = size.height * 0.135;

    final paint = Paint()
      ..color = foregroundColor.withValues(alpha: 0.65 + 0.15 * math.sin(t))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, radius, paint);
  }

  /// 绘制环绕粒子
  void _drawParticles(Canvas canvas, Size size, Offset center, double t) {
    final baseRadius = size.height * 0.36;

    final paint = Paint()..style = PaintingStyle.fill;

    // 左右两侧粒子弧
    const count = 180;

    for (int i = 0; i < count; i++) {
      final side = i % 2 == 0 ? -1.0 : 1.0;
      final index = i ~/ 2;

      final progress = index / (count / 2);

      // 左右两侧分别形成弧形
      final angle = side < 0
          ? math.pi * (0.55 + progress * 0.90)
          : -math.pi * (0.45 + progress * 0.90);

      final phase = i * 12.9898;

      final radiusOffset =
          math.sin(phase + t * 1.5) * 7 + math.cos(phase * 0.7 + t) * 3;

      final radius = baseRadius + radiusOffset;

      final x = center.dx + math.cos(angle + t * 0.06) * radius;
      final y = center.dy + math.sin(angle + t * 0.06) * radius;

      final pulse = 0.65 + 0.35 * math.sin(t * 2 + phase);

      final dotRadius = 0.6 + pulse * 1.0;

      paint.color = foregroundColor.withValues(alpha: 0.35 + pulse * 0.55);

      canvas.drawCircle(Offset(x, y), dotRadius, paint);
    }

    // 内侧不规则螺旋粒子
    _drawSpiralParticles(canvas, center, size, t, paint);
  }

  /// 螺旋粒子
  void _drawSpiralParticles(
    Canvas canvas,
    Offset center,
    Size size,
    double t,
    Paint paint,
  ) {
    const count = 100;

    for (int i = 0; i < count; i++) {
      final progress = i / count;

      final angle = progress * math.pi * 4 + t * 0.35;

      final radius =
          size.height *
          (0.18 + progress * 0.23 + 0.025 * math.sin(t + i * 0.3));

      final x = center.dx + math.cos(angle) * radius;
      final y = center.dy + math.sin(angle) * radius;

      final alpha = (1 - progress * 0.5).clamp(0.0, 1.0);

      paint.color = foregroundColor.withValues(alpha: alpha * 0.7);

      canvas.drawCircle(Offset(x, y), 0.7 + (i % 3) * 0.35, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.text != text ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.foregroundColor != foregroundColor ||
        oldDelegate.dotColor != dotColor;
  }
}

//--

class InteractiveParticleText extends StatefulWidget {
  const InteractiveParticleText({
    super.key,
    this.text = 'atomcode',
    this.dotSpacing = 4.0,
    this.dotRadius = 1.15,
    this.interactionRadius = 42,
    this.strength = 5.0,
  });

  final String text;
  final double dotSpacing;
  final double dotRadius;
  final double interactionRadius;
  final double strength;

  @override
  State<InteractiveParticleText> createState() =>
      _InteractiveParticleTextState();
}

class _InteractiveParticleTextState extends State<InteractiveParticleText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  Offset? _mousePosition;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 399 / 103,
      child: MouseRegion(
        onHover: (event) {
          setState(() {
            _mousePosition = event.localPosition;
          });
        },
        onExit: (_) {
          setState(() {
            _mousePosition = null;
          });
        },
        child: CustomPaint(
          painter: _ParticleTextPainter(
            text: widget.text,
            mousePosition: _mousePosition,
            animation: _controller,
            dotSpacing: widget.dotSpacing,
            dotRadius: widget.dotRadius,
            interactionRadius: widget.interactionRadius,
            strength: widget.strength,
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _ParticleTextPainter extends CustomPainter {
  _ParticleTextPainter({
    required this.text,
    required this.mousePosition,
    required this.animation,
    required this.dotSpacing,
    required this.dotRadius,
    required this.interactionRadius,
    required this.strength,
  }) : super(repaint: animation);

  final String text;
  final Offset? mousePosition;
  final Animation<double> animation;

  final double dotSpacing;
  final double dotRadius;
  final double interactionRadius;
  final double strength;

  static const background = Color(0xFF10130F);
  static const normalColor = Color(0xFF777B73);
  static const activeColor = Color(0xFFC5D982);

  @override
  void paint(Canvas canvas, Size size) {
    //canvas.drawColor(background, BlendMode.src);

    // 1. 绘制默认点阵文字
    _drawText(canvas, size);

    // 2. 只有鼠标悬停时才产生交互效果
    final mouse = mousePosition;

    if (mouse != null) {
      final t = animation.value * math.pi * 2;

      // 覆盖鼠标附近原有文字
      _drawInteractionBackground(canvas, mouse);

      // 绘制环绕粒子
      _drawOrbitParticles(canvas, size, mouse, t);

      // 绘制中心准星
      _drawCursorCircle(canvas, mouse, t);
    }
  }

  /// 点阵文字
  void _drawText(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size.height * 0.70,
          fontWeight: FontWeight.w500,
          fontFamily: 'monospace',
          color: Colors.white,
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    tp.layout();

    final scale = math.min(1.0, size.width * 0.97 / tp.width);

    canvas.save();

    canvas.translate(
      (size.width - tp.width * scale) / 2,
      (size.height - tp.height * scale) / 2,
    );

    canvas.scale(scale);

    canvas.saveLayer(Rect.fromLTWH(0, 0, tp.width, tp.height), Paint());

    tp.paint(canvas, Offset.zero);

    final dotPaint = Paint()..blendMode = BlendMode.srcIn;

    for (double y = 0; y < tp.height; y += dotSpacing) {
      for (double x = 0; x < tp.width; x += dotSpacing) {
        dotPaint.color = normalColor.withValues(alpha: 0.85);

        canvas.drawCircle(Offset(x, y), dotRadius, dotPaint);
      }
    }

    canvas.restore();
    canvas.restore();
  }

  /// 鼠标周围的黑色遮罩
  void _drawInteractionBackground(Canvas canvas, Offset center) {
    canvas.drawCircle(
      center,
      interactionRadius * 0.82,
      Paint()..color = background,
    );
  }

  /// 鼠标周围的环形粒子
  void _drawOrbitParticles(Canvas canvas, Size size, Offset center, double t) {
    final paint = Paint()..style = PaintingStyle.fill;

    final random = math.Random(2026);

    const count = 150;

    for (int i = 0; i < count; i++) {
      final baseAngle = math.pi * 2 * i / count;

      // 角度扰动
      final angleNoise = (random.nextDouble() - 0.5) * 0.15;

      final angle = baseAngle + angleNoise + t * 0.08;

      // 半径扰动
      final radiusNoise = (random.nextDouble() - 0.5) * 13;

      final radius =
          interactionRadius + radiusNoise + math.sin(t + i * 0.25) * 2.5;

      // 让部分角度出现断裂，形成不完整粒子环
      final gap = math.sin(baseAngle * 3 + 0.5);

      if (gap > 0.93) {
        continue;
      }

      final position = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );

      final pulse = 0.5 + 0.5 * math.sin(t * 2 + i * 0.3);

      paint.color = activeColor.withValues(alpha: 0.35 + pulse * 0.65);

      final r = 0.6 + pulse * 1.0;

      canvas.drawCircle(position, r, paint);
    }

    // 内侧旋转粒子
    _drawInnerParticles(canvas, center, t, paint);
  }

  /// 内侧螺旋粒子
  void _drawInnerParticles(
    Canvas canvas,
    Offset center,
    double t,
    Paint paint,
  ) {
    const count = 70;

    for (int i = 0; i < count; i++) {
      final progress = i / count;

      final angle = progress * math.pi * 4 + t * 0.3;

      final radius = interactionRadius * (0.85 + progress * 0.2);

      final p = Offset(
        center.dx + math.cos(angle) * radius,
        center.dy + math.sin(angle) * radius,
      );

      paint.color = activeColor.withValues(alpha: 0.65);

      canvas.drawCircle(p, 0.7 + (i % 3) * 0.25, paint);
    }
  }

  /// 中心圆环
  void _drawCursorCircle(Canvas canvas, Offset center, double t) {
    final paint = Paint()
      ..color = activeColor.withValues(alpha: 0.65 + 0.1 * math.sin(t))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, interactionRadius * 0.42, paint);
  }

  @override
  bool shouldRepaint(covariant _ParticleTextPainter oldDelegate) {
    return oldDelegate.mousePosition != mousePosition ||
        oldDelegate.text != text ||
        oldDelegate.dotSpacing != dotSpacing ||
        oldDelegate.dotRadius != dotRadius;
  }
}

//--

class AtomicLogoPage extends StatefulWidget {
  const AtomicLogoPage({super.key});

  @override
  State<AtomicLogoPage> createState() => _AtomicLogoPageState();
}

class _AtomicLogoPageState extends State<AtomicLogoPage>
    with SingleTickerProviderStateMixin {
  // 鼠标当前位置（逻辑像素）
  Offset _mousePos = const Offset(-1000, -1000);
  bool _isHovering = false;
  // 当前动画平滑后的位置与激活权重
  Offset _smoothMouse = const Offset(-1000, -1000);
  double _hoverProgress = 0.0;

  late final AnimationController _ticker;

  // 排斥半径配置
  static const double _outerRadius = 95.0; // 影响外径
  static const double _innerRadius = 38.0; // 中心空洞半径

  @override
  void initState() {
    super.initState();
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _ticker.addListener(_onTick);
  }

  void _onTick() {
    if (!_isHovering) {
      // 鼠标移出时缓慢归位
      _hoverProgress = ui.lerpDouble(_hoverProgress, 0.0, 0.15)!;
    } else {
      _hoverProgress = ui.lerpDouble(_hoverProgress, 1.0, 0.2)!;
      _smoothMouse = Offset(
        ui.lerpDouble(_smoothMouse.dx, _mousePos.dx, 0.25)!,
        ui.lerpDouble(_smoothMouse.dy, _mousePos.dy, 0.25)!,
      );
    }
    setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C0A), // 深黑背景
      body: Center(
        child: MouseRegion(
          cursor: SystemMouseCursors.none,
          onHover: (event) {
            setState(() {
              _isHovering = true;
              _mousePos = event.localPosition;
            });
          },
          onExit: (event) {
            setState(() {
              _isHovering = false;
            });
          },
          child: GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _isHovering = true;
                _mousePos = details.localPosition;
              });
            },
            onPanEnd: (_) {
              setState(() {
                _isHovering = false;
              });
            },
            child: SizedBox(
              width: 820,
              height: 220,
              child: CustomPaint(
                painter: AtomicDotMatrixPainter(
                  text: 'atomiccode',
                  mousePos: _smoothMouse,
                  hoverAmount: _hoverProgress,
                  outerRadius: _outerRadius,
                  innerRadius: _innerRadius,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AtomicDotMatrixPainter extends CustomPainter {
  final String text;
  final Offset mousePos;
  final double hoverAmount;
  final double outerRadius;
  final double innerRadius;

  AtomicDotMatrixPainter({
    required this.text,
    required this.mousePos,
    required this.hoverAmount,
    required this.outerRadius,
    required this.innerRadius,
  });

  // 缓存生成的点阵坐标
  static List<Offset>? _cachedPoints;
  static Size? _cachedSize;

  // 通过离屏 Canvas 采样文字生成点阵
  Future<List<Offset>> _generateDotMatrix(Size size) async {
    if (_cachedPoints != null && _cachedSize == size) {
      return _cachedPoints!;
    }

    const double gridStep = 5.2; // 点间距
    final double dotSize = gridStep * 0.62; // 默认灰色方块/圆点大小

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(
      recorder,
      Rect.fromLTWH(0, 0, size.width, size.height),
    );

    // 使用等宽/几何感强的字体绘制采样遮罩
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 132,
          fontWeight: FontWeight.w700,
          letterSpacing: 6.0,
          color: Colors.white,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);

    final textOffset = Offset(
      (size.width - textPainter.width) / 2,
      (size.height - textPainter.height) / 2,
    );
    textPainter.paint(canvas, textOffset);

    final picture = recorder.endRecording();
    final img = picture.toImageSync(size.width.toInt(), size.height.toInt());
    final byteData = await img.toByteData(format: ui.ImageByteFormat.rawRgba);

    final points = <Offset>[];
    if (byteData != null) {
      final bytes = byteData.buffer.asUint8List();
      final int imgWidth = img.width;

      for (double y = 0; y < size.height; y += gridStep) {
        for (double x = 0; x < size.width; x += gridStep) {
          final int ix = x.round();
          final int iy = y.round();
          if (ix >= 0 && ix < img.width && iy >= 0 && iy < img.height) {
            final int alpha = bytes[iy * imgWidth + ix];
            if (alpha > 128) {
              points.add(Offset(x, y));
            }
          }
        }
      }
    }

    // 加粗边缘让点阵更饱满（类似图1的2格厚度）
    final Set<String> uniqueSet = {};
    final List<Offset> densePoints = [];
    for (final p in points) {
      final key = '${(p.dx / gridStep).round()}_${(p.dy / gridStep).round()}';
      if (uniqueSet.add(key)) {
        densePoints.add(p);
      }
    }

    _cachedPoints = densePoints;
    _cachedSize = size;
    return densePoints;
  }

  @override
  void paint(Canvas canvas, Size size) async {
    final points = await _generateDotMatrix(size);

    // 颜色定义
    const Color baseDotColor = Color(0xFF8A8D86); // 默认灰
    const Color activeDotColor = Color(0xFFD4F34A); // 荧光黄绿
    const Color ringColor = Color(0xFFB8D943);

    final Paint dotPaint = Paint()..style = PaintingStyle.fill;

    for (final p in points) {
      final double dist = (p - mousePos).distance;

      if (hoverAmount > 0.01 && dist < outerRadius * 1.35) {
        // 计算斥力权重 (0.0 ~ 1.0)
        double force = 0.0;
        if (dist < outerRadius) {
          force = 1.0 - (dist / outerRadius);
          // 平滑曲线
          force = math.pow(force, 1.4).toDouble() * hoverAmount;
        }

        // 计算位移方向：从鼠标中心向外推，并在内圈形成漩涡切向偏移
        final Offset dir = dist > 0.001
            ? (p - mousePos) / dist
            : const Offset(0, -1);
        // 切线方向向量
        final Offset tangent = Offset(-dir.dy, dir.dx);

        // 目标半径：内圈 -> 中心空心，外圈 -> 排斥推开
        final double targetRadius = innerRadius + (dist - innerRadius) * 0.45;
        final double radialShift = (targetRadius - dist) * force;

        // 切向旋转偏移（图2中环形扭曲感的关键）
        final double swirlShift =
            force * 22.0 * math.sin((dist / outerRadius) * math.pi);

        final Offset displaced = p + dir * radialShift + tangent * swirlShift;

        // 角度与拉伸：被推开的粒子变成沿环向拉长的胶囊状
        final double angle = math.atan2(dir.dy, dir.dx) + math.pi / 2;
        final double stretch = 1.0 + force * 1.8; // 拉长倍数

        // 颜色插值
        dotPaint.color = Color.lerp(
          baseDotColor,
          activeDotColor,
          force.clamp(0.0, 1.0),
        )!;

        canvas.save();
        canvas.translate(displaced.dx, displaced.dy);
        canvas.rotate(angle);
        // 绘制胶囊/椭圆粒子
        final double baseW = 2.8;
        final double baseH = 3.4;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: baseW * stretch,
              height: baseH,
            ),
            Radius.circular(baseW * 0.5),
          ),
          dotPaint,
        );
        canvas.restore();

        // 如果在内圈附近，绘制亮绿色粒子环效果
        if (dist < innerRadius * 1.25 &&
            dist > innerRadius * 0.65 &&
            hoverAmount > 0.2) {
          final double ringWeight =
              hoverAmount *
              (1.0 - (dist - innerRadius * 0.65).abs() / (innerRadius * 0.6))
                  .clamp(0.0, 1.0);
          dotPaint.color = activeDotColor.withOpacity(ringWeight * 0.9);
          canvas.drawCircle(
            p + dir * (6 * ringWeight),
            1.8 * ringWeight,
            dotPaint,
          );
        }
      } else {
        // 默认状态：灰白色小圆角方块
        dotPaint.color = baseDotColor;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: p, width: 3.0, height: 3.0),
            const Radius.circular(0.8),
          ),
          dotPaint,
        );
      }
    }

    // 绘制图2中心的细线空心圆环
    if (hoverAmount > 0.02) {
      final Paint ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = ringColor.withOpacity(hoverAmount * 0.9);

      canvas.drawCircle(mousePos, innerRadius * 0.72, ringPaint);

      // 外圈微弱光晕环
      final Paint outerGlowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = ringColor.withOpacity(hoverAmount * 0.25);
      canvas.drawCircle(mousePos, outerRadius * 0.92, outerGlowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AtomicDotMatrixPainter oldDelegate) {
    return oldDelegate.mousePos != mousePos ||
        oldDelegate.hoverAmount != hoverAmount;
  }
}

//--

/*/// 点阵字模：'#' 是一个点。宽 9 列；矮字母 10 行，d/t 为 14 行（底部对齐）。
const _glyphs = <String, List<String>>{
  'a': [
    '.######..',
    '.#######.',
    '......##.',
    '......##.',
    '.#######.',
    '########.',
    '##....##.',
    '##....##.',
    '########.',
    '.#######.',
  ],
  't': [
    '.........',
    '..##.....',
    '..##.....',
    '..##.....',
    '########.',
    '########.',
    '..##.....',
    '..##.....',
    '..##.....',
    '..##.....',
    '..##.....',
    '..##.....',
    '..###..##',
    '...#####.',
  ],
  'o': [
    '..#####..',
    '.#######.',
    '###...###',
    '##.....##',
    '##.....##',
    '##.....##',
    '##.....##',
    '###...###',
    '.#######.',
    '..#####..',
  ],
  'm': [
    '########.',
    '#########',
    '##..#..##',
    '##..#..##',
    '##..#..##',
    '##..#..##',
    '##..#..##',
    '##..#..##',
    '##..#..##',
    '##..#..##',
  ],
  'c': [
    '..######.',
    '.########',
    '###....##',
    '##.......',
    '##.......',
    '##.......',
    '##.......',
    '###....##',
    '.########',
    '..######.',
  ],
  'd': [
    '.......##',
    '.......##',
    '.......##',
    '.......##',
    '..#######',
    '.########',
    '###...###',
    '##.....##',
    '##.....##',
    '##.....##',
    '##.....##',
    '###...###',
    '.########',
    '..#######',
  ],
  'e': [
    '..#####..',
    '.#######.',
    '##.....##',
    '##.....##',
    '#########',
    '#########',
    '##.......',
    '###....#.',
    '.########',
    '..######.',
  ],
};

class Dot {
  Dot(this.home, this.seed) : pos = home;
  final Offset home; // 原始位置
  final double seed; // 固定随机数，让光环边缘不规则
  Offset pos;
  Offset velocity = Offset.zero;
}

/// 粒子模拟。继承 ChangeNotifier，用来直接驱动 CustomPainter 重绘。
class DotField extends ChangeNotifier {
  DotField(this.text);

  final String text;
  final List<Dot> dots = [];
  Offset? pointer;
  double pitch = 4; // 点间距
  Size _size = Size.zero;

  double get radius => pitch * 11; // 排斥半径

  void layout(Size size) {
    if (size == _size) return;
    _size = size;
    final cols = text.length * 11 - 2; // 每字 9 列 + 2 列间隔
    pitch = math.min(size.width / cols, size.height / 18);
    final left = (size.width - (cols - 1) * pitch) / 2;
    final top = (size.height - 13 * pitch) / 2;
    final random = math.Random(7);
    dots.clear();
    for (var i = 0; i < text.length; i++) {
      final rows = _glyphs[text[i]]!;
      final offsetY = 14 - rows.length; // 基线对齐
      for (var y = 0; y < rows.length; y++) {
        for (var x = 0; x < rows[y].length; x++) {
          if (rows[y][x] != '#') continue;
          final home = Offset(
            left + (i * 11 + x) * pitch,
            top + (offsetY + y) * pitch,
          );
          dots.add(Dot(home, random.nextDouble()));
        }
      }
    }
  }

  Offset _target(Dot dot) {
    final p = pointer;
    if (p == null) return dot.home;
    final delta = dot.home - p;
    final d = delta.distance;
    if (d >= radius) return dot.home;
    final dir = d < 0.001
        ? Offset.fromDirection(dot.seed * 2 * math.pi)
        : delta / d;
    // 把 [0, R) 压缩到 [0.72R, R)：中间留空，边缘连续不跳变
    final r =
        radius * 0.72 +
        d * 0.28 +
        (dot.seed - 0.5) * pitch * 3 * (1 - d / radius);
    return p + dir * r;
  }

  /// 固定步长推进一帧（1/60 秒）。返回 false 表示已经静止。
  bool step() {
    var moving = false;
    for (final dot in dots) {
      final target = _target(dot);
      // 弹簧拉力 + 阻尼（半隐式欧拉积分）
      dot.velocity = (dot.velocity + (target - dot.pos) * 0.12) * 0.76;
      dot.pos += dot.velocity;
      if (dot.velocity.distance > 0.02 || (target - dot.pos).distance > 0.05) {
        moving = true;
      } else {
        dot.pos = target;
        dot.velocity = Offset.zero;
      }
    }
    return moving;
  }

  void repaint() => notifyListeners();
}

class DotMatrixLogo extends StatefulWidget {
  const DotMatrixLogo({super.key});

  @override
  State<DotMatrixLogo> createState() => _DotMatrixLogoState();
}

class _DotMatrixLogoState extends State<DotMatrixLogo>
    with SingleTickerProviderStateMixin {
  final _field = DotField('atomcode');
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _pending = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
  }

  void _onTick(Duration elapsed) {
    // 累积真实时间，保证 60Hz 与 120Hz 屏幕上速度一致
    _pending += math.min((elapsed - _last).inMicroseconds / 1e6, 0.05);
    _last = elapsed;
    var moving = true;
    while (_pending >= 1 / 60) {
      moving = _field.step();
      _pending -= 1 / 60;
    }
    _field.repaint();
    if (!moving) _ticker.stop(); // 静止后停掉，省电
  }

  void _setPointer(Offset? position) {
    _field.pointer = position;
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _pending = 0;
      _ticker.start();
    }
    _field.repaint();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click, // 用画出来的圆环代替光标
      onHover: (e) => _setPointer(e.localPosition),
      onExit: (_) => _setPointer(null),
      // Listener 处理触摸和按住拖动
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => _setPointer(e.localPosition),
        onPointerMove: (e) => _setPointer(e.localPosition),
        onPointerUp: (e) {
          if (e.kind == PointerDeviceKind.touch) _setPointer(null);
        },
        onPointerCancel: (_) => _setPointer(null),
        child: LayoutBuilder(
          builder: (context, constraints) {
            _field.layout(constraints.biggest);
            return CustomPaint(
              size: constraints.biggest,
              painter: _DotPainter(_field),
            );
          },
        ),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.field) : super(repaint: field);

  final DotField field;
  static const _idle = Color(0xFF4B4E49);
  static const _active = Color(0xFFB5D96A);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final side = field.pitch * 0.72;
    for (final dot in field.dots) {
      // 偏离原位越远，颜色越接近高亮绿
      final t = ((dot.pos - dot.home).distance / (field.pitch * 2)).clamp(
        0.0,
        1.0,
      );
      paint.color = Color.lerp(_idle, _active, t)!;
      canvas.drawRect(
        Rect.fromCenter(center: dot.pos, width: side, height: side),
        paint,
      );
    }
    final p = field.pointer;
    if (p != null) {
      canvas.drawCircle(
        p,
        field.pitch * 4.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = _active.withAlpha(170),
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter oldDelegate) => oldDelegate.field != field;
}*/

//--2

/// 把任意文字渲染到离屏图片，再按网格采样生成点。
Future<({List<Dot> dots, double pitch})> sampleText(
  String text,
  Size size,
) async {
  const cell = 6; // 每个点对应 cell×cell 个像素
  const fontRows = 20; // 字号占多少行点，越大越精细
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: const TextStyle(
        fontFamily: 'monospace',
        fontSize: fontRows * cell * 1.0,
        fontWeight: FontWeight.bold,
        letterSpacing: cell * 2.0,
        color: Colors.white,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width.ceil();
  final height = painter.height.ceil();
  if (width == 0 || height == 0) {
    painter.dispose();
    return (dots: <Dot>[], pitch: 4.0);
  }

  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), Offset.zero);
  painter.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  picture.dispose();
  image.dispose();
  if (data == null) return (dots: <Dot>[], pitch: 4.0);

  // 一个格子的平均不透明度超过阈值，就生成一个点
  final cells = <Offset>[];
  for (var y = 0; y < height ~/ cell; y++) {
    for (var x = 0; x < width ~/ cell; x++) {
      var alpha = 0;
      for (var dy = 0; dy < cell; dy++) {
        for (var dx = 0; dx < cell; dx++) {
          final index = ((y * cell + dy) * width + x * cell + dx) * 4 + 3;
          alpha += data.getUint8(index);
        }
      }
      if (alpha / (cell * cell) > 100) {
        cells.add(Offset(x.toDouble(), y.toDouble()));
      }
    }
  }
  if (cells.isEmpty) return (dots: <Dot>[], pitch: 4.0);

  // 按实际点的包围盒缩放并居中
  var bounds = Rect.fromPoints(cells.first, cells.first);
  for (final c in cells) {
    bounds = bounds.expandToInclude(Rect.fromPoints(c, c));
  }
  final pitch = math.min(
    size.width / (bounds.width + 2),
    size.height / (bounds.height + 6),
  );
  final random = math.Random(7);
  final dots = [
    for (final c in cells)
      Dot(
        size.center(Offset.zero) + (c - bounds.center) * pitch,
        random.nextDouble(),
      ),
  ];
  return (dots: dots, pitch: pitch);
}

class Dot {
  Dot(this.home, this.seed) : pos = home;
  final Offset home; // 原始位置
  final double seed; // 固定随机数，让光环边缘不规则
  Offset pos;
  Offset velocity = Offset.zero;
}

/// 粒子模拟。继承 ChangeNotifier，用来直接驱动 CustomPainter 重绘。
class DotField extends ChangeNotifier {
  final List<Dot> dots = [];
  Offset? pointer;
  double pitch = 4; // 点间距

  double get radius => pitch * 11; // 排斥半径

  Offset _target(Dot dot) {
    final p = pointer;
    if (p == null) return dot.home;
    final delta = dot.home - p;
    final d = delta.distance;
    if (d >= radius) return dot.home;
    final dir = d < 0.001
        ? Offset.fromDirection(dot.seed * 2 * math.pi)
        : delta / d;
    // 把 [0, R) 压缩到 [0.72R, R)：中间留空，边缘连续不跳变
    final r =
        radius * 0.72 +
        d * 0.28 +
        (dot.seed - 0.5) * pitch * 3 * (1 - d / radius);
    return p + dir * r;
  }

  /// 固定步长推进一帧（1/60 秒）。返回 false 表示已经静止。
  bool step() {
    var moving = false;
    for (final dot in dots) {
      final target = _target(dot);
      // 弹簧拉力 + 阻尼（半隐式欧拉积分）
      dot.velocity = (dot.velocity + (target - dot.pos) * 0.12) * 0.76;
      dot.pos += dot.velocity;
      if (dot.velocity.distance > 0.02 || (target - dot.pos).distance > 0.05) {
        moving = true;
      } else {
        dot.pos = target;
        dot.velocity = Offset.zero;
      }
    }
    return moving;
  }

  void repaint() => notifyListeners();
}

class DotMatrixLogo extends StatefulWidget {
  const DotMatrixLogo({super.key, required this.text});

  final String text;

  @override
  State<DotMatrixLogo> createState() => _DotMatrixLogoState();
}

class _DotMatrixLogoState extends State<DotMatrixLogo>
    with SingleTickerProviderStateMixin {
  final _field = DotField();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _pending = 0;
  (String, Size)? _key; // 文字或尺寸变化时才重新采样
  int _generation = 0; // 丢弃过期的异步结果

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    // 字体（如 Web 端的中文回退字体）加载完成后重新采样
    PaintingBinding.instance.systemFonts.addListener(_onFontsChanged);
  }

  void _onFontsChanged() => setState(() => _key = null);

  Future<void> _rebuildDots(String text, Size size) async {
    final generation = ++_generation;
    final result = await sampleText(text, size);
    if (!mounted || generation != _generation) return;
    _field.dots
      ..clear()
      ..addAll(result.dots);
    _field.pitch = result.pitch;
    _setPointer(_field.pointer);
  }

  void _onTick(Duration elapsed) {
    // 累积真实时间，保证 60Hz 与 120Hz 屏幕上速度一致
    _pending += math.min((elapsed - _last).inMicroseconds / 1e6, 0.05);
    _last = elapsed;
    var moving = true;
    while (_pending >= 1 / 60) {
      moving = _field.step();
      _pending -= 1 / 60;
    }
    _field.repaint();
    if (!moving) _ticker.stop(); // 静止后停掉，省电
  }

  void _setPointer(Offset? position) {
    _field.pointer = position;
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _pending = 0;
      _ticker.start();
    }
    _field.repaint();
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onFontsChanged);
    _ticker.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.none, // 用画出来的圆环代替光标
      onHover: (e) => _setPointer(e.localPosition),
      onExit: (_) => _setPointer(null),
      // Listener 处理触摸和按住拖动
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => _setPointer(e.localPosition),
        onPointerMove: (e) => _setPointer(e.localPosition),
        onPointerUp: (e) {
          if (e.kind == PointerDeviceKind.touch) _setPointer(null);
        },
        onPointerCancel: (_) => _setPointer(null),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final key = (widget.text, constraints.biggest);
            if (key != _key) {
              _key = key;
              _rebuildDots(widget.text, constraints.biggest);
            }
            return CustomPaint(
              size: constraints.biggest,
              painter: _DotPainter(_field),
            );
          },
        ),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter(this.field) : super(repaint: field);

  final DotField field;
  static const _idle = Color(0xFF4B4E49);
  static const _active = Color(0xFFB5D96A);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final side = field.pitch * 0.72;
    for (final dot in field.dots) {
      // 偏离原位越远，颜色越接近高亮绿
      final t = ((dot.pos - dot.home).distance / (field.pitch * 2)).clamp(
        0.0,
        1.0,
      );
      paint.color = Color.lerp(_idle, _active, t)!;
      canvas.drawRect(
        Rect.fromCenter(center: dot.pos, width: side, height: side),
        paint,
      );
    }
    final p = field.pointer;
    if (p != null) {
      canvas.drawCircle(
        p,
        field.pitch * 4.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = _active.withAlpha(170),
      );
    }
  }

  @override
  bool shouldRepaint(_DotPainter oldDelegate) => oldDelegate.field != field;
}
