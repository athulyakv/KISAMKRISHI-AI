import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/auth_models.dart';

class AuthService {
  final Dio _dio;
  final _storage = const FlutterSecureStorage();
  final _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    clientId: 'YOUR_GOOGLE_CLIENT_ID.apps.googleusercontent.com', // Replace with real ID
  );

  AuthService(this._dio);

  Future<Map<String, dynamic>> login({required String login, String? password, String? otp}) async {
    final response = await _dio.post('/auth/login', data: {
      'login': login,
      if (password != null) 'password': password,
      if (otp != null) 'otp': otp,
    });
    return response.data;
  }

  Future<void> sendOtp(String phone) async {
    await _dio.post('/auth/send-otp', queryParameters: {'phone': phone});
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final response = await _dio.post('/auth/register', data: data);
    return response.data;
  }

  Future<Map<String, dynamic>> googleLogin() async {
    final account = await _googleSignIn.signIn();
    if (account == null) throw Exception('Google sign in cancelled');
    
    final auth = await account.authentication;
    final response = await _dio.post('/auth/google-login', data: {
      'id_token': auth.idToken,
    });
    return response.data;
  }

  Future<UserAccount> getProfile() async {
    final response = await _dio.get('/auth/profile');
    return UserAccount.fromJson(response.data);
  }

  Future<UserAccount> updateProfile(Map<String, dynamic> data) async {
    final response = await _dio.put('/auth/profile', data: data);
    return UserAccount.fromJson(response.data);
  }

  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post('/auth/logout', data: {'refresh_token': refreshToken});
    } finally {
      await _storage.deleteAll();
      await _googleSignIn.signOut();
    }
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    final response = await _dio.post('/auth/refresh-token', data: {
      'refresh_token': refreshToken,
    });
    return response.data;
  }

  // Token storage helpers
  Future<void> saveTokens(String access, String refresh) async {
    await _storage.write(key: 'access_token', value: access);
    await _storage.write(key: 'refresh_token', value: refresh);
  }

  Future<String?> getAccessToken() => _storage.read(key: 'access_token');
  Future<String?> getRefreshToken() => _storage.read(key: 'refresh_token');
}
