import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/result.dart';

class ResultModel extends Result {
  const ResultModel({
    required super.id,
    required super.userId,
    required super.userName,
    super.profession,
    super.email,
    super.whatsapp,
    super.additionalInfo,
    super.cohort,
    super.school,
    super.isMastercardScholar = false,
    super.status = "completed",
    required super.scores,
    required super.mbtiType,
    required super.code,
    required super.date,
  });

  factory ResultModel.fromJson(Map<String, dynamic> json, String id) {
    return ResultModel(
      id: id,
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? 'Anonyme',
      profession: json['profession'],
      email: json['email'],
      whatsapp: json['whatsapp'],
      additionalInfo: json['additionalInfo'],
      cohort: json['cohort'],
      school: json['school'],
      isMastercardScholar: json['isMastercardScholar'] ?? false,
      status: json['status'] ?? "completed",
      scores: Map<String, int>.from(json['scores'] ?? {}),
      mbtiType: json['mbtiType'] ?? '',
      code: json['code'] ?? '',
      date: json['date'] != null ? (json['date'] as Timestamp).toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'profession': profession,
      'email': email,
      'whatsapp': whatsapp,
      'additionalInfo': additionalInfo,
      'cohort': cohort,
      'school': school,
      'isMastercardScholar': isMastercardScholar,
      'status': status,
      'scores': Map<String, dynamic>.from(scores),
      'mbtiType': mbtiType,
      'code': code,
      'date': Timestamp.fromDate(date),
    };
  }
}
