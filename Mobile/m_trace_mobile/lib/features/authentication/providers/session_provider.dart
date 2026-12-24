import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m_trace_mobile/shared/models/app_result.dart';
import 'package:m_trace_mobile/shared/models/app_user.dart';
import 'package:m_trace_mobile/shared/models/user_role.dart';
import 'package:m_trace_mobile/shared/providers/repository_providers.dart';
import 'package:m_trace_mobile/shared/repositories/auth_repository.dart';

class SessionState {
  const SessionState({
    this.activeUser,
    this.isLoading = false,
    this.errorMessage,
  });

  final AppUser? activeUser;
  final bool isLoading;
  final String? errorMessage;

  SessionState copyWith({
    AppUser? activeUser,
    bool clearUser = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SessionState(
      activeUser: clearUser ? null : (activeUser ?? this.activeUser),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SessionNotifier extends StateNotifier<SessionState> {
  SessionNotifier(this._authRepository) : super(const SessionState());

  final AuthRepository _authRepository;

  Future<bool> selectRole(UserRole role) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _authRepository.getDemoUserForRole(role);
    switch (result) {
      case AppSuccess<AppUser>(:final data):
        state = SessionState(activeUser: data);
        return true;
      case AppFailure<AppUser>(:final message):
        state = state.copyWith(isLoading: false, errorMessage: message);
        return false;
    }
  }

  Future<void> clearSession() async {
    await _authRepository.signOut();
    state = const SessionState();
  }
}

final sessionProvider =
    StateNotifierProvider<SessionNotifier, SessionState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return SessionNotifier(authRepository);
});
