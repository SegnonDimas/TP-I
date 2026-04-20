import '../entities/question.dart';
import '../entities/result.dart';
import '../entities/access_code.dart';

abstract class MbtiRepository {
  Future<List<Question>> getQuestions();
  Future<void> saveResult(Result result);
  Future<List<Result>> getAllResults();
  Future<void> updateResult(Result result);
  Future<void> deleteResult(String id);
  Future<List<Result>> getResultsByType(String mbtiType);
  Future<String> generateAccessCode(bool isMastercardScholar);
  Future<AccessCode?> validateAccessCode(String code);
}
