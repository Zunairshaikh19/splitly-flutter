import 'package:flutter/material.dart';

class Group {
  const Group({
    required this.id,
    required this.name,
    required this.emoji,
    required this.memberIds,
    required this.color,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String emoji;
  final List<String> memberIds;
  final Color color;
  final DateTime createdAt;

  Group copyWith({List<String>? memberIds}) => Group(
        id: id,
        name: name,
        emoji: emoji,
        memberIds: memberIds ?? this.memberIds,
        color: color,
        createdAt: createdAt,
      );
}
