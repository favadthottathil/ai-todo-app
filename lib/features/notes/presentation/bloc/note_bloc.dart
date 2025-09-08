import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/repositories/note_repository.dart';
import 'note_event.dart';
import 'note_state.dart';

@injectable
class NoteBloc extends Bloc<NoteEvent, NoteState> {
  final NoteRepository repository;

  NoteBloc(this.repository) : super(NoteInitial()) {
    on<GetNotes>(_onGetNotes);
    on<CreateNoteEvent>(_onCreateNote);
    on<UpdateNoteEvent>(_onUpdateNote);
    on<DeleteNoteEvent>(_onDeleteNote);
    on<GenerateSummaryEvent>(_onGenerateSummary);
    on<SyncNotesEvent>(_onSyncNotes);
  }

  Future<void> _onGetNotes(GetNotes event, Emitter<NoteState> emit) async {
    emit(NoteLoading());
    final result = await repository.getNotes();
    result.fold(
      (failure) => emit(NoteError(failure.message)),
      (notes) => emit(NotesLoaded(notes)),
    );
  }

  Future<void> _onCreateNote(
      CreateNoteEvent event, Emitter<NoteState> emit) async {
    emit(NoteLoading());
    final result = await repository.createNote(event.note);
    result.fold(
      (failure) => emit(NoteError(failure.message)),
      (note) => emit(NoteCreated(note)),
    );
  }

  Future<void> _onUpdateNote(
      UpdateNoteEvent event, Emitter<NoteState> emit) async {
    emit(NoteLoading());
    final result = await repository.updateNote(event.note);
    result.fold(
      (failure) => emit(NoteError(failure.message)),
      (note) => emit(NoteUpdated(note)),
    );
  }

  Future<void> _onDeleteNote(
      DeleteNoteEvent event, Emitter<NoteState> emit) async {
    emit(NoteLoading());
    final result = await repository.deleteNote(event.id);
    result.fold(
      (failure) => emit(NoteError(failure.message)),
      (_) => emit(NoteDeleted(event.id)),
    );
  }

  Future<void> _onGenerateSummary(
      GenerateSummaryEvent event, Emitter<NoteState> emit) async {
    emit(NoteLoading());
    final result = await repository.generateSummary(event.content);
    result.fold(
      (failure) => emit(NoteError(failure.message)),
      (summary) => emit(const NotesLoaded(
          [])), // You might want to create a specific state for this
    );
  }

  Future<void> _onSyncNotes(
      SyncNotesEvent event, Emitter<NoteState> emit) async {
    emit(NoteLoading());
    final result = await repository.syncNotes();
    result.fold(
      (failure) => emit(NoteError(failure.message)),
      (_) => add(GetNotes()), // Refresh notes after sync
    );
  }
}
