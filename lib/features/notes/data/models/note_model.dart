import 'package:json_annotation/json_annotation.dart';

import '../../domain/entities/note.dart';

part 'note_model.g.dart';

@JsonSerializable()
class NoteModel extends Note {
  const NoteModel({
    required super.id,
    required super.title,
    required super.content,
    required super.tags,
    required super.createdAt,
    required super.updatedAt,
    super.summary,
    super.attachments,
    this.syncStatus = SyncStatus.notSynced,
  });

  final SyncStatus syncStatus;

  factory NoteModel.fromJson(Map<String, dynamic> json) =>
      _$NoteModelFromJson(json);

  Map<String, dynamic> toJson() => _$NoteModelToJson(this);

  factory NoteModel.fromEntity(Note note) {
    return NoteModel(
      id: note.id,
      title: note.title,
      content: note.content,
      tags: note.tags,
      createdAt: note.createdAt,
      updatedAt: note.updatedAt,
      summary: note.summary,
      attachments: note.attachments,
    );
  }

  @override
  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? summary,
    List<String>? attachments,
    SyncStatus? syncStatus,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      summary: summary ?? this.summary,
      attachments: attachments ?? this.attachments,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'tags': tags.join(','),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'summary': summary,
      'attachments': attachments?.join(','),
      'sync_status': syncStatus.index,
    };
  }

  factory NoteModel.fromMap(Map<String, dynamic> map) {
    return NoteModel(
      id: map['id'] as String,
      title: map['title'] as String,
      content: map['content'] as String,
      tags: (map['tags'] as String)
          .split(',')
          .where((tag) => tag.isNotEmpty)
          .toList(),
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      summary: map['summary'] as String?,
      attachments: map['attachments'] != null
          ? (map['attachments'] as String)
              .split(',')
              .where((attachment) => attachment.isNotEmpty)
              .toList()
          : null,
      syncStatus: SyncStatus.values[map['sync_status'] as int],
    );
  }
}

enum SyncStatus {
  synced,
  notSynced,
  pendingSync,
  syncError,
}
