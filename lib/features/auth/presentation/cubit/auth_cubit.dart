import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/utils/validators.dart';
import '../../data/auth_repository.dart';
import '../../domain/auth_models.dart';

enum AuthStatus { initial, unauthenticated, otpSent, authenticated, error }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.selectedRole = UserRole.customer,
    this.onboardingSeen = false,
    this.pendingPhone = '',
    this.user,
    this.loading = false,
    this.errorKey,
    this.emergencyAlarmEnabled = true,
  });

  final AuthStatus status;
  final UserRole selectedRole;
  final bool onboardingSeen;
  final String pendingPhone;
  final UserProfile? user;
  final bool loading;
  final String? errorKey;
  final bool emergencyAlarmEnabled;

  AuthState copyWith({
    AuthStatus? status,
    UserRole? selectedRole,
    bool? onboardingSeen,
    String? pendingPhone,
    UserProfile? user,
    bool clearUser = false,
    bool? loading,
    String? errorKey,
    bool clearError = false,
    bool? emergencyAlarmEnabled,
  }) =>
      AuthState(
        status: status ?? this.status,
        selectedRole: selectedRole ?? this.selectedRole,
        onboardingSeen: onboardingSeen ?? this.onboardingSeen,
        pendingPhone: pendingPhone ?? this.pendingPhone,
        user: clearUser ? null : (user ?? this.user),
        loading: loading ?? this.loading,
        errorKey: clearError ? null : (errorKey ?? this.errorKey),
        emergencyAlarmEnabled: emergencyAlarmEnabled ?? this.emergencyAlarmEnabled,
      );

  @override
  List<Object?> get props => [
        status,
        selectedRole,
        onboardingSeen,
        pendingPhone,
        user,
        loading,
        errorKey,
        emergencyAlarmEnabled,
      ];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo, this._prefs)
      : super(AuthState(
          onboardingSeen: _prefs.getBool(_onboardingKey) ?? false,
          emergencyAlarmEnabled: _prefs.getBool(_alarmKey) ?? true,
        ));

  final AuthRepository _repo;
  final SharedPreferences _prefs;

  static const _onboardingKey = 'onboarding_seen';
  static const _alarmKey = 'emergency_alarm';

  void selectRole(UserRole role) {
    final u = state.user;
    emit(state.copyWith(
      selectedRole: role,
      user: u?.copyWith(role: role),
      clearError: true,
    ));
  }

  Future<void> completeOnboarding() async {
    await _prefs.setBool(_onboardingKey, true);
    emit(state.copyWith(onboardingSeen: true));
  }

  Future<bool> sendOtp(String rawPhone) async {
    if (!Validators.egyptianPhone(rawPhone)) {
      emit(state.copyWith(errorKey: 'invalid_phone'));
      return false;
    }
    final normalized = Validators.normalizePhone(rawPhone);
    emit(state.copyWith(loading: true, clearError: true));
    try {
      await _repo.sendOtp(normalized);
      emit(state.copyWith(
        loading: false,
        status: AuthStatus.otpSent,
        pendingPhone: normalized,
      ));
      return true;
    } catch (_) {
      emit(state.copyWith(loading: false, errorKey: 'otp_send_failed'));
      return false;
    }
  }

  Future<bool> verifyOtp(String code) async {
    if (!Validators.otp(code)) {
      emit(state.copyWith(errorKey: 'invalid_otp'));
      return false;
    }
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final user = await _repo.verifyOtp(state.pendingPhone, code, state.selectedRole);
      emit(state.copyWith(
        loading: false,
        status: AuthStatus.authenticated,
        user: user,
      ));
      return true;
    } catch (_) {
      emit(state.copyWith(loading: false, errorKey: 'invalid_otp'));
      return false;
    }
  }

  Future<void> signInWithGoogle() async {
    emit(state.copyWith(loading: true, clearError: true));
    final user = await _repo.signInWithGoogle(state.selectedRole);
    emit(state.copyWith(
      loading: false,
      status: AuthStatus.authenticated,
      user: user,
    ));
  }

  Future<void> enterAsGuest() async {
    final user = await _repo.signInAsGuest(state.selectedRole);
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      user: user,
      clearError: true,
    ));
  }

  void switchRole(UserRole target) {
    final u = state.user;
    emit(state.copyWith(
      selectedRole: target,
      user: u?.copyWith(role: target),
    ));
  }

  void addSavedAddress(String address) {
    final u = state.user;
    if (u == null || address.trim().isEmpty) return;
    emit(state.copyWith(
      user: u.copyWith(savedAddresses: [...u.savedAddresses, address.trim()]),
    ));
  }

  void toggleEmergencyAlarm(bool enabled) {
    _prefs.setBool(_alarmKey, enabled);
    emit(state.copyWith(emergencyAlarmEnabled: enabled));
  }

  void rewardLoyaltyPoints(int delta) {
    final u = state.user;
    if (u == null || u.isGuest) return;
    emit(state.copyWith(
      user: u.copyWith(
        completedOrders: u.completedOrders + 1,
        loyaltyPoints: u.loyaltyPoints + delta,
      ),
    ));
  }

  Future<void> logout() async {
    await _repo.signOut();
    emit(AuthState(
      status: AuthStatus.unauthenticated,
      onboardingSeen: state.onboardingSeen,
      selectedRole: UserRole.customer,
      emergencyAlarmEnabled: state.emergencyAlarmEnabled,
    ));
  }
}
