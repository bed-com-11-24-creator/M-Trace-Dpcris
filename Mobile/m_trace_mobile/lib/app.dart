import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/core/constants/app_constants.dart';
import 'package:m_trace_mobile/core/routing/app_router.dart';
import 'package:m_trace_mobile/core/theme/app_theme.dart';

class MTraceApp extends ConsumerWidget {
  const MTraceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
