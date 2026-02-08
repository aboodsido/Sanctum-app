import 'dart:convert';

import '../../domain/entities/secure_note.dart';

/// Model class for SecureNote with JSON serialization
class SecureNoteModel extends SecureNote {
  const SecureNoteModel({
    required super.id,
    required super.title,
    required super.content,
    required super.createdAt,
    required super.updatedAt,
    required super.category,
  });

  /// Convert from entity to model
  factory SecureNoteModel.fromEntity(SecureNote note) {
    return SecureNoteModel(
      id: note.id,
      title: note.title,
      content: note.content,
      createdAt: note.createdAt,
      updatedAt: note.updatedAt,
      category: note.category,
    );
  }

  /// Convert from JSON
  factory SecureNoteModel.fromJson(Map<String, dynamic> json) {
    return SecureNoteModel(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      category: NoteCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => NoteCategory.other,
      ),
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'category': category.name,
    };
  }

  /// Convert model to entity
  SecureNote toEntity() {
    return SecureNote(
      id: id,
      title: title,
      content: content,
      createdAt: createdAt,
      updatedAt: updatedAt,
      category: category,
    );
  }

  /// Encode list of models to JSON string
  static String encodeList(List<SecureNoteModel> notes) {
    return jsonEncode(notes.map((note) => note.toJson()).toList());
  }

  /// Decode JSON string to list of models
  static List<SecureNoteModel> decodeList(String jsonString) {
    if (jsonString.isEmpty) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => SecureNoteModel.fromJson(json)).toList();
  }
}
