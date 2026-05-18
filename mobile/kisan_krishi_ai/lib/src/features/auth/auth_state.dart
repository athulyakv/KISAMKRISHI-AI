import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/network/dio_client.dart';
import 'models/auth_models.dart';
import 'services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return AuthService(dio);
});

final authControllerProvider =
    AsyncNotifierProvider<AuthController, UserAccount?>(AuthController.new);

class AuthController extends AsyncNotifier<UserAccount?> {
  AuthService get _service => ref.read(authServiceProvider);
  final _localAuth = LocalAuthentication();

  @override
  Future<UserAccount?> build() async {
    return Future.delayed(const Duration(milliseconds: 500), () async {
      final refresh = await _service.getRefreshToken();
      if (refresh == null) return null;

      try {
        final data = await _service.refreshToken(refresh).timeout(const Duration(seconds: 5));
        await _service.saveTokens(data['access_token'], data['refresh_token']);
        return await _service.getProfile();
      } catch (_) {
        return null;
      }
    }).timeout(const Duration(seconds: 8), onTimeout: () => null);
  }

  Future<bool> canUseBiometrics() async {
    final isAvailable = await _localAuth.canCheckBiometrics;
    final isDeviceSupported = await _localAuth.isDeviceSupported();
    return isAvailable && isDeviceSupported;
  }

  Future<void> biometricLogin() async {
    final authenticated = await _localAuth.authenticate(
      localizedReason: 'Please authenticate to login to KisanKrishi AI',
    );

    if (authenticated) {
      final refresh = await _service.getRefreshToken();
      if (refresh != null) {
        state = const AsyncLoading();
        state = await AsyncValue.guard(() async {
          final data = await _service.refreshToken(refresh);
          await _service.saveTokens(data['access_token'], data['refresh_token']);
          return await _service.getProfile();
        });
      } else {
        throw Exception('No saved session found for biometric login');
      }
    }
  }

  Future<void> sendOtp(String phone) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _service.sendOtp(phone);
      return state.value;
    });
  }

  Future<void> login({required String login, String? password, String? otp}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final data = await _service.login(login: login, password: password, otp: otp);
      await _service.saveTokens(data['access_token'], data['refresh_token']);
      return await _service.getProfile();
    });
  }

  Future<void> register(Map<String, dynamic> formData) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final data = await _service.register(formData);
      await _service.saveTokens(data['access_token'], data['refresh_token']);
      return await _service.getProfile();
    });
  }

  Future<void> googleLogin() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final data = await _service.googleLogin();
      await _service.saveTokens(data['access_token'], data['refresh_token']);
      return await _service.getProfile();
    });
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    state = await AsyncValue.guard(() async {
      final user = await _service.updateProfile(data);
      return user;
    });
  }

  Future<void> logout() async {
    final refresh = await _service.getRefreshToken();
    if (refresh != null) {
      await _service.logout(refresh);
    }
    state = const AsyncValue.data(null);
  }
}

