import '../entities/question.dart';

class GenerateTieBreakerQuestions {
  List<Question> call(List<Question> allQuestions, List<String> tiedDimensions) {
    final filtered = allQuestions.where((q) => tiedDimensions.contains(q.dimension)).toList();
    filtered.shuffle();
    return filtered;
  }
}
