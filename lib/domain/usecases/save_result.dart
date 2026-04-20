import '../entities/result.dart';
import '../repositories/mbti_repository.dart';

class SaveResult {
  final MbtiRepository repository;

  SaveResult(this.repository);

  Future<void> call(Result result) async {
    return await repository.saveResult(result);
  }
}
