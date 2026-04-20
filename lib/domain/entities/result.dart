import 'package:equatable/equatable.dart';

class Result extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String? profession;
  final String? email;
  final String? whatsapp;
  final String? additionalInfo;
  final String? cohort;
  final String? school;
  final bool isMastercardScholar;
  final String status; // "completed" | "incomplete"
  final Map<String, int> scores; // {'E': 5, 'I': 2, ...}
  final String mbtiType;
  final String code;
  final DateTime date;

  const Result({
    required this.id,
    required this.userId,
    required this.userName,
    this.profession,
    this.email,
    this.whatsapp,
    this.additionalInfo,
    this.cohort,
    this.school,
    this.isMastercardScholar = false,
    this.status = "completed",
    required this.scores,
    required this.mbtiType,
    required this.code,
    required this.date,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        profession,
        email,
        whatsapp,
        additionalInfo,
        cohort,
        school,
        isMastercardScholar,
        status,
        scores,
        mbtiType,
        code,
        date
      ];
}
