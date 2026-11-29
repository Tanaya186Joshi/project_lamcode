import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'auth_service.dart';

class ChatMessage {
  final bool fromLam;
  final String text;
  final bool failed;
  const ChatMessage(this.fromLam, this.text, {this.failed = false});

  Map<String, String> toJson() => {
        'role': fromLam ? 'assistant' : 'user',
        'content': text,
      };
}

/// Talks to the server's "Ask Mr. Lam" endpoint. The AI key and the
/// no-full-code rules live on the server; this only sends the conversation.
class LamChatService {
  /// The conversation survives closing and reopening the chat (until logout).
  static final List<ChatMessage> history = [];
  static int? _historyOwner;

  static List<ChatMessage> historyForCurrentUser() {
    final id = AuthService.currentStudent?.id;
    if (id != _historyOwner) {
      history.clear();
      _historyOwner = id;
    }
    return history;
  }

  static Future<String> send(List<ChatMessage> conversation) async {
    final messages = conversation.where((m) => !m.failed).map((m) => m.toJson()).toList();
    final trimmed = messages.length > 16 ? messages.sublist(messages.length - 16) : messages;
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/api/lam/chat'),
            headers: AuthService.authHeaders(),
            body: jsonEncode({'messages': trimmed}),
          )
          .timeout(const Duration(seconds: 45));
      final data = jsonDecode(r.body) as Map<String, dynamic>;
      if (data['success'] == true) return (data['reply'] ?? '') as String;
      throw ChatException((data['message'] ?? 'Mr. Lam could not answer.') as String);
    } on ChatException {
      rethrow;
    } catch (_) {
      throw const ChatException('Cannot reach the server. Is the backend running (npm start)?');
    }
  }
}

class ChatException implements Exception {
  final String message;
  const ChatException(this.message);
  @override
  String toString() => message;
}
