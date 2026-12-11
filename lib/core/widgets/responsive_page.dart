// ignore_for_file: deprecated_member_use

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_theme.dart';

/// The page body of every screen: safe area, side padding, and a scroll view
/// that fills the height when the content is short.
class ResponsivePage extends StatelessWidget {
  const ResponsivePage({
    super.key,
    required this.children,
    this.centerVertically = false,
    this.topPadding,
  });

  final List<Widget> children;

  /// True for short screens that sit in the middle of the page.
  final bool centerVertically;

  final double? topPadding;

  @override
  Widget build(BuildContext context) {
    final horizontal = AppSpacing.page.w;
    final vertical = topPadding ?? AppSpacing.lg.h;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final available = math.max(
            0.0,
            constraints.maxHeight - vertical * 2,
          );
          return SingleChildScrollView(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: horizontal,
              vertical: vertical,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: available,
                maxWidth: math.max(0.0, constraints.maxWidth - horizontal * 2),
              ),
              child: Column(
                mainAxisAlignment: centerVertically
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.max,
                children: children,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A gap between elements. Only for vertical space.
class AppGap extends StatelessWidget {
  const AppGap(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(height: size.h);
}
