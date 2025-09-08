import 'package:injectable/injectable.dart';

import '../../models/note_model.dart';
import 'database_helper.dart';

abstract class NoteLocalDataSource {
  Future<List<NoteModel>> getNotes();
  Future<NoteModel> getNoteById(String id);
  Future<void> insertNote(NoteModel note);
  Future<void> updateNote(NoteModel note);
  Future<void> deleteNote(String id);
  Future<List<NoteModel>> getUnsyncedNotes();
  Future<void> updateSyncStatus(String id, SyncStatus status);
}

@Injectable(as: NoteLocalDataSource)
class NoteLocalDataSourceImpl implements NoteLocalDataSource {
  final DatabaseHelper _databaseHelper;

  NoteLocalDataSourceImpl(this._databaseHelper);

  @override
  Future<List<NoteModel>> getNotes() async {
    return await _databaseHelper.getNotes();
  }

  @override
  Future<NoteModel> getNoteById(String id) async {
    return await _databaseHelper.getNoteById(id);
  }

  @override
  Future<void> insertNote(NoteModel note) async {
    await _databaseHelper.insertNote(note);
  }

  @override
  Future<void> updateNote(NoteModel note) async {
    await _databaseHelper.updateNote(note);
  }

  @override
  Future<void> deleteNote(String id) async {
    await _databaseHelper.deleteNote(id);
  }

  @override
  Future<List<NoteModel>> getUnsyncedNotes() async {
    return await _databaseHelper.getUnsyncedNotes();
  }

  @override
  Future<void> updateSyncStatus(String id, SyncStatus status) async {
    await _databaseHelper.updateSyncStatus(id, status);
  }
}
