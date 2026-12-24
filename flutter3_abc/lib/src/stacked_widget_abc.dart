import 'package:flutter/material.dart';
import 'package:flutter3_app/flutter3_app.dart';

import '../flutter3_abc.dart';

///
/// @author <a href="mailto:angcyo@126.com">angcyo</a>
/// @date 2026/12/24
///
/// 堆叠布局abc
class StackedWidgetAbc extends StatefulWidget {
  const StackedWidgetAbc({super.key});

  @override
  State<StackedWidgetAbc> createState() => _StackedWidgetAbcState();
}

class _StackedWidgetAbcState extends State<StackedWidgetAbc>
    with BaseAbcStateMixin {
  @override
  WidgetList buildBodyList(BuildContext context) {
    final overlayState = Overlay.of(context, rootOverlay: true);
    return [
      [
        GradientButton.min(
          child: "显示StackedToast(top)-reset".text(),
          onTap: () {
            count = 0;
            StackedToast.show(
              overlayState,
              generateText().text(useDefStyle: false).insets(all: kX),
            );
          },
        ),
        GradientButton.min(
          child: "显示StackedToast(top)".text(),
          onTap: () {
            StackedToast.show(
              overlayState,
              generateText().text(useDefStyle: false).insets(all: kX),
            );
          },
        ),
        GradientButton.min(
          child: "显示StackedToast(center)".text(),
          onTap: () {
            StackedToast.show(
              overlayState,
              generateText().text(useDefStyle: false).insets(all: kX),
              position: .center,
            );
          },
        ),
        GradientButton.min(
          child: "显示StackedToast(bottom)".text(),
          onTap: () {
            StackedToast.show(
              overlayState,
              generateText().text(useDefStyle: false).insets(all: kX),
              position: .bottom,
            );
          },
        ),
        //--
        GradientButton.min(
          child: "显示Toast(top)".text(),
          onTap: () {
            toast(generateText().text(useDefStyle: false), position: .top);
          },
        ).insets(left: kX),
        GradientButton.min(
          child: "显示Toast(center)".text(),
          onTap: () {
            toast(generateText().text(useDefStyle: false), position: .center);
          },
        ),
        GradientButton.min(
          child: "显示Toast(bottom)".text(),
          onTap: () {
            toast(generateText().text(useDefStyle: false), position: .bottom);
          },
        ),
        GradientButton.min(
          child: "显示Toast(bottom).background".text(),
          onTap: () {
            toast(
              generateText().text(useDefStyle: false),
              position: .bottom,
              background: Colors.white,
            );
          },
        ),
      ].flowLayout(gap: kM)!.insets(all: kL),
    ];
  }

  int count = 0;
  String generateText() {
    return '当前已是最新版本' * (++count);
  }
}
