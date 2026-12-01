import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter3_app/flutter3_app.dart';

import '../flutter3_abc.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/11/30
///
/// [PointerEvent] 手势事件
class PointerAbc extends StatefulWidget {
  const PointerAbc({super.key});

  @override
  State<PointerAbc> createState() => _PointerAbcState();
}

class _PointerAbcState extends State<PointerAbc> with BaseAbcStateMixin {
  /// 数据矩形
  final _rect = Rect.fromLTWH($screenWidth / 3, $screenHeight / 3, 100, 30);

  /// 参考原点
  Offset get _rectOrigin => Alignment.bottomCenter.withinRect(_rect);

  //--

  /// 按下位置
  Offset _downPosition = Offset.zero;

  /// 按下移动偏移
  Offset _downMoveOffset = Offset.zero;

  @override
  Widget buildAbc(BuildContext context) {
    return paintWidget((canvas, size) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()
          ..color = Colors.redAccent
          ..strokeWidth = 2
          ..style = .stroke,
      );

      canvas.drawRect(
        _rect,
        Paint()
          ..color = Colors.redAccent
          ..style = .stroke,
      );

      final p1 = _rectOrigin;
      final p2 = p1 + _downMoveOffset;
      _drawCircleInfo(
        canvas,
        CircleInfo.fromPoints(
          p1,
          p2,
          /*sagitta: 1,*/
          clockwise: true,
        ),
        Colors.blueAccent,
      );
      _drawCircleInfo(
        canvas,
        CircleInfo.fromPoints(
          p1,
          p2,
          /*sagitta: 100,*/
          clockwise: false,
        ),
        Colors.greenAccent,
      );
      _drawCircleInfo(
        canvas,
        CircleInfo.fromPointsSameX(p1, p2),
        Colors.purpleAccent,
      );
      _drawCircleInfo(
        canvas,
        CircleInfo.fromPointsSameY(p1, p2),
        Colors.pinkAccent,
      );

      //--
    }, size: Size(double.infinity, 600)).gesture(
      onTapDown: (details) {
        _downPosition = details.localPosition;
        _downMoveOffset = details.localPosition - _rectOrigin;
        updateState();
      },
      onTapMove: (details) {
        debugger();
      },
      onPanUpdate: (details) {
        _downMoveOffset = details.localPosition - _rectOrigin;
        updateState();
      },
      onTapUp: (details) {
        //debugger();
      },
    );
  }

  void _drawCircleInfo(Canvas canvas, CircleInfo circleInfo, Color color) {
    //--
    canvas.drawCircle(
      circleInfo.center,
      5,
      Paint()
        ..color = color
        ..style = .stroke,
    );
    canvas.drawCircle(
      circleInfo.center,
      circleInfo.radius,
      Paint()
        ..color = color
        ..style = .stroke,
    );
    canvas.drawText(
      circleInfo.radiusSide.toDigits(),
      offset: circleInfo.center,
      fontSize: 12,
      textColor: color,
    );
  }
}
