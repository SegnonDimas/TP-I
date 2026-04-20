class DetectTies {
  List<String> call(Map<String, int> scores) {
    final List<String> tiedDimensions = [];
    final pairs = [
      ['E', 'I'],
      ['S', 'N'],
      ['T', 'F'],
      ['J', 'P']
    ];

    for (var pair in pairs) {
      final score1 = scores[pair[0]] ?? 0;
      final score2 = scores[pair[1]] ?? 0;
      if (score1 == score2) {
        tiedDimensions.addAll(pair);
      }
    }
    return tiedDimensions;
  }
}
