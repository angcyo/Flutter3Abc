import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter3_basics/flutter3_basics.dart';

import '../flutter3_abc.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/24
///
class RgbToHslAbc extends StatefulWidget {
  const RgbToHslAbc({super.key});

  @override
  State<RgbToHslAbc> createState() => _RgbToHslAbcState();
}

class _RgbToHslAbcState extends State<RgbToHslAbc> with BaseAbcStateMixin {
  // 唯一数据源：HSLA。RGBA 每次由它推导。
  Hsla hsla = const Hsla(210, 0.8, 0.55, 1);

  void _setHsl(Hsla v) => setState(() => hsla = v);
  void _setRgb(Rgba v) => setState(() => hsla = v.toHsla(hsla));

  @override
  WidgetList buildBodyList(BuildContext context) {
    final c = hsla.toRgba();
    final Hsla(:h, :s, :l, :a) = hsla;
    final r = c.r.round(), g = c.g.round(), b = c.b.round();
    String hex(int v) => v.toRadixString(16).padLeft(2, '0').toUpperCase();
    final alpha = (a * 255).round();
    final alphaText = a.toStringAsFixed(2);

    final codes = {
      'CSS RGBA': 'rgba($r, $g, $b, $alphaText)',
      'CSS HSLA':
          'hsla(${h.round()}, ${(s * 100).round()}%, ${(l * 100).round()}%, $alphaText)',
      'CSS HEX / RGBA': '#${hex(r)}${hex(g)}${hex(b)}${hex(alpha)}',
      'CSS HEX / ARGB': '#${hex(alpha)}${hex(r)}${hex(g)}${hex(b)}',
      'Flutter / ARGB': 'Color(0x${hex(alpha)}${hex(r)}${hex(g)}${hex(b)})',
    };

    final titleStyle = Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold);
    final bodyStyle = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold);
    return [
      // 预览：棋盘格用来看清透明度
      SizedBox(
        height: 160,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CustomPaint(
            painter: Checker(),
            child: ColoredBox(color: c.toColor()),
          ),
        ),
      ),
      for (final e in codes.entries)
        ListTile(
          dense: true,
          title: Text(e.value, style: bodyStyle),
          subtitle: Text(e.key),
          trailing: const Icon(Icons.copy, size: 18),
          onTap: () {
            Clipboard.setData(ClipboardData(text: e.value));
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('已复制 ${e.value}')));
          },
        ),
      const Divider(),
      Text(' RGB👇 / 红（R）、绿（G）、蓝（B）三个颜色通道', style: titleStyle),
      ChannelSlider('R', c.r, 255, '$r', [
        Rgba(0, c.g, c.b, 1).toColor(),
        Rgba(255, c.g, c.b, 1).toColor(),
      ], (v) => _setRgb(Rgba(v, c.g, c.b, a))),
      ChannelSlider('G', c.g, 255, '$g', [
        Rgba(c.r, 0, c.b, 1).toColor(),
        Rgba(c.r, 255, c.b, 1).toColor(),
      ], (v) => _setRgb(Rgba(c.r, v, c.b, a))),
      ChannelSlider('B', c.b, 255, '$b', [
        Rgba(c.r, c.g, 0, 1).toColor(),
        Rgba(c.r, c.g, 255, 1).toColor(),
      ], (v) => _setRgb(Rgba(c.r, c.g, v, a))),
      Text(' HSL👇 / 色相（Hue）、饱和度（Saturation）和亮度（Lightness）', style: titleStyle),
      ChannelSlider('H', h, 360, '${h.round()}°', [
        for (var i = 0; i <= 6; i++) Hsla(i * 60.0, s, l, 1).toRgba().toColor(),
      ], (v) => _setHsl(Hsla(v, s, l, a))),
      ChannelSlider('S', s, 1, '${(s * 100).round()}%', [
        Hsla(h, 0, l, 1).toRgba().toColor(),
        Hsla(h, 1, l, 1).toRgba().toColor(),
      ], (v) => _setHsl(Hsla(h, v, l, a))),
      ChannelSlider('L', l, 1, '${(l * 100).round()}%', [
        for (final x in [0.0, 0.5, 1.0]) Hsla(h, s, x, 1).toRgba().toColor(),
      ], (v) => _setHsl(Hsla(h, s, v, a))),
      Text(' 不透明度👇 / 0.0:	完全透明 / 1.0:	完全不透明', style: titleStyle),
      ChannelSlider('A', a, 1, alphaText, [
        Rgba(c.r, c.g, c.b, 0).toColor(),
        Rgba(c.r, c.g, c.b, 1).toColor(),
      ], (v) => _setHsl(Hsla(h, s, l, v))),
    ];
  }
}

