import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../auth/auth_state.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? imagePath;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.imagePath,
  });
}

class ChatState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? error;

  ChatState({this.messages = const [], this.isLoading = false, this.error});

  ChatState copyWith({List<ChatMessage>? messages, bool? isLoading, String? error}) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final Ref _ref;
  ChatNotifier(this._ref) : super(ChatState(messages: [
    ChatMessage(
      text: 'வணக்கம்! நான் KisanKrishi AI (Gemini). உங்களுக்கு எப்படி உதவ முடியும்?',
      isUser: false,
      timestamp: DateTime.now(),
    ),
  ]));

  static const _baseUrl = 'http://127.0.0.1:8000';

  Future<void> sendMessage(String text, {XFile? imageFile}) async {
    final userMsg = ChatMessage(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
      imagePath: imageFile?.path,
    );
    
    state = state.copyWith(
      messages: [...state.messages, userMsg],
      isLoading: true,
      error: null,
    );

    try {
      String? imageB64;
      if (imageFile != null) {
        final bytes = await imageFile.readAsBytes();
        imageB64 = base64Encode(bytes);
      }

      final token = await _ref.read(authServiceProvider).getAccessToken();
      final headers = {
        'Content-Type': 'application/json',
      };
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }

      final res = await http.post(
        Uri.parse('$_baseUrl/ai/chat'),
        headers: headers,
        body: jsonEncode({
          'message': text,
          'language': 'ta',
          'image_b64': imageB64,
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final reply = data['reply'];
        final botMsg = ChatMessage(text: reply, isUser: false, timestamp: DateTime.now());
        state = state.copyWith(
          messages: [...state.messages, botMsg],
          isLoading: false,
        );
      } else {
        debugPrint('CHAT_ERROR: ${res.statusCode} - ${res.body}');
        throw Exception('Server Error: ${res.statusCode} - ${res.body}');
      }
    } catch (e) {
      debugPrint('CHAT_EXCEPTION: $e');
      state = state.copyWith(
        isLoading: false,
        error: 'தொடர்பு கொள்ள முடியவில்லை. மீண்டும் முயற்சிக்கவும். (Error: $e)',
      );
    }
  }
}

final chatProvider = StateNotifierProvider<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(ref);
});

