import '../entities/result.dart';
import '../repositories/mbti_repository.dart';

class GetResults {
  final MbtiRepository repository;

  GetResults(this.repository);

  Future<List<Result>> call() async {
    return await repository.getAllResults();
  }
}
