// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../features/notes/data/datasources/local/database_helper.dart'
    as _i661;
import '../../features/notes/data/datasources/local/note_local_data_source.dart'
    as _i736;
import '../../features/notes/data/datasources/remote/note_remote_data_source.dart'
    as _i710;
import '../../features/notes/data/repositories/note_repository_impl.dart'
    as _i559;
import '../../features/notes/data/services/openai_service.dart' as _i82;
import '../../features/notes/data/services/voice_input_service.dart' as _i143;
import '../../features/notes/domain/repositories/note_repository.dart' as _i539;
import '../../features/notes/domain/usecases/create_note.dart' as _i1060;
import '../../features/notes/presentation/bloc/note_bloc.dart' as _i895;
import '../network/api_client.dart' as _i557;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.singleton<_i82.GeminiService>(() => _i82.GeminiService());
    gh.singleton<_i143.VoiceInputService>(() => _i143.VoiceInputService());
    gh.singleton<_i661.DatabaseHelper>(() => _i661.DatabaseHelper());
    gh.singleton<_i557.ApiClient>(() => _i557.ApiClient());
    gh.factory<_i736.NoteLocalDataSource>(
        () => _i736.NoteLocalDataSourceImpl(gh<_i661.DatabaseHelper>()));
    gh.factory<_i710.NoteRemoteDataSource>(
        () => _i710.NoteRemoteDataSourceImpl(gh<_i557.ApiClient>()));
    gh.factory<_i539.NoteRepository>(() => _i559.NoteRepositoryImpl(
          gh<_i736.NoteLocalDataSource>(),
          gh<_i710.NoteRemoteDataSource>(),
        ));
    gh.factory<_i1060.CreateNote>(
        () => _i1060.CreateNote(gh<_i539.NoteRepository>()));
    gh.factory<_i895.NoteBloc>(
        () => _i895.NoteBloc(gh<_i539.NoteRepository>()));
    return this;
  }
}
