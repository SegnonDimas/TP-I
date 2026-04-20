import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'data/datasources/mbti_remote_data_source.dart';
import 'data/repositories/mbti_repository_impl.dart';
import 'domain/repositories/mbti_repository.dart';
import 'domain/usecases/detect_ties.dart';
import 'domain/usecases/generate_tie_breaker_questions.dart';
import 'domain/usecases/get_questions.dart';
import 'domain/usecases/get_results.dart';
import 'domain/usecases/save_result.dart';
import 'presentation/blocs/question_bloc.dart';
import 'presentation/blocs/result_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Blocs
  sl.registerFactory(() => QuestionBloc(
        getQuestions: sl(),
        detectTies: sl(),
        generateTieBreakerQuestions: sl(),
      ));
  sl.registerFactory(() => ResultBloc(
        saveResult: sl(),
        getResults: sl(),
        repository: sl(),
      ));

  // Use cases
  sl.registerLazySingleton(() => GetQuestions(sl()));
  sl.registerLazySingleton(() => SaveResult(sl()));
  sl.registerLazySingleton(() => GetResults(sl()));
  sl.registerLazySingleton(() => DetectTies());
  sl.registerLazySingleton(() => GenerateTieBreakerQuestions());

  // Repository
  sl.registerLazySingleton<MbtiRepository>(
    () => MbtiRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<MbtiRemoteDataSource>(
    () => MbtiRemoteDataSourceImpl(firestore: sl()),
  );

  // External
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseAuth.instance);
}
