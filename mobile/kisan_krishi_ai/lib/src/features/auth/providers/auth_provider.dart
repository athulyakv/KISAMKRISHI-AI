import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart'; // Assuming this exists or will be created
import '../models/auth_models.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  final dio = ref.watch(dioClientProvider);
  return AuthService(dio);
});

class AuthNotifier extends StateNotifier<AsyncValue<UserAccount?>> {
  final AuthService _service;

  AuthNotifier(this._service) : super(const AsyncValue.loading()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = const AsyncValue.loading();
    try {
      final refresh = await _service.getRefreshToken();
      if (refresh == null) {
        state = const AsyncValue.data(null);
        return;
      }

      // Try refresh or just get profile if access token is still valid
      final data = await _service.refreshToken(refresh);
      await _service.saveTokens(data['access_token'], data['refresh_token']);
      
      final user = await _service.getProfile();
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> login({required String login, String? password, String? otp}) async {
    state = const AsyncValue.loading();
    try {
      final data = await _service.login(login: login, password: password, otp: otp);
      await _service.saveTokens(data['access_token'], data['refresh_token']);
      
      final user = await _service.getProfile();
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> googleLogin() async {
    state = const AsyncValue.loading();
    try {
      final data = await _service.googleLogin();
      await _service.saveTokens(data['access_token'], data['refresh_token']);
      
      final user = await _service.getProfile();
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> register(Map<String, dynamic> formData) async {
    state = const AsyncValue.loading();
    try {
      final data = await _service.register(formData);
      await _service.saveTokens(data['access_token'], data['refresh_token']);
      
      final user = await _service.getProfile();
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      final user = await _service.updateProfile(data);
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> logout() async {
    final refresh = await _service.getRefreshToken();
    if (refresh != null) {
      await _service.logout(refresh);
    }
    state = const AsyncValue.data(null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserAccount?>>((ref) {
  return AuthNotifier(ref.watch(authServiceProvider));
});
