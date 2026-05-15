// lib/providers/chat_provider.dart
import 'package:flutter/foundation.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../services/api_service.dart';

class ChatProvider extends ChangeNotifier {
  final ApiService _api;

  ChatProvider(this._api);

  List<Conversation> _conversations = [];
  List<Message> _messages = [];
  int? _currentConversationId;
  String? _currentTitre;
  bool _isLoading = false;
  bool _isTyping = false;
  String? _error;

  List<Conversation> get conversations => _conversations;
  List<Message> get messages => _messages;
  int? get currentConversationId => _currentConversationId;
  String? get currentTitre => _currentTitre;
  bool get isLoading => _isLoading;
  bool get isTyping => _isTyping;
  String? get error => _error;
  Future<void> loadConversations() async {
    try {
      final list = await _api.getList('/conversations/');
      _conversations = list
          .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadMessages(int conversationId) async {
    _isLoading = true;
    _currentConversationId = conversationId;
    notifyListeners();
    try {
      final list = await _api.getList('/conversations/$conversationId/messages/');
      _messages = list
          .map((e) => Message.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> sendMessage(String question) async {
    _isTyping = true;
    _error = null;
    // Afficher le message utilisateur immédiatement
    _messages = [
      ..._messages,
      Message(
        id: DateTime.now().millisecondsSinceEpoch,
        role: 'user',
        contenu: question,
        createdAt: DateTime.now().toIso8601String(),
      ),
    ];
    notifyListeners();
    try {
      final data = await _api.post('/ask/', {
        'question': question,
        'conversation_id': _currentConversationId,
      });
      _currentConversationId ??= data['conversation_id'] as int;
      _currentTitre = data['titre_conversation'] as String?;
      await loadMessages(_currentConversationId!);
      await loadConversations();
    } catch (e) {
      _error = e.toString();
      // Retirer le message optimiste si erreur
      _messages = _messages.where((m) => m.role == 'assistant').toList();
    }
    _isTyping = false;
    notifyListeners();
  }

  Future<void> deleteConversation(int id) async {
    try {
      await _api.delete('/conversations/$id/');
      _conversations.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  void newConversation() {
    _currentConversationId = null;
    _currentTitre = null;
    _messages = [];
    _error = null;
    notifyListeners();
  }
}
