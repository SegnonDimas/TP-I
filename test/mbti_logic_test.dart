import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MBTI Logic Calculation', () {
    String calculateMbti(Map<String, int> scores) {
      String type = '';
      type += (scores['E'] ?? 0) >= (scores['I'] ?? 0) ? 'E' : 'I';
      type += (scores['S'] ?? 0) >= (scores['N'] ?? 0) ? 'S' : 'N';
      type += (scores['T'] ?? 0) >= (scores['F'] ?? 0) ? 'T' : 'F';
      type += (scores['J'] ?? 0) >= (scores['P'] ?? 0) ? 'J' : 'P';
      return type;
    }

    test('should return ISTJ when introverted, sensing, thinking, and judging scores are higher', () {
      final scores = {
        'E': 2, 'I': 8,
        'S': 7, 'N': 3,
        'T': 6, 'F': 4,
        'J': 9, 'P': 1,
      };
      expect(calculateMbti(scores), 'ISTJ');
    });

    test('should return ENFP when extroverted, intuitive, feeling, and perceiving scores are higher', () {
      final scores = {
        'E': 10, 'I': 0,
        'S': 2, 'N': 8,
        'T': 3, 'F': 7,
        'J': 4, 'P': 6,
      };
      expect(calculateMbti(scores), 'ENFP');
    });

    test('should favor first letter in case of tie (e.g., E over I)', () {
      final scores = {
        'E': 5, 'I': 5,
        'S': 5, 'N': 5,
        'T': 5, 'F': 5,
        'J': 5, 'P': 5,
      };
      expect(calculateMbti(scores), 'ESTJ');
    });
  });
}
