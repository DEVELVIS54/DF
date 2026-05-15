// lib/models/conversation.dart
class Conversation {
  final int id;
  final String titre;
  final String createdAt;
  final String updatedAt;

  const Conversation({
    required this.id,
    required this.titre,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
    id: json['id'] as int,
    titre: json['titre'] as String,
    createdAt: json['created_at'] as String,
    updatedAt: json['updated_at'] as String,
  );
}