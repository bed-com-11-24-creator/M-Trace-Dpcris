import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:m_trace_mobile/core/routing/app_routes.dart';
import 'package:m_trace_mobile/features/authentication/screens/role_selection_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/complaints_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/consumer_dashboard_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/consumer_parcel_detail_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/consumer_profile_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/help_assistant_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/identity_verification_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/my_parcels_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/notifications_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/satisfaction_rating_screen.dart';
import 'package:m_trace_mobile/features/consumer/screens/track_parcel_screen.dart';
import 'package:m_trace_mobile/features/field_agent/screens/field_agent_dashboard_screen.dart';
import 'package:m_trace_mobile/features/field_agent/screens/parcel_detail_screen.dart';
import 'package:m_trace_mobile/features/field_agent/screens/parcel_list_screen.dart';
import 'package:m_trace_mobile/features/field_agent/screens/pending_sync_screen.dart';
import 'package:m_trace_mobile/features/field_agent/screens/recent_activity_screen.dart';
import 'package:m_trace_mobile/features/field_agent/screens/register_parcel_screen.dart';
import 'package:m_trace_mobile/features/field_agent/screens/scan_qr_screen.dart';
import 'package:m_trace_mobile/features/field_agent/screens/update_status_screen.dart';
import 'package:m_trace_mobile/features/officer/screens/alert_detail_screen.dart';
import 'package:m_trace_mobile/features/officer/screens/alert_evidence_screen.dart';
import 'package:m_trace_mobile/features/officer/screens/alerts_list_screen.dart';
import 'package:m_trace_mobile/features/officer/screens/officer_activity_screen.dart';
import 'package:m_trace_mobile/features/officer/screens/officer_dashboard_screen.dart';
import 'package:m_trace_mobile/features/officer/screens/officer_mfa_screen.dart';
import 'package:m_trace_mobile/shared/widgets/app_scaffold.dart';
import 'package:m_trace_mobile/shared/widgets/error_state_view.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.roleSelection,
    routes: [
      GoRoute(
        path: AppRoutes.roleSelection,
        name: 'roleSelection',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.fieldAgent,
        name: 'fieldAgent',
        builder: (context, state) => const FieldAgentDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.fieldAgentRegister,
        name: 'fieldAgentRegister',
        builder: (context, state) => const RegisterParcelScreen(),
      ),
      GoRoute(
        path: AppRoutes.fieldAgentParcels,
        name: 'fieldAgentParcels',
        builder: (context, state) => const ParcelListScreen(),
      ),
      GoRoute(
        path: '/field-agent/parcels/:trackingCode',
        name: 'fieldAgentParcelDetail',
        builder: (context, state) => ParcelDetailScreen(
          trackingCode: state.pathParameters['trackingCode'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.fieldAgentUpdateStatus,
        name: 'fieldAgentUpdateStatus',
        builder: (context, state) => UpdateStatusScreen(
          initialTrackingCode: state.uri.queryParameters['code'],
        ),
      ),
      GoRoute(
        path: AppRoutes.fieldAgentScan,
        name: 'fieldAgentScan',
        builder: (context, state) => const ScanQrScreen(),
      ),
      GoRoute(
        path: AppRoutes.fieldAgentPendingSync,
        name: 'fieldAgentPendingSync',
        builder: (context, state) => const PendingSyncScreen(),
      ),
      GoRoute(
        path: AppRoutes.fieldAgentActivities,
        name: 'fieldAgentActivities',
        builder: (context, state) => const RecentActivityScreen(),
      ),
      GoRoute(
        path: AppRoutes.consumer,
        name: 'consumer',
        builder: (context, state) => const ConsumerDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.consumerTrack,
        name: 'consumerTrack',
        builder: (context, state) => TrackParcelScreen(
          initialCode: state.uri.queryParameters['code'],
        ),
      ),
      GoRoute(
        path: AppRoutes.consumerParcels,
        name: 'consumerParcels',
        builder: (context, state) => const MyParcelsScreen(),
      ),
      GoRoute(
        path: '/consumer/parcels/:trackingCode',
        name: 'consumerParcelDetail',
        builder: (context, state) => ConsumerParcelDetailScreen(
          trackingCode: state.pathParameters['trackingCode'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.consumerVerify,
        name: 'consumerVerify',
        builder: (context, state) => IdentityVerificationScreen(
          nextTrackingCode: state.uri.queryParameters['next'],
        ),
      ),
      GoRoute(
        path: AppRoutes.consumerComplaints,
        name: 'consumerComplaints',
        builder: (context, state) => ComplaintsScreen(
          initialTrackingCode: state.uri.queryParameters['code'],
        ),
      ),
      GoRoute(
        path: AppRoutes.consumerNotifications,
        name: 'consumerNotifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: AppRoutes.consumerRatings,
        name: 'consumerRatings',
        builder: (context, state) => const SatisfactionRatingScreen(),
      ),
      GoRoute(
        path: AppRoutes.consumerProfile,
        name: 'consumerProfile',
        builder: (context, state) => const ConsumerProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.consumerHelp,
        name: 'consumerHelp',
        builder: (context, state) => const HelpAssistantScreen(),
      ),
      GoRoute(
        path: AppRoutes.officer,
        name: 'officer',
        builder: (context, state) => const OfficerMfaScreen(),
      ),
      GoRoute(
        path: AppRoutes.officerDashboard,
        name: 'officerDashboard',
        builder: (context, state) => const OfficerDashboardScreen(),
      ),
      GoRoute(
        path: AppRoutes.officerAlerts,
        name: 'officerAlerts',
        builder: (context, state) => const AlertsListScreen(),
      ),
      GoRoute(
        path: '/officer/alerts/:alertId',
        name: 'officerAlertDetail',
        builder: (context, state) => AlertDetailScreen(
          alertId: state.pathParameters['alertId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/officer/alerts/:alertId/evidence',
        name: 'officerAlertEvidence',
        builder: (context, state) => AlertEvidenceScreen(
          alertId: state.pathParameters['alertId'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.officerActivity,
        name: 'officerActivity',
        builder: (context, state) => const OfficerActivityScreen(),
      ),
    ],
    errorBuilder: (context, state) {
      return AppScaffold(
        body: ErrorStateView(
          title: 'Page not found',
          message: 'The route "${state.uri}" does not exist in this prototype.',
          retryLabel: 'Return Home',
          onRetry: () => context.go(AppRoutes.roleSelection),
        ),
      );
    },
  );
});
