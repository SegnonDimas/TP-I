import '../../domain/entities/question.dart';
import '../../domain/entities/result.dart';
import '../../domain/repositories/mbti_repository.dart';
import '../datasources/mbti_remote_data_source.dart';
import '../models/result_model.dart';

import '../../domain/entities/access_code.dart';

class MbtiRepositoryImpl implements MbtiRepository {
  final MbtiRemoteDataSource remoteDataSource;

  MbtiRepositoryImpl({required this.remoteDataSource});

  @override
  Future<String> generateAccessCode(bool isMastercardScholar) async {
    return await remoteDataSource.generateAccessCode(isMastercardScholar);
  }

  @override
  Future<AccessCode?> validateAccessCode(String code) async {
    return await remoteDataSource.validateAccessCode(code);
  }

  @override
  Future<List<Question>> getQuestions() async {
    return await remoteDataSource.getQuestions();
  }

  @override
  Future<void> saveResult(Result result) async {
    final resultModel = ResultModel(
      id: result.id,
      userId: result.userId,
      userName: result.userName,
      profession: result.profession,
      email: result.email,
      whatsapp: result.whatsapp,
      additionalInfo: result.additionalInfo,
      cohort: result.cohort,
      school: result.school,
      isMastercardScholar: result.isMastercardScholar,
      status: result.status,
      scores: result.scores,
      mbtiType: result.mbtiType,
      code: result.code,
      date: result.date,
    );
    await remoteDataSource.saveResult(resultModel);
  }

  @override
  Future<List<Result>> getAllResults() async {
    return await remoteDataSource.getAllResults();
  }

  @override
  Future<void> updateResult(Result result) async {
    final resultModel = ResultModel(
      id: result.id,
      userId: result.userId,
      userName: result.userName,
      profession: result.profession,
      email: result.email,
      whatsapp: result.whatsapp,
      additionalInfo: result.additionalInfo,
      cohort: result.cohort,
      school: result.school,
      isMastercardScholar: result.isMastercardScholar,
      status: result.status,
      scores: result.scores,
      mbtiType: result.mbtiType,
      code: result.code,
      date: result.date,
    );
    await remoteDataSource.updateResult(resultModel);
  }

  @override
  Future<void> deleteResult(String id) async {
    await remoteDataSource.deleteResult(id);
  }

  @override
  Future<List<Result>> getResultsByType(String mbtiType) async {
    return await remoteDataSource.getResultsByType(mbtiType);
  }
}
