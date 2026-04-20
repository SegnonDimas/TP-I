import '../entities/question.dart';
import '../repositories/mbti_repository.dart';

class GetQuestions {
  final MbtiRepository repository;

  GetQuestions(this.repository);

  Future<List<Question>> call() async {
    final questions = await repository.getQuestions();
    questions.shuffle(); // Shuffle questions as requested
    return questions;
  }
}
