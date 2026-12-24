import 'package:flutter/material.dart';
import 'package:m_trace_mobile/core/constants/app_constants.dart';
import 'package:m_trace_mobile/core/constants/app_spacing.dart';
import 'package:m_trace_mobile/core/utils/responsive.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    super.key,
    this.appBar,
    this.maxWidth = AppConstants.maxContentWidth,
    this.scrollable = true,
    this.padding,
    this.bottomNavigationBar,
    this.floatingActionButton,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final double maxWidth;
  final bool scrollable;
  final EdgeInsetsGeometry? padding;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final horizontal = Responsive.horizontalPadding(context);
    final resolvedPadding = padding ??
        EdgeInsets.symmetric(
          horizontal: horizontal,
          vertical: AppSpacing.lg,
        );

    final constrainedBody = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: resolvedPadding,
          child: body,
        ),
      ),
    );

    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: scrollable
            ? SingleChildScrollView(child: constrainedBody)
            : constrainedBody,
      ),
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
    );
  }
}
