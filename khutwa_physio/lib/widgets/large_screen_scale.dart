import 'package:flutter/material.dart';

/// Enlarges the whole interface on tablets.
///
/// The screens are designed for phones; laid out at an iPad's full width
/// they come out tiny and stretched. Here the app is laid out as if the
/// screen were [_designWidth] wide and scaled up to fill it. Phones,
/// foldables and narrow iPad split-view windows are left alone.
class LargeScreenScale extends StatelessWidget {
  const LargeScreenScale({super.key, required this.child});

  final Widget child;

  static const double _designWidth = 680;

  static double scaleFor(Size size) => size.shortestSide > _designWidth ? size.shortestSide / _designWidth : 1;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final scale = scaleFor(media.size);
    // Same tree either way, so resizing the window never resets the app.
    return FittedBox(
      fit: BoxFit.fill,
      child: SizedBox.fromSize(
        size: media.size / scale,
        child: MediaQuery(
          data: media.copyWith(
            size: media.size / scale,
            devicePixelRatio: media.devicePixelRatio * scale,
            padding: media.padding / scale,
            viewPadding: media.viewPadding / scale,
            viewInsets: media.viewInsets / scale,
            systemGestureInsets: media.systemGestureInsets / scale,
          ),
          child: child,
        ),
      ),
    );
  }
}
