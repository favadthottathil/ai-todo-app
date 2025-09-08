import 'package:injectable/injectable.dart';

import '../../../../../core/network/api_client.dart';
import '../../models/note_model.dart';

abstract class NoteRemoteDataSource {
  Future<List<NoteModel>> getNotes();
  Future<NoteModel> createNote(NoteModel note);
  Future<NoteModel> updateNote(NoteModel note);
  Future<void> deleteNote(String id);
  Future<String> generateSummary(String content);
}

@Injectable(as: NoteRemoteDataSource)
class NoteRemoteDataSourceImpl implements NoteRemoteDataSource {
  final ApiClient _apiClient;

  NoteRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<NoteModel>> getNotes() async {
    final response = await _apiClient.get('/notes');
    return (response.data as List)
        .map((json) => NoteModel.fromJson(json))
        .toList();
  }

  @override
  Future<NoteModel> createNote(NoteModel note) async {
    final response = await _apiClient.post('/notes', data: note.toJson());
    return NoteModel.fromJson(response.data);
  }

  @override
  Future<NoteModel> updateNote(NoteModel note) async {
    final response =
        await _apiClient.put('/notes/${note.id}', data: note.toJson());
    return NoteModel.fromJson(response.data);
  }

  @override
  Future<void> deleteNote(String id) async {
    await _apiClient.delete('/notes/$id');
  }

  @override
  Future<String> generateSummary(String content) async {
    final response = await _apiClient.post('/notes/summarize', data: {
      'content': content,
    });
    return response.data['summary'];
  }
}
