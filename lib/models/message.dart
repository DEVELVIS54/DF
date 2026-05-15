// lib/models/message.dart
class Message {
  final int id;
  final String role;
  final String contenu;
  final String createdAt;

  const Message({
    required this.id,
    required this.role,
    required this.contenu,
    required this.createdAt,
  });

  bool get isUser => role == 'user';

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json['id'] as int,
    role: json['role'] as String,
    contenu: json['contenu'] as String,
    createdAt: json['created_at'] as String,
  );
}