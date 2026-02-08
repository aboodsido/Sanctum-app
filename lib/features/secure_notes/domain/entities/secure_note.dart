import 'package:equatable/equatable.dart';

/// Represents a secure note entity
class SecureNote extends Equatable {
  final String id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;
  final NoteCategory category;

  const SecureNote({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    required this.category,
  });

  SecureNote copyWith({
    String? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? updatedAt,
    NoteCategory? category,
  }) {
    return SecureNote(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    content,
    createdAt,
    updatedAt,
    category,
  ];
}

/// Categories for organizing notes
enum NoteCategory {
  password,
  bankAccount,
  creditCard,
  personalInfo,
  other;

  String get displayName {
    switch (this) {
      case NoteCategory.password:
        return 'Password';
      case NoteCategory.bankAccount:
        return 'Bank Account';
      case NoteCategory.creditCard:
        return 'Credit Card';
      case NoteCategory.personalInfo:
        return 'Personal Info';
      case NoteCategory.other:
        return 'Other';
    }
  }

  String get emoji {
    switch (this) {
      case NoteCategory.password:
        return '🔑';
      case NoteCategory.bankAccount:
        return '🏦';
      case NoteCategory.creditCard:
        return '💳';
      case NoteCategory.personalInfo:
        return '👤';
      case NoteCategory.other:
        return '📝';
    }
  }
}