// ───────────── 颜色模型与转换 ─────────────

/// r/g/b: 0–255，a: 0–1。内部用 double，避免来回转换时累积舍入误差。
class Rgba {
  const Rgba(this.r, this.g, this.b, this.a);
  final double r, g, b, a;

  Color toColor() => Color.fromRGBO(r.round(), g.round(), b.round(), a);

  /// [keep] 用于灰/黑/白：此时色相（或饱和度）无法从 RGB 推出，沿用旧值。
  Hsla toHsla([Hsla keep = const Hsla(0, 0, 0, 1)]) {
    final rn = r / 255, gn = g / 255, bn = b / 255;
    final mx = math.max(rn, math.max(gn, bn));
    final mn = math.min(rn, math.min(gn, bn));
    final d = mx - mn;
    final l = (mx + mn) / 2;

    if (d < 1e-9) {
      final isEdge = l < 1e-9 || l > 1 - 1e-9; // 纯黑或纯白
      return Hsla(keep.h, isEdge ? keep.s : 0, l, a);
    }

    final s = (d / (1 - (2 * l - 1).abs())).clamp(0.0, 1.0).toDouble();
    final double sector;
    if (mx == rn) {
      sector = ((gn - bn) / d) % 6;
    } else if (mx == gn) {
      sector = (bn - rn) / d + 2;
    } else {
      sector = (rn - gn) / d + 4;
    }
    return Hsla(sector * 60, s, l, a);
  }
}

/// h: 0–360，s/l/a: 0–1
class Hsla {
  const Hsla(this.h, this.s, this.l, this.a);
  final double h, s, l, a;

  Rgba toRgba() {
    final amp = s * math.min(l, 1 - l);
    double channel(int n) {
      final k = (n + h / 30) % 12;
      final w = math.max(-1.0, math.min(1.0, math.min(k - 3, 9 - k)));
      return (l - amp * w) * 255;
    }

    return Rgba(channel(0), channel(8), channel(4), a);
  }
}

/// 轨道渐变 = 只改变这一个通道时会得到的颜色
class ChannelSlider extends StatelessWidget {
  const ChannelSlider(
    this.label,
    this.value,
    this.max,
    this.text,
    this.colors,
    this.onChanged, {
    super.key,
  });
  final String label, text;
  final double value, max;
  final List<Color> colors;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 20, child: Text(label)).insets(left: kH),
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 12,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: LinearGradient(colors: colors),
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: Colors.transparent,
                  inactiveTrackColor: Colors.transparent,
                  overlayShape: const RoundSliderOverlayShape(
                    overlayRadius: 24,
                  ),
                ),
                child: Slider(
                  // 浮点误差可能略微越界，需要 clamp
                  value: value.clamp(0.0, max).toDouble(),
                  max: max,
                  semanticFormatterCallback: (_) => '$label $text',
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(text, textAlign: .end),
        ).insets(right: kH),
      ],
    );
  }
}

class Checker extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cell = 12.0;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final dark = Paint()..color = const Color(0xFFCCCCCC);
    for (var y = 0; y * cell < size.height; y++) {
      for (var x = y % 2; x * cell < size.width; x += 2) {
        canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), dark);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
