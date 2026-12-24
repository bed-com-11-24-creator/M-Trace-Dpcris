import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:m_trace_mobile/app.dart';
import 'package:m_trace_mobile/core/constants/app_strings.dart';
import 'package:m_trace_mobile/core/theme/app_theme.dart';
import 'package:m_trace_mobile/features/consumer/screens/track_parcel_screen.dart';
import 'package:m_trace_mobile/features/field_agent/screens/field_agent_dashboard_screen.dart';
import 'package:m_trace_mobile/features/officer/screens/officer_mfa_screen.dart';

void main() {
  testWidgets('renders role selection screen with all three roles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MTraceApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.prototypeNoticeTitle), findsOneWidget);
    expect(find.text(AppStrings.roleSelectionTitle), findsOneWidget);
    expect(find.text(AppStrings.fieldAgentTitle), findsOneWidget);
    expect(find.text(AppStrings.consumerTitle), findsOneWidget);
    expect(find.text(AppStrings.officerTitle), findsOneWidget);
  });

  testWidgets('renders field agent dashboard actions and offline toggle', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const FieldAgentDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Register Parcel'), findsOneWidget);
    expect(find.text('Scan QR Code'), findsOneWidget);
    expect(find.text('My Parcels'), findsOneWidget);
    expect(find.text('Update Status'), findsOneWidget);
    expect(find.text('Pending Sync'), findsWidgets);
    expect(find.text('Recent Activities'), findsWidgets);
  });

  testWidgets('renders consumer 5-stage vertical tracking timeline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const TrackParcelScreen(initialCode: 'MW-LLW24019'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Parcel Registration'), findsOneWidget);
    expect(find.text('Collection'), findsOneWidget);
    expect(find.text('In Transit'), findsOneWidget);
    expect(find.text('Arrival at Destination Hub'), findsOneWidget);
    expect(find.text('Delivery'), findsOneWidget);
  });

  testWidgets('renders officer simulated MFA verification screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OfficerMfaScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Officer MFA Verification'), findsOneWidget);
    expect(find.text('Verify and Open Dashboard'), findsOneWidget);
  });
}
