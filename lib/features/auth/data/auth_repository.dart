import '../domain/auth_models.dart';

abstract class AuthRepository {
  Future<void> sendOtp(String normalizedPhone);
  Future<UserProfile> verifyOtp(String normalizedPhone, String code, UserRole role);
  Future<UserProfile> signInWithGoogle(UserRole role);
  Future<UserProfile> signInAsGuest(UserRole role);
  Future<void> signOut();
}

class MockAuthRepository implements AuthRepository {
  @override
  Future<void> sendOtp(String normalizedPhone) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
  }

  @override
  Future<UserProfile> verifyOtp(String normalizedPhone, String code, UserRole role) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (code.length != 6 && code != '1234') {
      throw Exception('invalid_otp');
    }
    return UserProfile(
      id: 'usr-ahmed-01',
      name: 'أحمد عبد الرحمن',
      phone: '+20 0$normalizedPhone',
      role: role,
    );
  }

  @override
  Future<UserProfile> signInWithGoogle(UserRole role) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return UserProfile(
      id: 'usr-google-01',
      name: 'أحمد عبد الرحمن',
      phone: '+20 010 9876 5432',
      role: role,
    );
  }

  @override
  Future<UserProfile> signInAsGuest(UserRole role) async {
    return UserProfile(
      id: 'usr-guest',
      name: 'زائر طريقك',
      phone: '',
      role: role,
      isGuest: true,
      completedOrders: 0,
      loyaltyPoints: 0,
    );
  }

  @override
  Future<void> signOut() async {}
}
