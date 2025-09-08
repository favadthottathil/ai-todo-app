import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

abstract class NoteEvent extends Equatable {
  const NoteEvent();

  @override
  List<Object?> get props => [];
}

class GetNotes extends NoteEvent {}

class CreateNoteEvent extends NoteEvent {
  final Note note;

  const CreateNoteEvent(this.note);

  @override
  List<Object?> get props => [note];
}

class UpdateNoteEvent extends NoteEvent {
  final Note note;

  const UpdateNoteEvent(this.note);

  @override
  List<Object?> get props => [note];
}

class DeleteNoteEvent extends NoteEvent {
  final String id;

  const DeleteNoteEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class GenerateSummaryEvent extends NoteEvent {
  final String content;

  const GenerateSummaryEvent(this.content);

  @override
  List<Object?> get props => [content];
}

class SyncNotesEvent extends NoteEvent {}
