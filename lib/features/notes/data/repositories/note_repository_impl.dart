import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/local/note_local_data_source.dart';
import '../datasources/remote/note_remote_data_source.dart';
import '../models/note_model.dart';

@Injectable(as: NoteRepository)
class NoteRepositoryImpl implements NoteRepository {
  final NoteLocalDataSource _localDataSource;
  final NoteRemoteDataSource _remoteDataSource;

  NoteRepositoryImpl(this._localDataSource, this._remoteDataSource);

  @override
  Future<Either<Failure, List<Note>>> getNotes() async {
    try {
      final notes = await _localDataSource.getNotes();
      return Right(notes);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Note>> getNoteById(String id) async {
    try {
      final note = await _localDataSource.getNoteById(id);
      return Right(note);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Note>> createNote(Note note) async {
    try {
      final noteModel = NoteModel.fromEntity(note);
      await _localDataSource.insertNote(noteModel);
      return Right(noteModel);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Note>> updateNote(Note note) async {
    try {
      final noteModel = NoteModel.fromEntity(note);
      await _localDataSource.updateNote(noteModel);
      return Right(noteModel);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteNote(String id) async {
    try {
      await _localDataSource.deleteNote(id);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> generateSummary(String content) async {
    try {
      final summary = await _remoteDataSource.generateSummary(content);
      return Right(summary);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> syncNotes() async {
    try {
      final unsyncedNotes = await _localDataSource.getUnsyncedNotes();

      for (var note in unsyncedNotes) {
        try {
          final syncedNote = await _remoteDataSource.createNote(note);
          await _localDataSource.updateSyncStatus(
            syncedNote.id,
            SyncStatus.synced,
          );
        } catch (e) {
          await _localDataSource.updateSyncStatus(
            note.id,
            SyncStatus.syncError,
          );
        }
      }

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
